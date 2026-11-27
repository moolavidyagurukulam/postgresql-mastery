-- ============================================================
-- PostgreSQL Mastery  |  Class 10: The Storage & Page Layer
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Concept/architecture class (last of the tour). Install is Class 11.
-- The psql commands below are REAL, runnable PostgreSQL 17 commands,
-- shown with expected output so they are familiar later. The "ls"
-- commands run in your OS terminal (Linux/macOS), NOT inside psql.
-- Prompt looks like:  shop=#
-- ============================================================


-- === SECTION 1: Where is PGDATA? ============================
SHOW data_directory;
-- Expected:
--       data_directory
--  ---------------------------
--   /var/lib/pgsql/17/data
-- This folder IS your server on disk (PGDATA).


-- === SECTION 2: Find a table's file on disk =================
-- pg_relation_filepath() returns the path RELATIVE to PGDATA.
SELECT pg_relation_filepath('customers');
-- Expected:
--  pg_relation_filepath
--  ----------------------
--   base/16384/24576
--   base/16384 = the database folder (named by its OID)
--   24576      = the table's relfilenode (its on-disk file number)


-- === SECTION 3: How big is it on disk? ======================
SELECT pg_size_pretty(pg_relation_size('customers'))       AS table_only,
       pg_size_pretty(pg_total_relation_size('customers')) AS table_plus_indexes_toast;
-- Expected:
--  table_only | table_plus_indexes_toast
-- ------------+--------------------------
--  48 MB      | 61 MB
-- pg_relation_size   = just the table's main fork
-- pg_total_relation_size = table + its indexes + its TOAST data


-- === SECTION 4: Peek at the real folders (OS terminal) ======
-- Run these in your OS shell, NOT in psql.
--   $ ls /var/lib/pgsql/17/data/base
--     1  16384  16385  5           <- one numbered folder per database (OID)
--   $ ls /var/lib/pgsql/17/data/pg_wal
--     000000010000000000000012     <- a 16MB WAL segment file
--     000000010000000000000013
--     archive_status/
--   $ ls -l /var/lib/pgsql/17/data/base/16384/24576*
--     24576     24576.1   24576.2  <- a big table split into 1GB segment files


-- === SECTION 5: See TOAST at work ===========================
-- A table with a big text column gets a hidden TOAST companion table.
SELECT relname, reltoastrelid
FROM pg_class
WHERE relname = 'articles';
-- Expected (reltoastrelid is non-zero when a TOAST table exists):
--  relname  | reltoastrelid
-- ----------+---------------
--  articles |         24590
-- A non-zero reltoastrelid = large values are off-loaded to TOAST.


-- === SECTION 6: DEBUGGING LAB - table bloat =================
-- Symptom: a table is far bigger on disk than its live data.
SELECT pg_size_pretty(pg_total_relation_size('orders')) AS on_disk;
-- on_disk = 900 MB, but only ~50k live rows -> BLOAT
-- (dead row versions still occupying pages).
--
-- ROUTINE fix (gentle; autovacuum normally does this for you):
VACUUM orders;            -- marks dead space reusable
-- Expected reply:
-- VACUUM
--
-- AGGRESSIVE fix (rewrites the table, RETURNS space to the OS,
-- takes a lock - do it in a maintenance window):
VACUUM FULL orders;
-- Expected reply:
-- VACUUM


-- === SECTION 7: Common mistakes & the truth (reference) =====
-- 'I can edit PGDATA files by hand'   -> NO. You will corrupt the database.
-- 'One table = one file'               -> NO. Big tables split into 1GB segments.
-- 'Huge values sit in the main page'   -> NO. TOAST off-loads them automatically.
-- 'DELETE instantly shrinks the file'  -> NO. Space is reusable; VACUUM FULL returns it.


-- ============================================================
-- PRACTICE (5 tasks) - reading/thinking exercises for Class 10
-- ============================================================
-- 1. BASIC: What is PGDATA, in one sentence?
-- 2. BASIC: Why does Postgres split a big table into 1GB segments?
-- 3. MEDIUM: Name the 3 parts of an 8KB page and each part's job.
-- 4. MEDIUM: What does TOAST do, and when does it kick in?
-- 5. CHALLENGE: Draw the full path from the word "customers" down to
--    a tuple on disk: PGDATA -> base -> database OID folder ->
--    relfilenode file -> page -> tuple.


-- ============================================================
-- ANSWER KEY
-- ============================================================
-- 1. PGDATA is the one master data directory that holds every
--    database, table file, configuration, and the WAL for a single
--    PostgreSQL server - the whole server on disk.
-- 2. A single file cannot grow without limit; capping each piece at
--    1GB keeps files manageable, portable, and predictable, so a big
--    table spans several segment files (relfilenode, relfilenode.1 ...).
-- 3. Page header (bookkeeping about the page); item pointers (tiny
--    signposts to each row, growing down from the top); tuples (the
--    actual rows, growing up from the bottom). Free space sits between.
-- 4. TOAST (The Oversized-Attribute Storage Technique) automatically
--    compresses a too-large value and, if still too big, splits it
--    into chunks stored in a hidden companion TOAST table, leaving a
--    small pointer in the main row. It kicks in when a value is too
--    big to fit comfortably in an 8KB page.
-- 5. customers (table) -> PGDATA (/var/lib/pgsql/17/data) -> base/
--    -> 16384/ (database OID folder) -> 24576 (relfilenode file,
--    plus 24576.1, .2 if large) -> an 8KB page inside that file ->
--    a tuple (one row) stored in that page.
