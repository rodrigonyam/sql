-- ============================================================
--  EXPENSE TRACKER — QUERIES
--  Replace :user_id, :month, :year, :category_id with real values
-- ============================================================


-- ─────────────────────────────────────────────────────────────
--  1. ALL EXPENSES FOR A USER  (most recent first)
-- ─────────────────────────────────────────────────────────────
SELECT
    e.expense_id,
    c.name           AS category,
    e.description,
    e.amount,
    e.spent_on,
    e.notes
FROM expenses e
JOIN categories c ON c.category_id = e.category_id
WHERE e.user_id = :user_id
ORDER BY e.spent_on DESC;


-- ─────────────────────────────────────────────────────────────
--  2. EXPENSES FOR A SPECIFIC MONTH
-- ─────────────────────────────────────────────────────────────
SELECT
    e.expense_id,
    c.name           AS category,
    e.description,
    e.amount,
    e.spent_on
FROM expenses e
JOIN categories c ON c.category_id = e.category_id
WHERE e.user_id   = :user_id
  AND DATE_TRUNC('month', e.spent_on) = DATE_TRUNC('month', :month::DATE)
ORDER BY e.spent_on;


-- ─────────────────────────────────────────────────────────────
--  3. MONTHLY TOTAL SPENDING
-- ─────────────────────────────────────────────────────────────
SELECT
    TO_CHAR(DATE_TRUNC('month', spent_on), 'YYYY-MM') AS month,
    SUM(amount)                                        AS total_spent
FROM expenses
WHERE user_id = :user_id
GROUP BY DATE_TRUNC('month', spent_on)
ORDER BY DATE_TRUNC('month', spent_on) DESC;


-- ─────────────────────────────────────────────────────────────
--  4. SPENDING BY CATEGORY  (for a given month)
-- ─────────────────────────────────────────────────────────────
SELECT
    c.name                    AS category,
    c.color,
    COUNT(*)                  AS num_transactions,
    SUM(e.amount)             AS total_spent,
    ROUND(SUM(e.amount) * 100.0 /
        SUM(SUM(e.amount)) OVER (), 2) AS pct_of_total
FROM expenses e
JOIN categories c ON c.category_id = e.category_id
WHERE e.user_id = :user_id
  AND DATE_TRUNC('month', e.spent_on) = DATE_TRUNC('month', :month::DATE)
GROUP BY c.category_id, c.name, c.color
ORDER BY total_spent DESC;


-- ─────────────────────────────────────────────────────────────
--  5. BUDGET vs ACTUAL  (for a given month)
--     Shows how much was budgeted, spent, and remaining
-- ─────────────────────────────────────────────────────────────
SELECT
    c.name                              AS category,
    b.limit_amount                      AS budgeted,
    COALESCE(SUM(e.amount), 0)          AS spent,
    b.limit_amount - COALESCE(SUM(e.amount), 0) AS remaining,
    CASE
        WHEN COALESCE(SUM(e.amount), 0) > b.limit_amount THEN 'OVER BUDGET'
        WHEN COALESCE(SUM(e.amount), 0) >= b.limit_amount * 0.9 THEN 'NEAR LIMIT'
        ELSE 'ON TRACK'
    END AS status
FROM budgets b
JOIN categories c ON c.category_id = b.category_id
LEFT JOIN expenses e
    ON  e.category_id = b.category_id
    AND e.user_id     = b.user_id
    AND DATE_TRUNC('month', e.spent_on) = b.month
WHERE b.user_id = :user_id
  AND b.month   = DATE_TRUNC('month', :month::DATE)
GROUP BY c.name, b.limit_amount
ORDER BY remaining ASC;


-- ─────────────────────────────────────────────────────────────
--  6. MONTHLY NET SAVINGS  (income minus expenses)
-- ─────────────────────────────────────────────────────────────
WITH monthly_expenses AS (
    SELECT
        DATE_TRUNC('month', spent_on) AS month,
        SUM(amount)                   AS total_spent
    FROM expenses
    WHERE user_id = :user_id
    GROUP BY 1
),
monthly_income AS (
    SELECT
        DATE_TRUNC('month', received_on) AS month,
        SUM(amount)                      AS total_income
    FROM income
    WHERE user_id = :user_id
    GROUP BY 1
)
SELECT
    TO_CHAR(COALESCE(i.month, e.month), 'YYYY-MM') AS month,
    COALESCE(i.total_income, 0)                    AS income,
    COALESCE(e.total_spent,  0)                    AS expenses,
    COALESCE(i.total_income, 0) -
        COALESCE(e.total_spent, 0)                 AS net_savings
FROM monthly_income  i
FULL OUTER JOIN monthly_expenses e USING (month)
ORDER BY month DESC;


-- ─────────────────────────────────────────────────────────────
--  7. TOP 5 BIGGEST EXPENSES  (all time)
-- ─────────────────────────────────────────────────────────────
SELECT
    e.description,
    c.name   AS category,
    e.amount,
    e.spent_on
FROM expenses e
JOIN categories c ON c.category_id = e.category_id
WHERE e.user_id = :user_id
ORDER BY e.amount DESC
LIMIT 5;


-- ─────────────────────────────────────────────────────────────
--  8. DAILY SPENDING FOR CURRENT MONTH
-- ─────────────────────────────────────────────────────────────
SELECT
    spent_on            AS day,
    SUM(amount)         AS daily_total,
    COUNT(*)            AS num_transactions
FROM expenses
WHERE user_id = :user_id
  AND DATE_TRUNC('month', spent_on) = DATE_TRUNC('month', CURRENT_DATE)
GROUP BY spent_on
ORDER BY spent_on;


-- ─────────────────────────────────────────────────────────────
--  9. RUNNING BALANCE FOR THE MONTH  (window function)
-- ─────────────────────────────────────────────────────────────
SELECT
    e.spent_on,
    c.name            AS category,
    e.description,
    e.amount,
    SUM(e.amount) OVER (
        PARTITION BY DATE_TRUNC('month', e.spent_on)
        ORDER BY e.spent_on, e.expense_id
    )                 AS cumulative_spent
FROM expenses e
JOIN categories c ON c.category_id = e.category_id
WHERE e.user_id = :user_id
  AND DATE_TRUNC('month', e.spent_on) = DATE_TRUNC('month', :month::DATE)
ORDER BY e.spent_on, e.expense_id;


-- ─────────────────────────────────────────────────────────────
--  10. MONTH-OVER-MONTH SPENDING CHANGE PER CATEGORY
-- ─────────────────────────────────────────────────────────────
WITH monthly_cat AS (
    SELECT
        DATE_TRUNC('month', spent_on) AS month,
        category_id,
        SUM(amount)                   AS total
    FROM expenses
    WHERE user_id = :user_id
    GROUP BY 1, 2
)
SELECT
    TO_CHAR(curr.month, 'YYYY-MM')                       AS month,
    c.name                                               AS category,
    curr.total                                           AS this_month,
    prev.total                                           AS last_month,
    ROUND(curr.total - COALESCE(prev.total, 0), 2)       AS change,
    CASE
        WHEN prev.total IS NULL OR prev.total = 0 THEN NULL
        ELSE ROUND((curr.total - prev.total) / prev.total * 100, 1)
    END                                                  AS pct_change
FROM monthly_cat curr
JOIN categories c ON c.category_id = curr.category_id
LEFT JOIN monthly_cat prev
    ON  prev.category_id = curr.category_id
    AND prev.month = curr.month - INTERVAL '1 month'
ORDER BY curr.month DESC, curr.total DESC;


-- ─────────────────────────────────────────────────────────────
--  11. SEARCH EXPENSES BY KEYWORD
-- ─────────────────────────────────────────────────────────────
SELECT
    e.expense_id,
    c.name        AS category,
    e.description,
    e.amount,
    e.spent_on
FROM expenses e
JOIN categories c ON c.category_id = e.category_id
WHERE e.user_id     = :user_id
  AND e.description ILIKE '%' || :keyword || '%'
ORDER BY e.spent_on DESC;


-- ─────────────────────────────────────────────────────────────
--  12. AVERAGE DAILY SPEND  (last 30 days)
-- ─────────────────────────────────────────────────────────────
SELECT
    ROUND(SUM(amount) / 30.0, 2) AS avg_daily_spend
FROM expenses
WHERE user_id  = :user_id
  AND spent_on >= CURRENT_DATE - INTERVAL '30 days';
