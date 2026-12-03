-- =============================================================
-- PostgreSQL Mastery - Class 48
-- Specialized Joins: CROSS JOIN, SELF JOIN, and NATURAL JOIN (Why Avoid?)
-- Phase 3: Basic & Intermediate SQL Queries
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE customers (customer_id int PRIMARY KEY, name text);
INSERT INTO customers VALUES (1,'Asha Rao'),(2,'Ravi Kumar'),(3,'Meena Iyer'),(4,'Sam Guest');
CREATE TABLE products (product_id int PRIMARY KEY, name text);
INSERT INTO products VALUES (1,'Keyboard'),(2,'Notebook');
CREATE TABLE orders (order_id int PRIMARY KEY, customer_id int, amount numeric(10,2));
INSERT INTO orders VALUES (1,1,1280.00),(2,2,80.00),(3,1,950.00);

-- === SECTION 1: CROSS JOIN (every combination, on purpose) ===
SELECT c.name, p.name FROM customers c CROSS JOIN products p ORDER BY c.customer_id;
--  4 customers x 2 products = 8 rows (a full grid)

-- === SECTION 2: SELF JOIN (a table joined to itself) ===
CREATE TABLE emp (emp_id int PRIMARY KEY, name text, manager_id int);
INSERT INTO emp VALUES (1,'Riya',NULL),(2,'Arjun',1),(3,'Diya',1);
SELECT e.name AS employee, m.name AS manager
FROM emp e LEFT JOIN emp m ON e.manager_id = m.emp_id    -- e = employee, m = manager
ORDER BY e.emp_id;
--  Riya (NULL manager, top boss) | Arjun -> Riya | Diya -> Riya

-- === SECTION 3: NATURAL JOIN (auto-join on same-named columns) - AVOID ===
SELECT customer_id, name, order_id FROM customers NATURAL JOIN orders ORDER BY order_id;
--  works (joins on customer_id) BUT it is fragile:
--  add a second same-named column later and the join SILENTLY changes. Prefer explicit ON:
SELECT c.customer_id, c.name, o.order_id
FROM customers c JOIN orders o ON c.customer_id = o.customer_id ORDER BY o.order_id;

-- === SECTION 4: Common mistakes ===
-- 1) accidental CROSS JOIN: FROM a, b with no condition -> every pair (can be millions).
-- 2) self join without aliases -> impossible; Postgres cannot tell the two copies apart. Use e, m.
-- 3) NATURAL JOIN in long-lived code -> a future same-named column silently changes results.
--    FIX everywhere: write the join condition explicitly with ON.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. CROSS JOIN sizes x colours -> every combination.
-- 2. employees table with a manager_id column.
-- 3. SELF JOIN -> employee + manager name (aliases + LEFT JOIN).
-- 4. NATURAL JOIN two tables sharing one column name.
-- 5. add another same-named column -> watch NATURAL JOIN change -> rewrite with explicit ON.

-- ---------- SOLUTIONS ----------
CREATE TABLE sizes (size text);   INSERT INTO sizes VALUES ('S'),('M'),('L');
CREATE TABLE colours (colour text); INSERT INTO colours VALUES ('red'),('blue');
SELECT s.size, c.colour FROM sizes s CROSS JOIN colours c;   -- 3 x 2 = 6 combinations

SELECT e.name AS employee, m.name AS manager
  FROM emp e LEFT JOIN emp m ON e.manager_id = m.emp_id ORDER BY e.emp_id;

-- NATURAL JOIN works now, but prefer explicit ON (stable):
SELECT * FROM customers NATURAL JOIN orders;                 -- joins on customer_id
SELECT c.name, o.order_id FROM customers c JOIN orders o ON c.customer_id = o.customer_id;
