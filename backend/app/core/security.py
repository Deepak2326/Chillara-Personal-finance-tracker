# security.py — Firebase token verification and user authentication.
#
# Every API endpoint that requires login calls get_current_user().
# It reads the Authorization header from the request, verifies the
# Firebase token, and returns the authenticated user's ID.
#
# The flow:
#   Flutter app logs in with Firebase → gets an ID token
#   Flutter sends: Authorization: Bearer <firebase_id_token>
#   FastAPI calls Firebase to verify the token
#   Firebase confirms: "yes, this token belongs to user abc123"
#   FastAPI looks up that user in our PostgreSQL database

import logging

import firebase_admin
from firebase_admin import auth as firebase_auth
from firebase_admin import credentials
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from app.core.config import settings

logger = logging.getLogger(__name__)

# ─── Initialize Firebase Admin SDK ─────────────────────────────────────────────
# This runs once when the module is first imported.
# The service account JSON file gives our server permission to verify tokens.
def initialize_firebase() -> None:
    """Initialize Firebase Admin SDK if not already initialized."""
    if not firebase_admin._apps:
        try:
            cred = credentials.Certificate(settings.firebase_service_account_path)
            firebase_admin.initialize_app(cred)
            logger.info("Firebase Admin SDK initialized successfully.")
        except Exception as e:
            logger.error(f"Failed to initialize Firebase: {e}")
            # In development without a real Firebase project, we log but don't crash.
            # Production will fail fast here — intentional.
            if settings.is_production:
                raise


# ─── HTTP Bearer Token Extractor ───────────────────────────────────────────────
# Reads the "Authorization: Bearer <token>" header automatically.
bearer_scheme = HTTPBearer(auto_error=True)


# ─── Token Verification ────────────────────────────────────────────────────────
async def get_current_user_id(
    credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme),
) -> str:
    """
    FastAPI dependency that verifies the Firebase token and returns the user's UID.

    Usage in a protected route:
        async def my_route(user_id: str = Depends(get_current_user_id)):
            # user_id is the verified Firebase UID
            ...

    Raises HTTP 401 if the token is missing, expired, or invalid.
    """
    token = credentials.credentials

    try:
        # firebase_auth.verify_id_token() calls Firebase servers to validate
        # the token. It returns a dict with the user's claims.
        decoded_token = firebase_auth.verify_id_token(token)
        uid: str = decoded_token["uid"]
        return uid

    except firebase_auth.ExpiredIdTokenError:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token has expired. Please sign in again.",
            headers={"WWW-Authenticate": "Bearer"},
        )
    except firebase_auth.InvalidIdTokenError:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid authentication token.",
            headers={"WWW-Authenticate": "Bearer"},
        )
    except Exception as e:
        logger.warning(f"Token verification failed: {e}")
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Could not validate credentials.",
            headers={"WWW-Authenticate": "Bearer"},
        )
