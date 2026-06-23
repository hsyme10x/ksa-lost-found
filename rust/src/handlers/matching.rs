use std::sync::Arc;
use axum::{
    extract::{State, Query}, Json,
    http::{StatusCode, HeaderMap},
};
use serde::{Serialize, Deserialize};
use sqlx::Row;
use crate::{AppState, utils::token};

#[derive(Deserialize)]
pub struct ViewParams {
    pub post_id: i64,
}

#[derive(Serialize)]
pub struct ViewComponent {
    pub publish_id: i64,
    pub register_id: i64,
    pub publish_title: String,
    pub reporter_info: String,
    pub created_at: String,
}

#[derive(Serialize)]
pub struct ViewResponse {
    pub message: String,
    pub data: ViewComponent,
}

impl Default for ViewComponent {
    fn default() -> Self {
        Self {
            register_id: -1,
            publish_id: -1,
            publish_title: "".to_string(),
            reporter_info: "".to_string(),
            created_at: "".to_string(),
        }
    }
}
pub async fn handler_view(
    State(state): State<Arc<AppState>>,
    headers: HeaderMap,
    Query(params): Query<ViewParams>
) -> (StatusCode, Json<ViewResponse>) {

    // =========================================== 인증

    let _username = match token::extract_username_from_header(&headers, &state.token_secret) {
        Some(name) => name,
        None => return (
            StatusCode::UNAUTHORIZED,
            Json(ViewResponse {
                message: "Unauthorized".to_string(),
                data: ViewComponent::default(),
            }),
        )
    };

    // =========================================== sql

    let row = sqlx::query(r#"
        SELECT
            m.id,
            m.publish_id,
            m.register_id,
            p.title as publish_title,
            CASE
                WHEN u.id IS NULL THEN '탈퇴한 사용자'
                WHEN u.status = 'D' THEN '정지된 사용자'
                WHEN u.status = 'A' THEN CONCAT(u.username, ' ', u.name)
                ELSE '알 수 없음'
            END as reporter_info,
            DATE_FORMAT(m.created_at, '%Y-%m-%d %H:%i') as created_at
        FROM match_items m
        JOIN published_items p ON m.publish_id = p.id
        JOIN registered_items r ON m.register_id = r.id
        JOIN users u ON r.author_id = u.id
        WHERE m.id = ?;"#
    )
        .bind(params.post_id)
        .fetch_optional(&state.sql_pool)
        .await;

    match row {
        Ok(Some(row)) => {
            (
                StatusCode::OK,
                Json(ViewResponse {
                    message: "success".to_string(),
                    data: ViewComponent {
                        publish_id: row.get("publish_id"),
                        register_id: row.get("register_id"),
                        publish_title: row.get("publish_title"),
                        reporter_info: row.get("reporter_info"),
                        created_at: row.get("created_at"),
                    },
                }),
            )
        }
        Ok(None) => (
            StatusCode::NOT_FOUND,
            Json(ViewResponse {
                message: "Match record not found".to_string(),
                data: ViewComponent::default(),
            }),
        ),
        Err(e) => {
            eprintln!("DB Error: {:?}", e);
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(ViewResponse {
                    message: "Internal server error".to_string(),
                    data: ViewComponent::default(),
                }),
            )
        }
    }
}