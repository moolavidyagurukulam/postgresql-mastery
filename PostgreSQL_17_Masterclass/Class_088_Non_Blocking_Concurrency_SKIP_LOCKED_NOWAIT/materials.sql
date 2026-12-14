-- =============================================
-- PostgreSQL Mastery: Non-Blocking Concurrency
-- SKIP LOCKED and NOWAIT for Job Queues
-- Class 88 | Phase 7: Transactions, Concurrency & Locking
-- Tested on PostgreSQL 17
-- =============================================
-- Demos need TWO psql windows: Session A and Session B.
-- Run lines in the time order shown by the "-- [step N]" labels.
-- =============================================


-- === SETUP (run once) ===
DROP TABLE IF EXISTS jobs;
CREATE TABLE jobs (
  id     int PRIMARY KEY,
  task   text NOT NULL,
  status text NOT NULL DEFAULT 'pending'
);
INSERT INTO jobs VALUES
  (1,'resize image','pending'),
  (2,'send email','pending'),
  (3,'make report','pending');


-- =====================================================
-- The two non-blocking options added to FOR UPDATE:
--   NOWAIT       -> row locked? FAIL instantly with an error
--   SKIP LOCKED  -> row locked? SKIP it, return only the free rows
-- Both still lock the rows they DO return.
-- =====================================================


-- =====================================================
-- DEMO 1: NOWAIT - fail fast instead of waiting
-- =====================================================
-- Session A:
-- [A1]
BEGIN;
SELECT id FROM jobs WHERE id = 1 FOR UPDATE;   -- holds job 1

-- Session B:
-- [B1]
SELECT id FROM jobs WHERE id = 1 FOR UPDATE NOWAIT;
-- ERROR:  could not obtain lock on row in relation "jobs"
--   -> no waiting. Your code catches this and moves on.

-- Session A:
-- [A2]
ROLLBACK;


-- =====================================================
-- DEMO 2: SKIP LOCKED - step around the busy row
-- =====================================================
-- Session A:
-- [A1]
BEGIN;
SELECT id FROM jobs WHERE id = 1 FOR UPDATE;   -- holds job 1

-- Session B:
-- [B1]
SELECT id, task FROM jobs ORDER BY id FOR UPDATE SKIP LOCKED;
--  id |    task
-- ----+-------------
--   2 | send email
--   3 | make report
--   -> job 1 is SKIPPED (no error, no waiting)

-- Session A:
-- [A2]
ROLLBACK;


-- =====================================================
-- DEMO 3: the JOB QUEUE pattern (the real-world use)
-- Each worker runs the SAME query and grabs a DIFFERENT free job.
-- =====================================================
-- The one query every worker runs:
--   SELECT id, task FROM jobs
--   WHERE status = 'pending'
--   ORDER BY id
--   FOR UPDATE SKIP LOCKED
--   LIMIT 1;
--
-- Worker A (at the same moment)        | Worker B
-- [A1] BEGIN;                          | [B1] BEGIN;
-- [A2] <queue query> -> job 1          | [B2] <queue query> -> job 2 (skips locked 1)
-- [A3] UPDATE jobs SET status='done'   | [B3] UPDATE jobs SET status='done'
--        WHERE id = 1;                 |        WHERE id = 2;
-- [A4] COMMIT;                         | [B4] COMMIT;
--
-- Result: two workers, two different jobs, no waiting, no collisions.
-- Add 10 or 100 workers and each simply takes the next free job.


-- =====================================================
-- WHEN TO USE WHICH
--   NOWAIT      : you want ONE specific row; if busy, fail now (e.g. "record busy, try again").
--   SKIP LOCKED : you want ANY free row from a pile; job queues, email outbox, payments.
-- Safe-use tips for SKIP LOCKED queues:
--   * add ORDER BY  (take jobs in a sensible order)
--   * add LIMIT     (small batch per worker)
--   * after done -> UPDATE status + COMMIT  (so it is not taken again)
--   * SKIP LOCKED can return ZERO rows -> handle "no work right now".
-- =====================================================


-- =============================================
-- PRACTICE EXERCISES (use TWO windows)
-- =============================================

-- Exercise 1: Create a jobs table with 3 pending rows.
-- Exercise 2: A holds job 1 -> B: FOR UPDATE NOWAIT on job 1 -> see the instant error.
-- Exercise 3: A holds job 1 -> B: FOR UPDATE SKIP LOCKED -> gets only jobs 2 and 3.
-- Exercise 4: Run the queue query (SKIP LOCKED LIMIT 1) in two sessions at once ->
--             confirm they grab DIFFERENT jobs.
-- Exercise 5 (CHALLENGE): After grabbing a job, UPDATE its status to 'done' and COMMIT;
--             prove the same job is never taken twice.

-- Cleanup (optional):
-- DROP TABLE jobs;
