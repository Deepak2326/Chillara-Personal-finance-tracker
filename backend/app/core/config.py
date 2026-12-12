# config.py — Application configuration loaded from environment variables.
#
# pydantic-settings reads values from your .env file automatically.
# Every setting here has a type (str, bool, int) — if the value in .env
# doesn't match, the app refuses to start with a clear error message.
# This prevents "it worked on my machine" bugs from reaching production.

from functools import lru_cache
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    # ── Application ──────────────────────────────────────────────────────────
    app_name: str = "Chillara"
    app_version: str = "1.0.0"
    app_env: str = "development"
    debug: bool = True

    # ── Database ─────────────────────────────────────────────────────────────
    # Async URL used by SQLAlchemy during normal app operation
    database_url: str

    # Sync URL used by Alembic for migrations (different driver)
    database_url_sync: str

    # ── Firebase ─────────────────────────────────────────────────────────────
    firebase_service_account_path: str = "./firebase-service-account.json"

    # ── Security ─────────────────────────────────────────────────────────────
    secret_key: str
    # Token expiry in minutes (24 hours default)
    access_token_expire_minutes: int = 1440

    # ── CORS ─────────────────────────────────────────────────────────────────
    # Comma-separated list of allowed origins
    allowed_origins: str = "http://localhost:3000"

    # ── API ──────────────────────────────────────────────────────────────────
    api_prefix: str = "/api/v1"

    # ── Pagination ───────────────────────────────────────────────────────────
    default_page_size: int = 20
    max_page_size: int = 100

    # ── Gemini ───────────────────────────────────────────────────────────────
    # This is intentionally server-only. The Flutter app never receives this
    # key and Gemini is only allowed to return a proposal for user confirmation.
    gemini_api_key: str | None = None
    gemini_model: str = "gemini-2.5-flash"

    # ── Tells pydantic-settings to read from a .env file ─────────────────────
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
    )

    @property
    def allowed_origins_list(self) -> list[str]:
        """Split the comma-separated origins string into a Python list."""
        return [origin.strip() for origin in self.allowed_origins.split(",")]

    @property
    def is_production(self) -> bool:
        return self.app_env == "production"

    @property
    def is_development(self) -> bool:
        return self.app_env == "development"


# lru_cache means Settings() is only created once — not on every request.
# This is important for performance.
@lru_cache
def get_settings() -> Settings:
    return Settings()


# Convenient module-level access: from app.core.config import settings
settings = get_settings()
