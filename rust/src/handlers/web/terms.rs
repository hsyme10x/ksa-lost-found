use std::sync::Arc;
use axum::extract::{Query, State};
use axum::response::Html;
use serde::Deserialize;
use tera::Context;
use pulldown_cmark::{Parser, Options, html};
use std::fs;
use crate::AppState;

#[derive(Deserialize)]
pub struct TermsQuery {
    pub lang: Option<String>,
    pub v: Option<String>,
    pub mode: Option<String>,
}
pub async fn handler_terms(
    State(state): State<Arc<AppState>>,
    Query(params): Query<TermsQuery>,
) -> Html<String> {
    let lang = params.lang.unwrap_or_else(|| "ko".to_string());
    let version = params.v.unwrap_or_else(|| "1.0".to_string());
    let mode = params.mode.unwrap_or_else(|| "light".to_string());

    let body_md_path = format!("templates/docs/terms/v{}_{}.md", version.replace(".", "_"), lang);
    let history_md_path = format!("templates/docs/terms/history_{}.md", lang);

    let body_html = render_markdown(&body_md_path);
    let history_html = render_markdown(&history_md_path);

    let mut context = Context::new();
    context.insert("mode", &mode);
    context.insert("lang", &lang);
    context.insert("current_v", &version);
    context.insert("terms_body", &body_html);
    context.insert("terms_history", &history_html);

    match state.tera.render("terms.html", &context) {
        Ok(html) => Html(html),
        Err(e) => {
            println!("Tera Error: {:?}", e);
            Html("<h1>Server Error</h1>".into())
        }
    }
}
fn render_markdown(path: &str) -> String {
    let input = fs::read_to_string(path)
        .unwrap_or_else(|e| {
            eprintln!("error reading file: {}, path: {}", e, path);
            "Not Found".to_string()
        });
    let mut options = Options::empty();
    options.insert(Options::ENABLE_TABLES);
    let parser = Parser::new_ext(&input, options);
    let mut html_output = String::new();
    html::push_html(&mut html_output, parser);
    html_output
}