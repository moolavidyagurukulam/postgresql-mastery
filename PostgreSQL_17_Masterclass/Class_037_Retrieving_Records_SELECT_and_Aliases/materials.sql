-- =============================================================
-- PostgreSQL Mastery - Class 37
-- Retrieving Records: SELECT, Expressions, Column Aliasing, and Formatting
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
CREATE TABLE products (product_id int PRIMARY KEY, name text, price numeric(10,2), category text);
INSERT INTO products VALUES
 (1,'Keyboard',1200.00,'Electronics'),
 (2,'Notebook',80.00,'Stationery'),
 (3,'Desk Lamp',950.00,'Home');

-- === SECTION 1: Choose columns ===
SELECT name, city FROM customers;         -- only these two columns, in this order
SELECT * FROM customers;                  -- every column (quick explore only)

-- === SECTION 2: Expressions + aliases ===
SELECT name AS product, price, price * 1.18 AS price_with_tax FROM products;
--  price_with_tax = price + 18% tax, computed per row

-- === SECTION 3: Concatenation (||) ===
SELECT name || ' from ' || city AS label FROM customers;   -- 'Asha Rao from Mumbai'

-- === SECTION 4: DISTINCT + LIMIT ===
SELECT DISTINCT city FROM customers;      -- unique cities: Mumbai, Delhi
SELECT name, price FROM products LIMIT 2; -- first 2 rows only

-- === SECTION 5: Common mistakes (real errors) ===
-- 1) misspelled column:
--    SELECT naem FROM customers;
--    ERROR:  column "naem" does not exist
--    HINT:   Perhaps you meant to reference the column "customers.name".
-- 2) SELECT * in app code -> a new column later silently changes results -> list explicit columns.
-- 3) column order in SELECT = output order.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. SELECT name, price FROM products.
-- 2. Add price * 1.18 AS price_with_tax.
-- 3. name || ' - ' || category AS label.
-- 4. SELECT DISTINCT category FROM products.
-- 5. Trigger "column does not exist", read the HINT, then fix.

-- ---------- SOLUTIONS ----------
SELECT name, price FROM products;
SELECT name, price, price * 1.18 AS price_with_tax FROM products;
SELECT name || ' - ' || category AS label FROM products;
SELECT DISTINCT category FROM products;
-- 5: error then fix
-- SELECT prize FROM products;           -- ERROR: column "prize" does not exist (HINT: price)
SELECT price FROM products;              -- fixed
