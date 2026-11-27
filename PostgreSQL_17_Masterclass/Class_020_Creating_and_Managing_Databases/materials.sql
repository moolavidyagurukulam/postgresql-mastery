-- ============================================================
-- PostgreSQL Mastery  |  Class 20: Creating & Managing Databases
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Every command below was written for PostgreSQL 17. Connect as
-- a superuser (postgres). Your prompt will look like:  postgres=#
-- ============================================================


-- === SECTION 1: Create a database (full production syntax) ===
-- Each clause is explained in a comment.
CREATE DATABASE ecommerce
    WITH OWNER      = app_admin        -- who controls the database
         ENCODING   = 'UTF8'           -- store any language + emojis (MOST IMPORTANT)
         LC_COLLATE = 'en_US.UTF-8'    -- text sort/order rules
         LC_CTYPE   = 'en_US.UTF-8'    -- what counts as a letter/digit
         TEMPLATE   = template1;       -- which prototype to copy
-- Expected reply:
-- CREATE DATABASE


-- === SECTION 2: The shell wrapper (outside psql) =============
-- Run this in your OS terminal, NOT inside psql. Great for scripts.
--   $ createdb -U postgres -O app_admin -E UTF8 ecommerce
--   -U postgres  = connect AS this user
--   -O app_admin = Owner of the new database
--   -E UTF8      = Encoding
--   ecommerce    = name to create


-- === SECTION 3: Inspect databases ============================
-- \l            -> list all databases (name, owner, encoding, collate)
-- \l ecommerce  -> details for one database
-- \c ecommerce  -> connect INTO a database (prompt changes to ecommerce=#)


-- === SECTION 4: Manage existing databases ====================
-- Rename (you must NOT be connected to it - switch out first):
-- \c postgres
ALTER DATABASE ecommerce RENAME TO shop;
-- Change owner (instant catalog update, no data moved):
ALTER DATABASE shop OWNER TO senior_dba;


-- === SECTION 5: Drop a database SAFELY =======================
-- IRREVERSIBLE. No undo, no recycle bin. Add IF EXISTS in scripts.
-- You cannot drop the database you are connected to.
-- \c postgres
DROP DATABASE IF EXISTS shop;


-- === SECTION 6: DEBUGGING LAB ================================
-- Error you WILL hit:
--   ERROR:  database "shop" is being accessed by other users
--   DETAIL: There is 1 other session using the database.
--
-- FIX 1 (PostgreSQL 17, easiest): disconnect clients + drop
DROP DATABASE shop WITH (FORCE);
--
-- FIX 2 (investigate who is connected, then end the session)
SELECT pid, usename, state
FROM pg_stat_activity
WHERE datname = 'shop';

SELECT pg_terminate_backend(pid)
FROM pg_stat_activity
WHERE datname = 'shop' AND pid <> pg_backend_pid();


-- === SECTION 7: Common errors & fixes (reference) ============
-- 'database "ecommerce" already exists'          -> use a new name / CREATE DATABASE IF NOT EXISTS
-- 'cannot drop the currently open database'       -> \c postgres first
-- 'database "shop" is being accessed by other...' -> DROP ... WITH (FORCE)
-- 'new encoding (UTF8) is incompatible with ...'  -> use TEMPLATE template0 + matching LC_COLLATE/LC_CTYPE
-- 'permission denied to create database'          -> need superuser or a role WITH CREATEDB


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: Create a database named training with UTF8 encoding.
-- 2. BASIC: List all databases and confirm training appears.
-- 3. MEDIUM: Rename training to academy (switch out first!).
-- 4. MEDIUM: Create a user teacher, then make teacher the owner of academy.
-- 5. CHALLENGE: Open a 2nd terminal connected to academy, then from
--    the first terminal drop academy using WITH (FORCE). Watch it succeed.


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1.
CREATE DATABASE training WITH ENCODING = 'UTF8';

-- 2.   (meta-command, run in psql)
-- \l

-- 3.
-- \c postgres
ALTER DATABASE training RENAME TO academy;

-- 4.
CREATE USER teacher WITH PASSWORD 'ChangeMe_123';
ALTER DATABASE academy OWNER TO teacher;

-- 5.   (Terminal A creates the lock by connecting:)
-- Terminal B:   \c academy
-- Terminal A:
DROP DATABASE academy WITH (FORCE);
-- Expected reply:
-- DROP DATABASE
