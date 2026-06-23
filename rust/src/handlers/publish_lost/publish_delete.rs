use serde::{Serialize, Deserialize};
use std::sync::Arc;
use axum::{Json, extract::State, http::{StatusCode, HeaderMap}};
use crate::{AppState, utils::token};

#[derive(Deserialize)]
pub struct DeletePublishRequest {
    pub post_id: i64,
}
#[derive(Serialize)]
pub struct DeletePublishResponse {
    pub message: String,
}
pub async fn handler_delete_publish(
    State(state): State<Arc<AppState>>,
    headers: HeaderMap,
    Json(payload): Json<DeletePublishRequest>,
) -> (StatusCode, Json<DeletePublishResponse>) {
    // 토큰에서 username 추출
    let username = match token::extract_username_from_header(&headers, &state.token_secret) {
        Some(name) => name,
        None => return (
            StatusCode::UNAUTHORIZED,
            Json(DeletePublishResponse { message: "Please sign in.".to_string() }),
        ),
    };

    // 본인 확인 및 삭제
    let result = sqlx::query(
        r#"
        DELETE i FROM published_items i
        INNER JOIN users u ON i.author_id = u.id
        WHERE i.id = ? AND u.username = ?
        "#
    )
        .bind(payload.post_id)
        .bind(&username)
        .execute(&state.sql_pool)
        .await;

    match result {
        Ok(res) => {
            if res.rows_affected() == 0 {
                (
                    StatusCode::FORBIDDEN,
                    Json(DeletePublishResponse {
                        message: "You do not have permission to delete this post or it doesn't exist.".to_string()
                    }),
                )
            } else {
                (
                    StatusCode::OK,
                    Json(DeletePublishResponse { message: "Post deleted successfully.".to_string() }),
                )
            }
        }
        Err(e) => {
            eprintln!("Database error: {:?}", e);
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(DeletePublishResponse { message: "Internal server error.".to_string() }),
            )
        }
    }
}
