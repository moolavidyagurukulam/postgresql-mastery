-- ============================================================
-- PostgreSQL Mastery  |  Class 127: Dead Tuples — Garbage on Disk
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 11 — Routine Maintenance
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

practice=# CREATE TABLE bloat_demo (
id serial PRIMARY KEY,
name text,
value int
);
CREATE TABLE
practice=# INSERT INTO bloat_demo (name, value)
SELECT 'item_' || i, i
FROM generate_series(1, 10000) AS i;
INSERT 0 10000
-- Update all rows (creates 10,000 dead tuples):
practice=# UPDATE bloat_demo SET value = value + 1;
UPDATE 10000
-- Check dead tuples:
practice=# SELECT relname, n_live_tup, n_dead_tup,
round(n_dead_tup::numeric / NULLIF(n_live_tup, 0) * 100) AS dead_pct
FROM pg_stat_user_tables
WHERE relname = 'bloat_demo';
relname   | n_live_tup | n_dead_tup | dead_pct
------------+------------+------------+----------
bloat_demo |      10000 |      10000 |      100
(1 row)


-- === Scene 005 ================================================

-- Install pgstattuple extension:
practice=# CREATE EXTENSION pgstattuple;
CREATE EXTENSION
-- Get exact bloat measurements:
practice=# SELECT * FROM pgstattuple('bloat_demo');
table_len         | 802816
tuple_count       | 10000
tuple_len         | 400000
tuple_percent     | 49.83
dead_tuple_count  | 10000
dead_tuple_len    | 400000
dead_tuple_percent| 49.83
free_space        | 0
free_percent      | 0.00
-- Table size on disk:
practice=# SELECT pg_size_pretty(
pg_total_relation_size('bloat_demo'));
pg_size_pretty
----------------
1096 kB
(1 row)


-- === Scene 008 ================================================

-- Before updates (no dead tuples):
practice=# EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) FROM bloat_demo;
Seq Scan on bloat_demo
Buffers: shared hit=55
Planning Time: 0.05 ms
Execution Time: 1.2 ms
-- After 10,000 updates (10K dead tuples):
practice=# EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) FROM bloat_demo;
Seq Scan on bloat_demo
Buffers: shared hit=98
Planning Time: 0.05 ms
Execution Time: 2.1 ms
-- After VACUUM:
practice=# VACUUM bloat_demo;
VACUUM
practice=# EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) FROM bloat_demo;
Seq Scan on bloat_demo
Buffers: shared hit=55
Planning Time: 0.05 ms
Execution Time: 1.1 ms


-- === Scene 010 ================================================

-- Top tables by dead tuples:
practice=# SELECT schemaname, relname,
n_live_tup, n_dead_tup,
round(n_dead_tup::numeric /
NULLIF(n_live_tup + n_dead_tup, 0) * 100, 1)
AS dead_pct,
last_vacuum, last_autovacuum
FROM pg_stat_user_tables
WHERE n_dead_tup > 0
ORDER BY n_dead_tup DESC
LIMIT 10;
schemaname | relname     | n_live_tup | n_dead_tup | dead_pct | last_autovacuum
------------+-------------+------------+------------+----------+----------------
public     | bloat_demo  |      10000 |      10000 |     50.0 |
public     | orders      |       5004 |        120 |      2.3 | 2026-12-12...
public     | products    |       1000 |          0 |      0.0 | 2026-12-12...


-- === Scene 011 ================================================

-- See physical row location with ctid:
practice=# CREATE TABLE demo (id int, name text);
practice=# INSERT INTO demo VALUES (1, 'Alice');
practice=# SELECT ctid, * FROM demo;
ctid  | id | name
-------+----+-------
(0,1) |  1 | Alice    ← page 0, tuple 1
(1 row)
-- UPDATE creates a new tuple, old one becomes dead:
practice=# UPDATE demo SET name = 'Bob' WHERE id = 1;
practice=# SELECT ctid, * FROM demo;
ctid  | id | name
-------+----+------
(0,2) |  1 | Bob     ← moved to tuple 2! Tuple 1 is now dead.
(1 row)
-- pageinspect shows dead tuples on the page:
practice=# CREATE EXTENSION pageinspect;
practice=# SELECT lp, lp_off, lp_flags, t_xmin, t_xmax
FROM heap_page_items(get_raw_page('demo', 0));
lp | lp_off | lp_flags | t_xmin | t_xmax
----+--------+----------+--------+--------
1 |   8160 |        1 |    100 |    101   ← dead (t_xmax set)
2 |   8120 |        1 |    101 |      0   ← live (t_xmax = 0)
(2 rows)
-- lp 1: old 'Alice' row, dead. lp 2: new 'Bob' row, live.
