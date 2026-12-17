-- ============================================================
-- PostgreSQL Mastery  |  Class 119: Multi-Threaded Restores with pg_restore
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 10 — Backup, Restore & Disaster Recovery
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

-- Create empty target database:
practice=# CREATE DATABASE shop_restored;
CREATE DATABASE
-- Basic restore:
$ pg_restore -h localhost -p 5433 -U postgres \
-d shop_restored --verbose backup_custom.dump
pg_restore: creating TABLE "public.customers
pg_restore: creating TABLE "public.orders
pg_restore: creating TABLE "public.products
pg_restore: processing data for table "public.customers
pg_restore: processing data for table "public.orders
pg_restore: processing data for table "public.products
pg_restore: creating INDEX "public.idx_orders_customer_id
pg_restore: creating CONSTRAINT "public.orders_customer_id_fkey
-- Output SQL to stdout (inspect without restoring):
$ pg_restore backup_custom.dump > inspect.sql


-- === Scene 005 ================================================

-- Parallel restore with 4 workers:
$ pg_restore -h localhost -p 5433 -U postgres \
-d shop_restored -j 4 --verbose backup_custom.dump
pg_restore: [worker 0] processing data for table "customers
pg_restore: [worker 1] processing data for table "orders
pg_restore: [worker 2] processing data for table "products
pg_restore: [worker 3] processing data for table "inventory
pg_restore: [worker 0] creating INDEX "idx_customers_email
pg_restore: [worker 1] creating INDEX "idx_orders_date
Restore time comparison (200 GB database):
-j 1 (default):  8 hours
-j 2:            4.5 hours
-j 4:            2.5 hours
-j 8:            1.75 hours


-- === Scene 006 ================================================

-- Restore only the orders table:
$ pg_restore -d shop_restored -t orders backup_custom.dump
-- Restore only the public schema:
$ pg_restore -d shop_restored -n public backup_custom.dump
-- Restore schema only (no data):
$ pg_restore -d shop_restored --schema-only backup_custom.dump
-- Restore data only (tables must exist):
$ pg_restore -d shop_restored --data-only backup_custom.dump
-- Restore data for a specific table:
$ pg_restore -d shop_restored --data-only -t orders \
backup_custom.dump


-- === Scene 008 ================================================

-- Step 1: List the archive contents (TOC):
$ pg_restore -l backup_custom.dump > toc.list
$ cat toc.list
;
; Archive created at 2026-12-12 02:00:00
;
;     Entries:
;
2; 1259 16384 TABLE public customers postgres
3; 1259 16390 TABLE public orders postgres
4; 1259 16396 TABLE public products postgres
5; 2604 16384 TABLE DATA public customers postgres
6; 2604 16390 TABLE DATA public orders postgres
7; 2604 16396 TABLE DATA public products postgres
8; 1259 16402 INDEX public idx_orders_date postgres
-- Step 2: Edit toc.list — comment out what you DON'T want:
;7; 2604 16396 TABLE DATA public products postgres
-- Step 3: Restore using edited TOC:
$ pg_restore -d shop_restored -L toc.list backup_custom.dump
-- Products data is SKIPPED, everything else restores


-- === Scene 009 ================================================

-- Problem: restoring into existing database:
$ pg_restore -d shop_restored backup_custom.dump
pg_restore: error: could not execute query:
ERROR:  relation "customers" already exists
-- Solution 1: --clean drops before creating:
$ pg_restore -d shop_restored \
--clean --if-exists backup_custom.dump
-- Drops each object then recreates it
-- Solution 2: --create makes the database:
$ pg_restore --create --clean backup_custom.dump
-- Creates the database with the original name
-- Safest production restore:
$ pg_restore -d shop_restored -j 4 \
--clean --if-exists --verbose \
backup_custom.dump


-- === Scene 010 ================================================

-- Default: continues past errors:
$ pg_restore -d shop_restored backup_custom.dump 2>errors.log
$ cat errors.log
pg_restore: WARNING: errors ignored on restore: 3
pg_restore: error: could not execute: role "app_user" does not exist
-- Stop on first error:
$ pg_restore -d shop_restored \
--exit-on-error backup_custom.dump
-- Production pattern: single transaction (all or nothing):
$ pg_restore -d shop_restored \
--single-transaction backup_custom.dump
-- If ANY error occurs, entire restore is rolled back!
