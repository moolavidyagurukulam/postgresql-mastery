-- =============================================
-- PostgreSQL Mastery: Transactions in Action
-- BEGIN, COMMIT, ROLLBACK, and SAVEPOINT
-- Class 83 | Phase 7: Transactions, Concurrency & Locking
-- Tested on PostgreSQL 17
-- =============================================
-- This file has all the commands from the class.
-- Follow along, or use it after watching to practice.
-- Database used in the video: p7c   (any database is fine)
-- =============================================


-- === SECTION 0: Setup - a tiny accounts table ===
-- We use a bank-style table because transfers are the
-- classic reason transactions exist.

CREATE TABLE accounts (
  id      int PRIMARY KEY,
  owner   text NOT NULL,
  balance numeric(12,2) NOT NULL CHECK (balance >= 0)   -- rule: never below zero
);

INSERT INTO accounts (id, owner, balance) VALUES
  (1, 'Asha', 1000.00),
  (2, 'Ravi',  500.00);

SELECT id, owner, balance FROM accounts ORDER BY id;
--  id | owner | balance
-- ----+-------+---------
--   1 | Asha  | 1000.00
--   2 | Ravi  |  500.00


-- === SECTION 1: BEGIN / COMMIT - a safe transfer ===
-- Move 200 from Asha to Ravi as ONE all-or-nothing unit.
-- Inside a transaction the psql prompt shows a star:  p7c=*#

BEGIN;
UPDATE accounts SET balance = balance - 200 WHERE id = 1;   -- UPDATE 1
UPDATE accounts SET balance = balance + 200 WHERE id = 2;   -- UPDATE 1
SELECT id, owner, balance FROM accounts ORDER BY id;
--   1 | Asha  |  800.00
--   2 | Ravi  |  700.00   <- not saved yet!
COMMIT;                                                      -- now it is permanent


-- === SECTION 2: ROLLBACK - the big undo button ===
-- Make a bad change, then throw the whole block away.
-- Start state: Asha 800, Ravi 700.

BEGIN;
UPDATE accounts SET balance = 0 WHERE id = 1;   -- oops!
SELECT id, owner, balance FROM accounts ORDER BY id;
--   1 | Asha  |    0.00
ROLLBACK;                                        -- undo everything since BEGIN
SELECT id, owner, balance FROM accounts ORDER BY id;
--   1 | Asha  |  800.00   <- back to normal


-- === SECTION 3: Auto-commit - no BEGIN needed ===
-- A lone command is wrapped in its own BEGIN...COMMIT
-- by Postgres automatically. The prompt has NO star.
-- Start state: Ravi 700.

UPDATE accounts SET balance = balance + 50 WHERE id = 2;   -- saved immediately
SELECT id, owner, balance FROM accounts WHERE id = 2;
--   2 | Ravi  |  750.00


-- === SECTION 4: SAVEPOINT - undo just one part ===
-- A savepoint is an undo point INSIDE a transaction,
-- like a checkpoint in a video game.
-- Start state: Asha 800, Ravi 750.

BEGIN;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;   -- Asha 700
SAVEPOINT sp1;
UPDATE accounts SET balance = balance + 100 WHERE id = 2;   -- Ravi 850 (mistake)
ROLLBACK TO SAVEPOINT sp1;                                   -- undo ONLY Ravi's change
SELECT id, owner, balance FROM accounts ORDER BY id;
--   1 | Asha  |  700.00   <- kept
--   2 | Ravi  |  750.00   <- undone
COMMIT;


-- === SECTION 5: Common mistakes (REAL errors) ===

-- Mistake 1: a command fails inside a transaction -> block is aborted
BEGIN;
SELECT * FROM no_such_table;
-- ERROR:  relation "no_such_table" does not exist
SELECT 1;
-- ERROR:  current transaction is aborted, commands ignored until end of transaction block
ROLLBACK;   -- FIX: end the broken block, then start again. (prompt was p7c=!#)

-- Mistake 2: breaking a rule (balance below zero) -> whole txn undone
BEGIN;
UPDATE accounts SET balance = balance - 999999 WHERE id = 1;
-- ERROR:  new row for relation "accounts" violates check constraint "accounts_balance_check"
-- DETAIL:  Failing row contains (1, Asha, -999299.00).
ROLLBACK;

-- Mistake 3: forgetting to COMMIT
--   If you change data and never COMMIT, your work is NOT saved
--   and you may block other users. Always end with COMMIT or ROLLBACK.


-- =============================================
-- PRACTICE EXERCISES (answers are just the commands above)
-- =============================================

-- Exercise 1 (BASIC): Create your own accounts table with 2 people and balances.

-- Exercise 2 (BASIC): BEGIN, move 50 from one person to the other, COMMIT,
--                     then SELECT to see the new balances.

-- Exercise 3 (MEDIUM): BEGIN, make a wrong change, ROLLBACK,
--                      then SELECT to confirm the data went back.

-- Exercise 4 (MEDIUM): BEGIN, make a change, set a SAVEPOINT, make a second change,
--                      ROLLBACK TO the savepoint, COMMIT. Only the first change stays.

-- Exercise 5 (CHALLENGE): BEGIN, run a command with a wrong table name,
--                         read the "transaction is aborted" error,
--                         recover with ROLLBACK, then redo it correctly.

-- Cleanup (optional):
-- DROP TABLE accounts;
