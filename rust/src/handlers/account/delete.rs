use serde::{Serialize, Deserialize};
use std::sync::Arc;
use axum::{Json, extract::State, http::{StatusCode, HeaderMap}};
use sqlx::Row;
use crate::{AppState, utils::token};

#[derive(Deserialize)]
pub struct DeleteAccountRequest {
   pub password: String,
}

#[derive(Serialize)]
pub struct DeleteAccountResponse {
   pub message: String,
}

pub async fn handler_delete_account(
    State(state): State<Arc<AppState>>,
    headers: HeaderMap,
    Json(payload): Json<DeleteAccountRequest>,
) -> (StatusCode, Json<DeleteAccountResponse>) {
    let username = match token::extract_username_from_header(&headers, &state.token_secret) {
        Some(name) => name,
        None => return (
            StatusCode::UNAUTHORIZED,
            Json(DeleteAccountResponse { message: "Please sign in.".to_string() }),
        ),
    };

    let user_row = sqlx::query("SELECT id, password, status FROM users WHERE username = ?")
        .bind(&username)
        .fetch_optional(&state.sql_pool)
        .await;

    match user_row {
        Ok(Some(row)) => {
            let user_id: i64 = row.get("id");
            let db_password_hash: String = row.get("password");
            let current_status: String = row.get("status");

            // 이미 탈퇴한 계정인지 확인
            if current_status == "W" {
                return (
                    StatusCode::BAD_REQUEST,
                    Json(DeleteAccountResponse { message: "이미 탈퇴 처리된 계정입니다.".to_string() }),
                );
            }

            // 비밀번호 검증
            if !bcrypt::verify(&payload.password, &db_password_hash).unwrap_or(false) {
                return (
                    StatusCode::UNAUTHORIZED,
                    Json(DeleteAccountResponse { message: "비밀번호가 일치하지 않습니다.".to_string() }),
                );
            }

            let withdrawn_username = format!("withdrawn_{}", user_id);

            let result = sqlx::query(
                r#"
                UPDATE users
                SET
                    username = ?,
                    password = '',
                    email = 'withdrawn',
                    name = '탈퇴한 사용자',
                    status = 'W',
                    fcm_token = NULL,
                    updated_at = CURRENT_TIMESTAMP
                WHERE id = ?
                "#
            )
                .bind(&withdrawn_username)
                .bind(user_id)
                .execute(&state.sql_pool)
                .await;

            match result {
                Ok(_) => (
                    StatusCode::OK,
                    Json(DeleteAccountResponse { message: "계정 탈퇴 및 개인정보 파기가 완료되었습니다.".to_string() }),
                ),
                Err(e) => {
                    eprintln!("계정 탈퇴 처리 중 DB 에러: {:?}", e);
                    (
                        StatusCode::INTERNAL_SERVER_ERROR,
                        Json(DeleteAccountResponse { message: "Internal server error.".to_string() }),
                    )
                }
            }
        }
        Ok(None) => (
            StatusCode::NOT_FOUND,
            Json(DeleteAccountResponse { message: "User not found.".to_string() }),
        ),
        Err(e) => {
            eprintln!("유저 조회 중 DB 에러: {:?}", e);
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(DeleteAccountResponse { message: "Internal server error.".to_string() }),
            )
        }
    }
}
