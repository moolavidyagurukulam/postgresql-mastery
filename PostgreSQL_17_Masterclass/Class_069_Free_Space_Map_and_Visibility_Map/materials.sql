-- =============================================================
-- PostgreSQL Mastery - Class 69
-- The Free Space Map (FSM) & Visibility Map (VM)
-- Phase 5: Deep Dive: Internal Storage, MVCC & WAL Internals
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17  (pg_freespacemap + pg_visibility need a superuser)
-- =============================================================

CREATE EXTENSION IF NOT EXISTS pg_freespacemap;
CREATE EXTENSION IF NOT EXISTS pg_visibility;

-- === SECTION 1: The Free Space Map - free bytes per page ===
CREATE TABLE items (id int, v text);
INSERT INTO items SELECT g, repeat('x',200) FROM generate_series(1,500) g;
DELETE FROM items WHERE id % 2 = 0;      -- free up space on each page
VACUUM items;                            -- reclaims dead space AND refreshes the FSM
SELECT blkno, avail FROM pg_freespace('items') ORDER BY blkno LIMIT 5;
--  blkno | avail       <- approx free bytes per page; inserts jump straight to a page with room
--      0 |  4064
--      1 |  4064

-- === SECTION 2: The Visibility Map - 2 bits per page ===
SELECT blkno, all_visible, all_frozen
FROM pg_visibility_map('items') ORDER BY blkno LIMIT 5;
--  all_visible = t  (no dead/in-doubt rows on the page, after VACUUM)
--  all_frozen  = f  (rows are new, not old enough to be frozen yet)
SELECT count(*) FILTER (WHERE all_visible) AS visible_pages,
       count(*) AS total_pages
FROM pg_visibility_map('items');         -- every page all_visible after VACUUM

-- === SECTION 3: The payoff - all_visible powers INDEX-ONLY SCANS ===
CREATE TABLE nums (id int);
INSERT INTO nums SELECT g FROM generate_series(1,100000) g;
CREATE INDEX ON nums(id);
VACUUM ANALYZE nums;                     -- sets the VM so index-only scans can skip the heap
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF, SUMMARY OFF)
  SELECT count(*) FROM nums WHERE id BETWEEN 10 AND 20;
-- -> Index Only Scan ... Heap Fetches: 0   (answered from the index; no table pages visited)

-- === SECTION 4: concepts ===
-- FSM = approximate free space per page -> fast inserts, space reuse (less bloat).
-- VM  = all_visible (no dead/in-doubt rows) + all_frozen (rows never need checking again).
-- VACUUM builds & refreshes BOTH maps. Starve VACUUM -> stale FSM (bloat) + no index-only scans.

-- === SECTION 5: common mistakes ===
-- 1) expecting Heap Fetches: 0 without VACUUM -> the VM is not set -> it visits the table.
-- 2) treating the FSM as exact -> it is APPROXIMATE on purpose (small + fast).
-- 3) trying to manage the maps by hand -> you cannot; keep autovacuum healthy instead.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. pg_freespace on a small table.
-- 2. DELETE + VACUUM -> reclaimed space appears in pg_freespace.
-- 3. pg_visibility_map after VACUUM -> all_visible = t.
-- 4. index + VACUUM ANALYZE -> EXPLAIN ANALYZE -> Heap Fetches: 0.
-- 5. CHALLENGE: skip VACUUM ANALYZE on a fresh table -> why is Heap Fetches > 0?

-- ---------- SOLUTIONS ----------
CREATE TABLE s (id int, v text);
INSERT INTO s SELECT g, repeat('y',100) FROM generate_series(1,300) g;
SELECT blkno, avail FROM pg_freespace('s') ORDER BY blkno LIMIT 3;       -- 1
DELETE FROM s WHERE id % 3 = 0;
VACUUM s;
SELECT blkno, avail FROM pg_freespace('s') ORDER BY blkno LIMIT 3;       -- 2: more free space
SELECT blkno, all_visible FROM pg_visibility_map('s') ORDER BY blkno LIMIT 3;  -- 3: t after VACUUM
CREATE TABLE s2 (id int);
INSERT INTO s2 SELECT g FROM generate_series(1,50000) g;
CREATE INDEX ON s2(id);
VACUUM ANALYZE s2;
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF, SUMMARY OFF)
  SELECT count(*) FROM s2 WHERE id BETWEEN 1 AND 100;                    -- 4: Heap Fetches: 0
-- 5: On a fresh, un-vacuumed table the visibility map is NOT set, so Postgres cannot trust
--    that the pages are all-visible. Even with an index-only plan it must VISIT each table
--    page to check visibility -> Heap Fetches is greater than 0. Run VACUUM (ANALYZE) to set
--    the VM, and the same query reports Heap Fetches: 0.
