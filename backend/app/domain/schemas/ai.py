"""Strict, non-authoritative schemas for Gemini-assisted finance features."""

from datetime import date
from decimal import Decimal
from typing import Literal

from pydantic import BaseModel, Field, field_validator


class VoiceTransactionRequest(BaseModel):
    """A transcript supplied by the authenticated user for extraction."""

    transcript: str = Field(min_length=1, max_length=1_000)
    reference_date: date | None = None


class VoiceTransactionProposal(BaseModel):
    """A suggestion only; the client must show it for explicit confirmation."""

    transaction_type: Literal["expense", "income", "refund", "transfer"]
    amount: Decimal = Field(gt=0)
    transaction_date: date
    merchant: str | None = Field(default=None, max_length=255)
    description: str | None = Field(default=None, max_length=1_000)
    payment_method: Literal[
        "cash", "upi", "debit_card", "credit_card", "bank_transfer", "wallet"
    ] | None = None
    category_hint: str | None = Field(default=None, max_length=100)
    confidence: float = Field(ge=0, le=1)
    needs_confirmation: bool = True

    @field_validator("merchant", "description", "category_hint", mode="before")
    @classmethod
    def trim_optional_text(cls, value: str | None) -> str | None:
        if value is None:
            return None
        value = value.strip()
        return value or None
