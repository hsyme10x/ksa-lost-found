use std::sync::Arc;
use axum::{
    extract::{State, Json},
    http::{StatusCode, HeaderMap}
};
use serde::{Deserialize, Serialize};
use sqlx::Row;
use crate::{AppState, utils::token};

#[derive(Deserialize)]
pub struct UpdateSettingsRequest {
    pub language: Option<String>,
    pub theme: Option<String>,
}

#[derive(Serialize)]
pub struct SettingsResponse {
    pub message: String,
    pub data: Option<UserSettings>,
}

#[derive(Serialize)]
pub struct UserSettings {
    pub language: String,
    pub theme: String,
}

pub async fn handler_get_settings(
    State(state): State<Arc<AppState>>,
    headers: HeaderMap,
) -> (StatusCode, Json<SettingsResponse>) {

    // ========================================== 토큰

    let username = match token::extract_username_from_header(&headers, &state.token_secret) {
        Some(name) => name,
        None => return (StatusCode::UNAUTHORIZED, Json(SettingsResponse {
            message: "Unauthorized".into(),
            data: None,
        })),
    };

    // ========================================== db 조회

    let row = sqlx::query("SELECT language, theme FROM users WHERE username = ?")
        .bind(username)
        .fetch_optional(&state.sql_pool)
        .await;

    match row {
        Ok(Some(row)) => {
            (StatusCode::OK, Json(SettingsResponse {
                message: "success".into(),
                data: Some(UserSettings {
                    language: row.get("language"),
                    theme: row.get("theme"),
                }),
            }))
        }
        _ => (StatusCode::NOT_FOUND, Json(SettingsResponse {
            message: "User not found".into(),
            data: None,
        })),
    }
}

pub async fn handler_update_settings(
    State(state): State<Arc<AppState>>,
    headers: HeaderMap,
    Json(payload): Json<UpdateSettingsRequest>,
) -> (StatusCode, Json<SettingsResponse>) {
    let username = match token::extract_username_from_header(&headers, &state.token_secret) {
        Some(name) => name,
        None => return (StatusCode::UNAUTHORIZED, Json(SettingsResponse {
            message: "Unauthorized".into(),
            data: None,
        })),
    };

    // ========================================== 쿼리

    let res = sqlx::query(
        r#"
        UPDATE users
        SET
            language = COALESCE(?, language),
            theme = COALESCE(?, theme)
        WHERE username = ?
        "#
    )
        .bind(payload.language)
        .bind(payload.theme)
        .bind(username)
        .execute(&state.sql_pool)
        .await;

    match res {
        Ok(_) => (StatusCode::OK, Json(SettingsResponse {
            message: "Settings updated".into(),
            data: None,
        })),
        Err(e) => {
            eprintln!("Update Error: {:?}", e);
            (StatusCode::INTERNAL_SERVER_ERROR, Json(SettingsResponse {
                message: "Internal server error".into(),
                data: None,
            }))
        }
    }
}