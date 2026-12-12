# user.py (schemas) — Pydantic models for user profile API.

import uuid
from datetime import datetime

from pydantic import BaseModel, EmailStr, Field


class UserCreate(BaseModel):
    """Sent by the app after a user successfully registers via Firebase."""
    firebase_uid: str
    email: EmailStr
    full_name: str = Field(min_length=1, max_length=255)
    avatar_url: str | None = None


class UserRead(BaseModel):
    """Returned by the API when fetching a user profile."""
    id: uuid.UUID
    firebase_uid: str
    email: str
    full_name: str
    avatar_url: str | None
    is_active: bool
    created_at: datetime

    model_config = {"from_attributes": True}


class UserUpdate(BaseModel):
    """Sent when the user edits their profile."""
    full_name: str | None = Field(None, min_length=1, max_length=255)
    avatar_url: str | None = None
