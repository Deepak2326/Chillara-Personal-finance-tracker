# budget.py (schemas) — Pydantic models for budget API.

import uuid
from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel, Field, model_validator


class BudgetCreate(BaseModel):
    amount: Decimal = Field(gt=0)
    month: int = Field(ge=1, le=12)
    year: int = Field(ge=2020, le=2100)
    category_id: uuid.UUID | None = None  # None = overall budget


class BudgetUpdate(BaseModel):
    amount: Decimal | None = Field(None, gt=0)
    is_active: bool | None = None


class BudgetRead(BaseModel):
    id: uuid.UUID
    user_id: uuid.UUID
    amount: Decimal
    month: int
    year: int
    category_id: uuid.UUID | None
    is_active: bool
    created_at: datetime

    # Calculated fields — computed by the service, not stored in DB
    spent: Decimal = Decimal("0")
    remaining: Decimal = Decimal("0")
    utilization_percent: float = 0.0

    model_config = {"from_attributes": True}


class DashboardSummary(BaseModel):
    """The financial snapshot shown on the home screen."""
    month: int
    year: int
    total_income: Decimal
    total_expenses: Decimal
    total_refunds: Decimal
    balance: Decimal          # income + refunds - expenses
    savings_rate: float       # (balance / income) * 100 if income > 0
    budget_amount: Decimal | None
    budget_spent: Decimal | None
    budget_utilization: float | None
