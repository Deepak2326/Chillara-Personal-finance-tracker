# database.py — SQLAlchemy async database engine and session setup.
#
# SQLAlchemy is the ORM (Object Relational Mapper) we use to talk to
# PostgreSQL from Python. Instead of writing raw SQL like:
#   "SELECT * FROM transactions WHERE user_id = '...'"
# We write Python:
#   session.query(Transaction).filter_by(user_id=user_id).all()
#
# The "async" part means database calls don't block the server —
# while one request waits for a DB result, FastAPI can handle other requests.

from collections.abc import AsyncGenerator

from sqlalchemy.ext.asyncio import (
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)
from sqlalchemy.orm import DeclarativeBase

from app.core.config import settings

# ─── Engine ────────────────────────────────────────────────────────────────────
# The engine is the connection pool to the database.
# pool_pre_ping=True tests connections before using them (handles restarts).
engine = create_async_engine(
    settings.database_url,
    echo=settings.is_development,  # Logs every SQL query in development
    pool_pre_ping=True,
    pool_size=10,          # Number of persistent connections
    max_overflow=20,       # Extra connections allowed under heavy load
)

# ─── Session Factory ───────────────────────────────────────────────────────────
# A "session" is one unit of work with the database.
# expire_on_commit=False means we can still read objects after committing.
AsyncSessionLocal = async_sessionmaker(
    engine,
    class_=AsyncSession,
    expire_on_commit=False,
    autocommit=False,
    autoflush=False,
)


# ─── Base Model ────────────────────────────────────────────────────────────────
# All SQLAlchemy models (User, Transaction, Category, etc.) inherit from Base.
# This is how SQLAlchemy knows which classes map to database tables.
class Base(DeclarativeBase):
    pass


# ─── Dependency ────────────────────────────────────────────────────────────────
# FastAPI uses "dependencies" — reusable functions injected into route handlers.
# This function opens a DB session at the start of a request and closes it
# at the end, even if an error occurs (the try/finally guarantees cleanup).
async def get_db() -> AsyncGenerator[AsyncSession, None]:
    """
    FastAPI dependency that provides a database session per request.

    Usage in a route:
        async def my_route(db: AsyncSession = Depends(get_db)):
            ...
    """
    async with AsyncSessionLocal() as session:
        try:
            yield session
            await session.commit()
        except Exception:
            await session.rollback()
            raise
        finally:
            await session.close()
