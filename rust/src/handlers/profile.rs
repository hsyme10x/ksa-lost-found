use axum::{
    http::{StatusCode, HeaderMap},
    Json, extract::State,
};
use sqlx::Row;
use std::sync::Arc;
use bcrypt::DEFAULT_COST;
use serde::{Deserialize, Serialize};
use crate::{AppState, utils::{crypto, token}};

#[derive(Serialize)]
pub struct ProfileInfoResponse {
    name: String,
    username: String,
    email: String,
    created_at: String,
    updated_at: String,
}
pub async fn handler_profile_info(
    State(state): State<Arc<AppState>>,
    headers: HeaderMap,
) -> (StatusCode, Json<ProfileInfoResponse>) {

    let fail_json = Json(ProfileInfoResponse {
        name: "Unable to load".to_string(),
        username: "Unable to load".to_string(),
        email: "Unable to load".to_string(),
        created_at: "Unable to load".to_string(),
        updated_at: "Unable to load".to_string(),
    });

    let username = match token::extract_username_from_header(&headers, &state.token_secret) {
        Some(name) => name,
        None => return (
            StatusCode::UNAUTHORIZED,
            fail_json
        ),
    };

    // ================================================== 토큰 DB조회
    let user_row = sqlx::query(
        "SELECT
        username,
        name,
        email,
        DATE_FORMAT(created_at, '%Y-%m-%d %H:%i:%s') as created_at,
        DATE_FORMAT(updated_at, '%Y-%m-%d %H:%i:%s') as updated_at
        FROM users WHERE username = ?"
    )
        .bind(&username)
        .fetch_optional(&state.sql_pool)
        .await;

    match user_row {
        Ok(Some(row)) => {
            // ================================== 이메일 복호화

            let decrypted_email = crypto::decrypt(&state.encryption_key, row.get("email"))
                .unwrap_or_else(|_| "Unable to load".to_string());

            // ==================================

            (
                StatusCode::OK,
                Json(ProfileInfoResponse {
                    name: row.get("name"),
                    username: row.get("username"),
                    email: decrypted_email,
                    created_at: row.get("created_at"),
                    updated_at: row.get("updated_at"),
                }),
            )
        }
        Ok(None) => {
            (StatusCode::UNAUTHORIZED, fail_json)
        }
        Err(e) => {
            eprintln!("DB 조회 중 에러: {:?}", e);
            (StatusCode::INTERNAL_SERVER_ERROR, fail_json)
        }
    }
}

// ===============================================================

#[derive(Deserialize)]
pub struct ChangePasswordRequest {
    current_password: String,
    new_password: String,
}
#[derive(Serialize)]
pub struct ChangePasswordResponse {
    pub message: String,
}
pub async fn handler_change_password(
    State(state): State<Arc<AppState>>,
    headers: HeaderMap,
    Json(payload): Json<ChangePasswordRequest>,
) -> (StatusCode, Json<ChangePasswordResponse>) {
    // =============================
    let username = match token::extract_username_from_header(&headers, &state.token_secret) {
        Some(name) => name,
        None => return (
            StatusCode::UNAUTHORIZED,
            Json(ChangePasswordResponse {
                message: "Please sign in.".to_string(),
            }),
        ),
    };

    // =============================
    let user_row = sqlx::query("SELECT password FROM users WHERE username = ?")
        .bind(&username)
        .fetch_optional(&state.sql_pool)
        .await;

    match user_row {
        Ok(Some(row)) => {
            let db_password_hash: String = row.get("password");

            // =============================
            if !bcrypt::verify(&payload.current_password, &db_password_hash).unwrap_or(false) {
                return (
                    StatusCode::BAD_REQUEST,
                    Json(ChangePasswordResponse {
                        message: "현재 비밀번호가 일치하지 않습니다.".to_string(),
                    }),
                );
            }

            // ============================= 새 비밀번호 해싱
            let new_password_hash = match bcrypt::hash(&payload.new_password, DEFAULT_COST) {
                Ok(h) => h,
                Err(_) => return (
                    StatusCode::INTERNAL_SERVER_ERROR,
                    Json(ChangePasswordResponse {
                        message: "Internal server error.".to_string(),
                    }),
                ),
            };

            // =============================== DB
            let update_result = sqlx::query(
                "UPDATE users SET password = ?, updated_at = NOW() WHERE username = ?"
            )
                .bind(new_password_hash)
                .bind(&username)
                .execute(&state.sql_pool)
                .await;

            match update_result {
                Ok(_) => (
                    StatusCode::OK,
                    Json(ChangePasswordResponse {
                        message: "Success".to_string(),
                    }),
                ),
                Err(e) => {
                    eprintln!("비밀번호 업데이트 중 DB 에러: {:?}", e);
                    (
                        StatusCode::INTERNAL_SERVER_ERROR,
                        Json(ChangePasswordResponse {
                            message: "Internal server error.".to_string(),
                        }),
                    )
                }
            }
        }
        Ok(None) => (
            StatusCode::NOT_FOUND,
            Json(ChangePasswordResponse {
                message: "User not found".to_string()
            }),
        ),
        Err(e) => {
            eprintln!("사용자 조회 중 DB 에러: {:?}", e);
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(ChangePasswordResponse {
                    message: "Internal server error.".to_string()
                }),
            )
        }
    }
}
