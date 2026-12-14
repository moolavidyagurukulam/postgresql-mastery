-- =============================================================
-- PostgreSQL Mastery - Class 77
-- Partial & Expression Indexes
-- Phase 6: Indexes, Query Planning & Performance Tuning
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup: 200k orders, only ~2% pending; emails stored in mixed case
CREATE TABLE orders (id serial PRIMARY KEY, email text, status text, total numeric);
INSERT INTO orders (email, status, total)
SELECT 'User'||g||'@Mail.com',
       CASE WHEN g%50=0 THEN 'pending' ELSE 'done' END,     -- 2% pending
       (g%500)::numeric
FROM generate_series(1,200000) g;
ANALYZE orders;

-- === SECTION 1: PARTIAL INDEX - index only the rows you query ===
CREATE INDEX idx_orders_pending ON orders(id) WHERE status = 'pending';
EXPLAIN (COSTS OFF) SELECT id FROM orders WHERE status = 'pending';   -- uses the partial index
SELECT pg_size_pretty(pg_relation_size('idx_orders_pending'));        -- ~104 kB (only 2% of rows)
-- The query WHERE must be COVERED by the index WHERE, or Postgres cannot use it:
EXPLAIN (COSTS OFF) SELECT id FROM orders WHERE status = 'done';      -- partial index NOT usable here

-- === SECTION 2: EXPRESSION INDEX - index a computed value ===
CREATE INDEX idx_orders_lower_email ON orders(lower(email));
EXPLAIN (COSTS OFF) SELECT id FROM orders WHERE lower(email) = 'user12345@mail.com';
-- -> Index Scan using idx_orders_lower_email  (query uses the SAME expression -> match)
-- Without the matching expression the index is skipped:
EXPLAIN (COSTS OFF) SELECT id FROM orders WHERE email = 'User12345@Mail.com';  -- raw col -> no match

-- === SECTION 3: combine them (expression + partial) ===
CREATE INDEX idx_orders_lemail_pending
  ON orders(lower(email)) WHERE status = 'pending';   -- computed AND a subset

-- === SECTION 4: PARTIAL UNIQUE INDEX - encode a business rule ===
CREATE TABLE subs (id serial PRIMARY KEY, user_id int, status text);
CREATE UNIQUE INDEX uq_one_active ON subs(user_id) WHERE status = 'active';
INSERT INTO subs (user_id, status) VALUES (1,'active'), (1,'cancelled'), (1,'cancelled');  -- OK
-- A SECOND active row for the same user is MEANT to fail (commented so the file runs clean):
--   INSERT INTO subs (user_id, status) VALUES (1,'active');
--   ERROR: duplicate key value violates unique constraint "uq_one_active"
-- "Only one ACTIVE subscription per user; any number of cancelled ones."

-- === SECTION 5: concepts ===
-- Partial index    = CREATE INDEX ... WHERE <cond>  -> stores only matching rows (tiny, targeted).
-- Expression index = CREATE INDEX ... (func(col))   -> stores a computed value (e.g. lower(email)).
-- Rules: the query WHERE must be covered by the index WHERE; the query must use the SAME expression.

-- === SECTION 6: common mistakes ===
-- 1) partial index WHERE does not cover the query WHERE -> not used.
-- 2) query does not use the indexed expression exactly -> not used.
-- 3) creating a partial index for every filter -> each still costs writes; build for HOT queries.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. partial index WHERE status = 'pending'.
-- 2. query pending -> uses it; check its tiny size.
-- 3. expression index on lower(email) -> lower(email)=... uses it.
-- 4. query email=... (no lower) -> index NOT used (why?).
-- 5. CHALLENGE: partial UNIQUE (one active per user) -> 2nd active insert fails.

-- ---------- SOLUTIONS ----------
CREATE TABLE t (id serial PRIMARY KEY, uname text, state text);
INSERT INTO t (uname, state)
SELECT 'Name'||g, CASE WHEN g%100=0 THEN 'open' ELSE 'closed' END FROM generate_series(1,100000) g;
CREATE INDEX idx_t_open ON t(id) WHERE state = 'open';                 -- 1
ANALYZE t;
EXPLAIN (COSTS OFF) SELECT id FROM t WHERE state = 'open';            -- 2: uses idx_t_open
SELECT pg_size_pretty(pg_relation_size('idx_t_open'));                -- 2: tiny
CREATE INDEX idx_t_lower ON t(lower(uname));                          -- 3
ANALYZE t;
EXPLAIN (COSTS OFF) SELECT id FROM t WHERE lower(uname) = 'name500';  -- 3: uses idx_t_lower
EXPLAIN (COSTS OFF) SELECT id FROM t WHERE uname = 'Name500';         -- 4: idx_t_lower NOT used
-- 4 WHY: the index stores lower(uname). A filter on the RAW uname is a different value, so the
--        index cannot match it. The query must use lower(uname) to line up with the index.
CREATE TABLE subs2 (id serial PRIMARY KEY, user_id int, status text); -- 5
CREATE UNIQUE INDEX uq2 ON subs2(user_id) WHERE status = 'active';
INSERT INTO subs2 (user_id, status) VALUES (7,'active');
-- INSERT INTO subs2 (user_id, status) VALUES (7,'active');  -> ERROR duplicate key (second active)
