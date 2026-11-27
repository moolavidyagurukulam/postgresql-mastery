-- ============================================================
-- PostgreSQL Mastery  |  Class 8: The Query Processing Layer
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Concept/architecture class. PostgreSQL is installed in Class 11.
-- The psql commands below are REAL, runnable PostgreSQL 17
-- commands, shown with expected output so they are familiar later.
-- Prompt looks like:  shop=#
-- ============================================================


-- === SECTION 1: See the chosen plan WITHOUT running it ======
-- EXPLAIN shows the plan the planner picked. It does NOT run the query.
EXPLAIN SELECT * FROM customers WHERE city = 'Mumbai';
-- Expected output:
--                                    QUERY PLAN
-- --------------------------------------------------------------------------------
--  Index Scan using customers_city_idx on customers
--       (cost=0.29..18.44 rows=120 width=72)
--    Index Cond: (city = 'Mumbai'::text)
-- Reading tip:
--   Index Scan      = jumped straight to matching rows (good on big tables)
--   cost=start..total= planner's estimate in internal units
--   rows=120        = estimated number of matching rows


-- === SECTION 2: Run it AND show real timings ================
-- Add ANALYZE to actually run the query and report real time + real rows.
EXPLAIN ANALYZE SELECT * FROM customers WHERE city = 'Mumbai';
-- Expected (abbreviated) output adds lines like:
--    (actual time=0.031..0.112 rows=118 loops=1)
--  Planning Time: 0.140 ms
--  Execution Time: 0.195 ms
-- "actual time" and "Execution Time" are REAL measured numbers.


-- === SECTION 3: Refresh statistics so the planner is accurate =
-- ANALYZE (the command) recomputes the statistics the planner uses.
ANALYZE customers;
-- Expected reply:
-- ANALYZE
-- Stale statistics -> bad cost estimates -> bad plans. Keep them fresh.


-- === SECTION 4: DEBUGGING LAB - Seq Scan from a missing index =
-- Symptom: a filter on a big table is slow.
--   EXPLAIN ANALYZE SELECT * FROM orders WHERE customer_id = 42;
--    Seq Scan on orders  (cost=0.00..21000.00 rows=5 width=40)
--                        (actual time=0.3..512.9 rows=5 loops=1)   <-- scanned EVERY row
--      Filter: (customer_id = 42)
--      Rows Removed by Filter: 999995                              <-- threw away ~1M rows
--
-- Diagnosis: "Seq Scan" + a huge "Rows Removed by Filter" = no useful index.
--
-- FIX: create an index on the filtered column, then re-check the plan.
CREATE INDEX orders_customer_id_idx ON orders (customer_id);
-- Expected reply:
-- CREATE INDEX
--   EXPLAIN ANALYZE SELECT * FROM orders WHERE customer_id = 42;
--    Index Scan using orders_customer_id_idx on orders
--        (cost=0.42..8.44 rows=5 width=40) ...                     <-- now fast


-- === SECTION 5: Common mistakes & the truth (reference) =====
-- 'Postgres runs my SQL exactly as written' -> NO. The planner may reshape it.
-- 'EXPLAIN runs my query'                    -> NO. Plain EXPLAIN only shows the plan.
-- 'Statistics do not matter'                 -> NO. Stale stats -> bad plans; run ANALYZE.
-- 'An index is always used'                  -> NO. On tiny tables a Seq Scan can be cheaper.


-- ============================================================
-- PRACTICE (5 tasks) - reading/thinking exercises for Class 8
-- ============================================================
-- 1. BASIC: List the 5 pipeline stages in the correct order.
-- 2. BASIC: Parser vs analyzer - one sentence each.
-- 3. MEDIUM: In plain words, what does the planner choose between?
-- 4. MEDIUM: A plan shows "Seq Scan ... cost=8000". What does that
--            tell you, and give one fix.
-- 5. CHALLENGE: Trace SELECT * FROM customers WHERE city='Mumbai'
--            through all 5 stages, naming what each stage does.


-- ============================================================
-- ANSWER KEY
-- ============================================================
-- 1. Parser -> Analyzer -> Rewriter -> Planner -> Executor.
-- 2. Parser checks the GRAMMAR (valid SQL words/order) and builds a
--    parse tree. Analyzer checks the MEANING (the named tables and
--    columns actually exist and the types are valid).
-- 3. The planner chooses the cheapest way to get the data: e.g.
--    sequential scan vs index scan, which join method, and which
--    join order - estimating the cost of each using statistics.
-- 4. "Seq Scan cost=8000" means Postgres plans to read the whole
--    table (expensive). Likely a missing index on the filtered
--    column. Fix: CREATE INDEX on that column (then re-check EXPLAIN).
-- 5. Parser: checks grammar of the SELECT, builds a parse tree.
--    Analyzer: confirms table 'customers' and column 'city' exist.
--    Rewriter: applies any rules/views (here, usually nothing).
--    Planner: compares Seq Scan vs an index on city, picks cheapest.
--    Executor: runs the chosen plan, fetches pages (cache first),
--    filters city='Mumbai', and returns the matching tuples.
