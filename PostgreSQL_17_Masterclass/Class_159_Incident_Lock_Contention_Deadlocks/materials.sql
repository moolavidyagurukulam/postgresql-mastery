-- ============================================================
-- PostgreSQL Mastery  |  Class 159: Incident — Lock Contention & Deadlocks
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 14 — Capstone Projects & Graduation
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 003 ================================================

-- Find blocking and blocked queries:
practice=# SELECT
blocked.pid AS blocked_pid,
blocked.query AS blocked_query,
blocking.pid AS blocking_pid,
blocking.query AS blocking_query,
now() - blocking.query_start AS blocking_duration
FROM pg_catalog.pg_locks bl
JOIN pg_stat_activity blocked
ON bl.pid = blocked.pid
JOIN pg_catalog.pg_locks kl
ON bl.locktype = kl.locktype
AND bl.relation = kl.relation
AND bl.pid != kl.pid
JOIN pg_stat_activity blocking
ON kl.pid = blocking.pid
WHERE NOT bl.granted;
blocked_pid | blocked_query       | blocking_pid | blocking_query     | blocking_duration
-------------+---------------------+--------------+--------------------+------------------
12345 | UPDATE orders SET.. |        12300 | UPDATE orders SET..| 00:05:23
12346 | DELETE FROM orders...|        12300 | UPDATE orders SET..| 00:05:23
-- Quick view: who is waiting?
practice=# SELECT pid, state, wait_event_type,
wait_event, left(query, 50)
FROM pg_stat_activity
WHERE wait_event_type = 'Lock';


-- === Scene 004 ================================================

-- Option 1: Cancel the blocking query:
practice=# SELECT pg_cancel_backend(12300);
t
-- Query cancelled, transaction still open
-- If the app retries or commits, lock releases
-- Option 2: Terminate (if cancel doesn't work):
practice=# SELECT pg_terminate_backend(12300);
t
-- Connection dropped, all locks released
-- Blocked queries can proceed!
-- Verify locks cleared:
practice=# SELECT count(*)
FROM pg_stat_activity
WHERE wait_event_type = 'Lock';
0  ✓ No more waiting queries
-- Set lock timeout to auto-fail:
practice=# SET lock_timeout = '5s';
-- Queries that can't get a lock in 5s
-- will error instead of waiting forever
-- Set idle_in_transaction timeout:
practice=# ALTER SYSTEM SET
idle_in_transaction_session_timeout = '10min';
-- Auto-terminate idle transactions


-- === Scene 005 ================================================

-- Deadlock scenario:
-- Session A:                    Session B:
-- BEGIN;                        BEGIN;
-- UPDATE t SET x=1 WHERE id=1;  UPDATE t SET x=2 WHERE id=2;
-- (holds lock on row 1)         (holds lock on row 2)
-- UPDATE t SET x=1 WHERE id=2;  UPDATE t SET x=2 WHERE id=1;
-- (waits for row 2...)          (waits for row 1...)
-- DEADLOCK!
-- Postgres detects it (~1 second):
-- ERROR: deadlock detected
-- DETAIL: Process 12345 waits for ShareLock
--   on transaction 54321; blocked by process 12346.
-- Process 12346 waits for ShareLock
--   on transaction 54320; blocked by process 12345.
-- HINT: See server log for query details.
-- Check deadlock_timeout:
practice=# SHOW deadlock_timeout;
1s  (default: checks every 1 second)
-- Check logs for deadlocks:
$ grep -i deadlock /var/log/postgresql/*.log


-- === Scene 006 ================================================

-- Advisory lock: prevent concurrent cleanup jobs:
-- Job 1 starts:
practice=# SELECT pg_try_advisory_lock(12345);
pg_try_advisory_lock
----------------------
t                       ← got the lock!
(1 row)
-- ... runs cleanup ...
-- Job 2 tries at the same time:
practice=# SELECT pg_try_advisory_lock(12345);
pg_try_advisory_lock
----------------------
f                       ← someone else has it, skip!
(1 row)
-- Job 2 exits without running.
-- Job 1 finishes and releases:
practice=# SELECT pg_advisory_unlock(12345);
pg_advisory_unlock
--------------------
t
(1 row)
-- See all advisory locks:
practice=# SELECT pid, classid, objid, granted
FROM pg_locks
WHERE locktype = 'advisory';
pid  | classid | objid | granted
-------+---------+-------+---------
14523 |       0 | 12345 | t
(1 row)
-- Session-level vs transaction-level:
-- pg_advisory_lock(id)       = session level (manual unlock)
-- pg_advisory_xact_lock(id)  = auto-released at COMMIT/ROLLBACK


-- === Scene 009 ================================================

-- Set lock timeout for this session:
practice=# SET lock_timeout = '5s';
SET
-- Now DDL waits at most 5 seconds:
practice=# ALTER TABLE orders ADD COLUMN notes text;
ERROR:  canceling statement due to lock timeout
-- Table was locked by another query. Instead of waiting forever,
-- we got an error in 5 seconds.
-- Set globally (all sessions):
-- In postgresql.conf:
lock_timeout = '10s'       # 10 seconds for general queries
statement_timeout = '300s' # 5 minutes for overall query time
-- Per-role for specific applications:
practice=# ALTER ROLE web_app SET lock_timeout = '3s';
practice=# ALTER ROLE batch_job SET lock_timeout = '30s';
practice=# ALTER ROLE admin_user SET lock_timeout = '60s';
-- Check current settings:
practice=# SELECT rolname,
(SELECT option_value FROM pg_options_to_table(rolconfig)
WHERE option_name = 'lock_timeout') AS lock_timeout
FROM pg_roles
WHERE rolconfig IS NOT NULL;
rolname   | lock_timeout
------------+--------------
web_app    | 3s
batch_job  | 30s
admin_user | 60s
(3 rows)
