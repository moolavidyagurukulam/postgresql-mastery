-- =============================================================
-- PostgreSQL Mastery - Class 40
-- Sorting and Pagination: ORDER BY, NULLS FIRST/LAST, LIMIT, and OFFSET Hazards
-- Phase 3: Basic & Intermediate SQL Queries
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE customers (customer_id int PRIMARY KEY, name text, city text);
INSERT INTO customers VALUES (1,'Asha Rao','Mumbai'),(2,'Ravi Kumar','Delhi'),(3,'Meena Iyer','Mumbai');
CREATE TABLE products (product_id int PRIMARY KEY, name text, price numeric(10,2));
INSERT INTO products VALUES (1,'Keyboard',1200.00),(2,'Notebook',80.00),(3,'Desk Lamp',950.00);
CREATE TABLE scores (player text, score int);  -- score nullable
INSERT INTO scores VALUES ('Asha',90),('Ravi',NULL),('Meena',75),('Sam',90);

-- === SECTION 1: ORDER BY (ASC default, DESC to reverse) ===
SELECT name, price FROM products ORDER BY price ASC;    -- cheapest first (default)
SELECT name, price FROM products ORDER BY price DESC;   -- priciest first
-- multi-column: city decides, name breaks ties
SELECT name, city FROM customers ORDER BY city ASC, name ASC;

-- === SECTION 2: NULLS placement ===
SELECT player, score FROM scores ORDER BY score DESC;            -- DESC default -> NULL FIRST
SELECT player, score FROM scores ORDER BY score DESC NULLS LAST; -- NULL pushed to bottom
SELECT player, score FROM scores ORDER BY score ASC  NULLS FIRST;
-- Defaults to remember: DESC -> NULLs first, ASC -> NULLs last.

-- === SECTION 3: LIMIT + OFFSET (pagination) ===
SELECT name, price FROM products ORDER BY price DESC LIMIT 2 OFFSET 0;  -- page 1
SELECT name, price FROM products ORDER BY price DESC LIMIT 2 OFFSET 2;  -- page 2
-- Page N = LIMIT size OFFSET (N-1)*size.  ALWAYS pair LIMIT with ORDER BY.

-- === SECTION 4: Keyset / seek pagination (fast at any depth) ===
-- Instead of a big OFFSET, ask for rows AFTER the last value you saw:
SELECT product_id, name FROM products WHERE product_id > 1 ORDER BY product_id LIMIT 2;

-- === SECTION 5: Common mistakes ===
-- 1) no ORDER BY -> order not guaranteed (looks sorted on small tables, jumbles on big).
-- 2) LIMIT without ORDER BY -> unpredictable rows.
-- 3) NULLs appear first under DESC by default -> add NULLS LAST.
-- 4) deep OFFSET is slow (walks past all skipped rows) -> use keyset pagination.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. products cheapest first.
-- 2. products priciest first.
-- 3. customers by city, then name.
-- 4. top 2 priciest products.
-- 5. nullable column: compare DESC vs DESC NULLS LAST; explain where NULL lands.

-- ---------- SOLUTIONS ----------
SELECT name, price FROM products ORDER BY price ASC;
SELECT name, price FROM products ORDER BY price DESC;
SELECT name, city FROM customers ORDER BY city, name;
SELECT name, price FROM products ORDER BY price DESC LIMIT 2;
SELECT player, score FROM scores ORDER BY score DESC;            -- NULL on top (default)
SELECT player, score FROM scores ORDER BY score DESC NULLS LAST; -- NULL at bottom
-- WHY: under DESC, PostgreSQL defaults to NULLS FIRST; NULLS LAST overrides it.
