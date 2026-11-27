-- ============================================================
-- PostgreSQL Mastery  |  Class 7: The Memory Layer
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Concept/architecture class. PostgreSQL is installed in Class 11.
-- The psql commands below are REAL, runnable PostgreSQL 17
-- commands, shown with expected output so they are familiar later.
-- Connect to any database; your prompt looks like:  shop=#
-- ============================================================


-- === SECTION 1: Read the key memory settings ================
-- SHOW prints the current value of ONE setting.
SHOW shared_buffers;        -- shared data-page cache size
-- Expected:
--  shared_buffers
-- ----------------
--  128MB

SHOW work_mem;              -- private memory for ONE sort/hash, per backend
-- Expected:
--  work_mem
-- ----------
--  4MB

SHOW maintenance_work_mem;  -- bigger allowance for CREATE INDEX, VACUUM
-- Expected:
--  maintenance_work_mem
-- ----------------------
--  64MB

SHOW temp_buffers;          -- memory for temporary tables, per session
-- Expected:
--  temp_buffers
-- --------------
--  8MB

SHOW wal_buffers;           -- memory holding recent WAL records before write
-- Expected (often auto-sized):
--  wal_buffers
-- -------------
--  4MB


-- === SECTION 2: The buffer hit ratio (cache health) =========
-- blks_hit  = pages found already in memory (shared_buffers)
-- blks_read = pages that had to be fetched from disk
-- ratio = hits / (hits + reads).  Warm DB -> well above 99%.
SELECT datname,
       blks_hit,
       blks_read,
       round(100.0 * blks_hit / NULLIF(blks_hit + blks_read, 0), 2) AS cache_hit_pct
FROM pg_stat_database
WHERE datname = current_database();
-- Expected output:
--  datname | blks_hit | blks_read | cache_hit_pct
-- ---------+----------+-----------+---------------
--  shop    |  1048320 |      2910 |         99.72


-- === SECTION 3: Change work_mem for THIS session only =======
-- SET changes a setting for your current session (not the whole server).
SET work_mem = '64MB';
-- Expected reply:
-- SET
-- Reset back to the default at any time:
RESET work_mem;
-- Expected reply:
-- RESET


-- === SECTION 4: DEBUGGING LAB - a sort that spills to disk ===
-- EXPLAIN ANALYZE runs the query and reports how it really behaved.
-- Watch the "Sort Method" line.
--
-- BEFORE (work_mem too small): the sort spills to a temp file.
--   EXPLAIN ANALYZE SELECT * FROM sales ORDER BY amount;
--   ...
--      Sort Method: external merge  Disk: 24576kB     <-- SPILLED (slow)
--   ...
--
-- FIX: give this session more sort memory, then re-run.
SET work_mem = '64MB';
--   EXPLAIN ANALYZE SELECT * FROM sales ORDER BY amount;
--   ...
--      Sort Method: quicksort  Memory: 20480kB        <-- stayed in RAM (fast)
--   ...
-- Lesson: "external merge ... Disk" = raise work_mem (for that workload).


-- === SECTION 5: Common mistakes & the truth (reference) =====
-- 'work_mem is a server total'        -> NO. Per operation, per backend; it MULTIPLIES.
-- 'Set shared_buffers near all of RAM' -> NO. Start ~25% of RAM; the OS also caches.
-- 'shared_buffers = work_mem'          -> NO. Shared cache vs private sort memory.
-- 'Chase a 100% hit ratio'             -> NO. A few misses are normal.


-- ============================================================
-- PRACTICE (5 tasks) - reading/thinking exercises for Class 7
-- ============================================================
-- 1. BASIC: In one sentence, shared_buffers vs work_mem?
-- 2. BASIC: Cache hit vs cache miss, in your own words.
-- 3. MEDIUM: A DB shows blks_hit = 990, blks_read = 10.
--            Compute the buffer hit ratio.
-- 4. MEDIUM: Why could SET work_mem = '1GB' server-wide be dangerous?
-- 5. CHALLENGE: Describe the full read path, step by step, when the
--            needed page is NOT yet in shared_buffers.


-- ============================================================
-- ANSWER KEY
-- ============================================================
-- 1. shared_buffers is one shared data-page cache used by ALL
--    backends; work_mem is PRIVATE memory one backend uses for a
--    single sort/hash operation.
-- 2. Cache hit = the page was already in shared_buffers (served from
--    memory, instant). Cache miss = it was not, so Postgres read it
--    from disk and copied it into the cache for next time.
-- 3. 990 / (990 + 10) = 990 / 1000 = 0.99 = 99.00%.
-- 4. work_mem is per operation per backend. With many concurrent
--    sorts/joins, 1GB is multiplied by every operation and can
--    exhaust RAM, causing out-of-memory errors and crashes.
-- 5. Backend needs page -> looks in shared_buffers -> MISS -> reads
--    the page from disk -> places a copy into shared_buffers ->
--    uses it. The next read of that page is now a fast HIT.
