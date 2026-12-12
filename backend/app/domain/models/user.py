# user.py — The User database model.
#
# IMPORTANT: We do NOT store passwords here.
# Firebase handles authentication (passwords, tokens, OAuth).
# Our database only stores the user's profile information
# and links it to their Firebase UID.

import uuid

from sqlalchemy import Boolean, String, Text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.domain.models.base import TimestampedModel


class User(TimestampedModel):
    """
    Represents a registered Chillara user.

    The firebase_uid is the link between our database and Firebase Auth.
    When a user logs in, Firebase gives them a token containing their uid.
    We use that uid to find the matching User in our database.
    """
    __tablename__ = "users"

    # The unique identifier from Firebase Auth (e.g. "abc123XYZ")
    # This is the primary link between our DB and Firebase.
    firebase_uid: Mapped[str] = mapped_column(
        String(128),
        unique=True,
        nullable=False,
        index=True,
    )

    email: Mapped[str] = mapped_column(
        String(255),
        unique=True,
        nullable=False,
        index=True,
    )

    full_name: Mapped[str] = mapped_column(String(255), nullable=False)

    # Optional profile picture URL (from Google OAuth or uploaded)
    avatar_url: Mapped[str | None] = mapped_column(Text, nullable=True)

    # Soft delete — we never permanently delete users for audit purposes.
    # When a user deletes their account, is_active = False and their
    # financial data is anonymized.
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)

    # ── Relationships ──────────────────────────────────────────────────────────
    # These allow Python access like: user.transactions, user.budgets
    # SQLAlchemy handles the JOIN queries automatically.
    transactions: Mapped[list["Transaction"]] = relationship(  # noqa: F821
        back_populates="user",
        cascade="all, delete-orphan",
        lazy="select",
    )
    budgets: Mapped[list["Budget"]] = relationship(  # noqa: F821
        back_populates="user",
        cascade="all, delete-orphan",
        lazy="select",
    )

    def __repr__(self) -> str:
        return f"<User id={self.id} email={self.email}>"
