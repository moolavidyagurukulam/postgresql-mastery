-- ============================================================
-- PostgreSQL Mastery  |  Class 129: VACUUM FULL — The Trap of Reclaiming Disk
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 11 — Routine Maintenance
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

-- Install pgstattuple:
practice=# CREATE EXTENSION IF NOT EXISTS pgstattuple;
CREATE EXTENSION
-- Measure exact bloat:
practice=# SELECT * FROM pgstattuple('orders');
table_len          | 5368709120
tuple_count        | 500000
tuple_len          | 536870912
tuple_percent      | 10.00
dead_tuple_count   | 4500000
dead_tuple_len     | 4831838208
dead_tuple_percent | 90.00
free_space         | 0
free_percent       | 0.00
-- Table size on disk:
practice=# SELECT pg_size_pretty(pg_total_relation_size('orders'));
pg_size_pretty
----------------
5120 MB
(1 row)
-- Real data is only ~512 MB, rest is dead tuples!


-- === Scene 005 ================================================

-- Before VACUUM FULL:
practice=# SELECT pg_size_pretty(
pg_total_relation_size('bloat_demo'));
pg_size_pretty
----------------
1096 kB
-- Run VACUUM FULL:
practice=# VACUUM FULL bloat_demo;
VACUUM
-- After VACUUM FULL:
practice=# SELECT pg_size_pretty(
pg_total_relation_size('bloat_demo'));
pg_size_pretty
----------------
584 kB
-- Size dropped from 1096 KB to 584 KB!
-- In another session DURING VACUUM FULL:
practice=# SELECT count(*) FROM bloat_demo;
-- (hangs... waiting for exclusive lock)
-- Resumes only after VACUUM FULL finishes


-- === Scene 007 ================================================

-- Install pg_repack extension:
practice=# CREATE EXTENSION pg_repack;
CREATE EXTENSION
-- Check table size before:
practice=# SELECT pg_size_pretty(
pg_total_relation_size('orders'));
pg_size_pretty
----------------
125 MB
-- Run pg_repack (from command line):
$ pg_repack -h localhost -p 5433 -U postgres \
-d practice -t orders
INFO: repacking table "public.orders
INFO: finished repacking
-- Check table size after:
practice=# SELECT pg_size_pretty(
pg_total_relation_size('orders'));
pg_size_pretty
----------------
42 MB
-- Table was accessible the ENTIRE time!
-- Only 2-second lock at the end for the swap


-- === Scene 008 ================================================

-- Before CLUSTER:
practice=# SELECT pg_size_pretty(pg_total_relation_size('orders'));
pg_size_pretty
----------------
5120 MB
(1 row)
-- CLUSTER using the created_at index:
practice=# CLUSTER orders USING idx_orders_created;
CLUSTER
Time: 42315.789 ms (00:42.316)
-- After CLUSTER:
practice=# SELECT pg_size_pretty(pg_total_relation_size('orders'));
pg_size_pretty
----------------
512 MB
(1 row)
-- Verify physical order:
practice=# SELECT ctid, created_at FROM orders LIMIT 5;
ctid  |     created_at
--------+---------------------
(0,1)  | 2026-01-01 00:00:12
(0,2)  | 2026-01-01 00:01:45
(0,3)  | 2026-01-01 00:02:33
(0,4)  | 2026-01-01 00:03:11
(0,5)  | 2026-01-01 00:04:08
(5 rows)


-- === Scene 011 ================================================

-- Find VACUUM FULL in progress:
practice=# SELECT pid, state, query, wait_event_type
FROM pg_stat_activity
WHERE query ILIKE '%vacuum full%';
pid  | state  |       query        | wait_event_type
-------+--------+--------------------+-----------------
12345 | active | VACUUM FULL orders | (null)
(1 row)
-- Check who is blocked:
practice=# SELECT blocked.pid, blocked.query
FROM pg_locks bl
JOIN pg_stat_activity blocked ON blocked.pid = bl.pid
WHERE NOT bl.granted AND bl.relation = 'orders'::regclass;
pid  |           query
-------+---------------------------
12350 | SELECT * FROM orders ...
12351 | INSERT INTO orders ...
(2 rows)
-- Monitor VACUUM FULL progress (PG 12+):
practice=# SELECT phase, heap_tuples_scanned, heap_tuples_written
FROM pg_stat_progress_cluster;
phase        | heap_tuples_scanned | heap_tuples_written
--------------------+---------------------+---------------------
writing new heap   |              350000 |              280000
(1 row)
