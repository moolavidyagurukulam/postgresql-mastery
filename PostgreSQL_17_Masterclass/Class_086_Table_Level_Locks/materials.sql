-- =============================================
-- PostgreSQL Mastery: Table-Level Locks
-- From ACCESS SHARE to ACCESS EXCLUSIVE (what blocks what)
-- Class 86 | Phase 7: Transactions, Concurrency & Locking
-- Tested on PostgreSQL 17
-- =============================================
-- Some demos need TWO (or three) psql windows.
-- Run lines in the time order shown by the "-- [step N]" labels.
-- =============================================


-- === SETUP (run once) ===
DROP TABLE IF EXISTS accounts;
CREATE TABLE accounts (
  id      int PRIMARY KEY,
  owner   text NOT NULL,
  balance numeric(12,2) NOT NULL CHECK (balance >= 0)
);
INSERT INTO accounts VALUES (1,'Asha',1000.00), (2,'Ravi',500.00);


-- =====================================================
-- THE LOCK LADDER (gentle -> strong), verified names:
--   ACCESS SHARE      <- SELECT                       (gentlest)
--   ROW EXCLUSIVE     <- INSERT / UPDATE / DELETE
--   SHARE             <- CREATE INDEX                 (pauses writes)
--   ACCESS EXCLUSIVE  <- ALTER / DROP / TRUNCATE / LOCK (STRONGEST)
--
-- Rule: reads never block reads. Only ACCESS EXCLUSIVE blocks a plain SELECT.
-- A lock is released only at COMMIT or ROLLBACK.
-- =====================================================


-- =====================================================
-- DEMO 1: see which lock each statement takes
-- =====================================================
BEGIN;
SELECT * FROM accounts;                        -- takes ACCESS SHARE
UPDATE accounts SET balance = balance WHERE id = 1;  -- takes ROW EXCLUSIVE
SELECT mode, granted FROM pg_locks
  WHERE relation = 'accounts'::regclass ORDER BY mode;
--        mode       | granted
-- ------------------+---------
--  AccessShareLock  | t
--  RowExclusiveLock | t
COMMIT;

-- Schema-change lock modes (each rolled back so nothing really changes):
BEGIN; CREATE INDEX idx_tmp ON accounts(owner);
  SELECT mode FROM pg_locks WHERE relation='accounts'::regclass;  -- ShareLock
ROLLBACK;
BEGIN; ALTER TABLE accounts ADD COLUMN note text;
  SELECT mode FROM pg_locks WHERE relation='accounts'::regclass;  -- AccessExclusiveLock
ROLLBACK;
-- TRUNCATE also takes AccessExclusiveLock.


-- =====================================================
-- DEMO 2: ACCESS EXCLUSIVE freezes even a plain SELECT
-- =====================================================
-- Session A:
-- [step 1]
BEGIN;
LOCK TABLE accounts IN ACCESS EXCLUSIVE MODE;   -- the strongest lock (what ALTER takes)

-- Session B (a harmless read):
-- [step 2]
\timing on
SELECT count(*) FROM accounts;   -- ...FREEZES... waits for A

-- Session A:
-- [step 3]
COMMIT;                          -- lock released

-- Session B instantly returns:
--  count = 2
--  Time: 2165.701 ms   <- it waited ~2.1 seconds


-- =====================================================
-- DEMO 3: diagnose the freeze with pg_locks (3rd window)
-- =====================================================
-- While Session A holds the lock and Session B's SELECT is waiting,
-- run this in a THIRD session:
SELECT l.pid, l.mode, l.granted
  FROM pg_locks l
  JOIN pg_class c ON c.oid = l.relation
  WHERE c.relname = 'accounts'
  ORDER BY l.granted DESC;
--  pid | mode                | granted
-- -----+---------------------+---------
--  902 | AccessExclusiveLock | t        <- the HOLDER (Session A, LOCK TABLE)
--  903 | AccessShareLock     | f        <- the WAITER (Session B's SELECT)
--
-- granted = f  means WAITING. To fix a freeze, deal with the HOLDER (granted=t),
-- not the victim. You can see the holder's pid and, if needed,
-- end it with:  SELECT pg_terminate_backend(<holder_pid>);  (use with care)


-- =============================================
-- PRACTICE EXERCISES (use TWO or THREE windows)
-- =============================================

-- Exercise 1: Run a SELECT and an UPDATE in one transaction, then read
--             the lock modes they took from pg_locks.

-- Exercise 2: Session A: LOCK TABLE ... IN ACCESS EXCLUSIVE MODE (hold it).
--             Session B: SELECT -> watch it freeze.

-- Exercise 3: Session A: COMMIT -> watch Session B unblock instantly.

-- Exercise 4: While A holds + B waits, use a 3rd window to find the
--             waiting row in pg_locks (granted = f).

-- Exercise 5 (CHALLENGE): In plain words, write the safe way to run an
--             ALTER TABLE on a busy production table.
--             (Answer: off-peak, in a tiny/fast transaction so the
--              ACCESS EXCLUSIVE lock is held for the shortest time.)

-- Cleanup (optional):
-- DROP TABLE accounts;
