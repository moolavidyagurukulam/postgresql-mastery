-- ============================================================
-- PostgreSQL Mastery  |  Class 22: Tablespaces
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control (FINALE)
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Run as a superuser (postgres). Prompt:  postgres=#
-- A tablespace = a named disk location where PostgreSQL stores
-- the files for the tables/indexes you assign to it.
-- ============================================================


-- === SECTION 0: PREPARE THE FOLDER (OS shell, NOT psql) ======
-- The folder must EXIST, be EMPTY, and be OWNED by the postgres
-- OS user (the account that runs the server). This is the step
-- beginners get wrong most often.
--   # Linux:
--   $ sudo mkdir -p /mnt/fast_ssd/pg_space
--   $ sudo chown postgres:postgres /mnt/fast_ssd/pg_space
--   # Windows (run as the install user): create an empty folder,
--   # e.g. D:\pg_space, and grant the postgres service account full control.


-- === SECTION 1: Create a tablespace (inside psql) ============
-- LOCATION = the real disk folder this name points to.
CREATE TABLESPACE fast_ssd LOCATION '/mnt/fast_ssd/pg_space';
-- Expected reply:  CREATE TABLESPACE   (must be a superuser)


-- === SECTION 2: Built-in tablespaces (already exist) =========
-- pg_default -> where your tables live by default (inside PGDATA)
-- pg_global  -> shared system catalogs for the whole cluster


-- === SECTION 3: Place a NEW table on a tablespace ============
CREATE TABLE big_logs (id INT, msg TEXT) TABLESPACE fast_ssd;
-- Expected reply:  CREATE TABLE


-- === SECTION 4: MOVE an existing table onto a tablespace =====
-- This physically copies the files and briefly LOCKS the table,
-- so do large moves in a maintenance window.
ALTER TABLE live_orders SET TABLESPACE fast_ssd;
-- Expected reply:  ALTER TABLE


-- === SECTION 5: Inspect tablespaces =========================
-- \db lists tablespaces (name, owner, location):
--            List of tablespaces
--     Name     |  Owner   | Location
-- -------------+----------+-----------------------
--  fast_ssd    | postgres | /mnt/fast_ssd/pg_space
--  pg_default  | postgres |
--  pg_global   | postgres |
-- (3 rows)

-- Show the real folder path behind every tablespace:
SELECT spcname, pg_tablespace_location(oid) FROM pg_tablespace;


-- === SECTION 6: Drop a tablespace (must be empty first) ======
-- Move or drop its tables first, otherwise it refuses.
-- DROP TABLESPACE fast_ssd;


-- === SECTION 7: DEBUGGING LAB ================================
-- ERROR:  directory "/mnt/fast_ssd/pg_space" does not exist
--   FIX:  $ sudo mkdir -p /mnt/fast_ssd/pg_space
--
-- ERROR:  could not set permissions on directory "...": Permission denied
--   FIX:  $ sudo chown postgres:postgres /mnt/fast_ssd/pg_space


-- === SECTION 8: Common errors & fixes (reference) ===========
-- 'directory "..." does not exist'               -> create it: sudo mkdir -p <path>
-- 'could not set permissions ... Permission denied' -> sudo chown postgres:postgres <path>
-- 'tablespace "fast_ssd" is not empty'            -> move/drop its tables before DROP
-- 'tablespace "fast_ssd" does not exist'          -> CREATE TABLESPACE first
-- two servers sharing one tablespace folder       -> NEVER do this -> corruption


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: (OS) mkdir an empty folder and chown it to postgres.
-- 2. BASIC: CREATE TABLESPACE archive_space pointing at that folder.
-- 3. BASIC: \db and confirm archive_space is listed.
-- 4. MEDIUM: CREATE TABLE old_logs (...) on archive_space (TABLESPACE clause).
-- 5. CHALLENGE: Create a normal table, MOVE it onto archive_space with
--    ALTER TABLE ... SET TABLESPACE, then prove both tables' files live
--    in your folder using pg_tablespace_location().


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1.  (OS shell)
--   $ sudo mkdir -p /mnt/archive/pg_space
--   $ sudo chown postgres:postgres /mnt/archive/pg_space

-- 2.
CREATE TABLESPACE archive_space LOCATION '/mnt/archive/pg_space';

-- 3.
-- \db

-- 4.
CREATE TABLE old_logs (id INT, msg TEXT) TABLESPACE archive_space;

-- 5.
CREATE TABLE recent_logs (id INT, msg TEXT);          -- starts in pg_default
ALTER TABLE recent_logs SET TABLESPACE archive_space;  -- moved
SELECT spcname, pg_tablespace_location(oid) FROM pg_tablespace
WHERE spcname = 'archive_space';
-- Both old_logs and recent_logs now store their files under /mnt/archive/pg_space.
