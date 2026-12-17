-- ============================================================
-- PostgreSQL Mastery  |  Class 116: Zero-Downtime Rolling Upgrades with Logical Replication
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 9 — High Availability & Replication
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 005 ================================================

# Install new PG version alongside old:
$ sudo apt install postgresql-17
# Stop both clusters:
$ sudo systemctl stop postgresql@16-main
$ sudo systemctl stop postgresql@17-main
# Check compatibility first (dry run):
$ sudo -u postgres /usr/lib/postgresql/17/bin/pg_upgrade \
--old-datadir=/var/lib/postgresql/16/main \
--new-datadir=/var/lib/postgresql/17/main \
--old-bindir=/usr/lib/postgresql/16/bin \
--new-bindir=/usr/lib/postgresql/17/bin \
--check
Performing Consistency Checks
-----------------------------
Checking cluster versions                 ok
Checking database user is the install user ok
Checking database connection settings      ok
Checking for prepared transactions         ok
*Clusters are compatible*
# Run for real with --link (fast, uses hard links):
$ sudo -u postgres /usr/lib/postgresql/17/bin/pg_upgrade \
--old-datadir=/var/lib/postgresql/16/main \
--new-datadir=/var/lib/postgresql/17/main \
--old-bindir=/usr/lib/postgresql/16/bin \
--new-bindir=/usr/lib/postgresql/17/bin \
--link
Upgrade Complete


-- === Scene 006 ================================================

-- Export schema from old PG 15:
$ pg_dump -h old-server -U postgres -d shop \
--schema-only -f schema.sql
-- Import schema on new PG 17:
$ psql -h new-server -U postgres -d shop \
-f schema.sql
-- Verify tables match:
-- On OLD:
shop=# SELECT count(*) FROM information_schema.tables
WHERE table_schema = 'public';
count
-------
12
(1 row)
-- On NEW:
shop=# SELECT count(*) FROM information_schema.tables
WHERE table_schema = 'public';
count
-------
12
(1 row)


-- === Scene 007 ================================================

-- On OLD PG 15: create publication
shop=# CREATE PUBLICATION upgrade_pub FOR ALL TABLES;
CREATE PUBLICATION
-- On NEW PG 17: create subscription
shop=# CREATE SUBSCRIPTION upgrade_sub
CONNECTION 'host=old-server port=5432
dbname=shop user=replicator password=***
PUBLICATION upgrade_pub;
NOTICE:  created replication slot "upgrade_sub" on publisher
CREATE SUBSCRIPTION
-- Monitor sync status (on NEW):
shop=# SELECT srrelid::regclass, srsubstate
FROM pg_subscription_rel;
srrelid   | srsubstate
-----------+------------
orders    | r
products  | r
customers | r
...
(12 rows)


-- === Scene 010 ================================================

-- On OLD server: extract all sequence values:
old=# SELECT 'SELECT setval(' || quote_literal(schemaname || '.' || sequencename)
|| ', ' || last_value || ');
FROM pg_sequences
WHERE last_value IS NOT NULL;
?column?
----------------------------------------------
SELECT setval('public.orders_id_seq', 48723);
SELECT setval('public.customers_id_seq', 9841);
SELECT setval('public.products_id_seq', 2156);
(3 rows)
-- Copy and run on NEW server:
new=# SELECT setval('public.orders_id_seq', 48723);
setval
--------
48723
new=# SELECT setval('public.customers_id_seq', 9841);
setval
--------
9841
new=# SELECT setval('public.products_id_seq', 2156);
setval
--------
2156
-- Verify: next INSERT uses correct sequence:
new=# INSERT INTO orders (customer_id, total) VALUES (1, 99.99)
RETURNING id;
id
-------
48724   ← correct, continues from old server


-- === Scene 011 ================================================

-- Step 7: Stop writes on OLD server
postgres=# ALTER SYSTEM SET default_transaction_read_only = on;
ALTER SYSTEM
postgres=# SELECT pg_reload_conf();
t
-- Verify zero lag on NEW:
shop=# SELECT received_lsn, latest_end_lsn
FROM pg_stat_subscription;
received_lsn | latest_end_lsn
--------------+----------------
0/A000280    | 0/A000280
(1 row)
-- Both match → perfectly caught up!
-- Copy sequences:
shop=# SELECT setval('orders_order_id_seq', 50004);
shop=# SELECT setval('products_product_id_seq', 100003);
shop=# SELECT setval('customers_customer_id_seq', 25001);
-- Step 8: Switch application to NEW server (port/host change)
-- DOWNTIME: only the connection switch time (< 10 seconds)
