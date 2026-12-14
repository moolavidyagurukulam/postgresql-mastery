-- =============================================================
-- PostgreSQL Mastery - Class 57
-- Materialized Views: Caching Expensive Computations for Real-Time Dashboards
-- Phase 4: Advanced SQL, Views, CTEs & Windows
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE sales (region text, amount numeric);
INSERT INTO sales VALUES ('North',2000),('South',900),('North',300);

-- === SECTION 1: Create a materialized view (results STORED on disk) ===
CREATE MATERIALIZED VIEW region_totals AS
    SELECT region, sum(amount) AS total FROM sales GROUP BY region;
SELECT * FROM region_totals ORDER BY region;          -- North 2300, South 900 (read from storage)

-- === SECTION 2: Staleness - new data is invisible until REFRESH ===
INSERT INTO sales VALUES ('South', 1000);
SELECT * FROM region_totals ORDER BY region;          -- STILL South 900 (stale snapshot)
REFRESH MATERIALIZED VIEW region_totals;
SELECT * FROM region_totals ORDER BY region;          -- now South 1900

-- === SECTION 3: Plain view vs materialized view ===
-- Plain view   : stores the QUERY  -> always fresh, recomputed each read, no extra storage.
-- Materialized : stores the RESULTS -> fast reads, stale until refreshed, uses disk space.

-- === SECTION 4: WITH NO DATA (create empty, populate later) ===
CREATE MATERIALIZED VIEW region_totals_lazy AS
    SELECT region, sum(amount) AS total FROM sales GROUP BY region
    WITH NO DATA;
-- SELECT * FROM region_totals_lazy;   -- ERROR: materialized view "..." has not been populated
REFRESH MATERIALIZED VIEW region_totals_lazy;          -- populate it
SELECT * FROM region_totals_lazy ORDER BY region;      -- now returns rows

-- === SECTION 5: Common mistakes ===
-- 1) trusting a matview as live data -> it is stale until REFRESH. Know your refresh schedule.
-- 2) it uses disk space (it physically stores all its rows).
-- 3) SELECT from a WITH NO DATA matview before any REFRESH -> "has not been populated" error.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. CREATE MATERIALIZED VIEW totals AS SELECT ... GROUP BY ...
-- 2. SELECT from it (reads stored rows).
-- 3. insert into base table -> matview is stale (unchanged).
-- 4. REFRESH -> select again (updated).
-- 5. CREATE ... WITH NO DATA -> select (error) -> REFRESH -> rows appear.

-- ---------- SOLUTIONS ----------
CREATE TABLE orders (customer text, amount numeric);
INSERT INTO orders VALUES ('Asha',1000),('Ravi',500),('Asha',200);
CREATE MATERIALIZED VIEW cust_totals AS SELECT customer, sum(amount) AS total FROM orders GROUP BY customer;
SELECT * FROM cust_totals ORDER BY customer;           -- Asha 1200, Ravi 500
INSERT INTO orders VALUES ('Ravi', 500);
SELECT * FROM cust_totals ORDER BY customer;           -- stale: Ravi still 500
REFRESH MATERIALIZED VIEW cust_totals;
SELECT * FROM cust_totals ORDER BY customer;           -- Ravi now 1000
