use axum::Json;
use serde::{Serialize, Deserialize};
use std::sync::Arc;
use axum::extract::State;
use sqlx::Row;
use jsonwebtoken::{encode, Header, EncodingKey};
use chrono::{Utc, Duration};
use crate::{AppState, utils::token};

#[derive(Deserialize)]
pub struct LoginRequest {
    username: String,
    password: String,
}
#[derive(Serialize)]
pub struct LoginResponse {
    message: String,
    #[serde(skip_serializing_if = "Option::is_none")]
    token: Option<String>,
}
pub async fn handler_login(
    State(state): State<Arc<AppState>>,
    Json(payload): Json<LoginRequest>
) -> (axum::http::StatusCode, Json<LoginResponse>) {
    let user = sqlx::query(
        "SELECT password, name, status FROM users WHERE username = ?",
    )
        .bind(&payload.username)
        .fetch_optional(&state.sql_pool)
        .await;

    match user {
        Ok(Some(user_row)) => {
            let db_password: String = user_row.get("password");
            let db_name: String = user_row.get("name");
            let status: String = user_row.get("status");
            if bcrypt::verify(&payload.password, &db_password).unwrap_or(false) {
                if status == "P" {
                    return (
                        axum::http::StatusCode::FORBIDDEN,
                        Json(LoginResponse {
                            message: "이메일 인증이 완료되지 않았습니다. 메일함을 확인해주세요.".to_string(),
                            token: None,
                        }),
                    );
                }
                if status != "A" {
                    return (
                        axum::http::StatusCode::UNAUTHORIZED,
                        Json(LoginResponse {
                            message: "사용자이름 또는 비밀번호가 일치하지 않습니다.".to_string(),
                            token: None,
                        }),
                    )
                }

                let expiration = Utc::now()
                    .checked_add_signed(Duration::days(30))
                    .expect("valid timestamp")
                    .timestamp() as usize;

                let claims = token::Claims {
                    sub: payload.username.clone(),
                    exp: expiration,
                };

                let token = encode(&Header::default(), &claims, &EncodingKey::from_secret(state.token_secret.as_ref()));
                match token {
                    Ok(token) => {
                        (
                            axum::http::StatusCode::OK,
                            Json(LoginResponse {
                                message: format!("Welcome, {}!", db_name),
                                token: Some(token),
                            }),
                        )
                    }
                    Err(e) => {
                        eprintln!("토큰 생성 중 에러: {}", e);
                        (
                            axum::http::StatusCode::INTERNAL_SERVER_ERROR,
                            Json(LoginResponse {
                                message: "Internal server error.".to_string(),
                                token: None,
                            }),
                        )
                    }
                }
            }
            else {
                (
                    axum::http::StatusCode::UNAUTHORIZED,
                    Json(LoginResponse {
                        message: "사용자이름 또는 비밀번호가 일치하지 않습니다.".to_string(),
                        token: None,
                    }),
                )
            }
        }
        Ok(None) => {
            let dummy_hash = "$2b$12$Z8ZvStGRVACoQe8uIjkmCOm8G/GJvbtXU5wtS95fKQ/H.I6QVcgoy";
            let _ = bcrypt::verify(&payload.password, dummy_hash);

            (
                axum::http::StatusCode::UNAUTHORIZED,
                Json(LoginResponse {
                    message: "사용자이름 또는 비밀번호가 일치하지 않습니다.".to_string(),
                    token: None,
                }),
            )
        }
        Err(e) => {
            eprintln!("로그인 중 DB 조회 에러: {:?}", e);
            (
                axum::http::StatusCode::INTERNAL_SERVER_ERROR,
                Json(LoginResponse {
                    message: "Internal server error.".to_string(),
                    token: None,
                }),
            )
        }
    }
}


