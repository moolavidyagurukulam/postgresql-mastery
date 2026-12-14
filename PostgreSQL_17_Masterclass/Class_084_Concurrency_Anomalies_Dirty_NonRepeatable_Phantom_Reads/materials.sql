-- =============================================
-- PostgreSQL Mastery: Concurrency Anomalies
-- Dirty Reads, Non-Repeatable Reads, Phantom Reads
-- Class 84 | Phase 7: Transactions, Concurrency & Locking
-- Tested on PostgreSQL 17
-- =============================================
-- IMPORTANT: these demos need TWO psql windows open at once.
-- We call them Session A and Session B.
-- Open both connected to the same database (p7c in the video).
-- Run the lines in the time order shown by the "-- [step N]" labels.
-- =============================================


-- === SETUP (run once, in either window) ===
DROP TABLE IF EXISTS accounts;
CREATE TABLE accounts (
  id      int PRIMARY KEY,
  owner   text NOT NULL,
  balance numeric(12,2) NOT NULL CHECK (balance >= 0)
);
INSERT INTO accounts VALUES (1,'Asha',1000.00), (2,'Ravi',500.00);

-- Check the isolation level you are running (both sessions):
SHOW transaction_isolation;          -- default: read committed
SHOW default_transaction_isolation;  -- read committed


-- =====================================================
-- DEMO 1: DIRTY READ  ->  PostgreSQL PREVENTS this
-- (reading data that was never saved)
-- =====================================================
-- Session A:
-- [step 1]
BEGIN;
UPDATE accounts SET balance = 9999.00 WHERE id = 1;   -- UPDATE 1  (NOT committed)

-- Session B (while A is still open):
-- [step 2]
SELECT balance FROM accounts WHERE id = 1;
--  balance
-- ---------
--  1000.00    <- OLD saved value, NOT 9999. No dirty read!

-- Session A:
-- [step 3]
ROLLBACK;   -- A's change never existed


-- =====================================================
-- DEMO 2: NON-REPEATABLE READ  ->  POSSIBLE by default
-- (same row read twice gives different values)
-- =====================================================
-- First make sure Asha is 1000 again:
UPDATE accounts SET balance = 1000.00 WHERE id = 1;

-- Session A:
-- [step 1]
BEGIN;
SELECT balance FROM accounts WHERE id = 1;   -- balance = 1000.00

-- Session B (commits a change while A stays open):
-- [step 2]
UPDATE accounts SET balance = 500.00 WHERE id = 1;   -- UPDATE 1 (auto-committed)

-- Session A (same read, same transaction):
-- [step 3]
SELECT balance FROM accounts WHERE id = 1;   -- balance = 500.00  <- DIFFERENT!
COMMIT;


-- =====================================================
-- DEMO 3: PHANTOM READ  ->  POSSIBLE by default
-- (same search run twice; a NEW row appears)
-- =====================================================
-- Session A:
-- [step 1]
BEGIN;
SELECT count(*) FROM accounts WHERE balance >= 600;   -- count = 1 (only Asha)

-- Session B (adds a matching row and commits):
-- [step 2]
INSERT INTO accounts VALUES (3,'Meera',900.00);   -- INSERT 0 1

-- Session A (same search again):
-- [step 3]
SELECT count(*) FROM accounts WHERE balance >= 600;   -- count = 2  <- a PHANTOM row!
COMMIT;


-- =====================================================
-- WHAT WE LEARNED
-- =====================================================
--  Dirty read          -> read UNSAVED data     -> NEVER happens in Postgres
--  Non-repeatable read -> a row's VALUE changes -> possible at default level
--  Phantom read        -> a NEW row appears     -> possible at default level
--  Fix for the last two = isolation levels (next class).

-- Note: Postgres accepts "READ UNCOMMITTED" but still behaves as READ COMMITTED,
-- so even then dirty reads do NOT happen:
BEGIN TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SHOW transaction_isolation;   -- reports read uncommitted, but behaves as read committed
COMMIT;


-- =============================================
-- PRACTICE EXERCISES (use TWO windows: Session A and Session B)
-- =============================================

-- Exercise 1 (BASIC): In both sessions run SHOW transaction_isolation;

-- Exercise 2 (BASIC): Recreate DEMO 1. Confirm Session B sees the OLD value
--                     while Session A's change is uncommitted.

-- Exercise 3 (MEDIUM): Recreate DEMO 2. Watch the value change between
--                      Session A's two reads.

-- Exercise 4 (MEDIUM): Recreate DEMO 3. Watch a new row appear in
--                      Session A's second count.

-- Exercise 5 (CHALLENGE): Write down which ONE anomaly Postgres prevented
--                         for you, and which TWO still need isolation levels.

-- Cleanup (optional):
-- DROP TABLE accounts;
