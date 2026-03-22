-- ============================================================
--  EXPENSE TRACKER — SAMPLE DATA
--  Run schema.sql first before running this file
-- ============================================================

-- ─────────────────────────────────────────────────────────────
--  USERS
-- ─────────────────────────────────────────────────────────────
INSERT INTO users (name, email) VALUES
    ('Alice Johnson', 'alice@example.com'),
    ('Bob Smith',     'bob@example.com');

-- ─────────────────────────────────────────────────────────────
--  USER CUSTOM CATEGORIES  (in addition to the defaults)
-- ─────────────────────────────────────────────────────────────
INSERT INTO categories (user_id, name, color, is_default) VALUES
    (1, 'Pet Supplies', '#F39C12', FALSE),
    (1, 'Travel',       '#2980B9', FALSE),
    (2, 'Gaming',       '#8E44AD', FALSE);

-- ─────────────────────────────────────────────────────────────
--  BUDGETS  (January–March 2026 for Alice)
-- ─────────────────────────────────────────────────────────────
INSERT INTO budgets (user_id, category_id, month, limit_amount) VALUES
    -- Alice — January
    (1, 1,  '2026-01-01', 1500.00),  -- Housing
    (1, 2,  '2026-01-01',  400.00),  -- Food
    (1, 3,  '2026-01-01',  150.00),  -- Transport
    (1, 5,  '2026-01-01',  100.00),  -- Entertainment
    -- Alice — February
    (1, 1,  '2026-02-01', 1500.00),
    (1, 2,  '2026-02-01',  400.00),
    (1, 3,  '2026-02-01',  150.00),
    (1, 5,  '2026-02-01',  100.00),
    -- Alice — March
    (1, 1,  '2026-03-01', 1500.00),
    (1, 2,  '2026-03-01',  450.00),
    (1, 3,  '2026-03-01',  150.00),
    (1, 5,  '2026-03-01',  100.00);

-- ─────────────────────────────────────────────────────────────
--  EXPENSES — Alice (user_id = 1)
-- ─────────────────────────────────────────────────────────────
INSERT INTO expenses (user_id, category_id, description, amount, spent_on) VALUES
    -- January
    (1, 1, 'Rent',                    1400.00, '2026-01-01'),
    (1, 8, 'Electric Bill',             82.50, '2026-01-04'),
    (1, 2, 'Grocery Store',             95.20, '2026-01-05'),
    (1, 3, 'Monthly Bus Pass',          65.00, '2026-01-06'),
    (1, 2, 'Restaurant — Dinner',       42.00, '2026-01-10'),
    (1, 4, 'Pharmacy',                  28.75, '2026-01-12'),
    (1, 5, 'Netflix Subscription',      17.99, '2026-01-15'),
    (1, 2, 'Grocery Store',            110.40, '2026-01-18'),
    (1, 5, 'Cinema Tickets',            24.00, '2026-01-22'),
    (1, 6, 'Winter Jacket',             89.00, '2026-01-25'),
    (1, 11,'Dog Food & Toys',           55.00, '2026-01-28'),
    -- February
    (1, 1, 'Rent',                    1400.00, '2026-02-01'),
    (1, 8, 'Electric Bill',             76.00, '2026-02-03'),
    (1, 2, 'Grocery Store',            105.60, '2026-02-06'),
    (1, 3, 'Uber Rides',               38.50, '2026-02-08'),
    (1, 5, 'Netflix Subscription',     17.99, '2026-02-15'),
    (1, 2, 'Restaurant — Lunch x3',    57.30, '2026-02-17'),
    (1, 12,'Flight to NYC',           210.00, '2026-02-20'),
    (1, 4, 'Gym Membership',           40.00, '2026-02-22'),
    (1, 11,'Vet Visit',                95.00, '2026-02-25'),
    -- March  (in progress)
    (1, 1, 'Rent',                    1400.00, '2026-03-01'),
    (1, 8, 'Electric Bill',             80.00, '2026-03-03'),
    (1, 2, 'Grocery Store',             92.10, '2026-03-05'),
    (1, 5, 'Netflix Subscription',     17.99, '2026-03-15'),
    (1, 3, 'Monthly Bus Pass',          65.00, '2026-03-06'),
    (1, 2, 'Restaurant — Birthday',     78.50, '2026-03-10');

-- ─────────────────────────────────────────────────────────────
--  EXPENSES — Bob (user_id = 2)
-- ─────────────────────────────────────────────────────────────
INSERT INTO expenses (user_id, category_id, description, amount, spent_on) VALUES
    (2, 1, 'Mortgage',               1200.00, '2026-03-01'),
    (2, 2, 'Weekly Groceries',         88.00, '2026-03-02'),
    (2, 13,'New Video Game',           69.99, '2026-03-05'),
    (2, 3, 'Gas',                      55.00, '2026-03-07'),
    (2, 2, 'Takeout',                  32.50, '2026-03-09'),
    (2, 8, 'Internet Bill',            59.99, '2026-03-10'),
    (2, 13,'Gaming Headset',          129.00, '2026-03-14');

-- ─────────────────────────────────────────────────────────────
--  INCOME — Alice
-- ─────────────────────────────────────────────────────────────
INSERT INTO income (user_id, source, amount, received_on) VALUES
    (1, 'Salary',      3200.00, '2026-01-31'),
    (1, 'Freelance',    450.00, '2026-01-20'),
    (1, 'Salary',      3200.00, '2026-02-28'),
    (1, 'Salary',      3200.00, '2026-03-31');

-- ─────────────────────────────────────────────────────────────
--  INCOME — Bob
-- ─────────────────────────────────────────────────────────────
INSERT INTO income (user_id, source, amount, received_on) VALUES
    (2, 'Salary',      4500.00, '2026-03-31');
