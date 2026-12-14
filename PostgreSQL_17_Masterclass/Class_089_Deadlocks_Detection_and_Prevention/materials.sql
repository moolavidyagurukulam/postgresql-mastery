-- =============================================
-- PostgreSQL Mastery: Deadlocks
-- Why They Occur, Detection, and How to Prevent Them
-- Class 89 | Phase 7: Transactions, Concurrency & Locking
-- Tested on PostgreSQL 17
-- =============================================
-- Demos need TWO psql windows: Session A and Session B.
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
-- DEMO 1: CAUSE a deadlock (lock rows in OPPOSITE order)
-- =====================================================
-- Session A:                              | Session B:
-- [A1] BEGIN;                             | [B1] BEGIN;
-- [A2] UPDATE accounts                    | [B2] UPDATE accounts
--      SET balance=balance-100 WHERE id=1;|      SET balance=balance-100 WHERE id=2;
--      (A locks row 1)                    |      (B locks row 2)
-- [A3] UPDATE accounts                    |
--      SET balance=balance+100 WHERE id=2;|
--      -> A WAITS (B holds row 2)         | [B3] UPDATE accounts
--                                         |      SET balance=balance+100 WHERE id=1;
--                                         |      -> closes the loop
--
-- One session (the victim) gets:
--   ERROR:  deadlock detected
--   DETAIL:  Process 429 waits for ShareLock on transaction 863; blocked by process 437.
--   Process 437 waits for ShareLock on transaction 862; blocked by process 429.
--   HINT:  See server log for query details.
--   CONTEXT:  while updating tuple (0,2) in relation "accounts"
--   -> that session is ROLLED BACK. The OTHER session COMMITs normally.
--
-- Postgres detected the circle and broke it automatically (NOT a crash).


-- =====================================================
-- How detection works:
--   * A waiting transaction triggers a check after deadlock_timeout.
SHOW deadlock_timeout;   -- 1s (default)
--   * Postgres looks for a CIRCLE of waits, picks a VICTIM
--     (cheapest to undo), cancels + rolls it back, frees the rest.
-- =====================================================


-- =====================================================
-- DEMO 2: PREVENT it (lock rows in the SAME order)
-- Golden rule: always touch the LOWER id first.
-- =====================================================
UPDATE accounts SET balance=1000 WHERE id=1;
UPDATE accounts SET balance=500  WHERE id=2;

-- Session A:                              | Session B:
-- [A1] BEGIN;                             | [B1] BEGIN;
-- [A2] UPDATE accounts                    | [B2] UPDATE accounts
--      SET balance=balance-100 WHERE id=1;|      SET balance=balance-100 WHERE id=1;
--      (A locks row 1)                    |      -> B WAITS (normal line, no circle)
-- [A3] UPDATE accounts                    |
--      SET balance=balance+100 WHERE id=2;|
-- [A4] COMMIT;  (releases 1 and 2)        |
--                                         | -> B gets row 1, then:
--                                         | [B3] UPDATE accounts
--                                         |      SET balance=balance+100 WHERE id=2;
--                                         | [B4] COMMIT;
--
-- Result: BOTH COMMIT, 0 deadlocks. Just a short, normal wait.


-- =====================================================
-- HANDLING IN REAL LIFE
--   1. PREVENT: lock rows in a consistent order (lowest id first).
--   2. Keep transactions SHORT (locks held briefly).
--   3. CATCH the "deadlock detected" error and RETRY the transaction
--      (like a serialization error) - the retry almost always succeeds.
-- =====================================================


-- =============================================
-- PRACTICE EXERCISES (use TWO windows)
-- =============================================

-- Exercise 1: Set up an accounts table with two rows.
-- Exercise 2: Cause a deadlock (A: 1 then 2 ; B: 2 then 1) -> see "deadlock detected".
-- Exercise 3: Read the error -> which process was the victim, which survived?
-- Exercise 4: Prevent it -> both sessions update id=1 first, then id=2 -> both COMMIT.
-- Exercise 5 (CHALLENGE): SHOW deadlock_timeout; explain what a very high value would do.
--             (Answer: deadlocks would take longer to be detected and broken, so stuck
--              transactions would wait longer before one is cancelled.)

-- Cleanup (optional):
-- DROP TABLE accounts;
