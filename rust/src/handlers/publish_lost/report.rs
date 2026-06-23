use std::sync::Arc;
use axum::{
    extract::{State, Multipart, Query}, Json,
    http::{StatusCode, HeaderMap},
};
use serde::{Serialize, Deserialize};
use std::fs;
use std::path::Path;
use jsonwebtoken::{decode, DecodingKey, Validation};
use uuid::Uuid;
use sqlx::Row;
use crate::{AppState, utils::{token, translate_text}, handlers::notification};

#[derive(Serialize)]
pub struct ReportResponse {
    pub message: String,
}
pub async fn handler_report(
    State(state): State<Arc<AppState>>,
    headers: HeaderMap,
    mut multipart: Multipart,
) -> (StatusCode, Json<ReportResponse>) {

    let mut post_id: String = "".to_string();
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
            "post_id" => post_id = field.text().await.unwrap_or_default(),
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
            Json(ReportResponse { message: "Please sign in.".to_string() })
        ),
    };

    // ================================================== 유저네임 추출

    let token_data = decode::<token::Claims>(
        token,
        &DecodingKey::from_secret(state.token_secret.as_ref()),
        &Validation::default(),
    );

    let reporter_username = match token_data {
        Ok(data) => data.claims.sub,
        Err(_) => return (
            StatusCode::UNAUTHORIZED,
            Json(ReportResponse { message: "Please sign in.".to_string() })
        ),
    };

    // ================================================== 트랜젝션 시작

    let mut tx = state.sql_pool.begin().await.unwrap();

    // ================================================== 제보자 아이디 조회

    let reporter_id: i64 = match sqlx::query_scalar("SELECT id FROM users WHERE username = ?")
        .bind(&reporter_username)
        .fetch_optional(&mut *tx) // fetch_one 대신 fetch_optional 사용
        .await {
        Ok(Some(id)) => id,
        Ok(None) => return (StatusCode::NOT_FOUND, Json(ReportResponse { message: "User not found".into() })),
        Err(e) => {
            eprintln!("DB Error: {:?}", e);
            return (StatusCode::INTERNAL_SERVER_ERROR, Json(ReportResponse { message: "DB Error".into() }));
        }
    };

    // ================================================== 수신자 아이디 조회

    let receiver_id: i64 = match sqlx::query_scalar::<_, Option<i64>>("SELECT author_id FROM published_items WHERE id = ?")
        .bind(&post_id)
        .fetch_optional(&mut *tx)
        .await {
        Ok(Some(Some(id))) => id,
        Ok(Some(None)) => {
            return (StatusCode::BAD_REQUEST, Json(ReportResponse { message: "Post has no author.".into() }));
        },
        Ok(None) => return (StatusCode::NOT_FOUND, Json(ReportResponse { message: "Original post not found".into() })),
        Err(e) => {
            eprintln!("DB Error at receiver_id lookup: {:?}", e);
            return (StatusCode::INTERNAL_SERVER_ERROR, Json(ReportResponse { message: "DB Error".into() }));
        }
    };

    // ================================================== 제보 저장
    let images_json = serde_json::to_string(&saved_file_names).unwrap();
    let point_wkt = pin_x.and_then(|x| pin_y.map(|y| format!("POINT({} {})", x, y)));

    let insert_report_result = sqlx::query(
        r#"
        INSERT INTO item_reports
        (post_id, reporter_id, receiver_id, content, building, floor, location_desc, pin_offset, images)
        VALUES (?, ?, ?, ?, ?, ?, ?, ST_PointFromText(?), ?)
        "#
    )
        .bind(&post_id)
        .bind(reporter_id)
        .bind(receiver_id)
        .bind(&content)
        .bind(&building)
        .bind(&floor)
        .bind(&location_desc)
        .bind(point_wkt)
        .bind(&images_json)
        .execute(&mut *tx).await;

    if let Err(e) = insert_report_result {
        eprintln!("Report Insert Error: {:?}", e);
        return (StatusCode::INTERNAL_SERVER_ERROR, Json(ReportResponse { message: "DB Error".into() }));
    }

    let report_id = insert_report_result.unwrap().last_insert_id();

    // ================================================== 알림 생성

    if let Err(e) = notification::create_notification(
        &mut tx, receiver_id, "REPORT",
        "새로운 제보", "New Report",
        "분실하신 물건에 대한 제보가 도착했습니다! 지금 바로 확인해보세요.", "We’ve received a report about your lost item! Check it out right now.",
        report_id,
    ).await {
        eprintln!("Notification DB Error: {:?}", e);
        return (StatusCode::INTERNAL_SERVER_ERROR, Json(ReportResponse { message: "Notification Error".into() }));
    }

    // ================================================== 커밋 및 후처리
    if let Err(e) = tx.commit().await {
        eprintln!("DB Error: {:?}", e);
        return (StatusCode::INTERNAL_SERVER_ERROR, Json(ReportResponse { message: "Commit Failed".into() }));
    }

    (StatusCode::OK, Json(ReportResponse { message: "Success".into() }))
}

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
    pub post_id: i64,
    pub title: String,
    pub content: String,
    pub author: String,
    pub created_at: String,
    pub building: String,
    publish_title: String,
    pub floor: Option<String>,
    pub map_path: Option<String>,
    pub pin_offset: Option<PinOffset>,
    pub location_desc: Option<String>,
    pub images: Vec<String>,
    pub resolved: bool,
}

impl Default for ViewComponent {
    fn default() -> Self {
        Self {
            post_id: 0,
            title: "notification_report_title".into(),
            content: "".into(),
            author: "".into(),
            created_at: "".into(),
            building: "other".into(),
            publish_title: "".into(),
            floor: None,
            map_path: None,
            pin_offset: None,
            location_desc: None,
            images: vec![],
            resolved: false,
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

    let row = sqlx::query(
        r#"
    SELECT
        i.post_id,
        i.content,
        p.title AS publish_title,
        CASE
            WHEN u.id IS NULL THEN '탈퇴한 사용자'
            WHEN u.status = 'D' THEN '정지된 사용자'
            WHEN u.status = 'A' THEN CONCAT(u.username, ' ', u.name)
            ELSE '알 수 없음'
        END as reporter_name,
        DATE_FORMAT(i.created_at, '%Y-%m-%d') as created_at,
        i.building, i.floor, i.location_desc,
        ST_X(i.pin_offset) as pin_x, ST_Y(i.pin_offset) as pin_y,
        i.is_read,
        i.images
    FROM item_reports i
    LEFT JOIN users u ON i.reporter_id = u.id
    LEFT JOIN published_items p ON i.post_id = p.id
    WHERE i.id = ?
    "#
    )
        .bind(params.post_id)
        .fetch_optional(&state.sql_pool)
        .await;

    match row {
        Ok(Some(row)) => {
            let mut content: String = row.get("content");
            let mut location_desc: Option<String> = row.get("location_desc");

            let title = "notification_report_title".to_string();

            // =========================================== 번역

            if let Some(lang) = params.lang {
                if lang.to_lowercase() == "en" {
                    let content_fut = translate_text(&content);

                    if let Some(desc) = location_desc {
                        let desc_fut = translate_text(&desc);
                        let (c_res, d_res) = tokio::join!(content_fut, desc_fut);
                        content = c_res;
                        location_desc = Some(d_res);
                    } else {
                        content = content_fut.await;
                    }
                }
            }

            let building: String = row.get("building");
            let floor: Option<String> = row.get("floor");

            // =========================================== 지도

            let map_path = match &floor {
                Some(f) if f != "other" && f != "" => {
                    Some(format!("assets/images/maps/{}_{}.png", building, f))
                }
                Some(f) if f == "other" => None,
                _ => Some(format!("assets/images/maps/{}.png", building)),
            };

            // =========================================== 핀

            let pin_offset = match (row.try_get::<f64, _>("pin_x"), row.try_get::<f64, _>("pin_y")) {
                (Ok(x), Ok(y)) => Some(PinOffset { x, y }),
                _ => None,
            };

            // =========================================== 이미지

            let images_raw: Option<String> = row.get("images");
            let image_list: Vec<String> = images_raw
                .and_then(|s| serde_json::from_str(&s).ok())
                .unwrap_or_else(Vec::new);

            (
                StatusCode::OK,
                Json(ViewResponse {
                    message: "success".to_string(),
                    data: ViewComponent {
                        post_id: row.get("post_id"),
                        title,
                        content,
                        author: row.get("reporter_name"),
                        created_at: row.get::<String, _>("created_at"),
                        publish_title: row.get("publish_title"),
                        building,
                        floor,
                        map_path,
                        pin_offset,
                        location_desc,
                        images: image_list,
                        resolved: row.get::<i8, _>("is_read") != 0,
                    },
                }),
            )
        }
        Ok(None) => (
            StatusCode::NOT_FOUND,
            Json(ViewResponse {
                message: "Report not found".to_string(),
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