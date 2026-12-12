# transaction.py (schemas) — Pydantic models for API request/response.
#
# SQLAlchemy models define the DATABASE shape.
# Pydantic schemas define the API shape (what the Flutter app sends/receives).
# They are intentionally separate — the DB might have more fields than the API exposes.
#
# Pattern:
#   TransactionBase    — shared fields
#   TransactionCreate  — what the app sends when creating (POST)
#   TransactionUpdate  — what the app sends when editing (PATCH)
#   TransactionRead    — what the API sends back (GET)

import uuid
from datetime import date, datetime
from decimal import Decimal

from pydantic import BaseModel, Field, field_validator


class TransactionBase(BaseModel):
    """Fields shared by create, update, and read schemas."""

    transaction_type: str = Field(
        description="expense | income | refund | transfer"
    )
    amount: Decimal = Field(gt=0, description="Always positive. Must be > 0.")
    category_id: uuid.UUID | None = None
    merchant: str | None = Field(None, max_length=255)
    description: str | None = Field(None, max_length=1000)
    payment_method: str | None = Field(None, max_length=30)
    transaction_date: date

    @field_validator("transaction_type")
    @classmethod
    def validate_type(cls, v: str) -> str:
        allowed = {"expense", "income", "refund", "transfer"}
        if v not in allowed:
            raise ValueError(f"transaction_type must be one of: {allowed}")
        return v

    @field_validator("payment_method")
    @classmethod
    def validate_payment_method(cls, v: str | None) -> str | None:
        if v is None:
            return v
        allowed = {"cash", "upi", "debit_card", "credit_card", "bank_transfer", "wallet"}
        if v not in allowed:
            raise ValueError(f"payment_method must be one of: {allowed}")
        return v


class TransactionCreate(TransactionBase):
    """
    Schema for POST /transactions.
    The Flutter app sends this when the user saves a new transaction.
    """
    # Client can specify an ID for offline-first creation
    id: uuid.UUID | None = None
    source: str = "manual"
    related_transaction_id: uuid.UUID | None = None


class TransactionUpdate(BaseModel):
    """
    Schema for PATCH /transactions/{id}.
    All fields are optional — only send what changed.
    """
    transaction_type: str | None = None
    amount: Decimal | None = Field(None, gt=0)
    category_id: uuid.UUID | None = None
    merchant: str | None = None
    description: str | None = None
    payment_method: str | None = None
    transaction_date: date | None = None


class TransactionRead(TransactionBase):
    """
    Schema for GET responses. Includes server-generated fields.
    """
    id: uuid.UUID
    user_id: uuid.UUID
    source: str
    confidence_score: float
    is_confirmed: bool
    is_deleted: bool
    related_transaction_id: uuid.UUID | None
    created_at: datetime
    updated_at: datetime

    # category details nested in the response (avoids a second API call)
    category_name: str | None = None
    category_color: str | None = None
    category_icon: str | None = None

    # Pydantic v2: allow reading from SQLAlchemy ORM objects directly
    model_config = {"from_attributes": True}


class TransactionListResponse(BaseModel):
    """Paginated list of transactions."""
    items: list[TransactionRead]
    total: int
    page: int
    page_size: int
    has_more: bool
