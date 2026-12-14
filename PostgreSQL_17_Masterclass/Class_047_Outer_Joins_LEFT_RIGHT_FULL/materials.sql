-- =============================================================
-- PostgreSQL Mastery - Class 47
-- Outer Joins: LEFT JOIN, RIGHT JOIN, and FULL OUTER JOIN Demystified
-- Phase 3: Basic & Intermediate SQL Queries
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup: Meena & Sam have NO orders; order 4 is a GUEST order (no customer)
CREATE TABLE customers (customer_id int PRIMARY KEY, name text);
INSERT INTO customers VALUES (1,'Asha Rao'),(2,'Ravi Kumar'),(3,'Meena Iyer'),(4,'Sam Guest');
CREATE TABLE orders (order_id int PRIMARY KEY, customer_id int REFERENCES customers(customer_id), amount numeric(10,2));
INSERT INTO orders VALUES (1,1,1280.00),(2,2,80.00),(3,1,950.00),(4,NULL,500.00);

-- === SECTION 1: LEFT JOIN (keep ALL of the left table = customers) ===
SELECT c.name, o.order_id, o.amount
FROM customers c LEFT JOIN orders o ON c.customer_id = o.customer_id
ORDER BY c.customer_id, o.order_id;
--  Meena & Sam appear with NULL order columns (not dropped)

-- === SECTION 2: RIGHT JOIN (keep ALL of the right table = orders) ===
SELECT c.name, o.order_id, o.amount
FROM customers c RIGHT JOIN orders o ON c.customer_id = o.customer_id
ORDER BY o.order_id;
--  the guest order (4) appears with a NULL name

-- === SECTION 3: FULL OUTER JOIN (keep unmatched from BOTH sides) ===
SELECT c.name, o.order_id
FROM customers c FULL OUTER JOIN orders o ON c.customer_id = o.customer_id
ORDER BY c.customer_id NULLS LAST, o.order_id;
--  6 rows: matched + Meena/Sam (no order) + guest order (no customer)

-- === SECTION 4: Find the gaps (anti-join) ===
-- customers who have NEVER ordered:
SELECT c.name
FROM customers c LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;                 -- Meena Iyer, Sam Guest

-- === SECTION 5: Common mistakes ===
-- 1) a WHERE on the OUTER (right) table silently turns LEFT back into INNER:
--    ... LEFT JOIN orders o ON ... WHERE o.amount > 100   -- drops the NULL rows!
--    FIX: put right-table conditions in the ON clause:
--    ... LEFT JOIN orders o ON c.customer_id = o.customer_id AND o.amount > 100
-- 2) LEFT keeps the table written FIRST (before JOIN).
-- 3) unmatched columns are NULL -> handle with COALESCE, e.g. COALESCE(sum(amount),0).

-- 'keep all customers + total spent (0 if none)':
SELECT c.name, COALESCE(sum(o.amount), 0) AS total_spent
FROM customers c LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.name ORDER BY total_spent DESC;

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. LEFT JOIN customers -> orders; unmatched still appear.
-- 2. never-ordered customers (LEFT JOIN + WHERE o.order_id IS NULL).
-- 3. rewrite the main query as a RIGHT JOIN (swap table order).
-- 4. FULL OUTER JOIN; spot the unmatched on each side.
-- 5. LEFT JOIN + WHERE on right table (rows vanish) -> move it to ON (rows return).

-- ---------- SOLUTIONS ----------
SELECT c.name, o.order_id FROM customers c LEFT JOIN orders o ON c.customer_id = o.customer_id;
SELECT c.name FROM customers c LEFT JOIN orders o ON c.customer_id = o.customer_id WHERE o.order_id IS NULL;
SELECT c.name, o.order_id FROM orders o RIGHT JOIN customers c ON c.customer_id = o.customer_id;
SELECT c.name, o.order_id FROM customers c FULL OUTER JOIN orders o ON c.customer_id = o.customer_id;
-- 5: vanish, then fix
SELECT c.name, o.amount FROM customers c LEFT JOIN orders o ON c.customer_id = o.customer_id
  WHERE o.amount > 100;                   -- Meena & Sam vanish (became INNER)
SELECT c.name, o.amount FROM customers c LEFT JOIN orders o
  ON c.customer_id = o.customer_id AND o.amount > 100;   -- they return (NULL amount)
