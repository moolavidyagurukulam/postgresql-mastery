-- ============================================================
-- PostgreSQL Mastery  |  Class 27: Arrays in PostgreSQL
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 2: Data Types, Schema Design & Constraints
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Tested on PostgreSQL 17. Connect to a practice database first:
--   \c shop        (prompt becomes shop=#)
-- ============================================================
-- DEFINITIONS USED IN THIS CLASS
--   array        = one column value holding an ordered list of
--                  items that are all the same base type
--   element      = one item inside the array
--   subscript    = the position number used to reach an element
--   array literal= the {item,item} text form of an array
-- CRUCIAL RULE: PostgreSQL arrays are 1-BASED. The first element
--               is [1], NOT [0].
-- ============================================================


-- === SECTION 1: Declare an array column ======================
-- base type + [] = an array of that type
CREATE TABLE posts (
    title TEXT,        -- a single text value
    tags  TEXT[]       -- a LIST of text values (array)
);


-- === SECTION 2: Two ways to insert an array ==================
-- (A) ARRAY constructor:
INSERT INTO posts VALUES ('Intro', ARRAY['postgres','database']);
-- (B) Curly-brace literal:
INSERT INTO posts VALUES ('Guide', '{tutorial,beginner,sql}');

SELECT title, tags FROM posts;
-- Expected output (Postgres always displays arrays with {braces}):
--  title |          tags
-- -------+-------------------------
--  Intro | {postgres,database}
--  Guide | {tutorial,beginner,sql}


-- === SECTION 3: Read elements by subscript (1-BASED!) ========
SELECT title, tags[1] AS first_tag, tags[2] AS second_tag FROM posts;
-- Expected output:
--  title | first_tag | second_tag
-- -------+-----------+------------
--  Intro | postgres  | database
--  Guide | tutorial  | beginner

SELECT title, tags[0] AS position_zero FROM posts;
-- Expected output (position 0 does not exist -> NULL):
--  title | position_zero
-- -------+---------------
--  Intro |
--  Guide |


-- === SECTION 4: Search inside arrays with ANY / ALL ==========
SELECT title FROM posts WHERE 'postgres' = ANY(tags);
-- Expected output:
--  title
-- -------
--  Intro
-- ANY(array) = true if the value matches AT LEAST ONE element.
-- ALL(array) = true only if it matches EVERY element.


-- === SECTION 5: array_length + unnest ========================
SELECT title, array_length(tags, 1) AS tag_count FROM posts;
-- Expected output:
--  title | tag_count
-- -------+-----------
--  Intro |         2
--  Guide |         3
-- array_length(a, 1) = number of elements in dimension 1.

SELECT unnest(tags) AS every_tag FROM posts;
-- Expected output (one row per element):
--  every_tag
-- -----------
--  postgres
--  database
--  tutorial
--  beginner
--  sql
-- unnest(a) = expand the array into one row per element.


-- === SECTION 6: DEBUGGING LAB (real PG 17 error -> fix) ======
INSERT INTO posts VALUES ('Oops', 'postgres,database}');
--   ERROR:  malformed array literal: "postgres,database}"
--   DETAIL: Array value must start with "{" or dimension information.
-- FIX A: correct braces
INSERT INTO posts VALUES ('Oops', '{postgres,database}');       -- succeeds
-- FIX B: use the ARRAY constructor (no brace mistakes)
INSERT INTO posts VALUES ('Oops2', ARRAY['postgres','database']); -- succeeds


-- === SECTION 7: Common mistakes & fixes (reference) ==========
-- 'malformed array literal: "..."'      -> bad {} text -> fix braces or use ARRAY[...]
-- element is NULL unexpectedly          -> used [0] -> arrays are 1-based, use [1]
-- 'Array value must start with "{"'     -> missing opening brace -> wrap in {...}
-- (DESIGN) heavy query/join on elements -> slow/awkward -> normalize to a separate table


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: CREATE TABLE products (name TEXT, sizes TEXT[]); insert a shirt {S,M,L}.
-- 2. BASIC: Select sizes[1] (the first size) for every product.
-- 3. MEDIUM: Use array_length(sizes,1) to count sizes per product.
-- 4. MEDIUM: Find every product where 'L' = ANY(sizes).
-- 5. CHALLENGE: Force 'malformed array literal', fix it, unnest all sizes to one per line,
--            and explain in one sentence when to use a separate table instead of an array.


-- ============================================================
-- PRACTICE SOLUTIONS / ANSWER KEY
-- ============================================================
-- 1.
CREATE TABLE products (name TEXT, sizes TEXT[]);
INSERT INTO products VALUES ('Shirt', ARRAY['S','M','L']);

-- 2.
SELECT name, sizes[1] AS first_size FROM products;   -- S

-- 3.
SELECT name, array_length(sizes, 1) AS size_count FROM products;  -- 3

-- 4.
SELECT name FROM products WHERE 'L' = ANY(sizes);    -- Shirt

-- 5.
-- INSERT INTO products VALUES ('Cap', 'S,M}');       -- ERROR: malformed array literal
INSERT INTO products VALUES ('Cap', '{S,M}');         -- fixed
SELECT unnest(sizes) AS every_size FROM products;     -- one size per row
-- Use a separate table when each item has its own details, is shared across
-- many rows, or must be searched/joined/validated frequently (then normalize).
