-- =============================================================
-- PostgreSQL Mastery - Class 54
-- Recursive CTEs: Navigating Org Charts, Category Trees, and Graph Data
-- Phase 4: Advanced SQL, Views, CTEs & Windows
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup: an employee hierarchy (manager_id points to another emp)
CREATE TABLE emp (emp_id int PRIMARY KEY, name text, manager_id int);
INSERT INTO emp VALUES (1,'Riya (CEO)',NULL),(2,'Arjun (VP)',1),(3,'Diya (VP)',1),
                       (4,'Kiran',2),(5,'Sam',2),(6,'Noor',3);

-- === SECTION 1: Simplest recursion - count 1..5 ===
WITH RECURSIVE nums AS (
    SELECT 1 AS n                         -- ANCHOR: start at 1
    UNION ALL
    SELECT n + 1 FROM nums WHERE n < 5    -- RECURSIVE STEP + TERMINATION (n < 5)
)
SELECT n FROM nums;                       -- 1,2,3,4,5

-- === SECTION 2: Org chart with levels ===
WITH RECURSIVE chart AS (
    SELECT emp_id, name, manager_id, 1 AS level
    FROM emp WHERE manager_id IS NULL                       -- ANCHOR: the top (CEO)
    UNION ALL
    SELECT e.emp_id, e.name, e.manager_id, c.level + 1
    FROM emp e JOIN chart c ON e.manager_id = c.emp_id      -- RECURSIVE: the children
)
SELECT level, emp_id, name FROM chart ORDER BY level, emp_id;
-- level 1 Riya | level 2 Arjun, Diya | level 3 Kiran, Sam, Noor

-- === SECTION 3: The three parts ===
-- ANCHOR (start, once) + RECURSIVE STEP (build next from previous) + TERMINATION (stop).
-- No termination = infinite loop. The recursive step must eventually return NO rows.

-- === SECTION 4: Common mistakes ===
-- 1) forgetting RECURSIVE -> self-reference errors. Write WITH RECURSIVE.
-- 2) no termination -> runs forever. Ensure the recursive step can return nothing.
-- 3) a cycle in the data (A->B->A) -> loops. Use UNION (drops repeats) or a CYCLE clause.

-- === SECTION 5: Bonus - path from the top ===
WITH RECURSIVE chart AS (
    SELECT emp_id, name, name::text AS path FROM emp WHERE manager_id IS NULL
    UNION ALL
    SELECT e.emp_id, e.name, c.path || ' > ' || e.name
    FROM emp e JOIN chart c ON e.manager_id = c.emp_id
)
SELECT name, path FROM chart ORDER BY path;

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. recursive CTE counting 1..10; label anchor/step/termination.
-- 2. employees table with manager_id, 3+ levels.
-- 3. list every employee with their level (from the top).
-- 4. also show the path from the top.
-- 5. a step with no stop condition (why it loops) -> add a termination.

-- ---------- SOLUTIONS ----------
WITH RECURSIVE nums AS (SELECT 1 AS n UNION ALL SELECT n+1 FROM nums WHERE n < 10)
SELECT n FROM nums;

WITH RECURSIVE chart AS (
    SELECT emp_id, name, 1 AS level FROM emp WHERE manager_id IS NULL
    UNION ALL
    SELECT e.emp_id, e.name, c.level+1 FROM emp e JOIN chart c ON e.manager_id = c.emp_id
)
SELECT level, name FROM chart ORDER BY level, name;
-- 5: DANGER (do NOT run) - no termination loops forever:
--    WITH RECURSIVE bad AS (SELECT 1 AS n UNION ALL SELECT n+1 FROM bad) SELECT * FROM bad;
--    FIX: add WHERE n < 100 (a termination).
