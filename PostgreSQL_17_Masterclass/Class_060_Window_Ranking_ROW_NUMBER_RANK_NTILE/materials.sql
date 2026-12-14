-- =============================================================
-- PostgreSQL Mastery - Class 60
-- Window Ranking: ROW_NUMBER(), RANK(), DENSE_RANK(), and NTILE()
-- Phase 4: Advanced SQL, Views, CTEs & Windows
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE scores (player text, score int);
INSERT INTO scores VALUES ('Asha',90),('Ravi',90),('Meena',80),('Sam',70);
CREATE TABLE emp (name text, dept text, salary int);
INSERT INTO emp VALUES ('Asha','Eng',90000),('Ravi','Eng',70000),('Meena','Eng',70000),
 ('Noor','Sales',80000),('Sam','Sales',60000),('Dev','Sales',50000);

-- === SECTION 1: ROW_NUMBER vs RANK vs DENSE_RANK (watch the tie at 90) ===
SELECT player, score,
  row_number() OVER (ORDER BY score DESC) AS rn,
  rank()       OVER (ORDER BY score DESC) AS rnk,
  dense_rank() OVER (ORDER BY score DESC) AS drnk
FROM scores ORDER BY score DESC;
-- Asha/Ravi tie at 90: rn 1,2 | rnk 1,1 | drnk 1,1
-- Meena (80): rn 3, rnk 3 (GAP), drnk 2 (no gap). Sam (70): 4,4,3.

-- === SECTION 2: Rank within groups + NTILE ===
SELECT name, dept, salary,
  row_number() OVER (PARTITION BY dept ORDER BY salary DESC) AS rn,
  ntile(2)     OVER (PARTITION BY dept ORDER BY salary DESC) AS bucket
FROM emp ORDER BY dept, salary DESC;
-- rn = 1 is each department's top earner; NTILE(2) splits each dept into 2 buckets.

-- === SECTION 3: The universal Top-N-per-group pattern ===
WITH ranked AS (
  SELECT name, dept, salary,
         row_number() OVER (PARTITION BY dept ORDER BY salary DESC) AS rn
  FROM emp
)
SELECT name, dept, salary FROM ranked WHERE rn = 1 ORDER BY dept;   -- top earner per dept

-- === SECTION 4: Common mistakes ===
-- 1) no ORDER BY inside OVER -> ranks are meaningless. Always add OVER (ORDER BY ...).
-- 2) WHERE row_number() = 1 fails (ranking runs after WHERE) -> compute it in a CTE, filter outside.
-- 3) RANK leaves gaps after ties (1,1,3); DENSE_RANK does not (1,1,2).

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. scores with a tie; ROW_NUMBER ORDER BY score DESC.
-- 2. add RANK and DENSE_RANK; compare the tie.
-- 3. PARTITION BY dept -> rank employees by salary.
-- 4. NTILE(2) per department.
-- 5. top earner per dept -> ROW_NUMBER in a CTE, keep rn = 1.

-- ---------- SOLUTIONS ----------
SELECT player, score, row_number() OVER (ORDER BY score DESC) AS rn FROM scores;
SELECT player, score, rank() OVER (ORDER BY score DESC) AS rnk, dense_rank() OVER (ORDER BY score DESC) AS drnk FROM scores;
SELECT name, dept, salary, rank() OVER (PARTITION BY dept ORDER BY salary DESC) AS rnk FROM emp;
SELECT name, dept, salary, ntile(2) OVER (PARTITION BY dept ORDER BY salary DESC) AS bucket FROM emp;
WITH ranked AS (
  SELECT name, dept, row_number() OVER (PARTITION BY dept ORDER BY salary DESC) AS rn FROM emp
)
SELECT name, dept FROM ranked WHERE rn = 1;
