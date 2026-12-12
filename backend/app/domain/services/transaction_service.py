# transaction_service.py — Core business logic for transactions.
#
# This is where the financial rules live. The API routes call these
# functions. The functions call the repository (database layer).
#
# Why a separate service layer?
#   - Keeps routes thin and readable
#   - Business logic is testable without HTTP or database
#   - Multiple routes can reuse the same logic

import uuid
from datetime import date
from decimal import Decimal

from sqlalchemy.ext.asyncio import AsyncSession

from app.domain.models.transaction import Transaction
from app.domain.schemas.transaction import (
    TransactionCreate,
    TransactionListResponse,
    TransactionRead,
    TransactionUpdate,
)
from app.repositories.transaction_repository import TransactionRepository


class TransactionService:
    """
    Handles all business rules around creating, reading, updating,
    and calculating transactions.
    """

    def __init__(self, db: AsyncSession):
        self.repo = TransactionRepository(db)

    async def create_transaction(
        self, user_id: uuid.UUID, data: TransactionCreate
    ) -> TransactionRead:
        """
        Create a new transaction after applying business rules.

        Rules:
          - Amount must be positive (enforced by schema validator)
          - Confidence score is 1.0 for manual entries
          - is_confirmed is True for manual entries
        """
        transaction = await self.repo.create(
            user_id=user_id,
            transaction_type=data.transaction_type,
            amount=data.amount,
            category_id=data.category_id,
            merchant=data.merchant,
            description=data.description,
            payment_method=data.payment_method,
            transaction_date=data.transaction_date,
            source=data.source,
            confidence_score=1.0 if data.source == "manual" else 0.8,
            is_confirmed=data.source == "manual",
            related_transaction_id=data.related_transaction_id,
        )
        return self._to_read_schema(transaction)

    async def get_transaction(
        self, user_id: uuid.UUID, transaction_id: uuid.UUID
    ) -> TransactionRead:
        """
        Get a single transaction. Raises 404 if not found or not owned by user.
        """
        transaction = await self.repo.get_by_id(transaction_id, user_id)
        return self._to_read_schema(transaction)

    async def list_transactions(
        self,
        user_id: uuid.UUID,
        page: int = 1,
        page_size: int = 20,
        transaction_type: str | None = None,
        category_id: uuid.UUID | None = None,
        start_date: date | None = None,
        end_date: date | None = None,
        search: str | None = None,
    ) -> TransactionListResponse:
        """
        List transactions with optional filters and pagination.
        Results are always sorted newest first.
        """
        items, total = await self.repo.list_transactions(
            user_id=user_id,
            page=page,
            page_size=page_size,
            transaction_type=transaction_type,
            category_id=category_id,
            start_date=start_date,
            end_date=end_date,
            search=search,
        )
        return TransactionListResponse(
            items=[self._to_read_schema(t) for t in items],
            total=total,
            page=page,
            page_size=page_size,
            has_more=(page * page_size) < total,
        )

    async def update_transaction(
        self,
        user_id: uuid.UUID,
        transaction_id: uuid.UUID,
        data: TransactionUpdate,
    ) -> TransactionRead:
        """Update only the fields provided (partial update)."""
        # Only update fields that were explicitly set (not None)
        update_data = data.model_dump(exclude_unset=True)
        transaction = await self.repo.update(
            transaction_id=transaction_id,
            user_id=user_id,
            data=update_data,
        )
        return self._to_read_schema(transaction)

    async def delete_transaction(
        self, user_id: uuid.UUID, transaction_id: uuid.UUID
    ) -> None:
        """
        Soft-delete a transaction (sets is_deleted=True).
        The transaction is excluded from all calculations but preserved in the DB.
        """
        await self.repo.soft_delete(transaction_id, user_id)

    # ── Financial Calculations ───────────────────────────────────────────────
    # These are deterministic math — no AI involved.

    async def get_monthly_summary(
        self, user_id: uuid.UUID, month: int, year: int
    ) -> dict:
        """
        Calculate income, expenses, refunds, and balance for a given month.

        Balance formula: income + refunds - expenses
        Transfers are excluded from all calculations.
        """
        totals = await self.repo.get_monthly_totals(user_id, month, year)

        income = totals.get("income", Decimal("0"))
        expenses = totals.get("expense", Decimal("0"))
        refunds = totals.get("refund", Decimal("0"))
        balance = income + refunds - expenses

        savings_rate = 0.0
        if income > 0:
            savings_rate = float((balance / income) * 100)

        return {
            "month": month,
            "year": year,
            "total_income": income,
            "total_expenses": expenses,
            "total_refunds": refunds,
            "balance": balance,
            "savings_rate": round(savings_rate, 2),
        }

    # ── Internal Helpers ─────────────────────────────────────────────────────

    def _to_read_schema(self, t: Transaction) -> TransactionRead:
        """Convert a SQLAlchemy Transaction object to a TransactionRead schema."""
        return TransactionRead(
            id=t.id,
            user_id=t.user_id,
            transaction_type=t.transaction_type,
            amount=t.amount,
            category_id=t.category_id,
            merchant=t.merchant,
            description=t.description,
            payment_method=t.payment_method,
            transaction_date=t.transaction_date,
            source=t.source,
            confidence_score=t.confidence_score,
            is_confirmed=t.is_confirmed,
            is_deleted=t.is_deleted,
            related_transaction_id=t.related_transaction_id,
            created_at=t.created_at,
            updated_at=t.updated_at,
            # Category fields if relationship is loaded
            category_name=t.category.name if t.category else None,
            category_color=t.category.color if t.category else None,
            category_icon=t.category.icon if t.category else None,
        )
