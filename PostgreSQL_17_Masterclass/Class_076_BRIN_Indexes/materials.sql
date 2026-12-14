-- =============================================================
-- PostgreSQL Mastery - Class 76
-- BRIN Indexes: Billion-Row Time-Series on Minimal Disk
-- Phase 6: Indexes, Query Planning & Performance Tuning
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- === SECTION 1: A big, TIME-ORDERED table (rows appended in time order) ===
CREATE TABLE events (id bigserial, ts timestamptz, val int);
INSERT INTO events (ts, val)
SELECT timestamptz '2026-01-01' + (g||' seconds')::interval, g%100
FROM generate_series(1,2000000) g;      -- 2,000,000 rows, ts climbs as we insert

-- === SECTION 2: The size shock - BRIN vs B-Tree on the SAME column ===
CREATE INDEX idx_events_ts_brin  ON events USING brin(ts);
CREATE INDEX idx_events_ts_btree ON events USING btree(ts);
ANALYZE events;
SELECT pg_size_pretty(pg_relation_size('idx_events_ts_brin'))  AS brin_size,   -- ~24 kB
       pg_size_pretty(pg_relation_size('idx_events_ts_btree')) AS btree_size,  -- ~43 MB
       pg_size_pretty(pg_relation_size('events'))              AS table_size;  -- ~100 MB
-- BRIN is ~1800x smaller than the B-Tree on the same column.

-- === SECTION 3: BRIN actually speeds the range query (drop the B-Tree first) ===
DROP INDEX idx_events_ts_btree;   -- so the planner must consider BRIN
EXPLAIN (COSTS OFF)
  SELECT count(*) FROM events WHERE ts BETWEEN '2026-01-10' AND '2026-01-11';
-- -> Bitmap Index Scan on idx_events_ts_brin  (skips ranges outside the window)

-- === SECTION 4: how BRIN works (concept) ===
-- Postgres groups consecutive pages into BLOCK RANGES (default 128 pages).
-- For each range BRIN stores just the MIN and MAX value - two numbers per range, not per row.
-- A range query skips every range whose [min..max] cannot overlap the target, and reads only
-- the few ranges that might match. Tiny summaries -> huge skips -> a kilobyte-sized index.

-- === SECTION 5: the key condition - PHYSICAL ORDER must match the column ===
-- Works great when rows are stored in order of the indexed column (append-only time, serial id):
--   each range has a tight, non-overlapping min/max -> clean skips.
-- Fails on randomly scattered values: every range spans the whole value span -> nothing skippable.
-- New rows beyond the last summary need summarizing: VACUUM, or:
--   SELECT brin_summarize_new_values('idx_events_ts_brin');

-- === SECTION 6: common mistakes ===
-- 1) BRIN on a random column -> almost no benefit (no physical order).
-- 2) assuming BRIN is always current -> new ranges lag until summarized (VACUUM).
-- 3) expecting B-Tree precision -> BRIN finds candidate ranges then rechecks; B-Tree for exact lookups.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. a 1M-row table with a climbing timestamp.
-- 2. BRIN vs B-Tree on it -> compare sizes (huge gap).
-- 3. BRIN-only -> range query -> Bitmap Index Scan on BRIN.
-- 4. BRIN on a RANDOM column -> no benefit (why?).
-- 5. CHALLENGE: why does time-ordered appending make BRIN tiny AND effective?

-- ---------- SOLUTIONS ----------
CREATE TABLE logs (id bigserial, ts timestamptz, rnd double precision);
INSERT INTO logs (ts, rnd)
SELECT timestamptz '2026-03-01' + (g||' seconds')::interval, random()
FROM generate_series(1,1000000) g;                                 -- 1: ts climbs; rnd is random
CREATE INDEX idx_logs_ts_brin  ON logs USING brin(ts);
CREATE INDEX idx_logs_ts_btree ON logs USING btree(ts);
ANALYZE logs;
SELECT pg_size_pretty(pg_relation_size('idx_logs_ts_brin'))  AS brin,       -- 2: tiny
       pg_size_pretty(pg_relation_size('idx_logs_ts_btree')) AS btree;      -- 2: much bigger
DROP INDEX idx_logs_ts_btree;
EXPLAIN (COSTS OFF)
  SELECT count(*) FROM logs WHERE ts BETWEEN '2026-03-02' AND '2026-03-02 06:00';  -- 3: BRIN used
CREATE INDEX idx_logs_rnd_brin ON logs USING brin(rnd);                     -- 4: BRIN on random col
ANALYZE logs;
EXPLAIN (COSTS OFF) SELECT count(*) FROM logs WHERE rnd BETWEEN 0.50 AND 0.51;
-- 4 WHY: rnd is scattered, so almost every block range spans ~0..1 -> no range can be skipped
--        -> the BRIN gives little or no benefit (likely a Seq Scan).
-- 5: Appending in time order means each new row's ts is >= the previous, so every block range
--    holds a narrow, non-overlapping slice of time (a tight min..max). A range query can then
--    skip almost all ranges and read just a few. And because only min/max per range is stored,
--    the whole index is kilobytes - small AND effective, because physical order matches the column.
