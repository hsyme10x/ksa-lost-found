use std::sync::Arc;
use axum::{
    extract::{State, Query}, Json,
    http::{StatusCode, HeaderMap},
};
use serde::{Deserialize, Serialize};
use crate::{AppState, utils::{token, translate_text}};
use sqlx::Row;

// ================================================================================

#[derive(Debug, Serialize, Deserialize)]
pub struct PinOffset {
    pub x: f64,
    pub y: f64,
}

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
    floor: Option<String>,
    map_path: Option<String>,
    pin_offset: Option<PinOffset>,
    location_desc: Option<String>,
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
            floor: None,
            map_path: None,
            pin_offset: None,
            location_desc: None,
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

    let username = match token::extract_username_from_header(&headers, &state.token_secret) {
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
        i.building, i.floor, i.location_desc,
        ST_X(i.pin_offset) as pin_x, ST_Y(i.pin_offset) as pin_y,
        i.resolved,
        i.images,
        COALESCE(u.username = ?, 0) as is_author
    FROM registered_items i
    LEFT JOIN users u ON i.author_id = u.id
    WHERE i.id = ?
    "#
    )
        .bind(&username)
        .bind(params.post_id)
        .fetch_optional(&state.sql_pool)
        .await;
    match row {
        Ok(Some(row)) => {
            let mut title: String = row.get("title");
            let mut content: String = row.get("content");
            let mut location_desc: Option<String> = row.get("location_desc");

            if let Some(lang) = params.lang {
                if lang.to_lowercase() == "en" {
                    let title_fut = translate_text(&title);
                    let content_fut = translate_text(&content);

                    // 위치 묘사(location_desc)는 Option이므로 값이 있을 때만 번역 진행
                    if let Some(desc) = location_desc {
                        let desc_fut = translate_text(&desc);

                        let (t_res, c_res, d_res) = tokio::join!(title_fut, content_fut, desc_fut);
                        title = t_res;
                        content = c_res;
                        location_desc = Some(d_res);
                    } else {
                        let (t_res, c_res) = tokio::join!(title_fut, content_fut);
                        title = t_res;
                        content = c_res;
                    }
                }
            }

            let building: String = row.get("building");
            let floor: Option<String> = row.get("floor");

            // ===================== map_path
            let map_path = match &floor {
                Some(f) if f != "other" && f != "" => {
                    Some(format!("assets/images/maps/{}_{}.png", building, f))
                }
                Some(f) if f == "other" => None,
                _ => Some(format!("assets/images/maps/{}.png", building)),
            };

            // ===================== pin_offset
            let pin_offset = match (row.try_get::<f64, _>("pin_x"), row.try_get::<f64, _>("pin_y")) {
                (Ok(x), Ok(y)) => Some(PinOffset { x, y }),
                _ => None,
            };

            // ===================== images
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
                        floor,
                        map_path,
                        pin_offset,
                        location_desc,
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

// ====================================================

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
    let _username = match token::extract_username_from_header(&headers, &state.token_secret) {
        Some(name) => name,
        None => return (
            StatusCode::UNAUTHORIZED,
            Json(ResolveToggleResponse {
                message: "Unauthorized".to_string(),
            }),
        )
    };

    // =================================================

    let result = sqlx::query("UPDATE registered_items SET resolved = ? WHERE id = ?")
        .bind(payload.resolved)
        .bind(payload.post_id)
        .execute(&state.sql_pool)
        .await;

    match result {
        Ok(res) => {
            if res.rows_affected() == 0 {
                (
                    StatusCode::NOT_FOUND,
                    Json(ResolveToggleResponse {
                        message: "Post not found".to_string(),
                    }),
                )
            } else {
                (
                    StatusCode::OK,
                    Json(ResolveToggleResponse {
                        message: "Status updated successfully".to_string(),
                    }),
                )
            }
        }
        Err(e) => {
            eprintln!("Database error: {:?}", e);
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(ResolveToggleResponse {
                    message: format!("Database error: {}", e),
                }),
            )
        }
    }
}
