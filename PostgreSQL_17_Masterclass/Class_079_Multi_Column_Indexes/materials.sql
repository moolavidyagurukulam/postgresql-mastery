-- =============================================================
-- PostgreSQL Mastery - Class 79
-- Multi-Column Indexes: Column Ordering & the Leftmost Prefix Law
-- Phase 6: Indexes, Query Planning & Performance Tuning
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE people (id int, last_name text, first_name text, city text);
INSERT INTO people
SELECT g, 'Last'||(g%2000), 'First'||(g%3000), (ARRAY['Pune','Delhi','Mumbai'])[1+g%3]
FROM generate_series(1,500000) g;

-- ONE composite index: sorts by last_name, then first_name (like a phone book)
CREATE INDEX idx_people_name ON people(last_name, first_name);
ANALYZE people;

-- === SECTION 1: LEFT-anchored queries use the index (cheap) ===
EXPLAIN SELECT * FROM people WHERE last_name = 'Last100';                     -- leading col -> cost ~6
EXPLAIN SELECT * FROM people WHERE last_name = 'Last100' AND first_name = 'First100';  -- both -> cost ~8

-- === SECTION 2: Skipping the leading column = NO seek (expensive) ===
EXPLAIN SELECT * FROM people WHERE first_name = 'First100';                   -- cost ~5486 (reads whole index)
-- Same index, same data: cost 6 -> 5486 just by skipping the leading column.

-- === SECTION 3: The leftmost prefix law ===
-- Index (A, B, C) can SEEK only for left-anchored, gap-free column sets:
--   A           -> yes
--   A + B       -> yes
--   A + B + C   -> yes
--   A + range B -> yes (equality on A, then a range on B)
-- Cannot seek:  B alone, C alone, B + C (no A)  -> the leading column is required.

-- === SECTION 4: how to ORDER the columns ===
-- 1) the ALWAYS-filtered column goes FIRST (the leading column).
-- 2) EQUALITY columns BEFORE range columns (= then <,>,BETWEEN): a range stops further seeking.
-- 3) match the ORDER BY if the index should also provide sorted output.
-- Example: WHERE status = ? AND created_at > ? ORDER BY created_at  -> index (status, created_at).

-- === SECTION 5: common mistakes ===
-- 1) querying only non-leading columns -> leftmost prefix law -> put the filtered column first.
-- 2) range column before equality column -> kills the seek -> equality first.
-- 3) keeping (A,B) AND a separate (A) index -> (A,B) already covers leading A -> drop the (A) one.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. composite index on (col1, col2).
-- 2. query col1 alone -> low cost (index used).
-- 3. query col1 + col2 -> precise index scan.
-- 4. query col2 ALONE -> cost jumps (leading col skipped).
-- 5. CHALLENGE: best index for WHERE status=? AND created_at>? ORDER BY created_at - and why?

-- ---------- SOLUTIONS ----------
CREATE TABLE ev (id int, status text, created_at date, note text);
INSERT INTO ev
SELECT g, (ARRAY['new','open','done'])[1+g%3], DATE '2026-01-01' + (g%900), 'n'||g
FROM generate_series(1,400000) g;
CREATE INDEX idx_ev_pair ON ev(status, created_at);                          -- 1
ANALYZE ev;
EXPLAIN SELECT * FROM ev WHERE status = 'open';                             -- 2: leading col, cheap
EXPLAIN SELECT * FROM ev WHERE status = 'open' AND created_at = DATE '2026-06-01';  -- 3: precise
EXPLAIN SELECT * FROM ev WHERE created_at = DATE '2026-06-01';              -- 4: created_at alone -> cost jumps
-- 5: BEST index = (status, created_at).  WHY: status is tested with EQUALITY, so it belongs first
--    (equality before range). The index then seeks to status='...', and because created_at is the
--    next column it can continue into the created_at > ? RANGE and even return those rows already
--    sorted by created_at, serving the ORDER BY with no extra sort. Putting created_at first would
--    make status un-seekable for this query.
CREATE INDEX idx_ev_best ON ev(status, created_at);
ANALYZE ev;
EXPLAIN SELECT * FROM ev WHERE status='open' AND created_at > DATE '2026-06-01' ORDER BY created_at;
