use axum::{routing::{get, post}, Router, extract::DefaultBodyLimit};
use std::env;
use dotenvy::dotenv;
use tower_http::cors::{Any, CorsLayer};
use sqlx::MySqlPool;
use aes_gcm::{Aes256Gcm, Key, KeyInit};
use std::sync::Arc;
use tower_http::services::{ServeDir, ServeFile};
use tera::Tera;

#[allow(unused_imports)]
use tower_http::trace::TraceLayer;
#[allow(unused_imports)]
use tracing_subscriber::{layer::SubscriberExt, util::SubscriberInitExt};

mod handlers {
    pub mod auth;
    pub mod profile;
    pub mod register_found;
    pub mod account;
    pub mod publish_lost;
    pub mod notification;
    pub mod matching;
    pub mod web;
}
mod utils;

struct AppState {
    pub server_domain: String,
    pub sql_pool: MySqlPool,
    pub encryption_key: Aes256Gcm,
    pub token_secret: String,
    pub smtp_user: String,
    pub smtp_pass: String,
    pub tera: Tera,
    pub ai_api_key: String,
}

#[tokio::main]
async fn main() {
    // ============================== env
    dotenv().ok();
    let server_address = env::var("SERVER_ADDRESS")
        .expect("Server address must be set");
    let database_url = env::var("DATABASE_URL")
        .expect("DATABASE_URL must be set");
    let encryption_key_raw = env::var("ENCRYPTION_KEY")
        .expect("Encryption key must be set");
    let token_secret = env::var("TOKEN_SECRET")
        .expect("Token secret must be set");
    let smtp_user = env::var("SMTP_USER")
        .expect("SMTP_USER must be set");
    let smtp_pass = env::var("SMTP_PASS")
        .expect("SMTP_PASS must be set");
    let server_domain = env::var("SERVER_DOMAIN")
        .expect("SERVER_DOMAIN must be set");
    let ai_api_key = env::var("AI_API_KEY")
        .expect("AI_API_KEY must be set");
    
    // ============================== CORS
    let cors = CorsLayer::new()
        .allow_origin(Any)
        .allow_methods(Any)
        .allow_headers(Any);

    // ============================== key
    let key_bytes = hex::decode(&encryption_key_raw)
        .expect("ENCRYPTION_KEY must be 64 hex characters.");
    let key = Key::<Aes256Gcm>::from_slice(&key_bytes);
    let cipher = Aes256Gcm::new(key);

    // ============================== sql pool
    let sql_pool = MySqlPool::connect(&database_url).await.expect("DB connection failed");

    // ============================== tera
    let tera = Tera::new("templates/**/*").unwrap();

    // ============================== state
    let state = Arc::new(AppState {
        server_domain,
        sql_pool,
        encryption_key: cipher,
        token_secret,
        smtp_user,
        smtp_pass,
        tera,
        ai_api_key,
    });

    // ==============================
    // tracing_subscriber::registry()
    //     .with(tracing_subscriber::fmt::layer())
    //     .init();
    // ==============================

    let current_dir = env::current_dir().expect("Failed to get current dir");
    let web_dir = current_dir.parent().unwrap().join("flutter").join("build").join("web");
    let index_file = web_dir.join("index.html");

    let app = Router::new()
        .nest_service(
            "/pingo-web/",
            ServeDir::new(&web_dir)
                .not_found_service(ServeFile::new(&index_file))
        )

        .route("/user/update-fcm-token", post(handlers::notification::handler_update_fcm_token))
        .route("/user/settings", get(handlers::account::settings::handler_get_settings))
        .route("/user/settings", post(handlers::account::settings::handler_update_settings))

        .route("/signup-request", post(handlers::auth::signup::handler_signup_request))
        .route("/signup/verify/:token", get(handlers::auth::signup::handler_verify))
        .route("/login", post(handlers::auth::login::handler_login))
        .route("/login/resend-verification", post(handlers::auth::signup::handler_resend_verification))

        .route("/profile/info", get(handlers::profile::handler_profile_info))
        .route("/profile/change-password", post(handlers::profile::handler_change_password))
        .route("/delete-account", post(handlers::account::delete::handler_delete_account))

        .route("/main/register/list-info", get(handlers::register_found::register_list::handler_get_list))
        .route("/main/register/register", post(handlers::register_found::register_item::handler_register))
        .route("/main/register/view", get(handlers::register_found::register_view::handler_view))
        .route("/main/register/resolve-toggle", post(handlers::register_found::register_view::handler_resolve_toggle))
        .route("/main/register/delete", post(handlers::register_found::register_delete::handler_delete_register))
        
        .route("/main/publish/list-info", get(handlers::publish_lost::publish_list::handler_get_list))
        .route("/main/publish/publish", post(handlers::publish_lost::publish_item::handler_publish))
        .route("/main/publish/view", get(handlers::publish_lost::publish_view::handler_view))
        .route("/main/publish/resolve-toggle", post(handlers::publish_lost::publish_view::handler_resolve_toggle))
        .route("/main/publish/delete", post(handlers::publish_lost::publish_delete::handler_delete_publish))

        .route("/main/publish/report", post(handlers::publish_lost::report::handler_report))

        .route("/main/notifications", get(handlers::notification::get_notifications))
        .route("/main/notifications/read/:notification_id", post(handlers::notification::read_notification))
        .route("/main/notifications/report/view", get(handlers::publish_lost::report::handler_view))
        .route("/main/notifications/match/view", get(handlers::matching::handler_view))
        .route("/main/notifications/delete/:notification_id", post(handlers::notification::handler_delete_notification))

        .route("/terms", get(handlers::web::terms::handler_terms))
        .route("/privacy", get(handlers::web::privacy::handler_privacy))

        .nest_service("/images", ServeDir::new("uploads/images"))
        .nest_service("/static", ServeDir::new("static"))
        .nest_service("/templates", ServeDir::new("templates"))
        .nest_service("/docs", ServeDir::new("docs"))
        .layer(cors)
        // .layer(TraceLayer::new_for_http())
        .layer(DefaultBodyLimit::max(10 * 1024 * 1024))
        .with_state(state);

    let listener = tokio::net::TcpListener::bind(&server_address)
        .await.unwrap();
    println!("Listening on http://{}", server_address);

    axum::serve(listener, app).await.unwrap();
}
