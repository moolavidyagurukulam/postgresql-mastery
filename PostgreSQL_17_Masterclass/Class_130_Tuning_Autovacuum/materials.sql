-- ============================================================
-- PostgreSQL Mastery  |  Class 130: Tuning Autovacuum for Production
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 11 — Routine Maintenance
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

-- Check current global settings:
practice=# SELECT name, setting, short_desc
FROM pg_settings
WHERE name LIKE 'autovacuum%
ORDER BY name;
name               | setting
---------------------------------+---------
autovacuum                      | on
autovacuum_analyze_scale_factor | 0.1
autovacuum_analyze_threshold    | 50
autovacuum_max_workers          | 3
autovacuum_naptime              | 60
autovacuum_vacuum_cost_delay    | 2
autovacuum_vacuum_cost_limit    | -1
autovacuum_vacuum_scale_factor  | 0.2
autovacuum_vacuum_threshold     | 50
-- Tuned production settings:
practice=# ALTER SYSTEM SET autovacuum_max_workers = 5;
practice=# ALTER SYSTEM SET autovacuum_vacuum_cost_limit = 1000;
practice=# ALTER SYSTEM SET autovacuum_vacuum_cost_delay = 2;
practice=# SELECT pg_reload_conf();


-- === Scene 005 ================================================

-- Large high-churn table: lower scale_factor
practice=# ALTER TABLE orders SET (
autovacuum_vacuum_scale_factor = 0.01,
autovacuum_vacuum_threshold = 1000,
autovacuum_analyze_scale_factor = 0.005,
autovacuum_analyze_threshold = 500
);
ALTER TABLE
-- Very large table (100M+ rows): even lower
practice=# ALTER TABLE events SET (
autovacuum_vacuum_scale_factor = 0.001,
autovacuum_vacuum_threshold = 5000
);
ALTER TABLE
-- Check per-table settings:
practice=# SELECT relname, reloptions
FROM pg_class
WHERE relname = 'orders';
relname |                  reloptions
---------+----------------------------------------------
orders  | {autovacuum_vacuum_scale_factor=0.01,...}


-- === Scene 006 ================================================

-- See active autovacuum workers:
practice=# SELECT pid, datname, relid::regclass AS table_name,
phase, heap_blks_scanned, heap_blks_total,
dead_tuples, num_dead_tuples
FROM pg_stat_progress_vacuum;
pid  | datname  | table_name | phase           | heap_blks_scanned | heap_blks_total | dead_tuples
-------+----------+------------+-----------------+-------------------+-----------------+------------
14523 | practice | orders     | scanning heap   |            125000 |          500000 |      45000
14524 | practice | events     | vacuuming indexes |          80000 |           80000 |      12000
(2 rows)
-- How many workers are configured vs active:
practice=# SHOW autovacuum_max_workers;
autovacuum_max_workers
------------------------
3
(1 row)
-- Check if autovacuum is running on specific tables:
practice=# SELECT query, state, wait_event
FROM pg_stat_activity
WHERE query LIKE 'autovacuum:%';
query                     | state  | wait_event
----------------------------------------------+--------+------------
autovacuum: VACUUM public.orders             | active |
autovacuum: VACUUM public.events             | active |
(2 rows)


-- === Scene 009 ================================================

-- Autovacuum effectiveness:
practice=# SELECT relname, n_live_tup, n_dead_tup,
round(n_dead_tup::numeric /
NULLIF(n_live_tup, 0) * 100, 1) AS dead_pct,
last_autovacuum,
autovacuum_count
FROM pg_stat_user_tables
ORDER BY n_dead_tup DESC
LIMIT 10;
-- Currently running autovacuum workers:
practice=# SELECT pid, datname,
query, state, now() - query_start AS duration
FROM pg_stat_activity
WHERE query LIKE 'autovacuum:%';
pid  | datname  |             query              | duration
-------+----------+--------------------------------+----------
12345 | practice | autovacuum: VACUUM public.orders | 00:02:15
-- Tables that need vacuum but haven't been vacuumed:
practice=# SELECT relname, n_dead_tup, last_autovacuum
FROM pg_stat_user_tables
WHERE n_dead_tup > 10000
AND (last_autovacuum IS NULL
OR last_autovacuum < now() - interval '1 hour')
ORDER BY n_dead_tup DESC;


-- === Scene 011 ================================================

-- Check: when was this insert-only table last vacuumed?
practice=# SELECT relname, n_dead_tup, n_ins_since_vacuum,
last_autovacuum
FROM pg_stat_user_tables
WHERE relname = 'events';
relname | n_dead_tup | n_ins_since_vacuum |     last_autovacuum
---------+------------+--------------------+------------------------
events  |          0 |             850000 | 2026-11-15 02:00:00+00
(1 row)
-- 850K inserts since last vacuum, 0 dead tuples!
-- Set insert-based autovacuum trigger:
practice=# ALTER TABLE events SET (
autovacuum_vacuum_insert_threshold = 100000,
autovacuum_vacuum_insert_scale_factor = 0
);
ALTER TABLE
-- Verify the setting:
practice=# SELECT relname, reloptions
FROM pg_class WHERE relname = 'events';
relname |                           reloptions
---------+-----------------------------------------------------------
events  | {autovacuum_vacuum_insert_threshold=100000,...}
(1 row)
-- Now autovacuum runs after every 100K inserts, keeping XID age safe.
