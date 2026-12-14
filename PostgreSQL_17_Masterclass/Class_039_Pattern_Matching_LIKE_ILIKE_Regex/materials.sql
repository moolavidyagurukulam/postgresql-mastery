-- =============================================================
-- PostgreSQL Mastery - Class 39
-- Pattern Matching: LIKE, ILIKE, SIMILAR TO, and Regular Expressions
-- Phase 3: Basic & Intermediate SQL Queries
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE customers (customer_id int PRIMARY KEY, name text, email text, city text);
INSERT INTO customers VALUES
 (1,'Asha Rao','asha@example.com','Mumbai'),
 (2,'Ravi Kumar','ravi@example.com','Delhi'),
 (3,'Meena Iyer','meena@example.com','Mumbai');

-- === SECTION 1: LIKE + wildcards ( % = any run, _ = exactly one ) ===
SELECT name  FROM customers WHERE name  LIKE 'A%';              -- starts with A -> Asha Rao
SELECT email FROM customers WHERE email LIKE '%@example.com';   -- ends with    -> all 3
SELECT name  FROM customers WHERE name  LIKE '_avi%';           -- _=1 char     -> Ravi Kumar
SELECT name  FROM customers WHERE name  LIKE '%Iyer%';          -- contains     -> Meena Iyer

-- === SECTION 2: ILIKE (case-insensitive) ===
SELECT name FROM customers WHERE name ILIKE 'r%';   -- matches Ravi (small r)
-- compare: LIKE 'r%' would return 0 rows (capital R)

-- === SECTION 3: SIMILAR TO (SQL-standard patterns, uses | for alternatives) ===
SELECT name FROM customers WHERE name SIMILAR TO 'A%|M%';   -- Asha Rao, Meena Iyer

-- === SECTION 4: Regular expressions ( ~ matches, ~* ignores case ) ===
SELECT email FROM customers WHERE email ~ '^[am]';   -- starts with a or m -> asha, meena
SELECT name  FROM customers WHERE name  ~* 'rao';    -- contains 'rao', any case -> Asha Rao
-- ^ = start of text, [am] = any one of these letters, $ (not shown) = end of text

-- === SECTION 5: Common mistakes ===
-- 1) no wildcard: LIKE 'A' matches only the single letter "A" -> 0 rows. Add %: 'A%'.
-- 2) LIKE is case-sensitive: LIKE 'ravi%' misses 'Ravi Kumar'. Use ILIKE.
-- 3) % and _ are wildcards; to search for a literal one, escape it.
-- PERFORMANCE: a pattern starting with % (like '%book') cannot use an index -> scans all rows.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. names starting with M (LIKE).
-- 2. emails ending in example.com.
-- 3. find a name with ILIKE (ignore case).
-- 4. use _ to match a fixed second letter.
-- 5. regex ~ '^[ar]' on email; then try LIKE/ILIKE.

-- ---------- SOLUTIONS ----------
SELECT name  FROM customers WHERE name  LIKE 'M%';
SELECT email FROM customers WHERE email LIKE '%example.com';
SELECT name  FROM customers WHERE name  ILIKE 'aSHA%';   -- still finds 'Asha Rao'
SELECT name  FROM customers WHERE name  LIKE '_a%';      -- 2nd letter is 'a' -> Ravi, (Asha? 2nd is 's')
SELECT email FROM customers WHERE email ~ '^[ar]';       -- asha, ravi
-- LIKE/ILIKE cannot express "starts with a OR r" in one simple pattern;
-- you would need two conditions (email LIKE 'a%' OR email LIKE 'r%') - regex does it in one.
