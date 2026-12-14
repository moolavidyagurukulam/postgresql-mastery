-- =============================================================
-- PostgreSQL Mastery - Class 51
-- Set Operations: UNION, UNION ALL, INTERSECT, and EXCEPT
-- Phase 4: Advanced SQL, Views, CTEs & Windows
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup (Ravi & Meena shop both ways; Asha store-only; Sam online-only)
CREATE TABLE store_customers (name text);  INSERT INTO store_customers VALUES ('Asha'),('Ravi'),('Meena');
CREATE TABLE online_customers (name text); INSERT INTO online_customers VALUES ('Ravi'),('Meena'),('Sam');

-- === SECTION 1: UNION vs UNION ALL ===
SELECT name FROM store_customers UNION     SELECT name FROM online_customers ORDER BY name;  -- 4 (no dups)
SELECT name FROM store_customers UNION ALL SELECT name FROM online_customers ORDER BY name;  -- 6 (dups kept)

-- === SECTION 2: INTERSECT (in both) ===
SELECT name FROM store_customers INTERSECT SELECT name FROM online_customers ORDER BY name;  -- Meena, Ravi

-- === SECTION 3: EXCEPT (first only - direction matters) ===
SELECT name FROM store_customers EXCEPT SELECT name FROM online_customers ORDER BY name;     -- Asha (store only)
SELECT name FROM online_customers EXCEPT SELECT name FROM store_customers ORDER BY name;     -- Sam (online only)

-- === SECTION 4: Rules ===
-- Both queries need the SAME number of columns, in compatible types.
-- Column names come from the FIRST query. One ORDER BY at the end sorts the whole result.

-- === SECTION 5: Common mistakes (real errors) ===
-- 1) different column counts:
--    SELECT name FROM store_customers UNION SELECT name, 1 FROM online_customers;
--    ERROR:  each UNION query must have the same number of columns
-- 2) UNION removes duplicates (slower) -> prefer UNION ALL when you do not need de-dup.
-- 3) EXCEPT keeps the FIRST query's rows only -> swap the queries if the answer is reversed.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. two lists -> UNION (duplicates disappear).
-- 2. same lists -> UNION ALL (duplicates return).
-- 3. INTERSECT -> names in both.
-- 4. EXCEPT -> first-only; then swap and compare.
-- 5. UNION with mismatched column counts -> read error -> fix.

-- ---------- SOLUTIONS ----------
SELECT name FROM store_customers UNION SELECT name FROM online_customers ORDER BY name;
SELECT name FROM store_customers UNION ALL SELECT name FROM online_customers ORDER BY name;
SELECT name FROM store_customers INTERSECT SELECT name FROM online_customers ORDER BY name;
SELECT name FROM store_customers EXCEPT SELECT name FROM online_customers ORDER BY name;      -- Asha
SELECT name FROM online_customers EXCEPT SELECT name FROM store_customers ORDER BY name;      -- Sam
-- 5: mismatched then fixed
-- SELECT name FROM store_customers UNION SELECT name, 1 FROM online_customers;   -- ERROR
SELECT name FROM store_customers UNION SELECT name FROM online_customers;          -- fixed
