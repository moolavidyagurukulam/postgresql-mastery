-- ============================================================
-- PostgreSQL Mastery  |  Class 131: Optimizer Statistics & ANALYZE
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 11 — Routine Maintenance
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

-- ANALYZE one table:
practice=# ANALYZE orders;
ANALYZE
-- ANALYZE specific columns:
practice=# ANALYZE orders (status, customer_id);
ANALYZE
-- ANALYZE entire database:
practice=# ANALYZE;
ANALYZE
-- VACUUM ANALYZE (clean + update stats):
practice=# VACUUM ANALYZE orders;
VACUUM
-- Verify: planner estimates match reality
practice=# EXPLAIN SELECT * FROM orders
WHERE status = 'shipped';
Seq Scan on orders
Filter: (status = 'shipped'::text)
Rows Removed by Filter: 2000
(cost=0.00..125.05 rows=3004 width=48)
-- Estimated 3004, actual ~3000 → good estimate!


-- === Scene 005 ================================================

practice=# SELECT attname, n_distinct,
most_common_vals, most_common_freqs,
null_frac, correlation
FROM pg_stats
WHERE tablename = 'orders
AND attname = 'status';
attname | n_distinct | most_common_vals    | most_common_freqs
---------+------------+---------------------+-------------------
status  |          3 | {shipped,pending,   | {0.60,0.25,0.15}
|            |  cancelled}         |
null_frac | correlation
-----------+-------------
0.00 |        0.12
-- Reading: 3 distinct values
-- 'shipped' = 60%, 'pending' = 25%, 'cancelled' = 15%
-- No NULLs, low correlation with physical order


-- === Scene 006 ================================================

-- Check current default:
practice=# SHOW default_statistics_target;
100
-- Increase for a specific column:
practice=# ALTER TABLE orders
ALTER COLUMN customer_id
SET STATISTICS 500;
ALTER TABLE
-- Re-analyze to collect with new target:
practice=# ANALYZE orders (customer_id);
ANALYZE
-- Increase global default (for all columns):
practice=# ALTER SYSTEM SET default_statistics_target = 200;
practice=# SELECT pg_reload_conf();
-- Check histogram buckets:
practice=# SELECT array_length(histogram_bounds, 1)
FROM pg_stats
WHERE tablename = 'orders
AND attname = 'customer_id';
array_length
--------------
501


-- === Scene 009 ================================================

-- Before ANALYZE: planner thinks table is small:
practice=# EXPLAIN ANALYZE SELECT * FROM orders WHERE status = 'pending';
QUERY PLAN
-----------------------------------------------------------
Seq Scan on orders
Filter: (status = 'pending')
Rows Removed by Filter: 450000
Planning Time: 0.1 ms
Execution Time: 892.3 ms
→ estimated rows: 100    actual rows: 50000   ← 500x off!
-- Planner chose Seq Scan because it thought only 100 rows.
-- Run ANALYZE:
practice=# ANALYZE orders;
ANALYZE
-- After ANALYZE: planner knows the real distribution:
practice=# EXPLAIN ANALYZE SELECT * FROM orders WHERE status = 'pending';
QUERY PLAN
-----------------------------------------------------------
Bitmap Heap Scan on orders
Recheck Cond: (status = 'pending')
-> Bitmap Index Scan on idx_orders_status
Planning Time: 0.2 ms
Execution Time: 45.7 ms
→ estimated rows: 49800   actual rows: 50000   ← accurate!
-- Now planner uses the index. 892ms → 46ms = 19x faster!
-- Check when ANALYZE last ran:
practice=# SELECT relname, last_analyze, last_autoanalyze
FROM pg_stat_user_tables WHERE relname = 'orders';
relname | last_analyze            | last_autoanalyze
---------+-------------------------+------------------
orders  | 2026-12-13 10:30:00+00  |


-- === Scene 010 ================================================

-- Problem: correlated columns
practice=# EXPLAIN ANALYZE SELECT * FROM customers
WHERE city = 'New York' AND zip_code = '10001';
-- Estimated: 1 row (planner assumed independence)
-- Actual: 500 rows (city and zip are correlated!)
-- Solution: extended statistics
practice=# CREATE STATISTICS city_zip_stats
(dependencies) ON city, zip_code
FROM customers;
CREATE STATISTICS
practice=# ANALYZE customers;
ANALYZE
-- Now:
practice=# EXPLAIN ANALYZE SELECT * FROM customers
WHERE city = 'New York' AND zip_code = '10001';
-- Estimated: 480 rows ← much closer to 500!
