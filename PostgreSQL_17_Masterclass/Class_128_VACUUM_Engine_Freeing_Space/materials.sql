-- ============================================================
-- PostgreSQL Mastery  |  Class 128: The VACUUM Engine — Freeing Space
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 11 — Routine Maintenance
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

-- Before VACUUM:
practice=# SELECT n_dead_tup FROM pg_stat_user_tables
WHERE relname = 'bloat_demo';
n_dead_tup
------------
10000
-- Run VACUUM with verbose:
practice=# VACUUM (VERBOSE) bloat_demo;
INFO:  vacuuming "public.bloat_demo
INFO:  table "bloat_demo": found 10000 removable,
10000 nonremovable row versions in 98 pages
DETAIL:  0 dead row versions cannot be removed yet.
10000 unused item identifiers.
0 pages are entirely empty.
VACUUM
-- After VACUUM:
practice=# SELECT n_dead_tup FROM pg_stat_user_tables
WHERE relname = 'bloat_demo';
n_dead_tup
------------
0


-- === Scene 006 ================================================

-- Check autovacuum settings:
practice=# SHOW autovacuum;
autovacuum
------------
on
practice=# SHOW autovacuum_vacuum_threshold;
50
practice=# SHOW autovacuum_vacuum_scale_factor;
0.2
-- Trigger formula:
-- dead_tuples > threshold + (scale_factor × n_live_tup)
-- For 100,000 rows: 50 + (0.2 × 100,000) = 20,050
-- Autovacuum runs when dead_tuples > 20,050
-- Check when autovacuum last ran:
practice=# SELECT relname, last_autovacuum,
autovacuum_count, n_dead_tup
FROM pg_stat_user_tables
WHERE schemaname = 'public';
relname   | last_autovacuum     | autovacuum_count | n_dead_tup
------------+---------------------+------------------+------------
bloat_demo | 2026-12-12 10:30:00 |                1 |          0
orders     | 2026-12-12 10:28:00 |               42 |         15


-- === Scene 008 ================================================

-- VACUUM + ANALYZE (most common):
practice=# VACUUM (ANALYZE) bloat_demo;
VACUUM
-- VACUUM with parallel index cleanup:
practice=# VACUUM (PARALLEL 4) large_table;
VACUUM
-- VACUUM skip locked tables:
practice=# VACUUM (SKIP_LOCKED) bloat_demo;
VACUUM
-- VACUUM entire database:
practice=# VACUUM;
VACUUM
-- VACUUM ANALYZE entire database:
practice=# VACUUM ANALYZE;
VACUUM


-- === Scene 009 ================================================

-- While VACUUM is running on another session:
practice=# SELECT relid::regclass AS table_name,
phase,
heap_blks_total,
heap_blks_scanned,
heap_blks_vacuumed,
num_dead_tuples
FROM pg_stat_progress_vacuum;
table_name | phase           | blks_total | blks_scanned | blks_vacuumed | dead_tuples
------------+-----------------+------------+--------------+---------------+-------------
orders     | scanning heap   |      12800 |         6400 |          6400 |       45231
-- Progress: 6400/12800 = 50% complete
-- Dead tuples found so far: 45,231


-- === Scene 010 ================================================

-- Setup: 100K rows, then delete 80%:
practice=# CREATE TABLE vacuum_test AS
SELECT generate_series(1,100000) AS id, repeat('x',100) AS data;
practice=# SELECT pg_size_pretty(pg_total_relation_size('vacuum_test'));
pg_size_pretty
----------------
17 MB
practice=# DELETE FROM vacuum_test WHERE id > 20000;
DELETE 80000
-- After VACUUM: size stays the same!
practice=# VACUUM vacuum_test;
practice=# SELECT pg_size_pretty(pg_total_relation_size('vacuum_test'));
pg_size_pretty
----------------
17 MB           ← same! Space reusable but not returned.
-- After VACUUM FULL: size shrinks!
practice=# VACUUM FULL vacuum_test;
practice=# SELECT pg_size_pretty(pg_total_relation_size('vacuum_test'));
pg_size_pretty
----------------
3480 kB         ← shrunk from 17 MB! Space returned to OS.
-- But during VACUUM FULL, the table was locked:
-- Another session trying to read:
-- ERROR: could not obtain AccessShareLock on relation "vacuum_test
