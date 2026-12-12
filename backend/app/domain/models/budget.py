# budget.py — Monthly budget model.
#
# A budget sets a spending limit for a given month.
# Phase 1: one overall monthly budget per user.
# Phase 2+: per-category budgets.

import uuid
from datetime import datetime

from sqlalchemy import Boolean, ForeignKey, Integer, Numeric, String
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.domain.models.base import TimestampedModel


class Budget(TimestampedModel):
    """
    A spending budget for a specific month (and optionally a specific category).

    Examples:
        - Overall monthly budget: ₹30,000 for August 2026
        - Category budget: ₹5,000 for Food in August 2026
    """
    __tablename__ = "budgets"

    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )

    # NULL means this is an overall monthly budget (not category-specific)
    # Phase 1 uses NULL only. Category budgets come in Phase 2.
    category_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("categories.id", ondelete="SET NULL"),
        nullable=True,
    )

    # The budget amount in rupees
    amount: Mapped[float] = mapped_column(
        Numeric(precision=12, scale=2), nullable=False
    )

    # Month and year this budget applies to
    month: Mapped[int] = mapped_column(Integer, nullable=False)  # 1–12
    year: Mapped[int] = mapped_column(Integer, nullable=False)

    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)

    # ── Relationships ──────────────────────────────────────────────────────────
    user: Mapped["User"] = relationship(back_populates="budgets")  # noqa: F821

    def __repr__(self) -> str:
        return f"<Budget id={self.id} amount={self.amount} {self.month}/{self.year}>"
