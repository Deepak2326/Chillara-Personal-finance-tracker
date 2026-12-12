# users.py — User profile endpoints.

import uuid

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.security import get_current_user_id
from app.domain.models.user import User
from app.domain.schemas.user import UserCreate, UserRead, UserUpdate

router = APIRouter(prefix="/users", tags=["Users"])


@router.post(
    "/",
    response_model=UserRead,
    status_code=status.HTTP_201_CREATED,
    summary="Create user profile after Firebase registration",
)
async def create_user(
    data: UserCreate,
    db: AsyncSession = Depends(get_db),
    firebase_uid: str = Depends(get_current_user_id),
):
    """
    Called once after a user registers via Firebase Auth.
    Creates the user's profile row in our PostgreSQL database.

    The Firebase UID in the token must match the one in the request body.
    """
    # Security: the token's UID must match the requested UID
    if firebase_uid != data.firebase_uid:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Token UID does not match request UID.",
        )

    # Check if user already exists (idempotent — safe to call twice)
    existing = await db.execute(
        select(User).where(User.firebase_uid == data.firebase_uid)
    )
    if existing.scalar_one_or_none():
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="User already exists.",
        )

    user = User(
        firebase_uid=data.firebase_uid,
        email=data.email,
        full_name=data.full_name,
        avatar_url=data.avatar_url,
    )
    db.add(user)
    await db.flush()

    result = await db.execute(select(User).where(User.id == user.id))
    return result.scalar_one()


@router.get(
    "/me",
    response_model=UserRead,
    summary="Get the authenticated user's profile",
)
async def get_my_profile(
    db: AsyncSession = Depends(get_db),
    firebase_uid: str = Depends(get_current_user_id),
):
    """Used by the app on startup to load the current user's profile."""
    result = await db.execute(
        select(User).where(
            User.firebase_uid == firebase_uid,
            User.is_active.is_(True),
        )
    )
    user = result.scalar_one_or_none()
    if user is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found.")
    return user


@router.patch(
    "/me",
    response_model=UserRead,
    summary="Update the authenticated user's profile",
)
async def update_my_profile(
    data: UserUpdate,
    db: AsyncSession = Depends(get_db),
    firebase_uid: str = Depends(get_current_user_id),
):
    result = await db.execute(
        select(User).where(User.firebase_uid == firebase_uid)
    )
    user = result.scalar_one_or_none()
    if user is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found.")

    update_data = data.model_dump(exclude_unset=True)
    for field, value in update_data.items():
        setattr(user, field, value)

    await db.flush()
    return user
