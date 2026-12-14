-- =============================================
-- PostgreSQL Mastery: Transaction Isolation Levels
-- READ COMMITTED vs REPEATABLE READ vs SERIALIZABLE
-- Class 85 | Phase 7: Transactions, Concurrency & Locking
-- Tested on PostgreSQL 17
-- =============================================
-- Most demos need TWO psql windows: Session A and Session B.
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
-- The three levels you will use (least -> most strict):
--   READ COMMITTED  (default) : each statement sees latest SAVED data
--   REPEATABLE READ           : one frozen SNAPSHOT for the whole transaction
--   SERIALIZABLE              : transactions act as if run ONE AFTER ANOTHER
-- (READ UNCOMMITTED exists but Postgres treats it as READ COMMITTED.)
--
--  Level            | Dirty | Non-repeat | Phantom | Write-skew
--  READ COMMITTED   | block |   allow    |  allow  |   allow
--  REPEATABLE READ  | block |   block    |  block  |   allow
--  SERIALIZABLE     | block |   block    |  block  |   block
-- =====================================================


-- =====================================================
-- DEMO 1: REPEATABLE READ fixes the non-repeatable read
-- =====================================================
-- Session A:
-- [step 1]
BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT balance FROM accounts WHERE id = 1;   -- 1000.00  (snapshot taken here)

-- Session B (while A stays open):
-- [step 2]
UPDATE accounts SET balance = 500.00 WHERE id = 1;   -- UPDATE 1 (committed)

-- Session A (reads again from its frozen snapshot):
-- [step 3]
SELECT balance FROM accounts WHERE id = 1;   -- 1000.00  <- STILL 1000, fixed!
COMMIT;
SELECT balance FROM accounts WHERE id = 1;   -- 500.00  (snapshot is over)

-- Phantom reads are blocked the same way: a COUNT inside the RR transaction
-- will NOT change even if another session inserts + commits a matching row.


-- =====================================================
-- DEMO 2: the price of safety - a serialization error
-- (REPEATABLE READ, two writers on the SAME row)
-- =====================================================
-- First reset:
UPDATE accounts SET balance = 1000.00 WHERE id = 1;

-- Session A:
-- [step 1]
BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;   -- holds the row

-- Session B:
-- [step 2]
BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;   -- waits for A...

-- Session A:
-- [step 3]
COMMIT;

-- Session B now fails:
-- ERROR:  could not serialize access due to concurrent update
-- ROLLBACK
-- FIX: your application CATCHES this error and RETRIES the transaction.


-- =====================================================
-- DEMO 3: SERIALIZABLE stops write-skew
-- Rule: at least ONE doctor must stay on call.
-- =====================================================
DROP TABLE IF EXISTS doctors;
CREATE TABLE doctors (id int PRIMARY KEY, name text, on_call boolean NOT NULL);
INSERT INTO doctors VALUES (1,'Dr. Rao',true), (2,'Dr. Sen',true);

-- Session T1:
-- [step 1]
BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT count(*) FROM doctors WHERE on_call;   -- 2  (looks safe)

-- Session T2:
-- [step 2]
BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT count(*) FROM doctors WHERE on_call;   -- 2  (also looks safe)
UPDATE doctors SET on_call = false WHERE id = 2;
COMMIT;                                        -- T2 succeeds

-- Session T1:
-- [step 3]
UPDATE doctors SET on_call = false WHERE id = 1;
COMMIT;
-- ERROR:  could not serialize access due to read/write dependencies among transactions
-- DETAIL:  Reason code: Canceled on identification as a pivot, during write.
-- HINT:  The transaction might succeed if retried.
-- ROLLBACK
--
-- Result: Dr. Rao (id=1) is STILL on_call = true. The rule held!
SELECT * FROM doctors ORDER BY id;


-- =============================================
-- PRACTICE EXERCISES (use TWO windows)
-- =============================================

-- Exercise 1: REPEATABLE READ - read a row, have the other window update+commit,
--             read again, confirm your value did NOT change.

-- Exercise 2: Same as 1 but with COUNT(*) to confirm phantom reads are gone.

-- Exercise 3: Two REPEATABLE READ transactions update the SAME row ->
--             make the second one show "could not serialize access due to concurrent update".

-- Exercise 4: Build the doctors table and reproduce write-skew at SERIALIZABLE
--             until you see "...read/write dependencies among transactions".

-- Exercise 5 (CHALLENGE): In plain words, write your retry rule:
--             if you get a serialization error, what should the app do?
--             (Answer: roll back and run the whole transaction again.)

-- Cleanup (optional):
-- DROP TABLE accounts;
-- DROP TABLE doctors;
