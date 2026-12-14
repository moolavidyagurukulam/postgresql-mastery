-- =============================================================
-- PostgreSQL Mastery - Class 42
-- Deleting Data: DELETE vs TRUNCATE TABLE (Dead Tuples vs Deallocation)
-- Phase 3: Basic & Intermediate SQL Queries
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE customers (customer_id int PRIMARY KEY, name text);
INSERT INTO customers VALUES (1,'Asha'),(2,'Ravi'),(3,'Meena');
CREATE TABLE orders (order_id int PRIMARY KEY, customer_id int REFERENCES customers(customer_id), status text);
INSERT INTO orders VALUES (1,1,'paid'),(2,2,'paid'),(3,1,'pending');

-- === SECTION 1: DELETE (chosen rows, needs WHERE) ===
SELECT count(*) FROM orders;                                   -- 3
DELETE FROM orders WHERE status = 'pending' RETURNING order_id, status;  -- DELETE 1 (order 3)
SELECT count(*) FROM orders;                                   -- 2
-- DELETE marks rows as "dead tuples"; VACUUM reclaims the space later.
-- NO WHERE = deletes EVERY row (no error!). Always preview with a SELECT first.

-- === SECTION 2: TRUNCATE (whole table, instant, no WHERE) ===
TRUNCATE TABLE orders;                                         -- frees all pages at once
SELECT count(*) FROM orders;                                   -- 0
-- TRUNCATE is still transactional in PostgreSQL (can ROLLBACK).

-- === SECTION 3: RESTART IDENTITY ===
CREATE TABLE logs (id int GENERATED ALWAYS AS IDENTITY, msg text);
INSERT INTO logs (msg) VALUES ('a'),('b'),('c');              -- ids 1,2,3
TRUNCATE TABLE logs RESTART IDENTITY;                         -- empty + reset counter
INSERT INTO logs (msg) VALUES ('fresh') RETURNING id, msg;    -- id = 1 again

-- === SECTION 4: Common mistakes (real errors) ===
-- 1) DELETE FROM orders;            -- no WHERE -> removes every row (no error)
-- 2) TRUNCATE a referenced table:
--    TRUNCATE TABLE customers;
--    ERROR:  cannot truncate a table referenced in a foreign key constraint
--    DETAIL: Table "orders" references "customers".
--    HINT:   Truncate table "orders" at the same time, or use TRUNCATE ... CASCADE.
-- 3) TRUNCATE ... WHERE ...         -- not allowed; use DELETE for filtered removal.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. DELETE one order by id ... RETURNING.
-- 2. Preview that delete with a matching SELECT.
-- 3. TRUNCATE a temp table; confirm count = 0.
-- 4. TRUNCATE ... RESTART IDENTITY; next insert starts at 1.
-- 5. BEGIN; DELETE with no WHERE; see count; ROLLBACK; prove rows returned.

-- ---------- SOLUTIONS ----------
INSERT INTO orders VALUES (4,2,'cancelled');
SELECT * FROM orders WHERE order_id = 4;                      -- preview
DELETE FROM orders WHERE order_id = 4 RETURNING order_id;     -- DELETE 1

CREATE TEMP TABLE scratch (x int);
INSERT INTO scratch VALUES (1),(2),(3);
TRUNCATE TABLE scratch;
SELECT count(*) FROM scratch;                                 -- 0

TRUNCATE TABLE logs RESTART IDENTITY;
INSERT INTO logs (msg) VALUES ('again') RETURNING id;        -- 1

BEGIN;
  DELETE FROM orders;            -- removes all (see the count)
  SELECT count(*) FROM orders;   -- 0 inside the transaction
ROLLBACK;
SELECT count(*) FROM orders;     -- rows are back - ROLLBACK undid it
