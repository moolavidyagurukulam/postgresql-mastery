-- =============================================================
-- PostgreSQL Mastery - Class 81
-- Join Strategies: Nested Loop, Hash Join, and Merge Join
-- Phase 6: Indexes, Query Planning & Performance Tuning
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup: two tables with a join column
CREATE TABLE cust (id int PRIMARY KEY, name text);
CREATE TABLE ord  (id int PRIMARY KEY, cust_id int, amount int);
INSERT INTO cust SELECT g, 'C'||g        FROM generate_series(1,100000) g;
INSERT INTO ord  SELECT g, 1+g%100000, g%1000 FROM generate_series(1,100000) g;
ANALYZE cust; ANALYZE ord;

-- === SECTION 1: HASH JOIN - two big tables, no index to exploit ===
EXPLAIN (COSTS OFF) SELECT c.name, o.amount FROM cust c JOIN ord o ON o.cust_id = c.id;
-- -> Hash Join: build a hash of the smaller side (cust), probe it with the bigger side (ord).
--    Each table is read ONCE. Needs work_mem to hold the hash.

-- === SECTION 2: NESTED LOOP - tiny outer side + indexed inner ===
EXPLAIN (COSTS OFF)
  SELECT c.name, o.amount FROM cust c JOIN ord o ON o.cust_id = c.id WHERE c.id = 42;
-- -> Nested Loop: one outer row (c.id=42 via cust_pkey), then look up its orders.
--    Great when the outer side is small AND the inner is indexed.

-- === SECTION 3: MERGE JOIN - zipper two SORTED inputs (forced for learning) ===
SET enable_hashjoin = off;   -- LEARNING TRICK ONLY (never in production)
SET enable_nestloop = off;
EXPLAIN (COSTS OFF) SELECT c.id FROM cust c JOIN ord o ON o.cust_id = c.id;
-- -> Merge Join: cust comes pre-sorted (Index Only Scan on the pkey); ord gets a Sort first;
--    then the two sorted streams are walked together like a zipper.
RESET enable_hashjoin;
RESET enable_nestloop;

-- === SECTION 4: which join when (concept) ===
-- Nested Loop : small outer + indexed inner  (e.g. one customer's orders)
-- Hash Join   : both big, no sorted order/index (the big-join default; needs memory)
-- Merge Join  : both inputs already sorted on the join column (very large sorted data)
-- The PLANNER chooses, using statistics. You supply good indexes + fresh ANALYZE.

-- === SECTION 5: common mistakes ===
-- 1) "Nested Loop = bad" -> it is great with a small outer + indexed inner; bad only with a big outer.
-- 2) "Hash Join is free" -> it needs work_mem; too small -> spills to disk -> slower.
-- 3) stale stats -> the planner misjudges sizes -> wrong join -> ANALYZE after big changes.
-- 4) enable_*=off is for LEARNING/testing only, not production.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. two tables with a join column + ANALYZE.
-- 2. join both full tables -> identify the method (Hash Join).
-- 3. filter to one row on one side -> switches to Nested Loop.
-- 4. index the join columns -> note how the inner side is reached.
-- 5. CHALLENGE: enable_hashjoin/nestloop=off -> describe the Merge Join + why a Sort appears.

-- ---------- SOLUTIONS ----------
CREATE TABLE a (id int PRIMARY KEY, label text);
CREATE TABLE b (id int PRIMARY KEY, a_id int, qty int);
INSERT INTO a SELECT g, 'A'||g        FROM generate_series(1,80000) g;
INSERT INTO b SELECT g, 1+g%80000, g%50 FROM generate_series(1,80000) g;
ANALYZE a; ANALYZE b;
EXPLAIN (COSTS OFF) SELECT a.label, b.qty FROM a JOIN b ON b.a_id = a.id;            -- 2: Hash Join
EXPLAIN (COSTS OFF) SELECT a.label, b.qty FROM a JOIN b ON b.a_id = a.id WHERE a.id=7;-- 3: Nested Loop
CREATE INDEX idx_b_aid ON b(a_id);                                                    -- 4
ANALYZE b;
EXPLAIN (COSTS OFF) SELECT a.label, b.qty FROM a JOIN b ON b.a_id = a.id WHERE a.id=7;-- 4: inner via index
SET enable_hashjoin=off; SET enable_nestloop=off;                                     -- 5
EXPLAIN (COSTS OFF) SELECT a.id FROM a JOIN b ON b.a_id = a.id;
RESET enable_hashjoin; RESET enable_nestloop;
-- 5: A Merge Join walks two inputs that are SORTED on the join column, together like a zipper.
--    Here table a is reached by its primary-key index (already sorted by id), but b is not sorted
--    on a_id, so Postgres adds a Sort step on b first. Once both sides are sorted, it merges them
--    in one pass. (In reality the planner would usually pick a Hash Join here - we forced Merge to see it.)
