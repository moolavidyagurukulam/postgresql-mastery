-- ============================================================
-- PostgreSQL Mastery  |  Class 24: Character & String Data Types
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 2: Data Types, Schema Design & Constraints
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Tested on PostgreSQL 17. Connect to a practice database first:
--   \c shop        (prompt becomes shop=#)
-- ============================================================
-- DEFINITIONS USED IN THIS CLASS
--   string          = a piece of text (name, email, paragraph)
--   footprint       = number of bytes a value takes on disk
--   fixed length    = always the same size (CHAR pads with blanks)
--   variable length = size matches the actual text (VARCHAR, TEXT)
-- KEY TRUTH: In PostgreSQL, VARCHAR and TEXT are stored IDENTICALLY
--            and perform IDENTICALLY. Only CHAR pads/wastes space.
-- ============================================================


-- === SECTION 1: The three string types =======================
-- Type        Stores                          Limit        Speed
-- CHAR(n)     exactly n chars (PADS w/ blanks) fixed n      pads (avoid)
-- VARCHAR(n)  actual text + tiny header        rejects > n  same as TEXT
-- TEXT        actual text + tiny header        none         same as VARCHAR


-- === SECTION 2: Prove CHAR padding wastes space ==============
CREATE TABLE s_demo (fixed CHAR(10), flex VARCHAR(10));
INSERT INTO s_demo VALUES ('Ravi', 'Ravi');

SELECT length(fixed)          AS char_len,       -- expect 10 (padded!)
       length(flex)           AS varchar_len,    -- expect 4
       pg_column_size(fixed)  AS char_bytes,     -- expect 11
       pg_column_size(flex)   AS varchar_bytes   -- expect 5
FROM s_demo;
-- Expected output:
--  char_len | varchar_len | char_bytes | varchar_bytes
-- ----------+-------------+------------+---------------
--        10 |           4 |         11 |             5
-- length() counts characters; pg_column_size() counts bytes on disk.


-- === SECTION 3: TEXT and VARCHAR are stored IDENTICALLY ======
CREATE TABLE t_demo (a TEXT, b VARCHAR(50));
INSERT INTO t_demo VALUES ('Knowledge', 'Knowledge');

SELECT pg_column_size(a) AS text_bytes,      -- expect 10
       pg_column_size(b) AS varchar_bytes    -- expect 10
FROM t_demo;
-- Expected output:
--  text_bytes | varchar_bytes
-- ------------+---------------
--          10 |            10
-- Identical bytes -> TEXT has NO storage or speed penalty vs VARCHAR.


-- === SECTION 4: When to set a length limit ===================
-- Use VARCHAR(n) when a REAL-WORLD rule exists:
--   country_code VARCHAR(2)   -- ISO 2-letter code
--   phone        VARCHAR(15)  -- international numbers
--   ifsc         VARCHAR(11)  -- Indian bank code
-- Use TEXT for free-form input:
--   comment, bio, description, address
-- Rule of thumb: when unsure, use TEXT.


-- === SECTION 5: DEBUGGING LAB (real PG 17 error -> fix) ======
CREATE TABLE codes (code VARCHAR(5));
INSERT INTO codes VALUES ('ABCDEFGH');
--   ERROR:  value too long for type character varying(5)
-- FIX A: the longer value is valid -> widen the column
ALTER TABLE codes ALTER COLUMN code TYPE VARCHAR(10);
INSERT INTO codes VALUES ('ABCDEFGH');   -- now succeeds: INSERT 0 1
-- FIX B: the value is garbage -> keep the limit, correct the input


-- === SECTION 6: Common mistakes & fixes (reference) ==========
-- 'value too long for type character varying(n)' -> exceeded limit -> widen or fix input
-- (SILENT) CHAR comparisons fail                  -> hidden trailing blanks -> use VARCHAR/TEXT
-- (MYTH) 'TEXT is slower than VARCHAR'            -> false -> use TEXT freely
-- (DESIGN) VARCHAR(20) for email                 -> rejects valid long emails -> use TEXT


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: CREATE TABLE contacts (name TEXT, country_code VARCHAR(2)).
-- 2. BASIC: Store 'Ravi' in a CHAR(10) column; confirm length() = 10.
-- 3. MEDIUM: Store the same word in TEXT and VARCHAR(50); compare pg_column_size.
-- 4. MEDIUM: Force 'value too long' on a VARCHAR(2) column, then widen it.
-- 5. CHALLENGE: One sentence - why is CHAR(100) for a name a bad idea? (use "padding")


-- ============================================================
-- PRACTICE SOLUTIONS / ANSWER KEY
-- ============================================================
-- 1.
CREATE TABLE contacts (name TEXT, country_code VARCHAR(2));

-- 2.
CREATE TABLE pad_check (c CHAR(10));
INSERT INTO pad_check VALUES ('Ravi');
SELECT length(c) AS char_len FROM pad_check;   -- expect 10 (6 blanks added)

-- 3.
CREATE TABLE same_bytes (a TEXT, b VARCHAR(50));
INSERT INTO same_bytes VALUES ('Database', 'Database');
SELECT pg_column_size(a) AS text_bytes, pg_column_size(b) AS varchar_bytes
FROM same_bytes;                                -- both 9 -> identical

-- 4.
CREATE TABLE cc (code VARCHAR(2));
-- INSERT INTO cc VALUES ('IND');               -- ERROR: value too long for type character varying(2)
ALTER TABLE cc ALTER COLUMN code TYPE VARCHAR(3);
INSERT INTO cc VALUES ('IND');                  -- now succeeds

-- 5.
-- CHAR(100) pads every short name with blank spaces up to 100 characters,
-- wasting disk space and letting hidden padding break comparisons and searches.
