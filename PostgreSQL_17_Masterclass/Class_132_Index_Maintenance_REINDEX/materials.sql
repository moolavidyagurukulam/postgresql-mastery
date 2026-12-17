-- ============================================================
-- PostgreSQL Mastery  |  Class 132: Index Maintenance & REINDEX
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 11 — Routine Maintenance
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 003 ================================================

-- Using pgstatindex for exact bloat:
practice=# SELECT * FROM pgstatindex('idx_orders_customer_id');
version          | 4
tree_level       | 2
index_size       | 2097152
root_block_no    | 3
internal_pages   | 1
leaf_pages       | 254
empty_pages      | 0
deleted_pages    | 0
avg_leaf_density | 42.5
leaf_fragmentation| 15.3
-- 42.5% density = 57.5% wasted space!
-- Quick size comparison:
practice=# SELECT indexrelname,
pg_size_pretty(pg_relation_size(indexrelid)) AS index_size,
idx_scan AS times_used
FROM pg_stat_user_indexes
WHERE schemaname = 'public
ORDER BY pg_relation_size(indexrelid) DESC;


-- === Scene 004 ================================================

-- REINDEX one index (locks table for writes):
practice=# REINDEX INDEX idx_orders_customer_id;
REINDEX
-- REINDEX all indexes on a table:
practice=# REINDEX TABLE orders;
REINDEX
-- REINDEX CONCURRENTLY (no lock!):
practice=# REINDEX INDEX CONCURRENTLY idx_orders_customer_id;
REINDEX
-- REINDEX all indexes on table concurrently:
practice=# REINDEX TABLE CONCURRENTLY orders;
REINDEX
-- REINDEX entire database concurrently:
practice=# REINDEX DATABASE CONCURRENTLY practice;
REINDEX
-- Compare size before/after:
-- Before: 2 MB → After: 400 KB (5x smaller!)


-- === Scene 006 ================================================

-- Regular REINDEX (BLOCKS reads and writes!):
practice=# REINDEX INDEX idx_orders_customer;
REINDEX
Time: 12456.789 ms (00:12.457)
-- During those 12 seconds, ALL queries on orders were blocked!
-- REINDEX CONCURRENTLY (no blocking):
practice=# REINDEX INDEX CONCURRENTLY idx_orders_customer;
REINDEX
Time: 18234.567 ms (00:18.235)
-- Took longer, but ZERO downtime — reads and writes continued!
-- Reindex ALL indexes on a table concurrently:
practice=# REINDEX TABLE CONCURRENTLY orders;
REINDEX
-- Reindex entire database (maintenance window):
practice=# REINDEX DATABASE CONCURRENTLY practice;
REINDEX
-- Check: did it actually reduce bloat?
practice=# SELECT indexrelname,
pg_size_pretty(pg_relation_size(indexrelid)) AS size
FROM pg_stat_user_indexes
WHERE relname = 'orders';
indexrelname       |  size
--------------------------+--------
idx_orders_customer      | 128 MB   ← was 384 MB before
idx_orders_created       | 96 MB
orders_pkey              | 64 MB
(3 rows)


-- === Scene 007 ================================================

-- Find unused indexes:
practice=# SELECT schemaname, relname, indexrelname,
idx_scan, idx_tup_read,
pg_size_pretty(pg_relation_size(indexrelid)) AS size
FROM pg_stat_user_indexes
WHERE idx_scan = 0
ORDER BY pg_relation_size(indexrelid) DESC;
schemaname | relname | indexrelname       | idx_scan | size
------------+---------+--------------------+----------+------
public     | orders  | idx_orders_legacy  |        0 | 45 MB
public     | orders  | idx_orders_old_col |        0 | 12 MB
-- 57 MB of indexes NEVER used!
-- Drop them to save space and speed up writes:
-- (verify with application team first)


-- === Scene 008 ================================================

-- Find unused indexes (zero scans):
practice=# SELECT schemaname, relname, indexrelname,
idx_scan,
pg_size_pretty(pg_relation_size(indexrelid)) AS size
FROM pg_stat_user_indexes
WHERE idx_scan = 0
AND indexrelname NOT LIKE '%pkey%
ORDER BY pg_relation_size(indexrelid) DESC;
schemaname | relname  |     indexrelname      | idx_scan |  size
------------+----------+-----------------------+----------+--------
public     | orders   | idx_orders_legacy     |        0 | 256 MB
public     | events   | idx_events_old_status |        0 | 128 MB
public     | products | idx_products_sku_v1   |        0 | 32 MB
(3 rows)
-- Check when stats were last reset:
practice=# SELECT stats_reset FROM pg_stat_database
WHERE datname = 'practice';
stats_reset
----------------------------
2026-10-01 00:00:00+00   ← 2+ months ago, safe to trust
(1 row)
-- Safe to drop (saves 416 MB total):
practice=# DROP INDEX idx_orders_legacy;
practice=# DROP INDEX idx_events_old_status;
practice=# DROP INDEX idx_products_sku_v1;
