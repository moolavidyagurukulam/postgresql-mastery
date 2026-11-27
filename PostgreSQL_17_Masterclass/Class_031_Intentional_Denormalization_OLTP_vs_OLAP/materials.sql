-- ============================================================
-- PostgreSQL Mastery  |  Class 31: Intentional Denormalization
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 2: Data Types, Schema Design & Constraints
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Denormalization = DELIBERATELY adding duplicate data (or
-- pre-joining) so READS become faster. Opposite of Class 30.
--   OLTP = Online Transaction Processing (many small writes, normalized)
--   OLAP = Online Analytical Processing (few huge reads, denormalized)
-- Assumes the grocery tables from Class 30 exist (customers,
-- products, orders, order_items). Run in psql.  Prompt: shop=#
-- ============================================================


-- === SECTION 1: The slow problem (normalized report) ========
-- A big report must JOIN several tables over millions of rows.
-- It is CORRECT but SLOW. Use EXPLAIN to measure before fixing:
-- EXPLAIN ANALYZE
SELECT p.product_name, SUM(oi.quantity * p.price) AS revenue
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.product_name;


-- === SECTION 2: Tool 1 - a SUMMARY TABLE ====================
-- An ordinary table holding pre-computed totals, refreshed on a schedule.
CREATE TABLE product_sales_summary (
    product_name TEXT PRIMARY KEY,
    revenue      NUMERIC(12,2) NOT NULL
);                                        -- Expected: CREATE TABLE

-- Fill / refresh it from the live tables:
INSERT INTO product_sales_summary (product_name, revenue)
SELECT p.product_name, SUM(oi.quantity * p.price)
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.product_name
ON CONFLICT (product_name) DO UPDATE SET revenue = EXCLUDED.revenue;


-- === SECTION 3: Tool 2 - a MATERIALIZED VIEW ================
-- Runs the query ONCE and stores the result on disk (a snapshot).
-- Instant reads, but it can go STALE.
CREATE MATERIALIZED VIEW product_sales AS
SELECT p.product_name,
       SUM(oi.quantity * p.price) AS revenue
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.product_name;
-- Expected reply:  SELECT 3   (3 summary rows computed & stored)

-- Read it like a normal table - no joins at query time:
SELECT * FROM product_sales ORDER BY revenue DESC;
-- Expected:
--  product_name | revenue
-- --------------+---------
--  Eggs         |   60.00
--  Milk         |   50.00
--  Bread        |   30.00
-- (3 rows)


-- === SECTION 4: DEBUGGING LAB - the "stale snapshot" gotcha ==
-- A materialized view does NOT update itself when tables change.
-- shop=# INSERT INTO order_items VALUES (2, 1, 5);  -- 5 more Milk
-- shop=# SELECT revenue FROM product_sales WHERE product_name='Milk';
--   revenue
--  ---------
--     50.00    <- UNCHANGED (stale, not broken)
--
-- FIX: refresh the snapshot
REFRESH MATERIALIZED VIEW product_sales;
-- Expected reply:  REFRESH MATERIALIZED VIEW
-- Now the Milk revenue reflects the new sale.
--
-- PostgreSQL 17 non-blocking refresh needs a UNIQUE index:
-- CREATE UNIQUE INDEX ON product_sales (product_name);
-- REFRESH MATERIALIZED VIEW CONCURRENTLY product_sales;


-- === SECTION 5: Common errors & fixes (reference) ============
-- 'report shows old numbers'                                  -> matview not refreshed -> REFRESH MATERIALIZED VIEW
-- 'cannot refresh materialized view "..." concurrently'       -> no unique index -> CREATE UNIQUE INDEX first
-- 'relation "product_sales" already exists'                   -> re-created -> DROP MATERIALIZED VIEW ... first
-- 'two copies of a value disagree'                            -> duplication drifted -> keep one source, resync
-- 'denormalized with no measured problem'                     -> premature -> EXPLAIN / measure first


-- === SECTION 6: OLTP vs OLAP + STAR SCHEMA (reference) =======
-- OLTP: the live shop DB - many small fast writes - keep NORMALIZED (3NF).
-- OLAP: the reporting warehouse - few huge reads - often DENORMALIZED.
-- STAR SCHEMA (an OLAP design):
--   fact_sales(sale_id, amount, quantity, product_id, date_id, store_id)  <- the numbers
--   dim_product(product_id, name, category)                               <- the context
--   dim_date(date_id, day, month, year)
--   dim_store(store_id, city, region)
-- 1 central FACT table + many DIMENSION tables = fewer joins = fast analytics.


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: Define OLTP and OLAP in one sentence each.
-- 2. BASIC: Name the fact table + dimensions in a star schema.
-- 3. MEDIUM: CREATE a materialized view of total revenue per customer.
-- 4. MEDIUM: Insert an order, see the view is stale, REFRESH it.
-- 5. CHALLENGE: One real risk of denormalizing + one way to reduce it.


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1. OLTP = Online Transaction Processing: many small, fast
--    transactions (orders, payments); normalized for safe writes.
--    OLAP = Online Analytical Processing: few huge analytical
--    queries (yearly sales by region); often denormalized for reads.

-- 2. Center = fact table (measurable events/numbers). Points =
--    dimension tables (descriptive context: product, date, store).

-- 3.
CREATE MATERIALIZED VIEW customer_sales AS
SELECT c.name,
       SUM(oi.quantity * p.price) AS revenue
FROM order_items oi
JOIN orders    o ON o.order_id    = oi.order_id
JOIN customers c ON c.customer_id = o.customer_id
JOIN products  p ON p.product_id  = oi.product_id
GROUP BY c.name;

-- 4.
-- INSERT INTO order_items VALUES (1, 1, 3);     -- new sale
-- SELECT * FROM customer_sales;                 -- still old numbers (stale)
REFRESH MATERIALIZED VIEW customer_sales;        -- now up to date

-- 5. RISK: duplicated data can drift out of sync (an anomaly),
--    so reports may disagree with the source tables.
--    REDUCE IT: keep ONE source of truth and rebuild the
--    denormalized copy with a scheduled REFRESH (or a trigger).


-- === CLEANUP ================================================
-- DROP MATERIALIZED VIEW IF EXISTS customer_sales;
-- DROP MATERIALIZED VIEW IF EXISTS product_sales;
-- DROP TABLE IF EXISTS product_sales_summary;
