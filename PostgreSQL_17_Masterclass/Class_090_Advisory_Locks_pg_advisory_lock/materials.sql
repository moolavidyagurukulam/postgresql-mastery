-- =============================================
-- PostgreSQL Mastery: Advisory Locks
-- pg_advisory_lock for Application Coordination
-- Class 90 | Phase 7: Transactions, Concurrency & Locking
-- Tested on PostgreSQL 17
-- =============================================
-- Some demos need TWO psql windows: Session A and Session B.
-- Advisory locks need no table - they lock a NUMBER (a key) you choose.
-- =============================================


-- =====================================================
-- The functions:
--   pg_advisory_lock(key)        -> SESSION lock (held until unlock or disconnect)
--   pg_advisory_unlock(key)      -> release a session lock
--   pg_advisory_xact_lock(key)   -> TRANSACTION lock (auto-released at COMMIT/ROLLBACK)
--   pg_try_advisory_lock(key)    -> try WITHOUT waiting -> returns true/false
--   pg_advisory_unlock_all()     -> release all session advisory locks you hold
-- key is a bigint (or two int4 keys). YOU decide what each number means.
-- =====================================================


-- =====================================================
-- DEMO 1: session lock + try from another session
-- =====================================================
-- Session A:
-- [A1]
SELECT pg_advisory_lock(42);        -- A now holds key 42

-- Session B:
-- [B1]
SELECT pg_try_advisory_lock(42);    -- f  (false: A holds it; no waiting)

-- Session A:
-- [A2]
SELECT pg_advisory_unlock(42);      -- release key 42

-- Session B:
-- [B2]
SELECT pg_try_advisory_lock(42);    -- t  (true: B got it now)
SELECT pg_advisory_unlock(42);      -- clean up


-- =====================================================
-- DEMO 2: see advisory locks in pg_locks
-- =====================================================
-- While a session holds pg_advisory_lock(42), another session runs:
SELECT locktype, objid, mode, granted
  FROM pg_locks WHERE locktype = 'advisory';
--  locktype | objid |     mode      | granted
-- ----------+-------+---------------+---------
--  advisory |    42 | ExclusiveLock | t


-- =====================================================
-- DEMO 3: transaction advisory lock auto-releases at COMMIT
-- =====================================================
BEGIN;
SELECT pg_advisory_xact_lock(100);
SELECT count(*) AS held_during_txn
  FROM pg_locks WHERE locktype='advisory' AND objid=100;   -- 1
COMMIT;
SELECT count(*) AS held_after_commit
  FROM pg_locks WHERE locktype='advisory' AND objid=100;    -- 0  (auto-released!)


-- =====================================================
-- DEMO 4: the SINGLE-RUNNER pattern (only one server runs a job)
-- Each server runs this; exactly ONE gets the lock and runs the job.
-- =====================================================
-- Pseudo-code around real calls:
--   IF pg_try_advisory_lock(99) THEN         -- try, do not wait
--       -- I am the one winner
--       ... run the nightly report ...
--       PERFORM pg_advisory_unlock(99);
--   ELSE
--       -- someone else is running it -> skip
--   END IF;
--
-- 5 servers call pg_try_advisory_lock(99):
--   -> 1 gets TRUE (runs the job), 4 get FALSE (skip). Job runs exactly once.


-- =====================================================
-- WHEN TO USE (and NOT use)
--   USE for: run a job on ONE server, one-at-a-time code section,
--            leader election, rate-limiting a shared resource
--            (anywhere there is NO natural row to lock).
--   DO NOT use to protect row/table DATA - advisory locks do NOT block edits.
--            Use normal row/table locks (Postgres takes those automatically).
-- Tips: prefer pg_advisory_xact_lock (nothing to forget); plan your key numbers
--       like table names; pg_try_advisory_lock never waits - handle the FALSE.
-- =====================================================


-- =============================================
-- PRACTICE EXERCISES (use TWO windows)
-- =============================================

-- Exercise 1: A: pg_advisory_lock(42) -> B: pg_try_advisory_lock(42) = false.
-- Exercise 2: A: pg_advisory_unlock(42) -> B: try again = true.
-- Exercise 3: View your advisory lock in pg_locks (locktype = 'advisory').
-- Exercise 4: Use pg_advisory_xact_lock inside BEGIN/COMMIT; confirm via pg_locks
--             that it disappears after COMMIT (no manual unlock).
-- Exercise 5 (CHALLENGE): Write the single-runner logic with pg_try_advisory_lock
--             so only one of many servers runs a nightly job.

-- Cleanup:
-- SELECT pg_advisory_unlock_all();
