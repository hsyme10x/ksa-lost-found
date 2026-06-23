use std::sync::Arc;
use axum::{
    extract::{State, Path}, Json,
    http::{StatusCode, HeaderMap}
};
use serde::{Serialize, Deserialize};
use sqlx::{FromRow, MySqlConnection, Row};
use serde_json::json;
use reqwest::header::{AUTHORIZATION, CONTENT_TYPE};
use yup_oauth2::ServiceAccountAuthenticator;
use crate::{AppState, utils::token};

#[derive(Deserialize)]
pub struct FcmTokenRequest {
    pub token: String,
}
#[derive(Serialize)]
pub struct FcmTokenResponse {
    pub message: String,
}
pub async fn handler_update_fcm_token(
    State(state): State<Arc<AppState>>,
    headers: HeaderMap,
    Json(payload): Json<FcmTokenRequest>,
) -> (StatusCode, Json<FcmTokenResponse>) {
    let username = match token::extract_username_from_header(&headers, &state.token_secret) {
        Some(name) => name,
        None => return (StatusCode::UNAUTHORIZED, Json(FcmTokenResponse { message: "Unauthorized".into() })),
    };

    let result = sqlx::query("UPDATE users SET fcm_token = ? WHERE username = ?")
        .bind(&payload.token)
        .bind(&username)
        .execute(&state.sql_pool)
        .await;

    match result {
        Ok(_) => (StatusCode::OK, Json(FcmTokenResponse { message: "Token updated".into() })),
        Err(e) => {
            eprintln!("FCM Token Update Error: {:?}", e);
            (StatusCode::INTERNAL_SERVER_ERROR, Json(FcmTokenResponse { message: "DB Error".into() }))
        }
    }
}

// ==========================================================

#[derive(Serialize, FromRow)]
pub struct NotificationResponse {
    pub id: i64,
    #[sqlx(rename = "n_type")]
    pub n_type: String,
    pub title: String,
    pub message: String,
    pub related_id: Option<i64>,
    pub is_read: bool,
    pub created_at: String,
}

pub async fn get_notifications(
    State(state): State<Arc<AppState>>,
    headers: HeaderMap,
) -> (StatusCode, Json<Vec<NotificationResponse>>) {
    let username = match token::extract_username_from_header(&headers, &state.token_secret) {
        Some(name) => name,
        None => return (StatusCode::UNAUTHORIZED, Json(vec![])),
    };

    let user_id: i64 = match sqlx::query_scalar("SELECT id FROM users WHERE username = ?")
        .bind(&username)
        .fetch_one(&state.sql_pool)
        .await {
        Ok(id) => id,
        Err(_) => return (StatusCode::UNAUTHORIZED, Json(vec![])),
    };

    let result = sqlx::query_as::<sqlx::MySql, NotificationResponse>(
        r#"
        SELECT id, type as n_type, title, message, related_id, is_read,
               DATE_FORMAT(created_at, '%Y-%m-%d %H:%i') as created_at
        FROM notifications
        WHERE user_id = ?
        ORDER BY created_at DESC LIMIT 50
        "#
    )
        .bind(user_id)
        .fetch_all(&state.sql_pool)
        .await;

    match result {
        Ok(rows) => (StatusCode::OK, Json(rows)),
        Err(e) => {
            eprintln!("DB Error: {:?}", e);
            (StatusCode::INTERNAL_SERVER_ERROR, Json(vec![]))
        }
    }
}

// ==========================================================

pub async fn read_notification(
    State(state): State<Arc<AppState>>,
    Path(notification_id): Path<i64>,
) -> StatusCode {
    let result = sqlx::query("UPDATE notifications SET is_read = TRUE WHERE id = ?")
        .bind(notification_id)
        .execute(&state.sql_pool)
        .await;

    match result {
        Ok(_) => StatusCode::OK,
        Err(e) => {
            eprintln!("DB Error: {:?}", e);
            StatusCode::INTERNAL_SERVER_ERROR
        },
    }
}

// ==========================================================

pub async fn handler_delete_notification(
    headers: HeaderMap,
    State(state): State<Arc<AppState>>,
    Path(notification_id): Path<i64>,
) -> StatusCode {
    let _username = match token::extract_username_from_header(&headers, &state.token_secret) {
        Some(name) => name,
        None => return StatusCode::UNAUTHORIZED,
    };

    // =====================================================

    let result = sqlx::query("DELETE FroM notifications WHERE id = ?")
        .bind(notification_id)
        .execute(&state.sql_pool)
        .await;

    match result {
        Ok(_) => StatusCode::OK,
        Err(e) => {
            eprintln!("DB Error: {:?}", e);
            StatusCode::INTERNAL_SERVER_ERROR
        },
    }
}

// ==========================================================

pub async fn create_notification(
    executor: &mut MySqlConnection,
    user_id: i64,
    notif_type: &str,
    title_ko: &str,
    title_en: &str,
    message_ko: &str,
    message_en: &str,
    related_id: u64,
) -> Result<u64, sqlx::Error> {
    // 유저의 언어 설정 & FCM 토큰
    let user_info = sqlx::query(
        "SELECT language, fcm_token FROM users WHERE id = ?"
    )
        .bind(user_id)
        .fetch_one(&mut *executor)
        .await?;

    let lang: String = user_info.get("language");
    let device_token: Option<String> = user_info.get("fcm_token");

    // 텍스트 결정
    let (final_title, final_msg) = if lang == "en" {
        (title_en, message_en)
    } else {
        (title_ko, message_ko)
    };

    // 알림 저장
    let result = sqlx::query(
        r#"
    INSERT INTO notifications (user_id, type, title, message, related_id)
    VALUES (?, ?, ?, ?, ?)
    "#
    )
        .bind(user_id)
        .bind(notif_type)
        .bind(final_title)
        .bind(final_msg)
        .bind(related_id)
        .execute(executor)
        .await?;

    if let Some(token) = device_token {
        if !token.is_empty() {
            let t = final_title.to_string();
            let m = final_msg.to_string();

            // 비동기로 FCM 발송
            tokio::spawn(async move {
                if let Err(e) = send_fcm_notification(&token, &t, &m).await {
                    eprintln!("FCM 발송 에러: {:?}", e);
                }
            });
        }
    }

    Ok(result.last_insert_id())
}

// ==========================================================

pub async fn send_fcm_notification(device_token: &str, title: &str, body: &str) -> Result<(), Box<dyn std::error::Error>> {
    // 서비스 계정 JSON 로드
    let secret = yup_oauth2::read_service_account_key("service-account.json").await?;

    // Google OAuth2 토큰 획득
    let auth = ServiceAccountAuthenticator::builder(secret).build().await?;
    let scopes = &["https://www.googleapis.com/auth/firebase.messaging"];
    let token = auth.token(scopes).await?;

    // CM 메시지 구조체 생성 (FCM v1 API 기준)
    let payload = json!({
        "message": {
            "token": device_token,
            "notification": {
                "title": title,
                "body": body
            },
            "android": {
                "notification": {
                    "click_action": "TOP_STORY_ACTIVITY"
                }
            },
            "apns": {
                "payload": {
                    "aps": {
                        "category": "NEW_MESSAGE_CATEGORY"
                    }
                }
            }
        }
    });

    // HTTP POST 요청 발송
    let client = reqwest::Client::new();
    let project_id = "pingo-11f35";
    let url = format!("https://fcm.googleapis.com/v1/projects/{}/messages:send", project_id);

    let response = client
        .post(&url)
        .header(AUTHORIZATION, format!("Bearer {}", token.token().unwrap_or_default()))
        .header(CONTENT_TYPE, "application/json")
        .json(&payload)
        .send()
        .await?;

    if response.status().is_success() {
        // println!("알림 발송 성공!");
    } else {
        // let err_text = response.text().await?;
        // println!("알림 발송 실패: {}", err_text);
    }

    Ok(())
}
