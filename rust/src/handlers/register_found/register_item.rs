use std::sync::Arc;
use axum::{
    extract::{State, Multipart}, Json,
    http::{StatusCode, HeaderMap},
};
use serde::{Serialize};
use std::fs;
use std::path::Path;
use jsonwebtoken::{decode, DecodingKey, Validation};
use uuid::Uuid;

use crate::{AppState, utils::{token, ai}};

#[derive(Serialize)]
pub struct RegisterResponse {
    pub message: String,
}
pub async fn handler_register(
    State(state): State<Arc<AppState>>,
    headers: HeaderMap,
    mut multipart: Multipart,
) -> (StatusCode, Json<RegisterResponse>) {

    let mut title = String::new();
    let mut content = String::new();
    let mut building = String::new();
    let mut floor = String::new();
    let mut location_desc = String::new();
    let mut pin_x: Option<f64> = None;
    let mut pin_y: Option<f64> = None;
    let mut saved_file_names = Vec::new();

    while let Ok(Some(field)) = multipart.next_field().await {
        let name = field.name().unwrap_or("").to_string();

        match name.as_str() {
            "title" => title = field.text().await.unwrap_or_default(),
            "content" => content = field.text().await.unwrap_or_default(),
            "building" => building = field.text().await.unwrap_or_default(),
            "floor" => floor = field.text().await.unwrap_or_default(),
            "location_desc" => location_desc = field.text().await.unwrap_or_default(),
            "pin_x" => pin_x = field.text().await.ok().and_then(|v| v.parse().ok()),
            "pin_y" => pin_y = field.text().await.ok().and_then(|v| v.parse().ok()),
            "images" => {
                let data = field.bytes().await.unwrap_or_default();
                if !data.is_empty() {
                    let file_name = format!("{}.jpg", Uuid::new_v4());
                    let file_path = Path::new("uploads/images").join(&file_name);

                    let _ = fs::create_dir_all("uploads/images");

                    if fs::write(&file_path, data).is_ok() {
                        saved_file_names.push(file_name);
                    }
                }
            }
            _ => {}
        }
    }

    // ================================================== 토큰 추출
    let token = headers
        .get("Authorization")
        .and_then(|value| value.to_str().ok())
        .and_then(|auth| auth.strip_prefix("Bearer "));

    let token = match token {
        Some(t) => t,
        None => return (
            StatusCode::UNAUTHORIZED,
            Json(RegisterResponse { message: "Please sign in.".to_string() })
        ),
    };

    // ================================================== 유저네임 추출

    let token_data = decode::<token::Claims>(
        token,
        &DecodingKey::from_secret(state.token_secret.as_ref()),
        &Validation::default(),
    );

    let username = match token_data {
        Ok(data) => data.claims.sub,
        Err(_) => return (
            StatusCode::UNAUTHORIZED,
            Json(RegisterResponse { message: "Please sign in.".to_string() })
        ),
    };

    // ================================================== DB 저장

    let user_id_result: Result<i64, sqlx::Error> = sqlx::query_scalar(
        "SELECT id FROM users WHERE username = ?"
    )
        .bind(&username)
        .fetch_one(&state.sql_pool)
        .await;

    let author_id = match user_id_result {
        Ok(id) => id,
        Err(e) => {
            eprintln!("유저 조회 실패 (username: {}): {:?}", username, e);
            return (
                StatusCode::UNAUTHORIZED,
                Json(RegisterResponse { message: "Invalid user info.".to_string() })
            );
        }
    };

    // ================================================== DB 저장 준비

    let images_json = serde_json::to_string(&saved_file_names).unwrap_or_else(|_| "[]".to_string());

    let point_wkt = match (pin_x, pin_y) {
        (Some(x), Some(y)) => Some(format!("POINT({} {})", x, y)),
        _ => None,
    };

    let insert_query = r#"
        INSERT INTO registered_items
        (author_id, title, content, building, floor, location_desc, pin_offset, images)
        VALUES (?, ?, ?, ?, ?, ?, ST_PointFromText(?), ?)
    "#;

    let db_result = sqlx::query(insert_query)
        .bind(author_id)
        .bind(&title)
        .bind(&content)
        .bind(&building)
        .bind(&floor)
        .bind(&location_desc)
        .bind(point_wkt)
        .bind(images_json)
        .execute(&state.sql_pool)
        .await;

    match db_result {
        Ok(res) => {
            let last_id = res.last_insert_id() as i64;
            let pool = state.sql_pool.clone();
            let api_key = state.ai_api_key.clone();

            let image_path = if !saved_file_names.is_empty() {
                Some(std::path::PathBuf::from("uploads/images").join(&saved_file_names[0]))
            } else {
                None
            };

            tokio::spawn(async move {
                ai::process_ai_and_match(
                    last_id,
                    author_id,
                    "registered",
                    image_path,
                    pool,
                    api_key
                ).await;
            });

            (StatusCode::OK, Json(RegisterResponse { message: "Success".to_string() }))
        },
        Err(e) => {
            eprintln!("DB 저장 중 에러: {:?}", e);
            (StatusCode::INTERNAL_SERVER_ERROR, Json(RegisterResponse { message: "Internal server error.".to_string() }))
        }
    }
}

