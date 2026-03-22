-- ============================================================
--  EXPENSE TRACKER SCHEMA
--  Compatible with PostgreSQL 14+
-- ============================================================

-- ─────────────────────────────────────────────────────────────
--  USERS
--  Supports multiple users sharing the same database
-- ─────────────────────────────────────────────────────────────
CREATE TABLE users (
    user_id    SERIAL PRIMARY KEY,
    name       VARCHAR(150) NOT NULL,
    email      VARCHAR(255) NOT NULL UNIQUE,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ─────────────────────────────────────────────────────────────
--  CATEGORIES
--  Pre-defined and user-created spending categories
-- ─────────────────────────────────────────────────────────────
CREATE TABLE categories (
    category_id SERIAL      PRIMARY KEY,
    user_id     INT         NULL REFERENCES users(user_id) ON DELETE CASCADE,
    name        VARCHAR(100) NOT NULL,
    color       CHAR(7)      NULL,         -- hex color e.g. '#FF5733'
    is_default  BOOLEAN      NOT NULL DEFAULT FALSE,
    UNIQUE (user_id, name)                 -- no duplicate names per user
);

-- ─────────────────────────────────────────────────────────────
--  BUDGETS
--  Optional monthly spending limits per category per user
-- ─────────────────────────────────────────────────────────────
CREATE TABLE budgets (
    budget_id   SERIAL       PRIMARY KEY,
    user_id     INT          NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    category_id INT          NOT NULL REFERENCES categories(category_id) ON DELETE CASCADE,
    month       DATE         NOT NULL,     -- store as first day of month e.g. 2026-03-01
    limit_amount DECIMAL(12,2) NOT NULL CHECK (limit_amount > 0),
    UNIQUE (user_id, category_id, month)   -- one budget per category per month
);

-- ─────────────────────────────────────────────────────────────
--  EXPENSES
--  Core table — every spending transaction
-- ─────────────────────────────────────────────────────────────
CREATE TABLE expenses (
    expense_id  SERIAL        PRIMARY KEY,
    user_id     INT           NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    category_id INT           NOT NULL REFERENCES categories(category_id),
    description VARCHAR(255)  NOT NULL,
    amount      DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    spent_on    DATE          NOT NULL DEFAULT CURRENT_DATE,
    notes       TEXT          NULL,
    created_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

-- ─────────────────────────────────────────────────────────────
--  INCOME  (optional — enables net savings calculations)
-- ─────────────────────────────────────────────────────────────
CREATE TABLE income (
    income_id   SERIAL        PRIMARY KEY,
    user_id     INT           NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    source      VARCHAR(150)  NOT NULL,
    amount      DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    received_on DATE          NOT NULL DEFAULT CURRENT_DATE,
    notes       TEXT          NULL,
    created_at  TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

-- ─────────────────────────────────────────────────────────────
--  INDEXES
-- ─────────────────────────────────────────────────────────────

-- Most common query: "show my expenses" filtered by user + date
CREATE INDEX idx_expenses_user_date ON expenses(user_id, spent_on DESC);

-- Filtering expenses by category (budget reports)
CREATE INDEX idx_expenses_category ON expenses(category_id);

-- Budget lookups by user + month
CREATE INDEX idx_budgets_user_month ON budgets(user_id, month);

-- Income lookups by user + date
CREATE INDEX idx_income_user_date ON income(user_id, received_on DESC);

-- ─────────────────────────────────────────────────────────────
--  AUTO-UPDATE updated_at ON expenses
-- ─────────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_expenses_updated_at
BEFORE UPDATE ON expenses
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ─────────────────────────────────────────────────────────────
--  DEFAULT CATEGORIES  (global, not tied to any user)
-- ─────────────────────────────────────────────────────────────
INSERT INTO categories (user_id, name, color, is_default) VALUES
    (NULL, 'Housing',       '#4A90D9', TRUE),
    (NULL, 'Food',          '#7ED321', TRUE),
    (NULL, 'Transport',     '#F5A623', TRUE),
    (NULL, 'Health',        '#E74C3C', TRUE),
    (NULL, 'Entertainment', '#9B59B6', TRUE),
    (NULL, 'Clothing',      '#1ABC9C', TRUE),
    (NULL, 'Education',     '#3498DB', TRUE),
    (NULL, 'Utilities',     '#E67E22', TRUE),
    (NULL, 'Savings',       '#2ECC71', TRUE),
    (NULL, 'Other',         '#95A5A6', TRUE);
