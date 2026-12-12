"""001_initial_schema

Creates the initial Chillara database schema:
  - users
  - categories
  - transactions
  - budgets

Revision ID: 001
Revises: (none — this is the first migration)
Create Date: 2026-08-28
"""

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

# ── Migration metadata ────────────────────────────────────────────────────────
revision = "001"
down_revision = None  # No previous migration
branch_labels = None
depends_on = None


def upgrade() -> None:
    """Create all tables from scratch."""

    # ── users ─────────────────────────────────────────────────────────────────
    op.create_table(
        "users",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column("firebase_uid", sa.String(128), nullable=False, unique=True),
        sa.Column("email", sa.String(255), nullable=False, unique=True),
        sa.Column("full_name", sa.String(255), nullable=False),
        sa.Column("avatar_url", sa.Text(), nullable=True),
        sa.Column("is_active", sa.Boolean(), nullable=False, server_default="true"),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.func.now(),
            nullable=False,
        ),
        sa.Column(
            "updated_at",
            sa.DateTime(timezone=True),
            server_default=sa.func.now(),
            onupdate=sa.func.now(),
            nullable=False,
        ),
    )
    op.create_index("ix_users_firebase_uid", "users", ["firebase_uid"])
    op.create_index("ix_users_email", "users", ["email"])

    # ── categories ────────────────────────────────────────────────────────────
    op.create_table(
        "categories",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column("name", sa.String(100), nullable=False),
        sa.Column("icon", sa.String(100), nullable=False, server_default="category"),
        sa.Column("color", sa.String(7), nullable=False, server_default="#9E9E9E"),
        sa.Column("transaction_type", sa.String(20), nullable=False, server_default="expense"),
        sa.Column("is_system", sa.Boolean(), nullable=False, server_default="false"),
        sa.Column(
            "user_id",
            postgresql.UUID(as_uuid=True),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            nullable=True,
        ),
        sa.Column("is_active", sa.Boolean(), nullable=False, server_default="true"),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
    )
    op.create_index("ix_categories_user_id", "categories", ["user_id"])

    # ── transactions ──────────────────────────────────────────────────────────
    op.create_table(
        "transactions",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column(
            "user_id",
            postgresql.UUID(as_uuid=True),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("transaction_type", sa.String(20), nullable=False),
        sa.Column("amount", sa.Numeric(precision=12, scale=2), nullable=False),
        sa.Column(
            "category_id",
            postgresql.UUID(as_uuid=True),
            sa.ForeignKey("categories.id", ondelete="SET NULL"),
            nullable=True,
        ),
        sa.Column("merchant", sa.String(255), nullable=True),
        sa.Column("description", sa.Text(), nullable=True),
        sa.Column("payment_method", sa.String(30), nullable=True),
        sa.Column("transaction_date", sa.Date(), nullable=False),
        sa.Column("source", sa.String(20), nullable=False, server_default="manual"),
        sa.Column("confidence_score", sa.Float(), nullable=False, server_default="1.0"),
        sa.Column("is_confirmed", sa.Boolean(), nullable=False, server_default="true"),
        sa.Column("related_transaction_id", postgresql.UUID(as_uuid=True), nullable=True),
        sa.Column("is_deleted", sa.Boolean(), nullable=False, server_default="false"),
        sa.Column("notification_fingerprint", sa.String(512), nullable=True, unique=True),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
    )
    op.create_index("ix_transactions_user_id", "transactions", ["user_id"])
    op.create_index("ix_transactions_transaction_date", "transactions", ["transaction_date"])
    op.create_index("ix_transactions_transaction_type", "transactions", ["transaction_type"])
    op.create_index("ix_transactions_category_id", "transactions", ["category_id"])
    op.create_index("ix_transactions_is_deleted", "transactions", ["is_deleted"])
    # Composite index for the most common dashboard query (user + date range)
    op.create_index(
        "ix_transactions_user_date",
        "transactions",
        ["user_id", "transaction_date"],
    )

    # ── budgets ───────────────────────────────────────────────────────────────
    op.create_table(
        "budgets",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column(
            "user_id",
            postgresql.UUID(as_uuid=True),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "category_id",
            postgresql.UUID(as_uuid=True),
            sa.ForeignKey("categories.id", ondelete="SET NULL"),
            nullable=True,
        ),
        sa.Column("amount", sa.Numeric(precision=12, scale=2), nullable=False),
        sa.Column("month", sa.Integer(), nullable=False),
        sa.Column("year", sa.Integer(), nullable=False),
        sa.Column("is_active", sa.Boolean(), nullable=False, server_default="true"),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
    )
    op.create_index("ix_budgets_user_id", "budgets", ["user_id"])
    # Prevent duplicate budgets for the same user/category/month/year
    op.create_unique_constraint(
        "uq_budgets_user_category_month_year",
        "budgets",
        ["user_id", "category_id", "month", "year"],
    )

    # ── Seed system categories ─────────────────────────────────────────────────
    # These are pre-loaded for all users.
    op.execute("""
        INSERT INTO categories (id, name, icon, color, transaction_type, is_system, created_at, updated_at)
        VALUES
            (gen_random_uuid(), 'Food & Dining',     'restaurant',        '#FF7043', 'expense', true, now(), now()),
            (gen_random_uuid(), 'Transport',          'directions_car',    '#42A5F5', 'expense', true, now(), now()),
            (gen_random_uuid(), 'Shopping',           'shopping_bag',      '#AB47BC', 'expense', true, now(), now()),
            (gen_random_uuid(), 'Health & Medical',   'local_hospital',    '#26A69A', 'expense', true, now(), now()),
            (gen_random_uuid(), 'Entertainment',      'theaters',          '#FFCA28', 'expense', true, now(), now()),
            (gen_random_uuid(), 'Bills & Utilities',  'electric_bolt',     '#78909C', 'expense', true, now(), now()),
            (gen_random_uuid(), 'Education',          'school',            '#5C6BC0', 'expense', true, now(), now()),
            (gen_random_uuid(), 'Groceries',          'local_grocery_store','#66BB6A', 'expense', true, now(), now()),
            (gen_random_uuid(), 'Personal Care',      'spa',               '#EC407A', 'expense', true, now(), now()),
            (gen_random_uuid(), 'Travel',             'flight',            '#29B6F6', 'expense', true, now(), now()),
            (gen_random_uuid(), 'Home & Rent',        'home',              '#8D6E63', 'expense', true, now(), now()),
            (gen_random_uuid(), 'Other Expense',      'category',          '#9E9E9E', 'expense', true, now(), now()),
            (gen_random_uuid(), 'Salary',             'work',              '#00C896', 'income',  true, now(), now()),
            (gen_random_uuid(), 'Freelance',          'laptop_mac',        '#00BCD4', 'income',  true, now(), now()),
            (gen_random_uuid(), 'Business Income',    'business_center',   '#4CAF50', 'income',  true, now(), now()),
            (gen_random_uuid(), 'Investment Return',  'trending_up',       '#8BC34A', 'income',  true, now(), now()),
            (gen_random_uuid(), 'Gift / Bonus',       'card_giftcard',     '#FFC107', 'income',  true, now(), now()),
            (gen_random_uuid(), 'Other Income',       'attach_money',      '#9E9E9E', 'income',  true, now(), now())
        ;
    """)


def downgrade() -> None:
    """Drop all tables (rollback the initial migration)."""
    op.drop_table("budgets")
    op.drop_table("transactions")
    op.drop_table("categories")
    op.drop_table("users")
