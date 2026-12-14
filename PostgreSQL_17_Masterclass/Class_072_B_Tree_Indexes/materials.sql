-- =============================================================
-- PostgreSQL Mastery - Class 72
-- B-Tree Indexes: Equality, Range & Sorting (the default index)
-- Phase 6: Indexes, Query Planning & Performance Tuning
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup (a big table)
CREATE TABLE users (id int, email text, city text, age int, created_at date);
INSERT INTO users
SELECT g, 'user'||g||'@mail.com',
       (ARRAY['Pune','Delhi','Hyderabad','Mumbai'])[1+g%4],
       18+g%60,
       DATE '2020-01-01' + (g % 1500)
FROM generate_series(1,500000) g;
ANALYZE users;

-- === SECTION 1: CREATE INDEX with no type = a B-Tree ===
CREATE INDEX idx_users_age ON users(age);   -- this IS a B-Tree

-- === SECTION 2: One B-Tree serves equality, range, AND sorting ===
EXPLAIN (COSTS OFF) SELECT * FROM users WHERE age = 25;              -- equality -> index
EXPLAIN (COSTS OFF) SELECT * FROM users WHERE age BETWEEN 20 AND 22; -- range    -> index
EXPLAIN (COSTS OFF) SELECT id FROM users ORDER BY age LIMIT 5;       -- sort     -> index (no extra sort)

-- === SECTION 3: Prefix works (left-anchored); contains does NOT ===
CREATE INDEX idx_users_email ON users(email);
EXPLAIN (COSTS OFF) SELECT * FROM users WHERE email LIKE 'user123%';  -- prefix  -> index (text_pattern caveat below)
EXPLAIN (COSTS OFF) SELECT * FROM users WHERE email LIKE '%shop%';    -- floating -> Seq Scan (no fixed start)
-- NOTE: on some locales a plain B-Tree needs an opclass for LIKE prefix:
--   CREATE INDEX idx_users_email_pat ON users(email text_pattern_ops);
-- The '%shop%' case can never use a B-Tree (match floats inside) -> GIN handles contains (later).

-- === SECTION 4: PRIMARY KEY & UNIQUE are B-Trees under the hood ===
CREATE TABLE accounts (id int PRIMARY KEY, email text UNIQUE);  -- 2 B-Trees created automatically
SELECT indexname, indexdef FROM pg_indexes WHERE tablename = 'accounts';
-- PK lookups are always fast because the PK is a B-Tree.

-- === SECTION 5: inside a B-Tree (concept) ===
-- Root page (signposts) -> branch pages (finer signposts) -> LEAF pages (sorted values + row pointers).
-- Leaves are kept in sorted order AND linked to the next leaf, so:
--   range  = jump to start, walk the linked leaves to the end,
--   sort   = read leaves in order (no separate sort),
--   prefix = jump to the prefix, walk forward.
-- Balanced = every lookup is the same few hops, even for a billion rows.

-- === SECTION 6: common mistakes ===
-- 1) LIKE '%x%' expecting the index -> no fixed start -> Seq Scan (use GIN for contains).
-- 2) index on email but filter lower(email) -> index is on the RAW value -> use an expression index.
-- 3) adding an index on your PK column -> duplicate; the PK already has a B-Tree.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. B-Tree on a number -> equality uses it.
-- 2. BETWEEN range -> still index-driven.
-- 3. ORDER BY ... LIMIT -> index gives sorted output (no extra sort).
-- 4. LIKE 'Smi%' uses it; LIKE '%Smi%' falls back to a scan.
-- 5. CHALLENGE: why do sorted leaves enable ranges & ORDER BY, not just lookups?

-- ---------- SOLUTIONS ----------
EXPLAIN (COSTS OFF) SELECT * FROM users WHERE age = 40;              -- 1
EXPLAIN (COSTS OFF) SELECT * FROM users WHERE age BETWEEN 30 AND 35; -- 2
EXPLAIN (COSTS OFF) SELECT id FROM users ORDER BY age LIMIT 10;      -- 3
EXPLAIN (COSTS OFF) SELECT * FROM users WHERE email LIKE 'user999%'; -- 4a: prefix (may need text_pattern_ops)
EXPLAIN (COSTS OFF) SELECT * FROM users WHERE email LIKE '%999%';    -- 4b: Seq Scan
-- 5: The leaf pages store the values in SORTED order and link each leaf to the next. So for a
--    range Postgres jumps to the first matching value and walks the linked leaves until it
--    passes the end; for ORDER BY it simply reads the leaves in their existing order, with no
--    separate sort step. Exact lookups are just the special case of landing on one leaf entry.
