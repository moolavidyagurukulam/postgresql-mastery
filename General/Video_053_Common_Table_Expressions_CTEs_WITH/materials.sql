-- =============================================================
-- PostgreSQL Mastery - Class 53
-- Common Table Expressions (CTEs): Making Spaghetti SQL Readable with WITH
-- Phase 4: Advanced SQL, Views, CTEs & Windows
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE sales (region text, product text, amount numeric);
INSERT INTO sales VALUES ('North','Keyboard',2000),('North','Mouse',300),('South','Keyboard',900),('South','Lamp',500);

-- === SECTION 1: A single CTE ===
WITH regional AS (
    SELECT region, sum(amount) AS total FROM sales GROUP BY region
)
SELECT region, total FROM regional WHERE total > 1500 ORDER BY total DESC;   -- North 2300

-- === SECTION 2: Multiple CTEs (one builds on another) ===
WITH per_region AS (
    SELECT region, sum(amount) AS total FROM sales GROUP BY region
),
avg_region AS (
    SELECT avg(total) AS avg_total FROM per_region      -- uses the first CTE by name
)
SELECT r.region, r.total
FROM per_region r, avg_region a
WHERE r.total > a.avg_total;                            -- North (above the 1850 average)

-- === SECTION 3: Why CTEs ===
-- 1) Readability: named steps, top to bottom (like a recipe).
-- 2) Reuse: reference the same CTE several times, no copy-paste.
-- 3) Recursion: only CTEs can be recursive (next class).
-- A CTE is TEMPORARY - it exists only for the single statement that defines it.
-- Since PostgreSQL 12, a simple CTE can be inlined automatically (good performance).

-- === SECTION 4: Common mistakes ===
-- 1) A CTE does not survive to the next query -> for cross-query reuse, use a VIEW.
-- 2) CTEs read top-to-bottom: a CTE can only use ones defined ABOVE it (unless recursive).
-- 3) A CTE for a trivial scalar is overkill -> a plain subquery is simpler.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. WITH per_region AS (totals per region); select from it.
-- 2. main query WHERE total > threshold.
-- 3. 2nd CTE avg_region AS (avg of per_region totals).
-- 4. return regions above that average.
-- 5. rewrite a nested-subquery query using named CTEs; compare readability.

-- ---------- SOLUTIONS ----------
WITH per_region AS (SELECT region, sum(amount) AS total FROM sales GROUP BY region)
SELECT * FROM per_region;

WITH per_region AS (SELECT region, sum(amount) AS total FROM sales GROUP BY region)
SELECT * FROM per_region WHERE total > 1000;

WITH per_region AS (SELECT region, sum(amount) AS total FROM sales GROUP BY region),
     avg_region AS (SELECT avg(total) AS avg_total FROM per_region)
SELECT r.region, r.total FROM per_region r, avg_region a WHERE r.total > a.avg_total;

-- 5: subquery version vs CTE version (same result, CTE is clearer)
SELECT region, total FROM (SELECT region, sum(amount) AS total FROM sales GROUP BY region) s
WHERE total > (SELECT avg(t) FROM (SELECT sum(amount) t FROM sales GROUP BY region) x);   -- nested
WITH per_region AS (SELECT region, sum(amount) AS total FROM sales GROUP BY region)
SELECT region, total FROM per_region WHERE total > (SELECT avg(total) FROM per_region);   -- CTE, clearer
