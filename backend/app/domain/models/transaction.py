# transaction.py — The central Transaction model.
#
# This is the MOST IMPORTANT model in the entire application.
# Every rupee that goes in or out of a user's life lives in this table.
#
# Key design decisions:
#   - amount is always POSITIVE — the "type" field determines direction
#   - source tracks HOW the transaction was created (manual/voice/notification)
#   - confidence_score is 1.0 for manual entries, lower for AI-extracted ones
#   - related_transaction_id links refunds back to their original expense

import uuid
from datetime import date, datetime

from sqlalchemy import (
    Boolean,
    Date,
    ForeignKey,
    Numeric,
    String,
    Text,
    Float,
)
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.domain.models.base import TimestampedModel


class Transaction(TimestampedModel):
    """
    Central ledger entry for all financial activity.

    This table is the source of truth. Every balance, budget calculation,
    statistic, and AI insight is derived from rows in this table.
    """
    __tablename__ = "transactions"

    # ── Who ──────────────────────────────────────────────────────────────────
    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )

    # ── What ─────────────────────────────────────────────────────────────────

    # Type determines the financial direction:
    #   expense   → money leaves (food, bills, shopping)
    #   income    → money arrives (salary, freelance)
    #   refund    → money returned (cashback, returned item)
    #   transfer  → internal move between accounts (excluded from totals)
    transaction_type: Mapped[str] = mapped_column(
        String(20), nullable=False, index=True
    )

    # Amount is always stored as a positive number.
    # Precision(12, 2) allows values up to ₹9,999,999,999.99
    # We use Numeric (not Float) because Float has rounding errors.
    # You never want ₹99.99 stored as ₹99.98999999... in a finance app.
    amount: Mapped[float] = mapped_column(
        Numeric(precision=12, scale=2), nullable=False
    )

    # ── Category & Merchant ───────────────────────────────────────────────────
    category_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("categories.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )

    # The merchant or payer/payee name
    # e.g. "Zomato", "HDFC Salary", "Amazon"
    merchant: Mapped[str | None] = mapped_column(String(255), nullable=True)

    # Free-text note from the user
    description: Mapped[str | None] = mapped_column(Text, nullable=True)

    # ── Payment Method ────────────────────────────────────────────────────────
    # How the payment was made
    # Values: cash | upi | debit_card | credit_card | bank_transfer | wallet
    payment_method: Mapped[str | None] = mapped_column(String(30), nullable=True)

    # ── When ─────────────────────────────────────────────────────────────────
    # The date the transaction HAPPENED (not when it was recorded in the app).
    # Users can back-date entries, so this is separate from created_at.
    transaction_date: Mapped[date] = mapped_column(Date, nullable=False, index=True)

    # ── Source & Confidence ───────────────────────────────────────────────────
    # How was this transaction created?
    # Values: manual | voice | notification | import
    source: Mapped[str] = mapped_column(
        String(20), nullable=False, default="manual"
    )

    # 1.0 = certain (manually entered)
    # 0.8–0.99 = high confidence (AI extraction, auto-saved)
    # 0.5–0.79 = medium (needs user review)
    # < 0.5 = low (probably wrong, requires confirmation)
    confidence_score: Mapped[float] = mapped_column(
        Float, nullable=False, default=1.0
    )

    # Whether this transaction has been confirmed by the user
    # Auto-created transactions (voice/notification) start as is_confirmed=False
    # until the user reviews them
    is_confirmed: Mapped[bool] = mapped_column(
        Boolean, nullable=False, default=True
    )

    # ── Refund Linking ────────────────────────────────────────────────────────
    # If this is a refund, this field points to the original expense it reverses.
    # This allows the app to show "Refund for Zomato order on Aug 20"
    related_transaction_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("transactions.id", ondelete="SET NULL"),
        nullable=True,
    )

    # ── Soft Delete ───────────────────────────────────────────────────────────
    # We never hard-delete transactions — they might be needed for audit trails.
    # Deleted transactions are excluded from all calculations.
    is_deleted: Mapped[bool] = mapped_column(
        Boolean, nullable=False, default=False, index=True
    )

    # ── Notification Source Metadata ─────────────────────────────────────────
    # For notification-captured transactions, store a fingerprint to detect
    # duplicates (same notification processed twice).
    notification_fingerprint: Mapped[str | None] = mapped_column(
        String(512), nullable=True, unique=True
    )

    # ── Relationships ─────────────────────────────────────────────────────────
    user: Mapped["User"] = relationship(back_populates="transactions")  # noqa: F821
    category: Mapped["Category | None"] = relationship(back_populates="transactions")  # noqa: F821

    def __repr__(self) -> str:
        return (
            f"<Transaction id={self.id} type={self.transaction_type} "
            f"amount={self.amount} date={self.transaction_date}>"
        )
