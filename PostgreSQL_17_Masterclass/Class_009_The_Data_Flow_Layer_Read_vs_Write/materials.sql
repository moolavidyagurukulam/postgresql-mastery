-- ============================================================
-- PostgreSQL Mastery  |  Class 9: The Data Flow Layer (Read vs Write)
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Concept/architecture class. PostgreSQL is installed in Class 11.
-- The psql commands below are REAL, runnable PostgreSQL 17
-- commands, shown with expected output so they are familiar later.
-- Prompt looks like:  shop=#
-- ============================================================


-- === SECTION 1: Watch the WAL position advance on a write ===
-- pg_current_wal_lsn() returns the current write position in the WAL.
-- LSN = Log Sequence Number = the exact address of a spot in the WAL.
SELECT pg_current_wal_lsn();
-- Expected:
--  pg_current_wal_lsn
-- --------------------
--  0/16B3A08

-- A tiny table to write into (you will create tables for real in Class 23+):
-- CREATE TABLE sales (amount integer);

INSERT INTO sales(amount) VALUES (500);
-- Expected reply:
-- INSERT 0 1

SELECT pg_current_wal_lsn();
-- Expected (number has ADVANCED - the change was journaled to WAL):
--  pg_current_wal_lsn
-- --------------------
--  0/16B3A90


-- === SECTION 2: A pure read does NOT move the WAL ===========
-- Run a SELECT, then check the LSN did not advance from the read itself.
SELECT count(*) FROM sales;
-- Reads never write WAL - only changes (INSERT/UPDATE/DELETE) do.


-- === SECTION 3: Checkpoint & WAL settings ===================
SHOW checkpoint_timeout;   -- how often a time-based checkpoint runs
-- Expected:
--  checkpoint_timeout
-- --------------------
--  5min

SHOW max_wal_size;         -- how much WAL may accumulate before a checkpoint
-- Expected:
--  max_wal_size
-- --------------
--  1GB

-- Force a checkpoint now (superuser) - flushes all dirty pages to disk:
CHECKPOINT;
-- Expected reply:
-- CHECKPOINT


-- === SECTION 4: DEBUGGING LAB - checkpoints too frequent ====
-- Symptom (seen in the PostgreSQL server log, repeatedly):
--   LOG:  checkpoints are occurring too frequently (9 seconds apart)
--   HINT: Consider increasing the configuration parameter "max_wal_size".
--
-- Meaning: a write-heavy server fills WAL fast and is forced to
-- checkpoint again and again -> bursty disk writes -> periodic lag.
--
-- FIX: give WAL more room between checkpoints.
ALTER SYSTEM SET max_wal_size = '4GB';
-- Expected reply:
-- ALTER SYSTEM
SELECT pg_reload_conf();
-- Expected reply:
--  pg_reload_conf
-- ----------------
--  t
-- Result: fewer, smoother checkpoints -> less periodic write lag.


-- === SECTION 5: Common mistakes & the truth (reference) =====
-- 'A write goes straight to the data file' -> NO. Page changes in RAM; WAL flushes first.
-- 'Reads use the WAL'                        -> NO. Only changes write WAL.
-- 'Success = data file already updated'      -> NO. Success = WAL safe; page may be dirty.
-- 'I can delete WAL files to save space'     -> NO. They are the recovery lifeline.


-- ============================================================
-- PRACTICE (5 tasks) - reading/thinking exercises for Class 9
-- ============================================================
-- 1. BASIC: State the WAL "golden rule" in one sentence.
-- 2. BASIC: What is a dirty page, in your own words?
-- 3. MEDIUM: Why does a pure SELECT not need the WAL?
-- 4. MEDIUM: Power dies 1 second after a confirmed INSERT. What
--            happens on restart, and why is the data safe?
-- 5. CHALLENGE: Draw the SELECT path and the UPDATE path side by
--            side, labeling every hop (memory, WAL, checkpoint).


-- ============================================================
-- ANSWER KEY
-- ============================================================
-- 1. Log the change first: write and flush the WAL record to disk
--    BEFORE applying/confirming the change to the data.
-- 2. A dirty page is a data page that has been modified in memory
--    (shared_buffers) but has not yet been written to the data
--    files on disk.
-- 3. A SELECT does not change any data, and the WAL only records
--    changes - so there is nothing to log and the WAL is untouched.
-- 4. On restart Postgres runs crash recovery: it replays the WAL
--    records from the last checkpoint forward, rebuilding the
--    confirmed INSERT. It is safe because the WAL record was flushed
--    to disk before success was returned, even though the dirty
--    page in RAM was lost.
-- 5. SELECT: executor -> check shared_buffers -> hit: return rows /
--    miss: read from disk into buffers -> return rows (no WAL).
--    UPDATE: load page into buffers -> change it (dirty) -> write +
--    flush WAL record -> return success -> (later) checkpoint flushes
--    the dirty page to the data files on disk.
