pub mod crypto {
    use aes_gcm::{
        aead::Aead,
        Aes256Gcm, Nonce
    };
    use hex;
    use rand;

    #[derive(Debug)]
    pub enum CryptoError {
        EncryptionError,
        DecryptionError,
        InvalidHexError,
        DataTooShort,
        Utf8Error,
    }

    pub fn encrypt(cipher: &Aes256Gcm, plaintext: &str) -> Result<String, CryptoError> {
        let mut nonce_bytes = [0u8; 12];
        rand::RngCore::fill_bytes(&mut rand::thread_rng(), &mut nonce_bytes);
        let nonce = Nonce::from_slice(&nonce_bytes);

        let ciphertext = cipher
            .encrypt(nonce, plaintext.as_bytes())
            .map_err(|_| CryptoError::EncryptionError)?;

        let mut combined = nonce_bytes.to_vec();
        combined.extend_from_slice(&ciphertext);

        Ok(hex::encode(combined))
    }

    pub fn decrypt(cipher: &Aes256Gcm, encrypted_hex: &str) -> Result<String, CryptoError> {
        let combined = hex::decode(encrypted_hex).map_err(|_| CryptoError::InvalidHexError)?;

        if combined.len() < 12 {
            return Err(CryptoError::DataTooShort);
        }

        let (nonce_bytes, ciphertext) = combined.split_at(12);
        let nonce = Nonce::from_slice(nonce_bytes);

        let decrypted_bytes = cipher
            .decrypt(nonce, ciphertext)
            .map_err(|_| CryptoError::DecryptionError)?;

        String::from_utf8(decrypted_bytes).map_err(|_| CryptoError::Utf8Error)
    }
}

pub mod token {
    use serde::{Deserialize, Serialize};
    use axum::http;
    use http::HeaderMap;
    use jsonwebtoken::{decode, DecodingKey, Validation};

    #[derive(Debug, Serialize, Deserialize)]
    pub struct Claims {
        pub sub: String,
        pub exp: usize,
    }

    pub fn extract_username_from_header(headers: &HeaderMap, secret: &str) -> Option<String> {
        // ================================ Bearer 토큰 추출
        let token = headers
            .get("Authorization")
            .and_then(|value| value.to_str().ok())
            .and_then(|auth| auth.strip_prefix("Bearer "))?;

        // ================================ 토큰 디코딩
        let token_data = decode::<Claims>(
            token,
            &DecodingKey::from_secret(secret.as_bytes()),
            &Validation::default(),
        ).ok()?;

        // ================================
        Some(token_data.claims.sub)
    }
}

pub mod ai {
    use base64::{engine::general_purpose, Engine as _};
    use sqlx::{MySqlPool, Row};
    use std::path::PathBuf;
    use tokio::sync::Semaphore;
    use std::sync::Arc;
    use futures::future::join_all;
    use crate::handlers::notification;

    pub async fn analyze_image_with_ai(
        image_path: PathBuf,
        api_key: String
    ) -> Result<String, Box<dyn std::error::Error + Send + Sync>> {
        let image_data = tokio::fs::read(&image_path).await?;
        let base64_image = general_purpose::STANDARD.encode(image_data);

        let client = reqwest::Client::new();
        let url = format!(
            "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key={}",
            api_key
        );

        let payload = serde_json::json!({
            "contents": [{
                "parts": [
                    {"text": "이 이미지 속 물건의 종류, 주된 색상, 재질 들의 특징을 여러 형태의 키워드(예: 검은, 검정, ...)로 나열해줘. 한글과 영어 두 가지 언어로 묘사해줘. 답변에는 오직 키워드들만 포함되어야해."},
                    {
                        "inline_data": {
                            "mime_type": "image/jpeg",
                            "data": base64_image
                        }
                    }
                ]
            }]
        });

        let response = client.post(url).json(&payload).send().await?;
        let status = response.status();
        let json: serde_json::Value = response.json().await?;

        if !status.is_success() {
            eprintln!("Gemini API 호출 실패 (상태코드 {}): {:?}", status, json);
            return Err("API 호출 실패".into());
        }

        let description = json["candidates"]
            .get(0)
            .and_then(|c| c["content"]["parts"].get(0))
            .and_then(|p| p["text"].as_str())
            .map(|s| s.to_string())
            .ok_or_else(|| {
                eprintln!("Gemini 응답 구조가 예상과 다름: {:?}", json);
                ""
            })?;

        Ok(description)
    }

    // =========================================================

    pub async fn process_ai_and_match(
        item_id: i64,
        author_id: i64,
        item_type: &str,
        image_path: Option<PathBuf>,
        pool: MySqlPool,
        api_key: String,
    ) {
        let description = if let Some(path) = image_path {
            analyze_image_with_ai(path, api_key.clone()).await.unwrap_or_default()
        } else {
            "이미지 없음".to_string()
        };

        let table = if item_type == "registered" { "registered_items" } else { "published_items" };
        let query = format!("UPDATE {} SET ai_description = ? WHERE id = ?", table);

        if let Ok(_) = sqlx::query(&query).bind(&description).bind(item_id).execute(&pool).await {
            run_matching_logic(item_id, author_id, item_type, &pool, &api_key).await;
        }
    }

    async fn run_matching_logic(
        item_id: i64,
        author_id: i64,
        item_type: &str,
        pool: &MySqlPool,
        api_key: &str,
    ) {
        let is_reg = item_type == "registered";
        let current_table = if is_reg { "registered_items" } else { "published_items" };
        let target_table = if is_reg { "published_items" } else { "registered_items" };

        // 현재 아이템 정보 가져오기
        let current_row = match sqlx::query(&format!("SELECT title, content, ai_description FROM {} WHERE id = ?", current_table))
            .bind(item_id)
            .fetch_one(pool)
            .await {
            Ok(row) => row,
            Err(_) => return,
        };

        let current_title = current_row.get::<String, _>("title");
        let current_info = format!(
            "제목: {}\n내용: {}\nAI분석: {}",
            &current_title,
            current_row.get::<String, _>("content"),
            current_row.get::<Option<String>, _>("ai_description").unwrap_or_default()
        );

        // 상대 후보군 가져오기
        let query = format!(
            "SELECT id, author_id, title, content, ai_description FROM {} \
            WHERE resolved = 0 AND created_at > DATE_SUB(NOW(), INTERVAL 7 DAY)",
            target_table
        );
        let rows = sqlx::query(&query).fetch_all(pool).await.unwrap_or_default();

        let semaphore = Arc::new(Semaphore::new(5));
        let mut tasks = Vec::new();

        for row in rows {
            let target_id: i64 = row.get("id");
            let target_author: i64 = row.try_get::<Option<i64>, _>("author_id").ok().flatten().unwrap_or(0);
            if target_author == 0 { continue; }

            let target_title = row.get::<String, _>("title");

            let target_info = format!(
                "제목: {}\n내용: {}\nAI분석: {}",
                &target_title,
                row.get::<String, _>("content"),
                row.get::<Option<String>, _>("ai_description").unwrap_or_default()
            );

            let c_title = current_title.clone();
            let t_title = target_title.clone();
            let c_info = current_info.clone();
            let a_key = api_key.to_string();

            let sem = Arc::clone(&semaphore);

            tasks.push(async move {
                // permit을 획득해야만 아래 로직이 실행
                let _permit = sem.acquire().await.ok();

                if check_is_similar(c_title, t_title, &c_info, &target_info, &a_key).await {
                    Some((target_author, target_id))
                } else {
                    None
                }
            });
        }

        // 병렬 AI 비교
        let results = join_all(tasks).await;

        // match_items 저장 후 알림 발송
        for match_res in results {
            if let Some((target_user, target_item_id)) = match_res {
                // publish_id와 register_id 구분
                let (pub_id, reg_id) = if is_reg {
                    (target_item_id, item_id)
                } else {
                    (item_id, target_item_id)
                };

                let insert_match = sqlx::query("INSERT INTO match_items (publish_id, register_id) VALUES (?, ?)")
                    .bind(pub_id)
                    .bind(reg_id)
                    .execute(pool)
                    .await;

                if let Ok(m_res) = insert_match {
                    let match_id = m_res.last_insert_id();
                    let notify_user = if is_reg { target_user } else { author_id };

                    if let Ok(mut conn) = pool.acquire().await {
                        if let Err(e) = notification::create_notification(
                            &mut *conn,
                            notify_user,
                            "MATCH",
                            "새로운 매칭",
                            "New Matching",
                            "분실하신 물건과 일치할 가능성이 높은 습득물이 있습니다. 지금 바로 확인해보세요!",
                            "There is a found item that is highly likely to match the item you lost. Check it now!",
                            match_id
                        ).await {
                            eprintln!("Error creating notification: {:?}", e);
                        }
                    }
                }
            }
        }
    }

    async fn check_is_similar(_title1: String, _title2: String, info1: &str, info2: &str, api_key: &str) -> bool {
        // println!("ai 비교 시작")

        if info1.is_empty() || info2.is_empty() { return false; }

        let client = reqwest::Client::new();
        let payload = serde_json::json!({
            "contents": [{
                "parts": [{
                    "text": format!("다음 두 물건 정보를 비교해서 같은 물건일 가능성이 조금이라도 있다면 TRUE, 없다면 FALSE라고만 답해.\n\n[물건 1]\n{}\n\n[물건 2]\n{}", info1, info2)
                }]
            }]
        });

        let url = format!("https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key={}", api_key);
        if let Ok(res) = client.post(url).json(&payload).send().await {
            if let Ok(json) = res.json::<serde_json::Value>().await {
                let text = json["candidates"][0]["content"]["parts"][0]["text"].as_str().unwrap_or("");
                // println!("DBG: {} -- {} : [{}]", _title1, _title2, text);
                return text.to_uppercase().contains("TRUE");
            }
        }
        // println!("분석실패");
        false
    }
}

pub async fn translate_text(original: &str) -> String {
    let url = format!(
        "https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=en&dt=t&q={}",
        urlencoding::encode(original)
    );

    let client = reqwest::Client::new();
    let res = client.get(url).send().await;

    match res {
        Ok(response) => {
            let body: serde_json::Value = response.json().await.unwrap_or_default();

            // 첫 번째 리스트(문장들의 집합)
            if let Some(sentences) = body.get(0).and_then(|v| v.as_array()) {
                let mut translated_full = String::new();

                for s in sentences {
                    // 각 문장 뭉치에서 첫 번째 요소(번역 텍스트)
                    if let Some(t) = s.get(0).and_then(|v| v.as_str()) {
                        translated_full.push_str(t);
                    }
                }

                if !translated_full.is_empty() {
                    return translated_full;
                }
            }
            original.to_string()
        }
        Err(e) => {
            eprintln!("Translation Error: {:?}", e);
            original.to_string()
        }
    }
}
