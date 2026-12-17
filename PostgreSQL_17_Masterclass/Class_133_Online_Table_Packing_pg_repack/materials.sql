-- ============================================================
-- PostgreSQL Mastery  |  Class 133: Online Table Packing with pg_repack
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 11 — Routine Maintenance
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

# Install system package (Debian/Ubuntu):
$ sudo apt install postgresql-17-repack
# Install system package (RHEL/CentOS):
$ sudo yum install pg_repack_17
# Create extension in database:
practice=# CREATE EXTENSION pg_repack;
CREATE EXTENSION
# Verify:
practice=# SELECT extname, extversion
FROM pg_extension WHERE extname = 'pg_repack';
extname  | extversion
-----------+------------
pg_repack | 1.5.1


-- === Scene 005 ================================================

# Repack one table:
$ pg_repack -d practice -t orders
INFO: repacking table "public.orders
# Repack all tables in database:
$ pg_repack -d practice
INFO: repacking table "public.orders
INFO: repacking table "public.customers
INFO: repacking table "public.products
# Repack only indexes (table data untouched):
$ pg_repack -d practice -t orders --only-indexes
INFO: repacking indexes of "public.orders
# Repack with parallel index rebuild:
$ pg_repack -d practice -t orders -j 4
INFO: repacking table "public.orders
# Dry run (show what would be done):
$ pg_repack -d practice --dry-run


-- === Scene 006 ================================================

-- pg_repack running in another terminal...
-- Monitor from psql:
-- See repack sessions:
practice=# SELECT pid, state, query, wait_event
FROM pg_stat_activity
WHERE application_name = 'pg_repack';
pid  | state  |           query            | wait_event
-------+--------+----------------------------+------------
15001 | active | SELECT ... FROM orders ... |
15002 | active | INSERT INTO repack.table_... |
(2 rows)
-- Check lock type (should be AccessShareLock during copy):
practice=# SELECT l.mode, c.relname
FROM pg_locks l
JOIN pg_class c ON c.oid = l.relation
WHERE l.pid IN (15001, 15002);
mode         | relname
---------------------+-------------------
AccessShareLock      | orders          ← non-blocking!
RowExclusiveLock     | repack.table_xxx
(2 rows)
-- Track progress by temp table size:
practice=# SELECT pg_size_pretty(pg_total_relation_size(oid))
FROM pg_class
WHERE relname LIKE 'table_%' AND relnamespace =
(SELECT oid FROM pg_namespace WHERE nspname = 'repack');
pg_size_pretty
----------------
3200 MB          ← of 5120 MB total = ~63% done
(1 row)


-- === Scene 007 ================================================

# Parallel index rebuild (4 workers):
$ pg_repack -d practice -t orders -j 4
# Wait timeout for final lock (default: 60s):
$ pg_repack -d practice -t orders \
--wait-timeout=30
# Reorder table by an index (physical sort):
$ pg_repack -d practice -t orders \
--order-by='created_at DESC
# Repack specific schema:
$ pg_repack -d practice -s public
# Connection options:
$ pg_repack -d practice -t orders \
-h localhost -p 5433 -U postgres


-- === Scene 010 ================================================

-- Check: table is fine, but indexes are bloated:
practice=# SELECT relname,
pg_size_pretty(pg_relation_size(oid)) AS table_size,
pg_size_pretty(pg_indexes_size(oid)) AS indexes_size
FROM pg_class WHERE relname = 'orders';
relname | table_size | indexes_size
---------+------------+--------------
orders  | 512 MB     | 1536 MB       ← indexes 3x table!
(1 row)
-- Repack only indexes (faster, table untouched):
$ pg_repack -d practice -t orders --only-indexes
INFO: repacking indexes of "public.orders
INFO: index "idx_orders_customer" repacked (384MB -> 128MB)
INFO: index "idx_orders_created" repacked (256MB -> 96MB)
INFO: index "orders_pkey" repacked (192MB -> 64MB)
-- Or repack a single index:
$ pg_repack -d practice --index idx_orders_customer
INFO: repacking index "public.idx_orders_customer
-- After:
practice=# SELECT relname,
pg_size_pretty(pg_relation_size(oid)) AS table_size,
pg_size_pretty(pg_indexes_size(oid)) AS indexes_size
FROM pg_class WHERE relname = 'orders';
relname | table_size | indexes_size
---------+------------+--------------
orders  | 512 MB     | 288 MB        ← indexes compacted!
(1 row)
