-- =============================================================
-- PostgreSQL Mastery - Class 49
-- Aggregating Data: COUNT, SUM, AVG, MIN, MAX, GROUP BY, and HAVING
-- Phase 3: Basic & Intermediate SQL Queries  (Phase 3 finale)
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup (order 4 is a guest order: customer_id is NULL)
CREATE TABLE customers (customer_id int PRIMARY KEY, name text);
INSERT INTO customers VALUES (1,'Asha Rao'),(2,'Ravi Kumar'),(3,'Meena Iyer'),(4,'Sam Guest');
CREATE TABLE orders (order_id int PRIMARY KEY, customer_id int, amount numeric(10,2), status text);
INSERT INTO orders VALUES (1,1,1280.00,'paid'),(2,2,80.00,'paid'),(3,1,950.00,'paid'),(4,NULL,500.00,'paid');

-- === SECTION 1: Aggregates over the whole table ===
SELECT count(*) AS orders, sum(amount) AS total, round(avg(amount),2) AS avg_amt,
       min(amount) AS lo, max(amount) AS hi
FROM orders;
--  4 | 2810.00 | 702.50 | 80.00 | 1280.00
-- COUNT(*) counts all rows; COUNT(col) skips NULLs:
SELECT count(*) AS all_rows, count(customer_id) AS with_customer FROM orders;  -- 4 vs 3

-- === SECTION 2: GROUP BY (one summary row per group) ===
SELECT customer_id, count(*) AS n, sum(amount) AS spent
FROM orders GROUP BY customer_id ORDER BY customer_id NULLS LAST;
--  1 -> 2, 2230 | 2 -> 1, 80 | NULL (guest) -> 1, 500

-- === SECTION 3: HAVING (filter the GROUPS) ===
SELECT customer_id, sum(amount) AS spent
FROM orders GROUP BY customer_id HAVING sum(amount) > 1000 ORDER BY customer_id;
--  only customer 1 (2230)

-- === SECTION 4: WHERE vs HAVING + logical order ===
-- WHERE filters ROWS (before grouping); HAVING filters GROUPS (after).
-- Order: FROM/JOIN -> WHERE -> GROUP BY -> aggregates -> HAVING -> ORDER BY -> LIMIT
SELECT customer_id, sum(amount) AS spent
FROM orders
WHERE status = 'paid'            -- filter rows first
GROUP BY customer_id
HAVING sum(amount) > 1000        -- then filter groups
ORDER BY spent DESC;

-- === SECTION 5: Common mistakes (real errors) ===
-- 1) non-aggregated column not in GROUP BY:
--    SELECT customer_id, amount FROM orders GROUP BY customer_id;
--    ERROR:  column "orders.amount" must appear in the GROUP BY clause or be used in an aggregate function
-- 2) WHERE sum(amount) > 1000 -> fails (WHERE runs before grouping) -> use HAVING.
-- 3) COUNT(column) skips NULLs; COUNT(*) counts every row.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. COUNT, SUM, AVG, MIN, MAX over an amount column.
-- 2. GROUP BY customer_id -> count & total.
-- 3. ORDER BY total DESC (biggest spender first).
-- 4. HAVING total > a threshold.
-- 5. JOIN + WHERE(paid) + GROUP BY name + HAVING; explain WHERE vs HAVING.

-- ---------- SOLUTIONS ----------
SELECT count(*), sum(amount), round(avg(amount),2), min(amount), max(amount) FROM orders;
SELECT customer_id, count(*) AS n, sum(amount) AS total FROM orders GROUP BY customer_id;
SELECT customer_id, sum(amount) AS total FROM orders GROUP BY customer_id ORDER BY total DESC NULLS LAST;
SELECT customer_id, sum(amount) AS total FROM orders GROUP BY customer_id HAVING sum(amount) >= 500;
-- 5: full pipeline
SELECT c.name, sum(o.amount) AS total
FROM orders o JOIN customers c ON o.customer_id = c.customer_id
WHERE o.status = 'paid'          -- WHERE = filter rows (only paid)
GROUP BY c.name
HAVING sum(o.amount) > 1000      -- HAVING = filter groups (by total)
ORDER BY total DESC;
-- WHY: 'paid' tests one row -> WHERE (before grouping);
--      'total > 1000' tests a group's SUM -> HAVING (after grouping).
