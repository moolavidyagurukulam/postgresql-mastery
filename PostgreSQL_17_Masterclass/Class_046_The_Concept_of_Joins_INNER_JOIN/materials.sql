-- =============================================================
-- PostgreSQL Mastery - Class 46
-- The Concept of Joins: Cartesian Products and the INNER JOIN
-- Phase 3: Basic & Intermediate SQL Queries
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup (Sam Guest has NO orders - watch him disappear in an INNER JOIN)
CREATE TABLE customers (customer_id int PRIMARY KEY, name text, city text);
INSERT INTO customers VALUES (1,'Asha Rao','Mumbai'),(2,'Ravi Kumar','Delhi'),
                             (3,'Meena Iyer','Mumbai'),(4,'Sam Guest','Pune');
CREATE TABLE products (product_id int PRIMARY KEY, name text, price numeric(10,2));
INSERT INTO products VALUES (1,'Keyboard',1200.00),(2,'Notebook',80.00),(3,'Desk Lamp',950.00);
CREATE TABLE orders (order_id int PRIMARY KEY, customer_id int REFERENCES customers(customer_id), amount numeric(10,2));
INSERT INTO orders VALUES (1,1,1280.00),(2,2,80.00),(3,1,950.00);   -- customers 1 and 2 only

-- === SECTION 1: Cartesian product (every pair - rarely wanted) ===
SELECT count(*) AS cartesian FROM customers, products;   -- 4 x 3 = 12

-- === SECTION 2: INNER JOIN (keep only matching pairs) ===
SELECT o.order_id, c.name, o.amount
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;
--  1 Asha Rao 1280 | 2 Ravi Kumar 80 | 3 Asha Rao 950
--  Sam Guest (no orders) does NOT appear - inner join keeps only matches.

-- === SECTION 3: JOIN + WHERE together ===
SELECT o.order_id, c.name, o.amount
FROM orders o JOIN customers c ON o.customer_id = c.customer_id
WHERE o.amount > 500;                     -- only the bigger orders

-- === SECTION 4: Common mistakes (real errors) ===
-- 1) ambiguous column (exists in both tables):
--    SELECT customer_id FROM orders JOIN customers ON orders.customer_id = customers.customer_id;
--    ERROR:  column reference "customer_id" is ambiguous
--    FIX: qualify it -> o.customer_id  (or c.customer_id)
-- 2) a plain comma with no ON -> Cartesian product. Always use JOIN ... ON.
-- 3) joining on the wrong columns -> plausible but WRONG rows. Join FK = PK.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. Cartesian product with a comma; COUNT the rows.
-- 2. INNER JOIN orders + customers on customer_id (order_id, name).
-- 3. alias both tables and qualify every column.
-- 4. add WHERE o.amount > 500 to the join.
-- 5. trigger "column reference is ambiguous", then qualify to fix.

-- ---------- SOLUTIONS ----------
SELECT count(*) FROM customers, products;                 -- 12
SELECT o.order_id, c.name FROM orders o JOIN customers c ON o.customer_id = c.customer_id;
SELECT o.order_id, c.name, o.amount
  FROM orders o JOIN customers c ON o.customer_id = c.customer_id;
SELECT o.order_id, c.name, o.amount
  FROM orders o JOIN customers c ON o.customer_id = c.customer_id
  WHERE o.amount > 500;
-- 5: ambiguous then fixed
-- SELECT customer_id FROM orders o JOIN customers c ON o.customer_id = c.customer_id;  -- ERROR
SELECT o.customer_id FROM orders o JOIN customers c ON o.customer_id = c.customer_id;   -- fixed
