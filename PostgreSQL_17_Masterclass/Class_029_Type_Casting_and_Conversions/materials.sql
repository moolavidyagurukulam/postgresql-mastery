-- ============================================================
-- PostgreSQL Mastery  |  Class 29: Type Casting & Conversions
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 2: Data Types, Schema Design & Constraints
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Casting = converting a value from one data type into another.
-- Two explicit tools (same result):
--    CAST(value AS type)   -- standard, portable SQL
--    value::type           -- PostgreSQL :: (double colon) shorthand
-- Run everything in psql. Your prompt may look like:  shop=#
-- ============================================================


-- === SECTION 1: Explicit casts - both forms ==================
-- Text that LOOKS like a number is still text until you cast it.
SELECT '100'::INTEGER        AS shorthand;   -- :: operator
SELECT CAST('100' AS INTEGER) AS standard;   -- CAST(...) form
-- Expected reply (both):
--  shorthand
-- -----------
--        100
-- Right-aligned 100 proves it is now an integer, not text.


-- === SECTION 2: Common, everyday casts =======================
-- text -> integer
SELECT '250'::INTEGER             AS t_to_int;
-- integer -> numeric (exact decimal; keeps precision)
SELECT 7::NUMERIC                 AS i_to_num;
-- text -> date (a real calendar value you can sort / add days to)
SELECT '2026-03-15'::DATE         AS t_to_date;
-- numeric -> text (so you can concatenate it into a message)
SELECT 19.99::TEXT || ' only!'    AS price_label;
-- Expected:
--  t_to_int | i_to_num |  t_to_date  |  price_label
-- ----------+----------+-------------+----------------
--       250 |        7 | 2026-03-15  | 19.99 only!


-- === SECTION 3: SAFE vs LOSSY casts ==========================
-- SAFE (widening): nothing is lost
SELECT 5::NUMERIC AS safe_widen;        -- 5 -> 5  (now decimal-capable)

-- LOSSY (narrowing): the fractional part is DROPPED, not rounded
SELECT 9.9::INTEGER AS lossy_narrow;    -- 9.9 -> 9   (the .9 is gone!)
-- Expected:
--  lossy_narrow
-- --------------
--             9
-- Lesson: cast money/totals to NUMERIC, never to INTEGER.


-- === SECTION 4: DEBUGGING LAB ================================
-- Error you WILL hit when text is not a valid number:
--   shop=# SELECT 'abc'::INTEGER;
--   ERROR:  invalid input syntax for type integer: "abc"
--   LINE 1: SELECT 'abc'::INTEGER;
--                  ^
--
-- FIX 1: only cast rows that are genuinely numeric
--   (~ is the regex-match operator; '^[0-9]+$' = digits only)
-- SELECT val::INTEGER FROM import WHERE val ~ '^[0-9]+$';
--
-- FIX 2 (PostgreSQL 16+/17): validate first, bad -> skipped
-- SELECT val::INTEGER
-- FROM import
-- WHERE pg_input_is_valid(val, 'integer');


-- === SECTION 5: Common errors & fixes (reference) ============
-- 'invalid input syntax for type integer: "abc"' -> not a number -> clean/filter, or pg_input_is_valid()
-- 'integer out of range'                          -> too big for int4 -> cast to BIGINT
-- 'date/time field value out of range: "..."'     -> wrong date order -> use 'YYYY-MM-DD'
-- '(no error, wrong totals)'                       -> lossy int cast dropped decimals -> use NUMERIC
-- 'cannot cast type record to ...'                 -> casting a whole row -> cast a single column


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: Cast the text 250 to an integer using the :: operator.
-- 2. BASIC: Cast the text 250 using CAST(... AS INTEGER). Same result?
-- 3. MEDIUM: Cast the text 2026-12-25 to a DATE and SELECT it.
-- 4. MEDIUM: Cast 9.9 to INTEGER. In one line, what happened to the .9?
-- 5. CHALLENGE: A text column holds 10, 20, and nope. Cast ONLY the
--    valid numbers to integer and skip nope WITHOUT an error.


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1.
SELECT '250'::INTEGER;

-- 2.
SELECT CAST('250' AS INTEGER);
-- Yes - identical result (250). :: is just shorthand for CAST.

-- 3.
SELECT '2026-12-25'::DATE;

-- 4.
SELECT 9.9::INTEGER;        -- result: 9
-- The .9 was TRUNCATED (chopped off), not rounded. Narrowing is lossy.

-- 5.   Build a tiny demo table, then filter before casting.
CREATE TABLE cast_demo (val TEXT);
INSERT INTO cast_demo (val) VALUES ('10'), ('20'), ('nope');

-- Option A: regex filter
SELECT val::INTEGER AS n
FROM cast_demo
WHERE val ~ '^[0-9]+$';
-- Expected:
--  n
-- ----
--  10
--  20
-- (2 rows)  -- 'nope' is skipped, no error

-- Option B (PostgreSQL 16+/17): validate with pg_input_is_valid
SELECT val::INTEGER AS n
FROM cast_demo
WHERE pg_input_is_valid(val, 'integer');

-- Cleanup
DROP TABLE cast_demo;
