use axum::extract::State;
use axum::http::StatusCode;
use axum::routing::get;
use axum::{Json, Router};
use chrono::{DateTime, Utc};
use serde::Serialize;
use sqlx::postgres::PgPoolOptions;
use sqlx::{FromRow, PgPool};
use uuid::Uuid;

#[derive(Serialize, FromRow)]
struct Pie {
    id: Uuid,
    prediction: String,
    created_at: DateTime<Utc>,
}

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    let database_url = std::env::var("DATABASE_URL")?;
    let app_addr = std::env::var("APP_ADDR")?;

    let pool = PgPoolOptions::new()
        .max_connections(5)
        .connect(&database_url)
        .await?;

    let app = Router::new()
        .route("/pie", get(random_pie))
        .with_state(pool);

    let listener = tokio::net::TcpListener::bind(&app_addr).await?;
    println!("listening on http://{}", listener.local_addr()?);
    axum::serve(listener, app).await?;
    Ok(())
}

async fn random_pie(State(pool): State<PgPool>) -> Result<Json<Pie>, (StatusCode, &'static str)> {
    let pie = sqlx::query_as::<_, Pie>(
        "SELECT id, prediction, created_at FROM predictions ORDER BY random() LIMIT 1",
    )
    .fetch_optional(&pool)
    .await
    .map_err(|_| (StatusCode::INTERNAL_SERVER_ERROR, "database error"))?;

    pie.map(Json)
        .ok_or((StatusCode::NOT_FOUND, "no predictions"))
}
