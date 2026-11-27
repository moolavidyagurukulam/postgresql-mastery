-- ============================================================
-- PostgreSQL Mastery  |  Class 23: Numeric Data Types
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 2: Data Types, Schema Design & Constraints
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Every command below was tested on PostgreSQL 17. Connect to a
-- practice database first, e.g.:   \c shop
-- Your prompt will look like:  shop=#
-- ============================================================
-- DEFINITIONS USED IN THIS CLASS
--   data type  = the kind of value a column may hold
--   integer    = a whole number, no fractional part
--   decimal    = a number with a fractional part
--   overflow   = a value grew larger than the type can store
--   byte       = basic unit of storage (8 bits)
--   footprint  = number of bytes one value takes on disk
--   precision  = total number of digits (NUMERIC)
--   scale      = digits after the decimal point (NUMERIC)
--   floating point = a fast BINARY APPROXIMATION of a number
-- ============================================================


-- === SECTION 1: The numeric family at a glance ===============
-- Type             Bytes     Range / Notes
-- SMALLINT         2 bytes   -32768 .. +32767 (whole)
-- INTEGER          4 bytes   approx -2.1B .. +2.1B (whole)
-- BIGINT           8 bytes   approx -9.2 quintillion .. +9.2 quintillion
-- NUMERIC(p,s)     variable  EXACT decimals, no practical limit, slower
-- REAL             4 bytes   ~6 digits, FAST but APPROXIMATE
-- DOUBLE PRECISION 8 bytes   ~15 digits, FAST but APPROXIMATE


-- === SECTION 2: Prove the footprints with pg_column_size =====
CREATE TABLE num_demo (a SMALLINT, b INTEGER, c BIGINT);
INSERT INTO num_demo VALUES (100, 100, 100);

SELECT pg_column_size(a) AS smallint_bytes,   -- expect 2
       pg_column_size(b) AS integer_bytes,    -- expect 4
       pg_column_size(c) AS bigint_bytes      -- expect 8
FROM num_demo;
-- Expected output:
--  smallint_bytes | integer_bytes | bigint_bytes
-- ----------------+---------------+--------------
--               2 |             4 |            8
-- (1 row)


-- === SECTION 3: NUMERIC for EXACT money ======================
-- NUMERIC(10,2) = 10 total digits, 2 after the point.
-- Allows up to 99,999,999.99  (8 digits before the point).
CREATE TABLE products (name TEXT, price NUMERIC(10,2));
INSERT INTO products VALUES ('Laptop', 999.99);

SELECT name, price FROM products;
-- Expected output:
--   name  | price
-- --------+--------
--  Laptop | 999.99
-- (1 row)


-- === SECTION 4: Floats are APPROXIMATE (the famous trap) =====
SELECT 0.1::double precision + 0.2::double precision AS float_math;
-- Expected output:
--      float_math
-- ----------------------
--  0.30000000000000004      <- rounding tail! NEVER use for money

SELECT 0.1::numeric + 0.2::numeric AS exact_math;
-- Expected output:
--  exact_math
-- ------------
--         0.3               <- NUMERIC is exact


-- === SECTION 5: DEBUGGING LAB (real PG 17 errors -> fixes) ===
-- ERROR 1: smallint out of range
CREATE TABLE t (qty SMALLINT);
INSERT INTO t VALUES (50000);
--   ERROR:  smallint out of range
-- FIX: widen the type to INTEGER
ALTER TABLE t ALTER COLUMN qty TYPE INTEGER;
INSERT INTO t VALUES (50000);          -- now succeeds: INSERT 0 1

-- ERROR 2: numeric field overflow
INSERT INTO products VALUES ('Mansion', 123456789.00);
--   ERROR:  numeric field overflow
--   DETAIL: A field with precision 10, scale 2 must round to an
--           absolute value less than 10^8.
-- FIX: increase the precision so more whole digits fit
ALTER TABLE products ALTER COLUMN price TYPE NUMERIC(12,2);
INSERT INTO products VALUES ('Mansion', 123456789.00);  -- now succeeds


-- === SECTION 6: Common errors & fixes (reference) ============
-- 'integer out of range'                         -> value over ~2.1B -> use BIGINT
-- 'smallint out of range'                         -> value over 32767 -> use INTEGER
-- 'numeric field overflow'                        -> too many digits before point -> raise precision
-- (SILENT) money in REAL/DOUBLE rounds            -> use NUMERIC for money
-- 'invalid input syntax for type integer: "ten"'  -> text given, not a number -> insert a digit


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: CREATE TABLE employees (id INTEGER, age SMALLINT).
-- 2. BASIC: Insert one row, confirm pg_column_size(age) = 2.
-- 3. MEDIUM: CREATE TABLE invoices (amount NUMERIC(10,2)); insert 12345.67.
-- 4. MEDIUM: Force 'numeric field overflow' by inserting 100000000 into
--            invoices.amount, then ALTER the column so it fits.
-- 5. CHALLENGE: SELECT 0.1+0.2 as double precision, then as NUMERIC.
--            Explain the tail in one sentence.


-- ============================================================
-- PRACTICE SOLUTIONS / ANSWER KEY
-- ============================================================
-- 1.
CREATE TABLE employees (id INTEGER, age SMALLINT);

-- 2.
INSERT INTO employees VALUES (1, 30);
SELECT pg_column_size(age) AS age_bytes FROM employees;  -- expect 2

-- 3.
CREATE TABLE invoices (amount NUMERIC(10,2));
INSERT INTO invoices VALUES (12345.67);

-- 4.
-- INSERT INTO invoices VALUES (100000000);   -- ERROR: numeric field overflow
ALTER TABLE invoices ALTER COLUMN amount TYPE NUMERIC(12,2);
INSERT INTO invoices VALUES (100000000);      -- now succeeds

-- 5.
SELECT 0.1::double precision + 0.2::double precision AS float_result;  -- 0.30000000000000004
SELECT 0.1::numeric + 0.2::numeric            AS numeric_result;       -- 0.3
-- Explanation: DOUBLE PRECISION stores a binary APPROXIMATION, so tiny
-- rounding errors appear; NUMERIC stores the value exactly, so 0.1+0.2 = 0.3.
