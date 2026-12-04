use axum::extract::State;
use axum::http::StatusCode;
use axum::routing::get;
use axum::{Json, Router};
use chrono::{DateTime, Utc};
use serde::Serialize;
use sqlx::postgres::PgPoolOptions;
use sqlx::PgPool;
use uuid::Uuid;

#[derive(Serialize)]
struct Pie {
    id: Uuid,
    prediction: String,
    category: String,
    created_at: DateTime<Utc>,
}

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    let database_url = std::env::var("DATABASE_URL")?;
    let port: u16 = std::env::var("PORT")?.parse()?;

    let pool = PgPoolOptions::new()
        .max_connections(5)
        .connect(&database_url)
        .await?;

    let app = Router::new()
        .route("/pie", get(random_pie))
        .with_state(pool);

    let listener = tokio::net::TcpListener::bind(("127.0.0.1", port)).await?;
    println!("listening on http://{}", listener.local_addr()?);
    axum::serve(listener, app).await?;
    Ok(())
}

async fn random_pie(State(pool): State<PgPool>) -> Result<Json<Pie>, (StatusCode, &'static str)> {
    let row = sqlx::query!(
        "SELECT id, prediction, category, created_at FROM predictions ORDER BY random() LIMIT 1"
    )
    .fetch_optional(&pool)
    .await
    .map_err(|_| (StatusCode::INTERNAL_SERVER_ERROR, "database error"))?
    .ok_or((StatusCode::NOT_FOUND, "no predictions"))?;

    Ok(Json(Pie {
        id: row.id,
        prediction: row.prediction,
        category: row.category,
        created_at: row.created_at,
    }))
}
