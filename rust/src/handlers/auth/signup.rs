use serde::{Serialize, Deserialize};
use std::sync::Arc;
use axum::{Json, extract::{State, Path}, response::Html};
use bcrypt::{hash, DEFAULT_COST};
use chrono::{Utc, Duration};
use jsonwebtoken::{encode, Header, EncodingKey, decode, DecodingKey, Validation};
use lettre::{SmtpTransport,Transport, transport::smtp::authentication::Credentials};
use sqlx::Row;
use tera::Context;

use crate::{utils::*, AppState};

#[derive(Serialize, Deserialize)]
struct VerificationToken {
    email: String,
    student_number: String,
    exp: usize,
}
#[derive(Deserialize, Debug)]
pub struct SignupRequest {
    email: String,
    password: String,
    student_number: String,
    name: String,
}
#[derive(Serialize)]
pub struct SignupResponse {
    message: String,
}
pub async fn handler_signup_request(
    State(state): State<Arc<AppState>>,
    Json(payload): Json<SignupRequest>
) -> (axum::http::StatusCode, Json<SignupResponse>) {

    // println!("received signup request\n{:?}", payload);

    // ================================================= 이메일 확인

    if !payload.email.ends_with("@ksa.hs.kr") {
        return (
            axum::http::StatusCode::BAD_REQUEST,
            Json(SignupResponse { message: "Please enter your @ksa.hs.kr email".to_string() })
        );
    }

    // ================================================= 중복 확인

    let existing_user_result = sqlx::query(
        "SELECT id, status FROM users WHERE username = ?"
    )
        .bind(&payload.student_number)
        .fetch_optional(&state.sql_pool)
        .await;

    match existing_user_result {
        Ok(Some(row)) => {
            let status: String = row.get("status");
            if ["A", "P"].contains(&status.as_str())  {
                return (
                    axum::http::StatusCode::CONFLICT,
                    Json(SignupResponse { message: "이미 가입된 계정입니다.".to_string() })
                );
            }
        }
        Err(e) => {
            eprintln!("회원가입 중 DB 조회 에러: {:?}", e);
            return (
                axum::http::StatusCode::INTERNAL_SERVER_ERROR,
                Json(SignupResponse { message: "Internal server error.".to_string() })
            );
        }
        Ok(None) => (),
    }

    // ================================================= 비밀번호 암호화

    let hashed_password = match hash(&payload.password, DEFAULT_COST) {
        Ok(hashed) => hashed,
        Err(e) => {
            eprintln!("비밀번호 해시 중 에러: {:?}", e);
            return (
                axum::http::StatusCode::INTERNAL_SERVER_ERROR,
                Json(SignupResponse { message: "Internal server error.".to_string() })
            );
        }
    };

    // ================================================= 이메일 암호화

    let encrypted_email = match crypto::encrypt(&state.encryption_key, &payload.email) {
        Ok(encrypted_email) => encrypted_email,
        Err(e) => {
            eprintln!("이메일 암호화 중 에러: {:?}", e);
            return (
                axum::http::StatusCode::INTERNAL_SERVER_ERROR,
                Json(SignupResponse { message: "Internal server error.".to_string() })
            );
        }
    };

    // ================================================= 저장

    let insert_result = sqlx::query(
        r#"
        INSERT INTO users (username, password, email, name)
        VALUES (?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE
            password = VALUES(password),
            email = VALUES(email),
            status = 'P'
        "#
    )
        .bind(&payload.student_number)
        .bind(&hashed_password)
        .bind(&encrypted_email)
        .bind(&payload.name)
        .execute(&state.sql_pool)
        .await;

    match insert_result {
        Ok(_) => {},
        Err(e) => {
            eprintln!("회원가입 중 DB 저장 에러: {:?}", e);
            return (
                axum::http::StatusCode::INTERNAL_SERVER_ERROR,
                Json(SignupResponse { message: "Internal server error.".to_string() })
            );
        }
    }

    // ================================================= 이메일 인증

    let expiration = Utc::now() + Duration::hours(24);
    let claims = VerificationToken {
        email: payload.email.clone(),
        student_number: payload.student_number.clone(),
        exp: expiration.timestamp() as usize,
    };

    let token = match encode(&Header::default(), &claims, &EncodingKey::from_secret(state.token_secret.as_ref())) {
        Ok(t) => t,
        Err(_) => return (axum::http::StatusCode::INTERNAL_SERVER_ERROR, Json(SignupResponse { message: "토큰 생성 실패".into() })),
    };

    let verification_link = format!("https://{}/signup/verify/{}", state.server_domain, token);

    match send_verification_email(
        &payload.email,
        &verification_link,
        &state.smtp_user,
        &state.smtp_pass
    ).await {
        Ok(_) => {
            (
                axum::http::StatusCode::CREATED,
                Json(SignupResponse {
                    message: "Email sent.".to_string(),
                })
            )
        }
        Err(_) => {
            (
                axum::http::StatusCode::INTERNAL_SERVER_ERROR,
                Json(SignupResponse { message: "Internal server error.".to_string() })
            )
        }
    }
}
pub async fn send_verification_email(
    to_email: &str,
    link: &str,
    smtp_user: &str,
    smtp_pass: &str,
) -> Result<(), Box<dyn std::error::Error>> {
    let email = lettre::Message::builder()
        .from("Pingo <pingo.support@gmail.com>".parse()?)
        .to(to_email.parse()?)
        .subject("[Pingo] 이메일 인증을 완료해주세요 / Please verify your email")
        .header(lettre::message::header::ContentType::TEXT_HTML)
        .body(format!(
            r#"
            <div style="font-family: sans-serif; line-height: 1.6;">
                <h2>안녕하세요! Pingo입니다.</h2>

                <p>아래 버튼을 클릭하여 회원가입을 완료해주세요:</p>
                <a href="{link}" style="display: inline-block; padding: 10px 20px; background-color: #4C66A5; color: white; text-decoration: none; border-radius: 5px;">인증하기</a>

                <br><br><hr><br>

                <h2>Hello! This is Pingo.</h2>
                <p>Please click the button below to complete your registration:</p>
                <a href="{link}" style="display: inline-block; padding: 10px 20px; background-color: #4C66A5; color: white; text-decoration: none; border-radius: 5px;">Verify Email</a>

                <br><br>
                <p style="color: #888; font-size: 12px;">
                    이 메일은 발신 전용입니다. 문의사항은 관리자에게 연락주세요.<br>
                    This is a send-only email. If you have any questions, please contact the administrator.
                </p>
            </div>
            "#,
            link = link
        ))?;

    let creds = Credentials::new(smtp_user.to_string(), smtp_pass.to_string());

    let mailer = SmtpTransport::relay("smtp.gmail.com")?
        .credentials(creds)
        .port(465)
        .build();

    let res = tokio::task::spawn_blocking(move || {
        mailer.send(&email)
    }).await;

    match res {
        Ok(Ok(_)) => Ok(()),
        _ => Err("Mail delivery failed".into()),
    }
}

// ==================================================================

pub async fn handler_verify(
    State(state): State<Arc<AppState>>,
    Path(token): Path<String>,
) -> Html<String> {
    let mut context = Context::new();

    // ============================================= 토큰 검증
    let decoding_key = DecodingKey::from_secret(state.token_secret.as_ref());
    let token_data = decode::<VerificationToken>(
        &token,
        &decoding_key,
        &Validation::default(),
    );

    let rendered = match token_data {
        Ok(data) => {
            let student_number = data.claims.student_number;

            // ============================================= DB 업데이트
            let result = sqlx::query(
                "UPDATE users SET status = 'A' WHERE username = ? AND status = 'P'"
            )
                .bind(&student_number)
                .execute(&state.sql_pool)
                .await;

            match result {
                Ok(res) if res.rows_affected() > 0 => {
                    context.insert("status", "success");
                }
                _ => {
                    context.insert("status", "invalid");
                }
            }
            state.tera.render("verify_result.html", &context)
        }
        Err(_) => {
            context.insert("status", "expired");
            state.tera.render("verify_result.html", &context)
        }
    };

    match rendered {
        Ok(html) => Html(html),
        Err(e) => {
            eprintln!("Tera 렌더링 에러: {}", e);
            Html("<h1>Internal server error.</h1>".into())
        }
    }
}

// ========================================================
#[derive(Deserialize)]
pub struct ResendVerificationRequest {
    pub student_number: String,
    pub password: String,
    pub email: String,
}
pub async fn handler_resend_verification(
    State(state): State<Arc<AppState>>,
    Json(payload): Json<ResendVerificationRequest>
) -> (axum::http::StatusCode, Json<SignupResponse>) {

    let user_row = sqlx::query(
        "SELECT password, status, email FROM users WHERE username = ?"
    )
        .bind(&payload.student_number)
        .fetch_optional(&state.sql_pool)
        .await;

    match user_row {
        Ok(Some(row)) => {
            let db_password: String = row.get("password");
            let status: String = row.get("status");

            if status == "A" {
                return (axum::http::StatusCode::BAD_REQUEST, Json(SignupResponse { message: "이미 인증된 계정입니다.".into() }));
            }

            if !bcrypt::verify(&payload.password, &db_password).unwrap_or(false) {
                return (axum::http::StatusCode::UNAUTHORIZED, Json(SignupResponse { message: "Invalid auth info".into() }));
            }

            // =================== 이메일 검증

            let db_email: String = row.get("email");
            let decrypted_db_email = crypto::decrypt(&state.encryption_key, &db_email).unwrap_or_default();

            if decrypted_db_email != payload.email {
                return (axum::http::StatusCode::UNAUTHORIZED, Json(SignupResponse { message: "Invalid auth info".into() }));
            }

            // ===================

            let expiration = Utc::now() + Duration::hours(24);
            let claims = VerificationToken {
                email: payload.email.clone(),
                student_number: payload.student_number.clone(),
                exp: expiration.timestamp() as usize,
            };

            let token = match encode(&Header::default(), &claims, &EncodingKey::from_secret(state.token_secret.as_ref())) {
                Ok(t) => t,
                Err(_) => return (axum::http::StatusCode::INTERNAL_SERVER_ERROR, Json(SignupResponse { message: "토큰 생성 실패".into() })),
            };

            let verification_link = format!("https://{}/signup/verify/{}", state.server_domain, token);

            match send_verification_email(&payload.email, &verification_link, &state.smtp_user, &state.smtp_pass).await {
                Ok(_) => (axum::http::StatusCode::OK, Json(SignupResponse { message: "인증 메일이 재발송되었습니다.".into() })),
                Err(_) => (axum::http::StatusCode::INTERNAL_SERVER_ERROR, Json(SignupResponse { message: "메일 발송 실패".into() })),
            }
        }
        _ => {
            let _ = bcrypt::verify("dummy", "$2b$12$dummyhashdummyhashdummyhashdummyhashdummy");
            (axum::http::StatusCode::UNAUTHORIZED, Json(SignupResponse { message: "Invalid auth info".into() }))
        }
    }
}
