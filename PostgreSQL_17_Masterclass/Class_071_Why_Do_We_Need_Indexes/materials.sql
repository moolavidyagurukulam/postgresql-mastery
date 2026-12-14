-- =============================================================
-- PostgreSQL Mastery - Class 71
-- Why Do We Need Indexes? Sequential Scans vs Index Seeks
-- Phase 6: Indexes, Query Planning & Performance Tuning
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- === SECTION 1: A big table to feel the difference ===
CREATE TABLE users (id int, email text, city text, age int);
INSERT INTO users
SELECT g, 'user'||g||'@mail.com',
       (ARRAY['Pune','Delhi','Hyderabad','Mumbai'])[1+g%4], 18+g%60
FROM generate_series(1,500000) g;
ANALYZE users;   -- refresh statistics so the planner chooses well

-- === SECTION 2: WITHOUT an index -> sequential scan (reads every row, O(N)) ===
EXPLAIN (ANALYZE, TIMING OFF, SUMMARY OFF)
  SELECT * FROM users WHERE email = 'user499000@mail.com';
-- -> (Parallel) Seq Scan, cost ~7748, "Rows Removed by Filter" in the hundreds of thousands.

-- === SECTION 3: WITH an index -> index scan (jumps to the row, O(log N)) ===
CREATE INDEX idx_users_email ON users(email);
EXPLAIN (ANALYZE, TIMING OFF, SUMMARY OFF)
  SELECT * FROM users WHERE email = 'user499000@mail.com';
-- -> Index Scan using idx_users_email, cost 8.44  (was ~7748). Same query, ~1000x less work.

-- === SECTION 4: An index does NOT always help ===
EXPLAIN (COSTS OFF) SELECT * FROM users;          -- no WHERE -> Seq Scan (needs every row)
-- Reading the whole table straight through beats millions of index jumps.

-- === SECTION 5: The trade-offs ===
SELECT pg_size_pretty(pg_relation_size('users'))            AS table_size,
       pg_size_pretty(pg_relation_size('idx_users_email'))  AS index_size;
-- Index = extra disk. It also slows writes: every INSERT/UPDATE/DELETE updates every index.

-- === SECTION 6: Common mistakes ===
-- 1) indexing every column -> taxes writes + disk. Index for real query needs; drop unused ones.
-- 2) expecting an index to help a low-selectivity filter (value in 90% of rows) -> a scan is correct.
-- 3) forgetting ANALYZE after a big load -> stale stats -> poor plans.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. build a 100,000-row table with generate_series.
-- 2. EXPLAIN ANALYZE a lookup on an unindexed column -> Seq Scan + cost.
-- 3. CREATE INDEX -> same query -> Index Scan + far lower cost.
-- 4. EXPLAIN SELECT * (no WHERE) -> still a Seq Scan (why?).
-- 5. CHALLENGE: why does the index speed reads but slow a 1M-row bulk insert?

-- ---------- SOLUTIONS ----------
CREATE TABLE t (id int, code text);
INSERT INTO t SELECT g, 'C'||g FROM generate_series(1,100000) g;   -- 1
ANALYZE t;
EXPLAIN (ANALYZE, TIMING OFF, SUMMARY OFF)
  SELECT * FROM t WHERE code = 'C98765';                           -- 2: Seq Scan
CREATE INDEX idx_t_code ON t(code);
EXPLAIN (ANALYZE, TIMING OFF, SUMMARY OFF)
  SELECT * FROM t WHERE code = 'C98765';                           -- 3: Index Scan, low cost
EXPLAIN (COSTS OFF) SELECT * FROM t;                               -- 4: Seq Scan (needs all rows)
-- 5: Reads get faster because the index lets Postgres jump to the row instead of scanning.
--    But the index must stay correct, so EVERY inserted row is also added to the index. A
--    1M-row bulk insert therefore does 1M table inserts PLUS 1M index inserts (kept sorted),
--    which is extra work -> slower writes. (Tip: for huge loads, create the index AFTER loading.)
