# transaction_repository.py — All database queries for transactions.
#
# The repository pattern separates SQL queries from business logic.
# The service says WHAT to do; the repository says HOW to query the DB.
# This makes queries easy to test and reuse.

import uuid
from datetime import date
from decimal import Decimal

from fastapi import HTTPException, status
from sqlalchemy import and_, func, select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.domain.models.category import Category
from app.domain.models.transaction import Transaction


class TransactionRepository:

    def __init__(self, db: AsyncSession):
        self.db = db

    async def create(self, user_id: uuid.UUID, **kwargs) -> Transaction:
        """Insert a new transaction row into the database."""
        transaction = Transaction(user_id=user_id, **kwargs)
        self.db.add(transaction)
        await self.db.flush()  # Gets the DB-generated values without committing

        # Reload with category relationship
        return await self._get_with_category(transaction.id)

    async def get_by_id(
        self, transaction_id: uuid.UUID, user_id: uuid.UUID
    ) -> Transaction:
        """
        Fetch a single transaction by ID.
        Raises 404 if not found or if it belongs to a different user.
        (Security: users can never see each other's data.)
        """
        result = await self.db.execute(
            select(Transaction)
            .options(selectinload(Transaction.category))
            .where(
                and_(
                    Transaction.id == transaction_id,
                    Transaction.user_id == user_id,
                    Transaction.is_deleted.is_(False),
                )
            )
        )
        transaction = result.scalar_one_or_none()

        if transaction is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Transaction not found.",
            )
        return transaction

    async def list_transactions(
        self,
        user_id: uuid.UUID,
        page: int,
        page_size: int,
        transaction_type: str | None,
        category_id: uuid.UUID | None,
        start_date: date | None,
        end_date: date | None,
        search: str | None,
    ) -> tuple[list[Transaction], int]:
        """
        List transactions with filters. Returns (items, total_count).
        Always filtered to the authenticated user — no cross-user leakage.
        """
        # Base query — always filter by user and exclude soft-deleted rows
        base_where = [
            Transaction.user_id == user_id,
            Transaction.is_deleted.is_(False),
        ]

        # Apply optional filters
        if transaction_type:
            base_where.append(Transaction.transaction_type == transaction_type)
        if category_id:
            base_where.append(Transaction.category_id == category_id)
        if start_date:
            base_where.append(Transaction.transaction_date >= start_date)
        if end_date:
            base_where.append(Transaction.transaction_date <= end_date)
        if search:
            # Case-insensitive search across merchant and description
            search_term = f"%{search.lower()}%"
            base_where.append(
                func.lower(Transaction.merchant).like(search_term)
                | func.lower(Transaction.description).like(search_term)
            )

        # Count total matching rows (for pagination)
        count_result = await self.db.execute(
            select(func.count()).select_from(Transaction).where(and_(*base_where))
        )
        total = count_result.scalar_one()

        # Fetch the page of results
        offset = (page - 1) * page_size
        items_result = await self.db.execute(
            select(Transaction)
            .options(selectinload(Transaction.category))
            .where(and_(*base_where))
            .order_by(Transaction.transaction_date.desc(), Transaction.created_at.desc())
            .offset(offset)
            .limit(page_size)
        )
        items = list(items_result.scalars().all())

        return items, total

    async def update(
        self,
        transaction_id: uuid.UUID,
        user_id: uuid.UUID,
        data: dict,
    ) -> Transaction:
        """Update a transaction's fields. Only updates what's in `data`."""
        transaction = await self.get_by_id(transaction_id, user_id)

        for field, value in data.items():
            setattr(transaction, field, value)

        await self.db.flush()
        return await self._get_with_category(transaction.id)

    async def soft_delete(
        self, transaction_id: uuid.UUID, user_id: uuid.UUID
    ) -> None:
        """Mark a transaction as deleted without removing the database row."""
        transaction = await self.get_by_id(transaction_id, user_id)
        transaction.is_deleted = True
        await self.db.flush()

    async def get_monthly_totals(
        self, user_id: uuid.UUID, month: int, year: int
    ) -> dict[str, Decimal]:
        """
        Calculate the sum of each transaction type for a given month.
        Returns: {"income": Decimal, "expense": Decimal, "refund": Decimal}
        Transfers are excluded.
        """
        result = await self.db.execute(
            select(
                Transaction.transaction_type,
                func.sum(Transaction.amount).label("total"),
            )
            .where(
                and_(
                    Transaction.user_id == user_id,
                    Transaction.is_deleted.is_(False),
                    Transaction.transaction_type != "transfer",
                    func.extract("month", Transaction.transaction_date) == month,
                    func.extract("year", Transaction.transaction_date) == year,
                )
            )
            .group_by(Transaction.transaction_type)
        )
        return {row.transaction_type: row.total or Decimal("0") for row in result}

    async def _get_with_category(self, transaction_id: uuid.UUID) -> Transaction:
        """Fetch a transaction with its category relationship loaded."""
        result = await self.db.execute(
            select(Transaction)
            .options(selectinload(Transaction.category))
            .where(Transaction.id == transaction_id)
        )
        return result.scalar_one()
