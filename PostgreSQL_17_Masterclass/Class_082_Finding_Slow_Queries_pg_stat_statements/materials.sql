-- =============================================================
-- PostgreSQL Mastery - Class 82
-- Identifying Bottlenecks: pg_stat_statements & the Top-10 Slow Queries
-- Phase 6: Indexes, Query Planning & Performance Tuning
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- === SECTION 0: ENABLE IT (one-time, needs a RESTART) ===
-- Run as superuser, then restart the server ONCE:
--   ALTER SYSTEM SET shared_preload_libraries = 'pg_stat_statements';
--   -- (restart PostgreSQL)
-- Then, in your database:
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
-- (If you see "must be loaded via shared_preload_libraries", the restart step was missed.)

-- Some data to query
CREATE TABLE cust (id int PRIMARY KEY, name text);
CREATE TABLE ord  (id int PRIMARY KEY, cust_id int, amount int);
INSERT INTO cust SELECT g, 'C'||g        FROM generate_series(1,100000) g;
INSERT INTO ord  SELECT g, 1+g%100000, g%1000 FROM generate_series(1,100000) g;
CREATE INDEX idx_cust_name ON cust(name);
ANALYZE cust; ANALYZE ord;

-- === SECTION 1: reset the counters, then run a workload ===
SELECT pg_stat_statements_reset();
SELECT count(*) FROM cust WHERE name = 'C5';     -- run a parameterized shape...
SELECT count(*) FROM cust WHERE name = 'C9';     -- ...with a different value (same shape)
SELECT avg(amount) FROM ord;
SELECT c.name FROM cust c JOIN ord o ON o.cust_id = c.id WHERE c.id = 10;

-- === SECTION 2: TOP queries by TOTAL time (your bottleneck finder) ===
SELECT substring(query,1,45) AS query, calls,
       round(total_exec_time::numeric,2) AS total_ms,
       round(mean_exec_time::numeric,3)  AS mean_ms, rows
FROM pg_stat_statements
WHERE query NOT LIKE '%pg_stat_statements%'
ORDER BY total_exec_time DESC
LIMIT 10;
-- The two "WHERE name = ..." runs appear as ONE row with calls=2 (normalization).

-- === SECTION 3: TOP queries by MEAN time (slowest per call) ===
SELECT substring(query,1,45) AS query, calls, round(mean_exec_time::numeric,3) AS mean_ms
FROM pg_stat_statements
WHERE query NOT LIKE '%pg_stat_statements%'
ORDER BY mean_exec_time DESC
LIMIT 10;

-- === SECTION 4: concepts ===
-- Records per query: calls, total_exec_time, mean_exec_time, rows, cache hit vs disk.
-- NORMALIZATION: queries differing only in literal values are grouped (WHERE id = $1).
-- total_exec_time = biggest overall cost (slow OR frequent) -> speed up the WHOLE system.
-- mean_exec_time  = slowest per call -> hunt one painful query.
-- THE TUNING LOOP: rank (pg_stat_statements) -> EXPLAIN (ANALYZE, BUFFERS) -> fix -> reset -> verify.

-- === SECTION 5: common mistakes ===
-- 1) CREATE EXTENSION without shared_preload_libraries + restart -> the view errors.
-- 2) sorting only by mean time -> a fast query run millions of times can be the real cost.
-- 3) reading stale totals -> reset before a focused test.
-- 4) trying to fix every query -> fix the top 2-3 by total time (most of the win).

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. enable + CREATE EXTENSION pg_stat_statements.
-- 2. pg_stat_statements_reset() then run several queries.
-- 3. ORDER BY total_exec_time -> read calls/total/mean.
-- 4. run one query with different values -> one normalized row, calls counts all.
-- 5. CHALLENGE: EXPLAIN ANALYZE your top query -> what would you change?

-- ---------- SOLUTIONS ----------
SELECT pg_stat_statements_reset();                                   -- 2
SELECT * FROM cust WHERE id = 100;
SELECT * FROM cust WHERE id = 200;
SELECT * FROM cust WHERE id = 300;
SELECT count(*) FROM ord WHERE amount > 500;
SELECT query, calls, round(total_exec_time::numeric,2) AS total_ms   -- 3
FROM pg_stat_statements
WHERE query NOT LIKE '%pg_stat_statements%'
ORDER BY total_exec_time DESC LIMIT 5;
SELECT calls, query FROM pg_stat_statements                          -- 4: the id=$1 shape, calls=3
WHERE query LIKE 'SELECT * FROM cust WHERE id =%';
-- 5: Take the top row by total_exec_time, run EXPLAIN (ANALYZE, BUFFERS) on it, and read the plan:
--    a Seq Scan on a filtered column -> add a matching index; a disk Sort -> raise work_mem or add a
--    sorted index; a bad row estimate -> run ANALYZE. Fix, then pg_stat_statements_reset() and
--    re-measure to confirm the total time dropped.
