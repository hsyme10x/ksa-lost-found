use std::sync::Arc;
use axum::{
    extract::{Query, State},
    http::{HeaderMap, StatusCode},
    Json,
};
use serde::{Deserialize, Serialize};
use crate::{AppState, utils::{token, translate_text}};

#[derive(Serialize)]
pub struct ListResponse {
    pub data: Vec<ListComponent>,
    pub message: Option<String>,
}

#[derive(Serialize, sqlx::FromRow)]
pub struct ListComponent {
    pub id: i64,
    pub title: String,
    pub building: String,
    pub floor: Option<String>,
    pub created_at: String,
    pub resolved: bool,
}

#[derive(Deserialize)]
pub struct ListQuery {
    pub page: Option<i64>,
    pub search: Option<String>,
    pub sort: Option<String>,
    pub hide_resolved: Option<bool>,
    pub building: Option<String>,
    pub floor: Option<String>,
    pub lang: Option<String>,
}
pub async fn handler_get_list(
    State(state): State<Arc<AppState>>,
    headers: HeaderMap,
    Query(params): Query<ListQuery>,
) -> (StatusCode, Json<ListResponse>) {

    // ========================================================= 유효성

    if token::extract_username_from_header(&headers, &state.token_secret).is_none() {
        return (
            StatusCode::UNAUTHORIZED,
            Json(ListResponse {
                data: vec![],
                message: Some("Please sign in.".to_string()),
            }),
        );
    }

    // ========================================================= 페이지 기본 설정

    let limit = 10;
    let page = params.page.unwrap_or(1).max(1);
    let offset = (page - 1) * limit;

    // ========================================================= 기본 쿼리

    let mut query_builder: sqlx::QueryBuilder<sqlx::MySql> = sqlx::QueryBuilder::new(
        r#"SELECT
            ri.id, ri.title, ri.building, ri.floor,
            DATE_FORMAT(ri.created_at, '%Y-%m-%d') as created_at,
            ri.resolved
           FROM registered_items ri
           LEFT JOIN users u ON ri.author_id = u.id
           WHERE 1=1 "#
    );

    // ========================================================= 상태

    query_builder.push(" AND ri.status = 'A' ");

    // ========================================================= 해결 항목 숨기기

    if params.hide_resolved.unwrap_or(false) {
        query_builder.push(" AND ri.resolved = 0 ");
    }

    // ========================================================= 층 건물

    let b_list: Vec<String>;
    if let Some(buildings) = &params.building {
        b_list = buildings.split(',').filter(|s| !s.is_empty()).map(|s| s.to_string()).collect();
        if !b_list.is_empty() {
            query_builder.push(" AND ri.building IN (");
            let mut separated = query_builder.separated(", ");
            for b in &b_list {
                separated.push_bind(b);
            }
            query_builder.push(") ");
        }
    }

    // ========================================================= 층 필터

    let f_list: Vec<String>;
    if let Some(floors) = &params.floor {
        f_list = floors.split(',').filter(|s| !s.is_empty()).map(|s| s.to_string()).collect();
        if !f_list.is_empty() {
            query_builder.push(" AND ri.floor IN (");
            let mut separated = query_builder.separated(", ");
            for f in &f_list {
                separated.push_bind(f);
            }
            query_builder.push(") ");
        }
    }

    // ========================================================= 정렬 및 검색

    let sort_type = params.sort.as_deref().unwrap_or("latest");
    let search_val = params.search.as_deref().filter(|s| !s.is_empty());
    let search_pattern = search_val.map(|s| format!("%{}%", s));

    if let (Some(search), Some(pattern)) = (search_val, search_pattern.as_deref()) {
        apply_search_filter(&mut query_builder, search, pattern, sort_type == "accuracy");
    } else {
        match sort_type {
            "oldest" => {
                query_builder.push(" ORDER BY ri.created_at ASC ");
            }
            _ => {
                query_builder.push(" ORDER BY ri.created_at DESC ");
            }
        }
    }

    // ========================================================= 페이징

    query_builder.push(" LIMIT ");
    query_builder.push_bind(limit);
    query_builder.push(" OFFSET ");
    query_builder.push_bind(offset);

    // ========================================================= 쿼리

    let items_result = query_builder
        .build_query_as::<ListComponent>()
        .fetch_all(&state.sql_pool)
        .await;

    // ========================================================= 결과

    match items_result {
        Ok(mut items) => {
            if let Some(target_lang) = params.lang {
                if target_lang.to_lowercase() == "en" {
                    let translation_futures: Vec<_> = items
                        .iter()
                        .map(|item| translate_text(&item.title))
                        .collect();

                    let translated_titles = futures::future::join_all(translation_futures).await;

                    for (item, new_title) in items.iter_mut().zip(translated_titles) {
                        item.title = new_title;
                    }
                }
            }

            (StatusCode::OK, Json(ListResponse { data: items, message: None }))
        },
        Err(e) => {
            eprintln!("DB Error: {:?}", e);
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(ListResponse {
                    data: vec![],
                    message: Some("Internal server error.".to_string()),
                }),
            )
        }
    }
}

// =========================================================

fn apply_search_filter<'a>(
    query_builder: &mut sqlx::QueryBuilder<'a, sqlx::MySql>,
    _search: &'a str,
    search_pattern: &'a str,
    is_accuracy_sort: bool,
) {
    // 검색 조건
    query_builder.push(" AND (ri.title LIKE ");
    query_builder.push_bind(search_pattern);
    query_builder.push(" OR ri.content LIKE ");
    query_builder.push_bind(search_pattern);
    query_builder.push(" OR ri.ai_description LIKE ");
    query_builder.push_bind(search_pattern);
    query_builder.push(" OR ri.building LIKE ");
    query_builder.push_bind(search_pattern);
    query_builder.push(" OR u.name LIKE ");
    query_builder.push_bind(search_pattern);
    query_builder.push(") ");

    if is_accuracy_sort {
        query_builder.push(" ORDER BY (");

        // AI 묘사 매칭
        query_builder.push("  CASE WHEN ri.ai_description LIKE ");
        query_builder.push_bind(search_pattern);
        query_builder.push(" THEN 0 ELSE 500 END + ");

        // 제목 매칭
        query_builder.push("  CASE WHEN ri.title LIKE ");
        query_builder.push_bind(search_pattern);
        query_builder.push(" THEN 100 ELSE 300 END + ");

        // 건물명 매칭
        query_builder.push("  CASE WHEN ri.building LIKE ");
        query_builder.push_bind(search_pattern);
        query_builder.push(" THEN 50 ELSE 150 END");

        query_builder.push(") ASC, ri.created_at DESC ");
    } else {
        query_builder.push(" ORDER BY ri.created_at DESC ");
    }
}