-- =============================================================
-- PostgreSQL Mastery - Class 80
-- Reading Execution Plans: EXPLAIN and EXPLAIN (ANALYZE, BUFFERS)
-- Phase 6: Indexes, Query Planning & Performance Tuning
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE people (id int, last_name text, first_name text, city text);
INSERT INTO people
SELECT g, 'Last'||(g%2000), 'First'||(g%3000), (ARRAY['Pune','Delhi','Mumbai'])[1+g%3]
FROM generate_series(1,500000) g;
CREATE INDEX idx_people_name ON people(last_name, first_name);
ANALYZE people;

-- === SECTION 1: EXPLAIN = estimated plan (does NOT run the query) ===
EXPLAIN SELECT * FROM people WHERE last_name = 'Last100';
-- Line form: Node (cost=START..TOTAL rows=ESTIMATED width=BYTES/ROW)
--   cost   = estimated EFFORT in Postgres units (NOT seconds); lower = cheaper
--   rows   = estimated rows this step produces
--   width  = estimated bytes per row

-- === SECTION 2: EXPLAIN ANALYZE = runs it, reports REALITY ===
EXPLAIN ANALYZE SELECT * FROM people WHERE last_name = 'Last100';
-- adds: (actual time=START..TOTAL rows=ACTUAL loops=N)
--   compare ESTIMATED rows vs ACTUAL rows -> far apart means stale stats (run ANALYZE)
--   a step's true cost = actual time x loops

-- === SECTION 3: BUFFERS = the real I/O (pages from memory vs disk) ===
EXPLAIN (ANALYZE, BUFFERS, COSTS OFF, TIMING OFF)
  SELECT * FROM people WHERE last_name='Last100' AND first_name='First100';
-- Buffers: shared hit=84 read=3
--   buffer   = one 8KB page
--   hit      = found already in memory
--   read     = fetched from disk
-- Planning Time / Execution Time are real milliseconds.

-- === SECTION 4: read a plan INSIDE-OUT ===
-- A plan is a tree drawn with indentation + arrows. The MOST INDENTED steps run FIRST and
-- feed their rows UP to the step above, until the TOP line produces the final result.
-- Find the slow query by walking to the step with the biggest actual time / worst row estimate.

-- === SECTION 5: EXPLAIN ANALYZE on a WRITE - stay safe ===
BEGIN;
  EXPLAIN ANALYZE DELETE FROM people WHERE id = 1;   -- it REALLY deletes inside the txn...
ROLLBACK;                                             -- ...rolled back, so no data is lost

-- === SECTION 6: red flags to hunt for ===
-- 1) Seq Scan on a big table where you expected an index.
-- 2) estimated rows vs actual rows far apart -> stale stats -> ANALYZE.
-- 3) high loops on an inner step (time x loops dominates).
-- 4) an external / disk Sort (spilled out of work_mem).
-- 5) many "Buffers: ... read" (heavy disk I/O).

-- === SECTION 7: common mistakes ===
-- 1) treating cost as milliseconds -> it is estimate units; use ANALYZE for real time.
-- 2) trusting estimated rows -> verify against actual; if off, run ANALYZE.
-- 3) EXPLAIN ANALYZE on INSERT/UPDATE/DELETE changes data -> wrap in BEGIN ... ROLLBACK.
-- 4) reading top-down -> the real work is in the inner (most indented) steps.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. EXPLAIN -> cost, estimated rows, scan type.
-- 2. EXPLAIN ANALYZE -> estimated vs actual rows.
-- 3. add BUFFERS -> shared hit vs read.
-- 4. Seq Scan -> add an index -> confirm Index Scan + lower cost.
-- 5. CHALLENGE: EXPLAIN ANALYZE a join -> read inside-out -> which step took the most time?

-- ---------- SOLUTIONS ----------
CREATE TABLE a (id int, v int);
INSERT INTO a SELECT g, g%1000 FROM generate_series(1,300000) g;
ANALYZE a;
EXPLAIN SELECT * FROM a WHERE v = 42;                              -- 1: Seq Scan, cost, est rows
EXPLAIN ANALYZE SELECT * FROM a WHERE v = 42;                      -- 2: est vs actual rows
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM a WHERE v = 42;           -- 3: shared hit/read
CREATE INDEX idx_a_v ON a(v);
ANALYZE a;
EXPLAIN SELECT * FROM a WHERE v = 42;                              -- 4: now Index/Bitmap scan, lower cost
CREATE TABLE b (id int, a_id int);
INSERT INTO b SELECT g, 1+g%300000 FROM generate_series(1,300000) g;
ANALYZE b;
EXPLAIN ANALYZE SELECT a.v FROM a JOIN b ON b.a_id = a.id WHERE a.v < 10;  -- 5
-- 5: Read the join plan inside-out. The deepest scans run first and feed the join; the step with
--    the largest "actual time x loops" is the one to optimize (often the scan that returns the
--    most rows, or a join running many loops). That is your bottleneck.
