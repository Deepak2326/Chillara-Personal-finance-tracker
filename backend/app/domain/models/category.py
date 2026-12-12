# category.py — Transaction categories (Food, Transport, Bills, etc.)
#
# Categories are pre-seeded with sensible defaults.
# In later phases, users can create custom categories.

import uuid

from sqlalchemy import Boolean, ForeignKey, String
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.domain.models.base import TimestampedModel


class Category(TimestampedModel):
    """
    A transaction category like "Food & Dining", "Transport", "Salary".

    System categories (is_system=True) are pre-seeded and shared by all users.
    User categories (is_system=False) are created by individual users.
    """
    __tablename__ = "categories"

    name: Mapped[str] = mapped_column(String(100), nullable=False)

    # Icon name — maps to a Flutter icon or emoji
    # e.g. "restaurant", "directions_car", "electric_bolt"
    icon: Mapped[str] = mapped_column(String(100), nullable=False, default="category")

    # Hex color code for this category's chip/icon background
    # e.g. "#FF7043" for food (orange-red)
    color: Mapped[str] = mapped_column(String(7), nullable=False, default="#9E9E9E")

    # "expense", "income", or "both" — determines where this category appears
    transaction_type: Mapped[str] = mapped_column(
        String(20), nullable=False, default="expense"
    )

    # System categories are shared across all users and cannot be deleted
    is_system: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)

    # NULL for system categories; set to a user's ID for custom categories
    user_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=True,
        index=True,
    )

    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)

    # ── Relationships ──────────────────────────────────────────────────────────
    transactions: Mapped[list["Transaction"]] = relationship(  # noqa: F821
        back_populates="category",
        lazy="select",
    )

    def __repr__(self) -> str:
        return f"<Category id={self.id} name={self.name}>"
