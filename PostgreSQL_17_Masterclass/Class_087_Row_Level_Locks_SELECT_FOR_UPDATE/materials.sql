-- =============================================
-- PostgreSQL Mastery: Row-Level Locks
-- SELECT ... FOR UPDATE and SELECT ... FOR SHARE
-- Class 87 | Phase 7: Transactions, Concurrency & Locking
-- Tested on PostgreSQL 17
-- =============================================
-- Most demos need TWO (or three) psql windows: Session A and Session B.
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
-- DEMO 1: the LOST UPDATE bug (no row lock)
-- Both read 1000, both write 1100 -> final 1100 (one +100 lost)
-- =====================================================
-- Reset:
UPDATE accounts SET balance = 1000.00 WHERE id = 1;

-- Session A:                         | Session B:
-- [A1] BEGIN;                        | [B1] BEGIN;
-- [A2] SELECT balance                | [B2] SELECT balance
--      FROM accounts WHERE id=1;     |      FROM accounts WHERE id=1;
--      -> 1000                       |      -> 1000
-- [A3] UPDATE accounts               |
--      SET balance=1100 WHERE id=1;  |
-- [A4] COMMIT;                       | [B3] UPDATE accounts
--                                    |      SET balance=1100 WHERE id=1;
--                                    | [B4] COMMIT;
-- Final:
SELECT balance FROM accounts WHERE id = 1;   -- 1100.00  <- WRONG, should be 1200!


-- =====================================================
-- DEMO 2: the FIX - SELECT ... FOR UPDATE
-- B waits, reads the FRESH value, result is correct 1200
-- =====================================================
UPDATE accounts SET balance = 1000.00 WHERE id = 1;

-- Session A:                                 | Session B:
-- [A1] BEGIN;                                | [B1] BEGIN;
-- [A2] SELECT balance FROM accounts          |
--      WHERE id=1 FOR UPDATE;  -> 1000       |
--      (row is now locked)                   | [B2] SELECT balance FROM accounts
--                                            |      WHERE id=1 FOR UPDATE;
--                                            |      ...WAITS for A...
-- [A3] UPDATE accounts                       |
--      SET balance=1100 WHERE id=1;          |
-- [A4] COMMIT;  (lock released)              |
--                                            |      -> now reads FRESH 1100
--                                            | [B3] UPDATE accounts
--                                            |      SET balance=balance+100 WHERE id=1;
--                                            | [B4] COMMIT;
-- Final:
SELECT balance FROM accounts WHERE id = 1;   -- 1200.00  <- CORRECT!


-- =====================================================
-- DEMO 3: only the SAME row waits
-- =====================================================
-- TEST 1 (same row -> waits):
-- Session A:  BEGIN; SELECT balance FROM accounts WHERE id=1 FOR UPDATE;  (hold)
-- Session B:  \timing on
--             BEGIN; SELECT balance FROM accounts WHERE id=1 FOR UPDATE; COMMIT;
--             -> waits ~2 s (e.g. Time: 2019 ms)
-- Session A:  COMMIT;

-- TEST 2 (different row -> no wait):
-- Session A:  BEGIN; SELECT balance FROM accounts WHERE id=1 FOR UPDATE;  (hold)
-- Session B:  BEGIN; SELECT balance FROM accounts WHERE id=2 FOR UPDATE; COMMIT;
--             -> instant (e.g. Time: 0.7 ms)
-- Plain read is never blocked:
-- Session B:  SELECT balance FROM accounts WHERE id=1;   -> instant


-- =====================================================
-- DEMO 4: FOR SHARE (gentle) - many coexist, UPDATE waits
-- =====================================================
-- Session A:  BEGIN; SELECT balance FROM accounts WHERE id=1 FOR SHARE;  (hold)
-- Session B:  BEGIN; SELECT balance FROM accounts WHERE id=1 FOR SHARE; COMMIT;
--             -> instant (two FOR SHARE coexist on the same row)
-- Session C:  UPDATE accounts SET balance=balance+1 WHERE id=1;
--             -> WAITS until A releases (e.g. Time: ~1400 ms)
-- Session A:  COMMIT;


-- =====================================================
-- WHEN TO USE WHICH
--   FOR UPDATE : you WILL change the row (read -> decide -> write back)
--   FOR SHARE  : the row must stay the same while you read, but you won't change it
--   single UPDATE ... SET x = x + 1  : already safe, locks itself, no FOR UPDATE needed
-- =====================================================


-- =============================================
-- PRACTICE EXERCISES (use TWO or THREE windows)
-- =============================================

-- Exercise 1: Recreate the LOST UPDATE (Demo 1) -> confirm final is 1100 (wrong).
-- Exercise 2: Add FOR UPDATE to each first read (Demo 2) -> final is 1200 (right).
-- Exercise 3: Same row FOR UPDATE in both sessions -> time how long B waits.
-- Exercise 4: Different row in B -> confirm it does NOT wait.
-- Exercise 5 (CHALLENGE): Two FOR SHARE on the same row coexist;
--             a 3rd session's UPDATE waits for them.

-- Cleanup (optional):
-- DROP TABLE accounts;
