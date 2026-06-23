use std::sync::Arc;
use axum::{
    extract::{State, Query}, Json,
    http::{StatusCode, HeaderMap},
};
use serde::{Deserialize, Serialize};
use crate::{AppState, utils::{token, translate_text}};
use sqlx::Row;

// ================================================================================

#[derive(Deserialize)]
pub struct ViewParams {
    pub post_id: i64,
    pub lang: Option<String>,
}
#[derive(Serialize)]
pub struct ViewResponse {
    pub message: String,
    pub data: ViewComponent,
}
#[derive(Serialize)]
pub struct ViewComponent {
    title: String,
    content: String,
    author: String,
    created_at: String,
    building: String,
    images: Vec<String>,
    resolved: bool,
    is_author: bool,
}

impl Default for ViewComponent {
    fn default() -> Self {
        Self {
            title: "No Data".into(),
            content: "".into(),
            author: "".into(),
            created_at: "".into(),
            building: "other".into(),
            images: vec![],
            resolved: false,
            is_author: false,
        }
    }
}
pub async fn handler_view(
    State(state): State<Arc<AppState>>,
    headers: HeaderMap,
    Query(params): Query<ViewParams>
) -> (StatusCode, Json<ViewResponse>) {

    let token_username = match token::extract_username_from_header(&headers, &state.token_secret) {
        Some(name) => name,
        None => return (
            StatusCode::UNAUTHORIZED,
            Json(ViewResponse {
                message: "Unauthorized".to_string(),
                data: ViewComponent::default(),
            }),
        )
    };

    let row = sqlx::query(
        r#"
        SELECT
            i.title, i.content,
            CASE
                WHEN u.id IS NULL THEN '탈퇴한 사용자'
                WHEN u.status = 'D' THEN '정지된 사용자'
                WHEN u.status = 'A' THEN CONCAT(u.username, ' ', u.name)
                ELSE '알 수 없음'
            END as author,
            DATE_FORMAT(i.created_at, '%Y-%m-%d') as created_at,
            i.building,
            i.resolved,
            i.images,
            COALESCE(u.username = ?, 0) as is_author
        FROM published_items i
        LEFT JOIN users u ON i.author_id = u.id
        WHERE i.id = ?
        "#
    )
        .bind(&token_username)
        .bind(params.post_id)
        .fetch_optional(&state.sql_pool)
        .await;

    match row {
        Ok(Some(row)) => {
            let mut title: String = row.get("title");
            let mut content: String = row.get("content");

            // ===================== 번역 로직 추가
            if let Some(lang) = params.lang {
                if lang.to_lowercase() == "en" {
                    let t_future = translate_text(&title);
                    let c_future = translate_text(&content);

                    let (t_res, c_res) = tokio::join!(t_future, c_future);
                    title = t_res;
                    content = c_res;
                }
            }

            let building: String = row.get("building");
            let images_raw: Option<String> = row.get("images");
            let image_list: Vec<String> = images_raw
                .and_then(|s| serde_json::from_str(&s).ok())
                .unwrap_or_else(Vec::new);

            (
                StatusCode::OK,
                Json(ViewResponse {
                    message: "success".to_string(),
                    data: ViewComponent {
                        title,
                        content,
                        author: row.get("author"),
                        created_at: row.get::<String, _>("created_at"),
                        building,
                        images: image_list,
                        resolved: row.get::<i8, _>("resolved") != 0,
                        is_author: row.get("is_author"),
                    },
                }),
            )
        }
        Ok(None) => (
            StatusCode::NOT_FOUND,
            Json(ViewResponse {
                message: "Item not found".to_string(),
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

// =======================================================

#[derive(Deserialize)]
pub struct ResolveToggleRequest {
    pub post_id: i64,
    pub resolved: bool,
}
#[derive(Serialize)]
pub struct ResolveToggleResponse {
    pub message: String,
}
pub async fn handler_resolve_toggle(
    State(state): State<Arc<AppState>>,
    headers: HeaderMap,
    Json(payload): Json<ResolveToggleRequest>,
) -> (StatusCode, Json<ResolveToggleResponse>) {
    let token_username = match token::extract_username_from_header(&headers, &state.token_secret) {
        Some(name) => name,
        None => return (
            StatusCode::UNAUTHORIZED,
            Json(ResolveToggleResponse { message: "Unauthorized".to_string() }),
        )
    };
    let result = sqlx::query(
        r#"
        UPDATE published_items ri
        JOIN users u ON ri.author_id = u.id
        SET ri.resolved = ?
        WHERE ri.id = ? AND u.username = ?
        "#
    )
        .bind(payload.resolved)
        .bind(payload.post_id)
        .bind(&token_username)
        .execute(&state.sql_pool)
        .await;

    match result {
        Ok(res) => {
            if res.rows_affected() == 0 {
                (
                    StatusCode::FORBIDDEN,
                    Json(ResolveToggleResponse {
                        message: "Forbidden".to_string(),
                    }),
                )
            } else {
                (
                    StatusCode::OK,
                    Json(ResolveToggleResponse {
                        message: "Success".to_string(),
                    }),
                )
            }
        }
        Err(e) => {
            eprintln!("DB error: {:?}", e);
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(ResolveToggleResponse {
                    message: "internal server error".to_string(),
                }),
            )
        }
    }
}