# base.py — Shared columns that every database model inherits.
#
# Instead of repeating id, created_at, updated_at in every model,
# we define them once here. All models extend TimestampedModel.

import uuid
from datetime import datetime, timezone

from sqlalchemy import DateTime, func
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column

from app.core.database import Base


def utc_now() -> datetime:
    """Return the current UTC time (timezone-aware)."""
    return datetime.now(timezone.utc)


class TimestampedModel(Base):
    """
    Abstract base model with auto-managed id, created_at, updated_at.
    Every Chillara model inherits from this.
    """
    __abstract__ = True  # SQLAlchemy won't create a table for this class itself

    # UUID primary key — safer than auto-increment integers because:
    #   - No sequential guessing of IDs (security)
    #   - Can be generated on the client before saving (offline-first)
    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
        index=True,
    )

    # server_default uses the DB clock — more reliable than Python clock
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        server_default=func.now(),
        nullable=False,
    )

    # onupdate automatically updates this column whenever the row changes
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        server_default=func.now(),
        onupdate=func.now(),
        nullable=False,
    )
