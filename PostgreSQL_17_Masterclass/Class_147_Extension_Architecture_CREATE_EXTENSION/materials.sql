-- ============================================================
-- PostgreSQL Mastery  |  Class 147: Extension Architecture & CREATE EXTENSION
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 13 — Extensions & Ecosystem
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 002 ================================================

-- Step 1: Install system package (contrib modules):
-- $ sudo apt install postgresql-17-contrib
-- (most popular extensions are in contrib)
-- Step 2: CREATE EXTENSION in database:
practice=# CREATE EXTENSION pg_trgm;
CREATE EXTENSION
practice=# CREATE EXTENSION pgstattuple;
CREATE EXTENSION
-- List installed extensions:
practice=# SELECT extname, extversion
FROM pg_extension
ORDER BY extname;
extname    | extversion
--------------+------------
pg_trgm      | 1.6
pgstattuple  | 1.5
plpgsql      | 1.0
-- List available (but not installed):
practice=# SELECT name, default_version, comment
FROM pg_available_extensions
WHERE installed_version IS NULL
ORDER BY name;


-- === Scene 003 ================================================

-- Update extension to latest version:
practice=# ALTER EXTENSION pg_trgm UPDATE;
ALTER EXTENSION
-- Update to specific version:
practice=# ALTER EXTENSION pg_trgm UPDATE TO '1.7';
ALTER EXTENSION
-- Install in specific schema:
practice=# CREATE EXTENSION pg_trgm
SCHEMA extensions;
CREATE EXTENSION
-- Safe install (skip if exists):
practice=# CREATE EXTENSION IF NOT EXISTS pg_trgm;
NOTICE: extension "pg_trgm" already exists, skipping
-- Drop extension:
practice=# DROP EXTENSION pgstattuple;
DROP EXTENSION
-- Drop with dependencies:
practice=# DROP EXTENSION pg_trgm CASCADE;
DROP EXTENSION


-- === Scene 005 ================================================

# Extension control file:
$ cat /usr/share/postgresql/17/extension/dba_utils--1.0.sql
-- dba_utils: Custom DBA utility functions
CREATE FUNCTION bloat_check(table_name text)
RETURNS TABLE(table_size text, dead_tuples bigint, bloat_pct numeric)
AS $$
SELECT pg_size_pretty(pg_total_relation_size(table_name::regclass)),
n_dead_tup,
ROUND(100.0 * n_dead_tup / NULLIF(n_live_tup + n_dead_tup, 0), 1)
FROM pg_stat_user_tables
WHERE relname = table_name;
$$ LANGUAGE sql;
$ cat /usr/share/postgresql/17/extension/dba_utils.control
comment = 'Custom DBA utility functions
default_version = '1.0
relocatable = true
-- Install the extension:
practice=# CREATE EXTENSION dba_utils;
CREATE EXTENSION
-- Use it:
practice=# SELECT * FROM bloat_check('orders');
table_size | dead_tuples | bloat_pct
------------+-------------+-----------
512 MB     |       45000 |       8.3
(1 row)
-- List installed extensions:
practice=# \dx
List of installed extensions
Name     | Version |   Schema   | Description
-------------+---------+------------+-----------------------------------
dba_utils   | 1.0     | public     | Custom DBA utility functions
plpgsql     | 1.0     | pg_catalog | PL/pgSQL procedural language
(2 rows)


-- === Scene 006 ================================================

-- Install:
practice=# ALTER SYSTEM SET
shared_preload_libraries = 'pg_stat_statements';
-- Restart required
practice=# CREATE EXTENSION pg_stat_statements;
-- Top 10 slowest queries by total time:
practice=# SELECT
left(query, 60) AS query,
calls,
round(total_exec_time::numeric, 1) AS total_ms,
round(mean_exec_time::numeric, 1) AS mean_ms,
rows
FROM pg_stat_statements
ORDER BY total_exec_time DESC
LIMIT 10;
query             | calls | total_ms | mean_ms | rows
--------------------------------+-------+----------+---------+------
SELECT * FROM orders WHERE ... |  5000 |  45000.0 |     9.0 | 50000
UPDATE orders SET status = ... |  2000 |  12000.0 |     6.0 |  2000
-- Reset statistics:
practice=# SELECT pg_stat_statements_reset();


-- === Scene 008 ================================================

-- Top 10 queries by total time (optimize these first):
practice=# SELECT calls,
ROUND(total_exec_time::numeric, 1) AS total_ms,
ROUND(mean_exec_time::numeric, 1) AS avg_ms,
rows,
LEFT(query, 60) AS query
FROM pg_stat_statements
ORDER BY total_exec_time DESC
LIMIT 10;
calls  | total_ms   | avg_ms | rows    | query
---------+------------+--------+---------+------------------------------------------
1245678 | 892345.2   |   0.7  | 1245678 | SELECT id, name FROM users WHERE email =
89012 | 456789.1   |   5.1  |   89012 | SELECT o.*, c.name FROM orders o JOIN cu
345678 | 234567.8   |   0.7  |  345678 | UPDATE sessions SET last_seen = $1 WHERE
5678 | 123456.7   |  21.7  |   28390 | SELECT * FROM events WHERE tenant_id = $
2345678 |  98765.4   |   0.0  | 2345678 | INSERT INTO app_logs (level, message, cr
(5 rows shown)
-- Reset stats (do this monthly to get fresh data):
practice=# SELECT pg_stat_statements_reset();
pg_stat_statements_reset
--------------------------
(1 row)
-- Query #1: 0.7ms avg BUT 1.2M calls = 892 seconds total!
-- Adding an index on users.email would fix this.
