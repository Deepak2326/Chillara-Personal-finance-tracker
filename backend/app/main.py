# main.py — FastAPI application entry point.
#
# This file creates the FastAPI app, configures middleware,
# registers all API routes, and sets up startup/shutdown events.
#
# To run the server locally:
#   uvicorn app.main:app --reload --port 8000
#
# Then open http://localhost:8000/docs in your browser to see
# all API endpoints with interactive documentation.

import logging

import structlog
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.api.v1.router import api_router
from app.core.config import settings
from app.core.security import initialize_firebase

# ─── Logging Setup ─────────────────────────────────────────────────────────────
# structlog gives us structured JSON logs — much easier to read in production
# log tools like Google Cloud Logging than plain text logs.
logging.basicConfig(level=logging.DEBUG if settings.debug else logging.INFO)
logger = structlog.get_logger(__name__)


# ─── App Factory ───────────────────────────────────────────────────────────────

def create_app() -> FastAPI:
    app = FastAPI(
        title=settings.app_name,
        version=settings.app_version,
        description=(
            "Chillara API — Know where your money goes.\n\n"
            "All endpoints require a Firebase Auth bearer token except /health."
        ),
        # Disable the auto-generated docs in production for security
        docs_url="/docs" if not settings.is_production else None,
        redoc_url="/redoc" if not settings.is_production else None,
    )

    # ── CORS Middleware ─────────────────────────────────────────────────────────
    # CORS (Cross-Origin Resource Sharing) controls which clients can call the API.
    # The mobile app needs to be in this list. In production, lock this down.
    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.allowed_origins_list,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    # ── Routes ──────────────────────────────────────────────────────────────────
    # All API routes live under /api/v1
    app.include_router(api_router, prefix=settings.api_prefix)

    # ── Health Check ────────────────────────────────────────────────────────────
    # A simple endpoint that infrastructure can ping to confirm the server is up.
    # No authentication required.
    @app.get("/health", tags=["Health"], include_in_schema=False)
    async def health_check():
        return JSONResponse(
            content={
                "status": "healthy",
                "version": settings.app_version,
                "env": settings.app_env,
            }
        )

    # ── Startup Events ──────────────────────────────────────────────────────────
    @app.on_event("startup")
    async def on_startup():
        logger.info("Starting Chillara API...", env=settings.app_env)
        initialize_firebase()
        logger.info("Chillara API started successfully.")

    @app.on_event("shutdown")
    async def on_shutdown():
        logger.info("Shutting down Chillara API.")

    return app


# Create the app instance
app = create_app()
