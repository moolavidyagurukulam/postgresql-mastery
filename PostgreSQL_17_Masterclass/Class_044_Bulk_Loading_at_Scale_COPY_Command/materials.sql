-- =============================================================
-- PostgreSQL Mastery - Class 44
-- Bulk Loading at Scale: The COPY Command (CSV, TSV, and High-Speed STDIN)
-- Phase 3: Basic & Intermediate SQL Queries
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- === SECTION 1: COPY FROM STDIN (load CSV data) ===
CREATE TABLE cities (name text, pop int);
COPY cities (name, pop) FROM STDIN WITH (FORMAT csv);
Mumbai,20000000
Delhi,19000000
Pune,7000000
\.
SELECT * FROM cities;      -- 3 rows loaded (COPY 3)

-- === SECTION 2: COPY TO STDOUT (export CSV) ===
COPY cities TO STDOUT WITH (FORMAT csv, HEADER);
-- name,pop
-- Mumbai,20000000
-- ...

-- === SECTION 3: COPY vs \copy ===
-- COPY (server-side): reads/writes a file on the DATABASE SERVER's machine, needs privileges:
--   COPY cities FROM '/var/lib/postgresql/data.csv' WITH (FORMAT csv, HEADER);
-- \copy (client-side, a psql command): reads a file on YOUR OWN computer:
--   \copy cities FROM 'C:/Users/me/data.csv' WITH (FORMAT csv, HEADER)
-- For your own local files, ALWAYS use \copy.

-- === SECTION 4: TSV + exporting a query ===
CREATE TABLE t (a text, b text);
COPY t FROM STDIN WITH (FORMAT csv, DELIMITER E'\t');
one	two
three	four
\.
SELECT * FROM t;
-- export a QUERY (not just a table):
COPY (SELECT name, pop FROM cities WHERE pop > 10000000) TO STDOUT WITH (FORMAT csv, HEADER);

-- === SECTION 5: Common mistakes (real errors) ===
-- 1) server-side COPY on a local file:
--    COPY cities FROM '/tmp/does_not_exist.csv' WITH (FORMAT csv);
--    ERROR:  could not open file "/tmp/does_not_exist.csv" for reading: No such file or directory
--    HINT:   ... You may want a client-side facility such as psql's \copy.
-- 2) forgot HEADER -> the header row loads as data -> type error.
-- 3) column list does not match the file's columns/order.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. CREATE TABLE products_load (...).
-- 2. COPY ... FROM STDIN (FORMAT csv); 3 rows; end with \.
-- 3. COPY ... TO STDOUT (FORMAT csv, HEADER).
-- 4. load a local CSV with psql \copy.
-- 5. server COPY from a missing path -> read error+hint -> switch to \copy.

-- ---------- SOLUTIONS ----------
CREATE TABLE products_load (sku text, name text, price numeric);
COPY products_load (sku, name, price) FROM STDIN WITH (FORMAT csv);
A1,Keyboard,1200
B2,Mouse,450
C3,Monitor,9000
\.
SELECT * FROM products_load;
COPY products_load TO STDOUT WITH (FORMAT csv, HEADER);
-- 4 & 5 use \copy / a real file on your machine (client-side):
--   \copy products_load FROM 'my_products.csv' WITH (FORMAT csv, HEADER)
