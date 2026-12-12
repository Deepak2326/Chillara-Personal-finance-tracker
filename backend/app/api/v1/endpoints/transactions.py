# transactions.py — API endpoints for transaction CRUD.
#
# These are the HTTP routes that the Flutter app calls.
# FastAPI automatically generates documentation at /docs
# (visible at http://localhost:8000/docs when the server is running).
#
# Every endpoint requires authentication — unauthenticated requests
# get a 401 Unauthorized response automatically.

import uuid
from datetime import date

from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.security import get_current_user_id
from app.domain.schemas.transaction import (
    TransactionCreate,
    TransactionListResponse,
    TransactionRead,
    TransactionUpdate,
)
from app.domain.services.transaction_service import TransactionService

router = APIRouter(prefix="/transactions", tags=["Transactions"])


@router.post(
    "/",
    response_model=TransactionRead,
    status_code=status.HTTP_201_CREATED,
    summary="Create a new transaction",
)
async def create_transaction(
    data: TransactionCreate,
    db: AsyncSession = Depends(get_db),
    user_id: str = Depends(get_current_user_id),
):
    """
    Record a new income, expense, refund, or transfer.

    The Flutter app calls this when the user taps "Save Transaction".
    """
    service = TransactionService(db)
    return await service.create_transaction(
        user_id=uuid.UUID(user_id), data=data
    )


@router.get(
    "/",
    response_model=TransactionListResponse,
    summary="List transactions with optional filters",
)
async def list_transactions(
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=20, ge=1, le=100),
    transaction_type: str | None = Query(default=None),
    category_id: uuid.UUID | None = Query(default=None),
    start_date: date | None = Query(default=None),
    end_date: date | None = Query(default=None),
    search: str | None = Query(default=None, max_length=100),
    db: AsyncSession = Depends(get_db),
    user_id: str = Depends(get_current_user_id),
):
    """
    Fetch a paginated list of the authenticated user's transactions.

    Used by the transaction history screen and dashboard recent list.
    """
    service = TransactionService(db)
    return await service.list_transactions(
        user_id=uuid.UUID(user_id),
        page=page,
        page_size=page_size,
        transaction_type=transaction_type,
        category_id=category_id,
        start_date=start_date,
        end_date=end_date,
        search=search,
    )


@router.get(
    "/summary",
    summary="Get monthly financial summary (balance, income, expenses)",
)
async def get_monthly_summary(
    month: int = Query(ge=1, le=12),
    year: int = Query(ge=2020, le=2100),
    db: AsyncSession = Depends(get_db),
    user_id: str = Depends(get_current_user_id),
):
    """
    Returns income, expense, refund totals and the calculated balance
    for the given month. Used by the dashboard and statistics screen.
    """
    service = TransactionService(db)
    return await service.get_monthly_summary(
        user_id=uuid.UUID(user_id), month=month, year=year
    )


@router.get(
    "/{transaction_id}",
    response_model=TransactionRead,
    summary="Get a single transaction",
)
async def get_transaction(
    transaction_id: uuid.UUID,
    db: AsyncSession = Depends(get_db),
    user_id: str = Depends(get_current_user_id),
):
    service = TransactionService(db)
    return await service.get_transaction(
        user_id=uuid.UUID(user_id), transaction_id=transaction_id
    )


@router.patch(
    "/{transaction_id}",
    response_model=TransactionRead,
    summary="Update a transaction (partial update)",
)
async def update_transaction(
    transaction_id: uuid.UUID,
    data: TransactionUpdate,
    db: AsyncSession = Depends(get_db),
    user_id: str = Depends(get_current_user_id),
):
    """
    Update specific fields of a transaction.
    Only the fields included in the request body are changed.
    """
    service = TransactionService(db)
    return await service.update_transaction(
        user_id=uuid.UUID(user_id),
        transaction_id=transaction_id,
        data=data,
    )


@router.delete(
    "/{transaction_id}",
    status_code=status.HTTP_204_NO_CONTENT,
    summary="Delete a transaction (soft delete)",
)
async def delete_transaction(
    transaction_id: uuid.UUID,
    db: AsyncSession = Depends(get_db),
    user_id: str = Depends(get_current_user_id),
):
    """
    Soft-delete a transaction. The record is hidden from the user
    but preserved in the database for audit purposes.
    """
    service = TransactionService(db)
    await service.delete_transaction(
        user_id=uuid.UUID(user_id), transaction_id=transaction_id
    )
