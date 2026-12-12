# router.py — Combines all API v1 endpoint routers into one.
#
# Each feature (transactions, users, budgets) has its own router file.
# This file wires them all together under the /api/v1 prefix.

from fastapi import APIRouter

from app.api.v1.endpoints import ai, transactions, users

api_router = APIRouter()

api_router.include_router(users.router)
api_router.include_router(transactions.router)
api_router.include_router(ai.router)
# Phase 1 additions:
# api_router.include_router(budgets.router)
# api_router.include_router(categories.router)
