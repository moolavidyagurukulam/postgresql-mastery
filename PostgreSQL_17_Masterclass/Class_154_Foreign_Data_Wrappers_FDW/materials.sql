-- ============================================================
-- PostgreSQL Mastery  |  Class 154: Foreign Data Wrappers (FDW)
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 13 — Extensions & Ecosystem
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 003 ================================================

practice=# CREATE EXTENSION postgres_fdw;
CREATE EXTENSION
-- Define the remote server:
practice=# CREATE SERVER analytics_db
FOREIGN DATA WRAPPER postgres_fdw
OPTIONS (
host 'analytics-server',
port '5432',
dbname 'analytics
);
CREATE SERVER
-- Map local user to remote credentials:
practice=# CREATE USER MAPPING
FOR current_user
SERVER analytics_db
OPTIONS (
user 'readonly_user',
password 'secure_pass
);
CREATE USER MAPPING
-- Import all tables from remote schema:
practice=# IMPORT FOREIGN SCHEMA public
FROM SERVER analytics_db
INTO fdw_analytics;
IMPORT FOREIGN SCHEMA
-- Query remote data like local!
practice=# SELECT count(*)
FROM fdw_analytics.page_views
WHERE view_date > '2026-12-01';
count
--------
125000


-- === Scene 004 ================================================

practice=# CREATE EXTENSION file_fdw;
CREATE EXTENSION
practice=# CREATE SERVER csv_files
FOREIGN DATA WRAPPER file_fdw;
CREATE SERVER
-- Map a CSV file to a table:
practice=# CREATE FOREIGN TABLE sales_import (
date date,
product text,
quantity int,
amount numeric
)
SERVER csv_files
OPTIONS (
filename '/tmp/sales_data.csv',
format 'csv',
header 'true',
delimiter ',
);
CREATE FOREIGN TABLE
-- Query the CSV with SQL:
practice=# SELECT product,
sum(amount) AS total
FROM sales_import
GROUP BY product
ORDER BY total DESC;
product   |  total
------------+--------
Widget A   | 45000
Widget B   | 32000


-- === Scene 005 ================================================

-- Check if WHERE is pushed down to remote:
practice=# EXPLAIN (VERBOSE) SELECT * FROM remote_orders
WHERE customer_id = 42;
QUERY PLAN
-----------------------------------------------------------
Foreign Scan on public.remote_orders
Output: id, customer_id, total, created_at
Remote SQL: SELECT id, customer_id, total, created_at
FROM public.orders
WHERE ((customer_id = 42))   ← pushed down!
(3 rows)
-- Good! Only matching rows sent over network.
-- Bad example (function not pushable):
practice=# EXPLAIN (VERBOSE) SELECT * FROM remote_orders
WHERE lower(status) = 'shipped';
QUERY PLAN
-----------------------------------------------------------
Foreign Scan on public.remote_orders
Output: id, customer_id, total, status
Filter: (lower(status) = 'shipped')   ← NOT pushed!
Remote SQL: SELECT id, customer_id, total, status
FROM public.orders     ← fetches ALL rows!
(4 rows)
-- Bad! All rows transferred, filtered locally.
-- Fix: use direct comparison instead:
practice=# EXPLAIN (VERBOSE) SELECT * FROM remote_orders
WHERE status = 'shipped';
Remote SQL: ... WHERE ((status = 'shipped'))   ← pushed!


-- === Scene 007 ================================================

-- Join local customers with remote analytics:
practice=# SELECT c.name,
count(pv.page) AS views
FROM customers c
JOIN fdw_analytics.page_views pv
ON pv.customer_id = c.id
WHERE c.country = 'India
GROUP BY c.name
ORDER BY views DESC LIMIT 5;
name    | views
------------+-------
Priya S.   |   342
Rahul M.   |   287
-- Check pushdown with EXPLAIN:
practice=# EXPLAIN VERBOSE
SELECT * FROM fdw_analytics.page_views
WHERE view_date > '2026-12-01';
Foreign Scan on fdw_analytics.page_views
Remote SQL: SELECT ... FROM public.page_views
WHERE ((view_date > '2026-12-01'))
-- ✓ WHERE pushed to remote server!


-- === Scene 008 ================================================

-- Import all tables from remote schema:
practice=# IMPORT FOREIGN SCHEMA public
FROM SERVER remote_db
INTO remote_schema;
IMPORT FOREIGN SCHEMA
-- Or import only specific tables:
practice=# IMPORT FOREIGN SCHEMA public
LIMIT TO (orders, customers, products)
FROM SERVER remote_db
INTO remote_schema;
IMPORT FOREIGN SCHEMA
-- See what was imported:
practice=# \det remote_schema.*
List of foreign tables
Schema     |   Table    |  Server
---------------+------------+-----------
remote_schema | orders     | remote_db
remote_schema | customers  | remote_db
remote_schema | products   | remote_db
(3 rows)
-- Now join local + remote tables:
practice=# SELECT l.event_type, r.customer_name, r.total
FROM local_events l
JOIN remote_schema.orders r ON l.order_id = r.id
WHERE l.event_type = 'purchase
LIMIT 5;
event_type | customer_name | total
------------+---------------+--------
purchase   | Alice Kumar   | 2499.00
purchase   | Bob Reddy     |  899.50
(2 rows)
