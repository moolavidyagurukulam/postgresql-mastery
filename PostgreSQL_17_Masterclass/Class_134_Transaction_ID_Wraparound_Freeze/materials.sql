-- ============================================================
-- PostgreSQL Mastery  |  Class 134: Transaction ID Wraparound & Freeze
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 11 — Routine Maintenance
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 005 ================================================

-- Database-level XID age:
practice=# SELECT datname,
age(datfrozenxid) AS xid_age,
round(age(datfrozenxid)::numeric /
2000000000 * 100, 1) AS pct_to_wraparound
FROM pg_database
ORDER BY age(datfrozenxid) DESC;
datname  |  xid_age  | pct_to_wraparound
-----------+-----------+-------------------
practice  | 150000000 |               7.5
postgres  |  50000000 |               2.5
template1 |  50000000 |               2.5
-- Table-level XID age:
practice=# SELECT relname,
age(relfrozenxid) AS xid_age
FROM pg_class
WHERE relkind = 'r
ORDER BY age(relfrozenxid) DESC
LIMIT 10;
relname  |  xid_age
-----------+-----------
orders    | 150000000
events    | 120000000


-- === Scene 006 ================================================

-- Freeze one table:
practice=# VACUUM FREEZE orders;
VACUUM
-- Verify age dropped:
practice=# SELECT relname, age(relfrozenxid)
FROM pg_class WHERE relname = 'orders';
relname | age
---------+-----
orders  |   0
-- Freeze entire database:
practice=# VACUUM FREEZE;
VACUUM
-- Freeze with VERBOSE:
practice=# VACUUM (FREEZE, VERBOSE) orders;
INFO: aggressively vacuuming "public.orders
INFO: table "orders": found 0 removable,
50000 nonremovable row versions in 500 pages
DETAIL: 50000 rows were frozen.


-- === Scene 007 ================================================

-- Emergency: find the most urgent tables:
practice=# SELECT c.relname,
age(c.relfrozenxid) AS xid_age,
pg_size_pretty(pg_total_relation_size(c.oid)) AS size
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relkind = 'r' AND n.nspname = 'public
ORDER BY age(c.relfrozenxid) DESC
LIMIT 5;
relname   |   xid_age   |   size
------------+-------------+----------
events     | 1,800,000,000 | 50 GB    ← CRITICAL!
orders     | 1,200,000,000 | 12 GB
sessions   |   800,000,000 | 8 GB
products   |   200,000,000 | 1 GB
categories |    50,000,000 | 100 MB
(5 rows)
-- VACUUM FREEZE the most critical first:
practice=# VACUUM (FREEZE, VERBOSE) events;
INFO:  aggressively vacuuming "public.events
INFO:  scanned 6553600 of 6553600 pages
INFO:  found 0 removable, 50000000 nonremovable row versions
INFO:  frozen 50000000 row versions
VACUUM
Time: 487235.123 ms (08:07.235)
-- Verify age dropped:
practice=# SELECT relname, age(relfrozenxid)
FROM pg_class WHERE relname = 'events';
relname |  age
---------+------
events  | 1000   ← reset to near zero!


-- === Scene 011 ================================================

-- Check BOTH XID and MultiXact age:
practice=# SELECT c.relname,
age(c.relfrozenxid) AS xid_age,
mxid_age(c.relminmxid) AS mxid_age,
GREATEST(age(c.relfrozenxid), mxid_age(c.relminmxid)) AS worst
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relkind = 'r' AND n.nspname = 'public
ORDER BY worst DESC LIMIT 5;
relname   |  xid_age    | mxid_age    |   worst
------------+-------------+-------------+-------------
sessions   | 500,000,000 | 900,000,000 | 900,000,000  ← mxid is worse!
events     | 800,000,000 | 100,000,000 | 800,000,000
orders     | 600,000,000 | 600,000,000 | 600,000,000
(3 rows)
-- sessions table: XID is fine, but MultiXact is dangerous!
-- VACUUM FREEZE fixes BOTH:
practice=# VACUUM (FREEZE) sessions;
VACUUM
-- Database-wide check:
practice=# SELECT datname,
age(datfrozenxid) AS db_xid_age,
mxid_age(datminmxid) AS db_mxid_age
FROM pg_database;
datname  | db_xid_age  | db_mxid_age
-----------+-------------+-------------
practice  | 800,000,000 | 900,000,000
postgres  | 100,000,000 |  50,000,000
(2 rows)


-- === Scene 012 ================================================

-- Monitoring query for alerting:
practice=# SELECT datname,
age(datfrozenxid) AS xid_age,
CASE
WHEN age(datfrozenxid) > 1500000000
THEN 'CRITICAL — VACUUM FREEZE NOW
WHEN age(datfrozenxid) > 1000000000
THEN 'WARNING — investigate
WHEN age(datfrozenxid) > 500000000
THEN 'NOTICE — monitor closely
ELSE 'OK
END AS status
FROM pg_database
ORDER BY age(datfrozenxid) DESC;
datname  |  xid_age  |  status
-----------+-----------+---------
practice  | 150000000 | OK
postgres  |  50000000 | OK
