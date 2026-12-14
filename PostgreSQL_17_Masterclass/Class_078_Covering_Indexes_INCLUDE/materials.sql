-- =============================================================
-- PostgreSQL Mastery - Class 78
-- Covering Indexes (INCLUDE): Answering a Query from the Index Alone
-- Phase 6: Indexes, Query Planning & Performance Tuning
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE emp (id int, dept int, name text, salary int);
INSERT INTO emp SELECT g, g%20, 'Emp'||g, 30000+g%50000 FROM generate_series(1,300000) g;

-- === SECTION 1: a PLAIN index on the search column still visits the table ===
CREATE INDEX idx_emp_dept ON emp(dept);
VACUUM ANALYZE emp;
EXPLAIN (COSTS OFF) SELECT dept, name, salary FROM emp WHERE dept = 7;
-- -> finds rows by dept, then hops to the TABLE for name, salary (heap visits).

-- === SECTION 2: a COVERING index (INCLUDE) answers from the index alone ===
CREATE INDEX idx_emp_dept_cov ON emp(dept) INCLUDE (name, salary);
VACUUM ANALYZE emp;   -- sets the visibility map so an index-only scan is possible
EXPLAIN (COSTS OFF) SELECT dept, name, salary FROM emp WHERE dept = 7;
-- -> Index Only Scan using idx_emp_dept_cov  (dept, name, salary ALL read from the index)

-- Confirm Heap Fetches: 0
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF, SUMMARY OFF)
  SELECT dept, name, salary FROM emp WHERE dept = 7;      -- look for "Heap Fetches: 0"

-- === SECTION 3: KEY vs INCLUDE (concept) ===
-- KEY columns     (e.g. dept): SORTED + SEARCHABLE -> use for WHERE / ORDER BY / joins.
-- INCLUDE columns (name, salary): NOT sorted, NOT searchable -> carried ONLY to be returned.
-- Put search/sort columns in the KEY; put columns you only RETURN in INCLUDE (lighter).

-- === SECTION 4: needs the visibility map ===
-- An index-only scan (covering or not) needs VACUUM to have set the visibility map.
-- Many recent changes + VACUUM behind -> Heap Fetches > 0; run VACUUM (ANALYZE) / keep autovacuum healthy.

-- === SECTION 5: common mistakes ===
-- 1) INCLUDE a column you filter/sort on -> INCLUDE is not searchable -> put it in the KEY.
-- 2) INCLUDE many columns -> bloats the index + slows writes -> INCLUDE only the few returned.
-- 3) expecting Heap Fetches: 0 before VACUUM -> run VACUUM ANALYZE first.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. table with a search column + a couple of value columns.
-- 2. CREATE INDEX ... (search) INCLUDE (value cols).
-- 3. VACUUM ANALYZE -> query -> Index Only Scan.
-- 4. plain index instead -> plan visits the table for the values.
-- 5. CHALLENGE: KEY vs INCLUDE - the difference and when each?

-- ---------- SOLUTIONS ----------
CREATE TABLE t (id int, category int, title text, price int);
INSERT INTO t SELECT g, g%30, 'Item'||g, g%1000 FROM generate_series(1,200000) g;  -- 1
CREATE INDEX idx_t_cat_cov ON t(category) INCLUDE (title, price);                  -- 2
VACUUM ANALYZE t;
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF, SUMMARY OFF)
  SELECT category, title, price FROM t WHERE category = 5;                         -- 3: Index Only Scan, Heap Fetches: 0
DROP INDEX idx_t_cat_cov;
CREATE INDEX idx_t_cat ON t(category);                                            -- 4: plain index
VACUUM ANALYZE t;
EXPLAIN (COSTS OFF) SELECT category, title, price FROM t WHERE category = 5;       -- 4: now visits the table
-- 5: KEY columns are stored SORTED and are SEARCHABLE - use them for WHERE, ORDER BY, and joins.
--    INCLUDE columns are NOT sorted and NOT searchable - they are carried only to be RETURNED,
--    which keeps the searchable part of the index small. Choose KEY when you filter/sort by the
--    column; choose INCLUDE when the column only needs to come back in the result (to cover the query).
