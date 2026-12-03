-- =============================================================
-- PostgreSQL Mastery - Class 55
-- The Anatomy of a VIEW: What, Why Invented, Where Used, and Limitations
-- Phase 4: Advanced SQL, Views, CTEs & Windows
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE orders (order_id int, customer text, amount numeric);
INSERT INTO orders VALUES (1,'Asha',1280),(2,'Ravi',80),(3,'Asha',950),(4,'Meena',500);

-- === SECTION 1: Create and query a view ===
CREATE VIEW big_orders AS
    SELECT order_id, customer, amount FROM orders WHERE amount > 500;
SELECT * FROM big_orders ORDER BY amount DESC;      -- order 1 (1280), order 3 (950)

-- === SECTION 2: A view is always live ===
INSERT INTO orders VALUES (5,'Sam',2000);           -- add a new qualifying row
SELECT * FROM big_orders ORDER BY amount DESC;      -- now shows Sam 2000 too - no view change needed
-- confirm it is a view (run in psql):  \d big_orders   -> 'View "public.big_orders"'
--                                      \d+ big_orders  -> shows the stored definition

-- === SECTION 3: Change / remove a view ===
CREATE OR REPLACE VIEW big_orders AS
    SELECT order_id, customer, amount FROM orders WHERE amount >= 1000;   -- redefine
SELECT * FROM big_orders ORDER BY amount DESC;      -- now only >= 1000
-- DROP VIEW big_orders;                            -- remove it

-- === SECTION 4: Why views ===
-- Simplicity (hide a complex query), Consistency (one definition), Security (expose only
-- chosen columns/rows), Abstraction (change tables, keep the view's output stable).
-- LIMITATION: a plain view stores NO results - it re-runs its query each time (no caching).
-- For caching an expensive query, use a MATERIALIZED view (next class).

-- === SECTION 5: Common mistakes ===
-- 1) a plain view does NOT make a slow query fast (it re-runs it) -> use a materialized view.
-- 2) a view depends on its tables: DROP TABLE is blocked -> DROP the view first, or DROP ... CASCADE.
-- 3) SELECT * in a view can break if columns change later -> list explicit columns.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. CREATE VIEW big_orders (amount > N).
-- 2. SELECT * FROM the view.
-- 3. insert a qualifying row -> it appears automatically.
-- 4. \d and \d+ on the view.
-- 5. a join-view exposing only safe columns; grant access to it, not the tables.

-- ---------- SOLUTIONS ----------
DROP VIEW IF EXISTS big_orders;
CREATE VIEW big_orders AS SELECT order_id, customer, amount FROM orders WHERE amount > 500;
SELECT * FROM big_orders;
INSERT INTO orders VALUES (6,'Riya',700);
SELECT * FROM big_orders ORDER BY amount DESC;      -- Riya 700 now appears
-- 5: a safe window over a join (example shape):
CREATE TABLE customers (customer text PRIMARY KEY, phone text, secret text);
INSERT INTO customers VALUES ('Asha','99999','ssn-1');
CREATE VIEW customer_public AS SELECT customer, phone FROM customers;  -- hides 'secret'
-- GRANT SELECT ON customer_public TO some_role;   -- grant the VIEW, not the base table
SELECT * FROM customer_public;   -- only safe columns are exposed
