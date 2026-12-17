-- ============================================================
-- PostgreSQL Mastery  |  Class 155: Database Migration — Ora2Pg & pgloader
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 13 — Extensions & Ecosystem
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 003 ================================================

-- Install Ora2Pg:
-- $ sudo apt install ora2pg
-- Configure ora2pg.conf:
-- ORACLE_DSN dbi:Oracle:host=oracle-server;sid=PROD
-- ORACLE_USER migration_user
-- ORACLE_PWD secret
-- PG_DSN dbi:Pg:dbname=newdb;host=pg-server
-- SCHEMA HR
-- Step 1: Assessment report
$ ora2pg -t SHOW_REPORT -c ora2pg.conf
---------------------------------------
Migration Assessment Report
---------------------------------------
Objects  : 42 tables, 15 views,
8 procedures, 3 packages
Total rows: 2.4 million
Cost     : B-3 (moderate complexity)
Estimated: 5 person-days
---------------------------------------
-- Step 2: Export schema
$ ora2pg -t TABLE -o tables.sql -c ora2pg.conf
$ ora2pg -t INDEX -o indexes.sql -c ora2pg.conf
$ ora2pg -t SEQUENCE -o sequences.sql -c ora2pg.conf
-- Step 3: Load schema into Postgres
$ psql -d newdb -f tables.sql
$ psql -d newdb -f sequences.sql
-- Step 4: Migrate data
$ ora2pg -t COPY -o data.sql -c ora2pg.conf
$ psql -d newdb -f data.sql


-- === Scene 004 ================================================

-- Install pgloader:
-- $ sudo apt install pgloader
-- MySQL to PostgreSQL (command file):
-- migrate.load:
LOAD DATABASE
FROM mysql://user:pass@mysql-server/olddb
INTO postgresql://user:pass@pg-server/newdb
WITH include drop, create tables,
create indexes, reset sequences
SET maintenance_work_mem to '512MB',
work_mem to '64MB
CAST type varchar to text,
type int with extra auto_increment
to serial;
-- Run migration:
$ pgloader migrate.load
table name  rows  errors  time
-------------------  --------  ------  -----
customers    125000       0  2.3s
orders    890000       0  8.7s
line_items   2340000       0  22.1s
-------------------  --------  ------  -----
Total import     3355000       0  33.1s
-- CSV to PostgreSQL:
$ pgloader --type csv sales.csv
postgresql://user@localhost/db?sales_import


-- === Scene 005 ================================================

# pgloader command file for CSV import:
$ cat load_customers.load
LOAD CSV
FROM 'customers.csv
HAVING FIELDS (id, name, email, signup_date)
INTO postgresql://postgres@localhost/practice
TARGET TABLE customers
WITH truncate,
skip header = 1,
fields terminated by ',
SET client_encoding to 'UTF-8
BEFORE LOAD DO
$$ CREATE TABLE IF NOT EXISTS customers (
id integer PRIMARY KEY,
name text,
email text,
signup_date date
); $$;
$ pgloader load_customers.load
table name     errors       rows      bytes
------------------------------  ---------  ---------  ---------
fetch metadata          0          0
before load            0          1
------------------------------  ---------  ---------  ---------
public.customers          0       9841    512.3kB
------------------------------  ---------  ---------  ---------
Files Coverage              0       9841    512.3kB
Total import time        ✓      9841    512.3kB   1.2s
# MySQL to Postgres migration:
$ cat migrate_mysql.load
LOAD DATABASE
FROM mysql://user:pass@mysqlhost/olddb
INTO postgresql://postgres@localhost/practice
WITH include no drop, create tables, create indexes
ALTER SCHEMA 'olddb' RENAME TO 'public';


-- === Scene 008 ================================================

-- Compare row counts:
-- Source (MySQL):
mysql> SELECT 'customers', count(*) FROM customers
UNION ALL
SELECT 'orders', count(*) FROM orders;
customers | 125000
orders    | 890000
-- Target (PostgreSQL):
practice=# SELECT 'customers', count(*) FROM customers
UNION ALL
SELECT 'orders', count(*) FROM orders;
customers | 125000  ✓
orders    | 890000  ✓
-- Check for constraint violations:
practice=# SELECT conname, conrelid::regclass
FROM pg_constraint
WHERE NOT convalidated;
-- Should be 0 rows
-- Compare aggregates:
practice=# SELECT sum(amount), avg(amount),
min(amount), max(amount)
FROM orders;
-- Compare with source database values
-- Check sequences:
practice=# SELECT sequencename, last_value
FROM pg_sequences;
-- last_value must be >= max(id) in each table


-- === Scene 009 ================================================

-- Step 1: Compare row counts:
-- Source (MySQL):
mysql> SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'customers', COUNT(*) FROM customers;
+-----------+----------+
| orders    |    48723 |
| customers |     9841 |
+-----------+----------+
-- Target (Postgres):
practice=# SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'customers', COUNT(*) FROM customers;
?column?  | count
------------+-------
orders     | 48723   ← matches!
customers  |  9841   ← matches!
(2 rows)
-- Step 2: Check data types:
practice=# SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'orders';
column_name |     data_type
-------------+-------------------
id          | integer
total       | numeric           ← DECIMAL converted correctly
created_at  | timestamp with tz ← DATETIME converted correctly
status      | text              ← VARCHAR converted correctly
-- Step 3: Check constraints:
practice=# SELECT conname, contype
FROM pg_constraint
WHERE conrelid = 'orders'::regclass;
conname      | contype
------------------+---------
orders_pkey      | p        ← primary key
orders_cust_fkey | f        ← foreign key
(2 rows)
