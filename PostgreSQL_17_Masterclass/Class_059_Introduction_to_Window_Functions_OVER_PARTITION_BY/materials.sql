-- =============================================================
-- PostgreSQL Mastery - Class 59
-- Introduction to Window Functions: The OVER() Clause and PARTITION BY
-- Phase 4: Advanced SQL, Views, CTEs & Windows
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE emp (name text, dept text, salary int);
INSERT INTO emp VALUES ('Asha','Eng',90000),('Ravi','Eng',70000),('Meena','Eng',70000),
 ('Noor','Sales',80000),('Sam','Sales',60000),('Dev','Sales',50000);

-- === SECTION 1: OVER () - aggregate across ALL rows, keep every row ===
SELECT name, dept, salary, round(avg(salary) OVER ()) AS company_avg
FROM emp ORDER BY dept, salary DESC;            -- company_avg = 70000 on every row

-- === SECTION 2: PARTITION BY - per-group, rows still kept ===
SELECT name, dept, salary, round(avg(salary) OVER (PARTITION BY dept)) AS dept_avg
FROM emp ORDER BY dept, salary DESC;            -- Eng 76667, Sales 63333

-- more aggregates as window functions:
SELECT name, dept, salary,
       sum(salary)   OVER (PARTITION BY dept) AS dept_total,
       count(*)      OVER (PARTITION BY dept) AS dept_headcount
FROM emp ORDER BY dept, salary DESC;

-- === SECTION 3: Window vs GROUP BY ===
-- GROUP BY collapses rows into one summary row. A window function keeps every row
-- and attaches the summary as a new column. PARTITION BY = the window's GROUP BY.

-- === SECTION 4: Common mistakes ===
-- 1) you CANNOT use a window function in WHERE (they run after WHERE) -> wrap in a CTE/subquery.
-- 2) OVER () = all rows; for per-group use PARTITION BY.
-- 3) a window function keeps every row (that is the point) - use GROUP BY to collapse.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. avg(salary) OVER () on every row.
-- 2. avg(salary) OVER (PARTITION BY dept).
-- 3. sum(salary) OVER (PARTITION BY dept).
-- 4. count(*) OVER (PARTITION BY dept); rows still present.
-- 5. salary - dept avg; wrap in a CTE; keep only above-average employees.

-- ---------- SOLUTIONS ----------
SELECT name, salary, round(avg(salary) OVER ()) AS company_avg FROM emp;
SELECT name, dept, round(avg(salary) OVER (PARTITION BY dept)) AS dept_avg FROM emp;
SELECT name, dept, sum(salary) OVER (PARTITION BY dept) AS dept_total FROM emp;
SELECT name, dept, count(*) OVER (PARTITION BY dept) AS headcount FROM emp;
-- 5: filter on a window result via a CTE
WITH diffs AS (
    SELECT name, dept, salary,
           salary - avg(salary) OVER (PARTITION BY dept) AS above_dept_avg
    FROM emp
)
SELECT name, dept, salary, round(above_dept_avg) AS above_dept_avg
FROM diffs WHERE above_dept_avg > 0 ORDER BY dept;   -- only above-average earners
