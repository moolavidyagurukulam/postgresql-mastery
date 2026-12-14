-- =============================================================
-- PostgreSQL Mastery - Class 58
-- Refreshing Materialized Views: Full Lock vs REFRESH ... CONCURRENTLY
-- Phase 4: Advanced SQL, Views, CTEs & Windows
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE sales (region text, amount numeric);
INSERT INTO sales VALUES ('North',2000),('South',900),('North',300);
CREATE MATERIALIZED VIEW region_totals AS
    SELECT region, sum(amount) AS total FROM sales GROUP BY region;

-- === SECTION 1: Full REFRESH (simple, but locks readers while it rebuilds) ===
INSERT INTO sales VALUES ('South', 1000);
REFRESH MATERIALIZED VIEW region_totals;
SELECT * FROM region_totals ORDER BY region;      -- North 2300, South 1900
-- Full REFRESH rebuilds everything + takes a lock -> fine for small / off-peak refreshes.

-- === SECTION 2: REFRESH ... CONCURRENTLY needs a UNIQUE index ===
-- Without one it fails:
--   REFRESH MATERIALIZED VIEW CONCURRENTLY region_totals;
--   ERROR:  cannot refresh materialized view "public.region_totals" concurrently
--   HINT:   Create a unique index with no WHERE clause on one or more columns ...
-- Fix: create a unique index (identifies each row so changed rows can be swapped):
CREATE UNIQUE INDEX region_totals_uidx ON region_totals (region);
REFRESH MATERIALIZED VIEW CONCURRENTLY region_totals;   -- now works; readers never blocked
SELECT * FROM region_totals ORDER BY region;

-- === SECTION 3: Full vs CONCURRENTLY ===
-- Full       : rebuilds all, exclusive lock, readers BLOCKED, simple + fast. (small / off-peak)
-- CONCURRENTLY: swaps changed rows, readers NOT blocked, a bit slower, needs a UNIQUE index. (busy / always-on)

-- === SECTION 4: Scheduling (a matview never refreshes itself) ===
-- OS cron:   */10 * * * *  psql -d mydb -c "REFRESH MATERIALIZED VIEW CONCURRENTLY region_totals;"
-- pg_cron:   SELECT cron.schedule('10 min', $$REFRESH MATERIALIZED VIEW CONCURRENTLY region_totals$$);
-- or your app, right after a known data load.
-- Frequency = how fresh it must be (minutes for near-real-time; nightly for daily reports).

-- === SECTION 5: Common mistakes ===
-- 1) CONCURRENTLY without a unique index -> error (create the unique index first).
-- 2) full REFRESH on a big, busy matview -> dashboard freezes each refresh -> use CONCURRENTLY.
-- 3) never scheduling a refresh -> data grows stale forever.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. create a matview; run a plain REFRESH.
-- 2. add base rows -> full REFRESH -> totals update.
-- 3. REFRESH ... CONCURRENTLY -> read the unique-index error.
-- 4. CREATE UNIQUE INDEX -> REFRESH ... CONCURRENTLY succeeds.
-- 5. comment how you would schedule it every 10 min (cron / pg_cron).

-- ---------- SOLUTIONS ----------
CREATE TABLE orders (customer text, amount numeric);
INSERT INTO orders VALUES ('Asha',1000),('Ravi',500);
CREATE MATERIALIZED VIEW cust_totals AS SELECT customer, sum(amount) AS total FROM orders GROUP BY customer;
INSERT INTO orders VALUES ('Ravi', 500);
REFRESH MATERIALIZED VIEW cust_totals;                        -- full refresh
-- REFRESH MATERIALIZED VIEW CONCURRENTLY cust_totals;        -- ERROR until a unique index exists
CREATE UNIQUE INDEX cust_totals_uidx ON cust_totals (customer);
REFRESH MATERIALIZED VIEW CONCURRENTLY cust_totals;          -- works now
SELECT * FROM cust_totals ORDER BY customer;
-- 5: schedule example -> every 10 min via pg_cron:
--    SELECT cron.schedule('*/10 * * * *', $$REFRESH MATERIALIZED VIEW CONCURRENTLY cust_totals$$);
