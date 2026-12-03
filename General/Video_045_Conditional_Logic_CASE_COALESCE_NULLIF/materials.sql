-- =============================================================
-- PostgreSQL Mastery - Class 45
-- Conditional SQL Logic: CASE ... WHEN, COALESCE, and NULLIF
-- Phase 3: Basic & Intermediate SQL Queries
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE products (product_id int PRIMARY KEY, name text, price numeric(10,2));
INSERT INTO products VALUES (1,'Keyboard',1200.00),(2,'Notebook',80.00),(3,'Desk Lamp',950.00);
CREATE TABLE customers (customer_id int PRIMARY KEY, name text, email text);
INSERT INTO customers VALUES (1,'Asha Rao','asha@example.com'),(2,'Ravi Kumar','ravi@example.com'),
                             (3,'Meena Iyer','meena@example.com'),(4,'Sam Guest',NULL);

-- === SECTION 1: CASE (if-then-else) ===
SELECT name, price,
       CASE WHEN price > 1000 THEN 'premium'
            WHEN price > 100  THEN 'mid'
            ELSE 'budget' END AS tier
FROM products;
--  Keyboard premium | Notebook budget | Desk Lamp mid

-- === SECTION 2: COALESCE (first non-null) ===
SELECT name, COALESCE(email, 'no email on file') AS contact FROM customers;
--  Sam Guest -> 'no email on file'

-- === SECTION 3: NULLIF (null if equal) ===
SELECT NULLIF(10, 10) AS same,   -- NULL (equal)
       NULLIF(10, 5)  AS diff;   -- 10   (differ)
-- classic trick: safe division (divisor 0 -> NULL instead of a crash)
SELECT 100 / NULLIF(0, 0) AS safe_div;   -- NULL, no divide-by-zero error

-- === SECTION 4: Simple vs searched CASE ===
SELECT CASE 'pending'
            WHEN 'paid'    THEN 'done'
            WHEN 'pending' THEN 'waiting'
            ELSE 'unknown' END AS status_label;   -- simple form (compare one value)

-- === SECTION 5: Common mistakes ===
-- 1) CASE without END -> syntax error. Always close with END.
-- 2) CASE with no ELSE -> unmatched rows become NULL (silent). Add ELSE for a guaranteed value.
-- 3) NULLIF(a,b) returns NULL when a = b (equal), not when they differ.
-- 4) COALESCE skips only NULL; an empty string '' is a real value (handle it separately).

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. CASE -> premium/mid/budget by price.
-- 2. COALESCE(email, 'no email on file').
-- 3. NULLIF(5,5) and NULLIF(5,9) - predict then test.
-- 4. safe division with NULLIF(divisor, 0).
-- 5. CASE bucket an amount + COALESCE a nullable column together.

-- ---------- SOLUTIONS ----------
SELECT name, CASE WHEN price > 1000 THEN 'premium' WHEN price > 100 THEN 'mid' ELSE 'budget' END AS tier FROM products;
SELECT name, COALESCE(email, 'no email on file') FROM customers;
SELECT NULLIF(5,5) AS a, NULLIF(5,9) AS b;      -- NULL, 5
SELECT 50 / NULLIF(0,0) AS safe;                -- NULL
-- combine CASE + COALESCE: bucket a possibly-null amount
CREATE TABLE sales (id int, amount numeric);
INSERT INTO sales VALUES (1, 5000), (2, NULL), (3, 50);
SELECT id,
       CASE WHEN COALESCE(amount,0) >= 1000 THEN 'big'
            WHEN COALESCE(amount,0) > 0     THEN 'small'
            ELSE 'none' END AS bucket
FROM sales;   -- NULL amount -> treated as 0 -> 'none'
