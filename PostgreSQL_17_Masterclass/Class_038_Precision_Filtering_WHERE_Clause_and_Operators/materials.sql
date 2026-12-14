-- =============================================================
-- PostgreSQL Mastery - Class 38
-- Precision Filtering: The WHERE Clause, Boolean Logic, and IN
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
CREATE TABLE orders (order_id int PRIMARY KEY, amount numeric(10,2), status text);
INSERT INTO orders VALUES (1,1280.00,'paid'),(2,80.00,'paid'),(3,950.00,'pending');

-- === SECTION 1: Equality + comparison ===
SELECT name, city FROM customers WHERE city = 'Mumbai';   -- text in single quotes
SELECT name, price FROM products WHERE price > 100;       -- numbers bare

-- === SECTION 2: Boolean logic (AND / OR / NOT) ===
SELECT order_id, amount, status FROM orders WHERE status = 'paid' AND amount > 100;
SELECT name FROM products WHERE category = 'Home' OR category = 'Electronics';
SELECT name FROM products WHERE NOT category = 'Stationery';

-- === SECTION 3: IN + BETWEEN ===
SELECT name, category FROM products WHERE category IN ('Electronics','Home');
SELECT name, price FROM products WHERE price BETWEEN 100 AND 1000;  -- inclusive both ends

-- === SECTION 4: NULL handling (the trap) ===
SELECT name FROM customers WHERE email = NULL;       -- TRAP: 0 rows, no error
SELECT name FROM customers WHERE email IS NULL;      -- correct: rows with no email
SELECT name FROM customers WHERE email IS NOT NULL;  -- correct: rows that have an email

-- === SECTION 5: Common mistakes (real errors) ===
-- 1) = NULL returns nothing silently -> use IS NULL.
-- 2) text without quotes:
--    SELECT name FROM customers WHERE city = Mumbai;
--    ERROR:  column "mumbai" does not exist
-- 3) mixing AND/OR without parentheses changes meaning -> group: (a AND b) OR c

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. customers in Delhi.
-- 2. products with price > 500.
-- 3. products IN ('Electronics','Stationery').
-- 4. products priced BETWEEN 100 AND 1000.
-- 5. email = NULL (0 rows) vs email IS NULL - explain why the first fails.

-- ---------- SOLUTIONS ----------
SELECT * FROM customers WHERE city = 'Delhi';
SELECT name, price FROM products WHERE price > 500;
SELECT name, category FROM products WHERE category IN ('Electronics','Stationery');
SELECT name, price FROM products WHERE price BETWEEN 100 AND 1000;
SELECT name FROM customers WHERE email = NULL;    -- 0 rows (nothing equals NULL)
SELECT name FROM customers WHERE email IS NULL;   -- correct way
-- WHY: in SQL, NULL means "unknown", and nothing (not even NULL) is equal to NULL,
-- so "= NULL" is never true -> use IS NULL / IS NOT NULL.
