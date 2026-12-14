-- =============================================================
-- PostgreSQL Mastery - Class 52
-- Scalar Subqueries, Correlated Subqueries, and the EXISTS Operator
-- Phase 4: Advanced SQL, Views, CTEs & Windows
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup (Sam has no orders)
CREATE TABLE customers (customer_id int PRIMARY KEY, name text);
INSERT INTO customers VALUES (1,'Asha'),(2,'Ravi'),(3,'Meena'),(4,'Sam');
CREATE TABLE orders (order_id int PRIMARY KEY, customer_id int REFERENCES customers, amount numeric);
INSERT INTO orders VALUES (1,1,1280),(2,2,80),(3,1,950),(4,3,500);

-- === SECTION 1: Scalar subquery (exactly one value) ===
SELECT round((SELECT avg(amount) FROM orders), 2) AS avg_order;        -- 702.50
SELECT order_id, amount FROM orders
WHERE amount > (SELECT avg(amount) FROM orders) ORDER BY amount DESC;   -- 1280, 950

-- === SECTION 2: Correlated subquery (runs once per outer row) ===
-- orders above that customer's OWN average:
SELECT o.order_id, o.customer_id, o.amount FROM orders o
WHERE o.amount > (SELECT avg(o2.amount) FROM orders o2 WHERE o2.customer_id = o.customer_id);
-- only order 1 (customer 1 avg = 1115; 1280 > 1115)

-- === SECTION 3: EXISTS / NOT EXISTS ===
SELECT c.name FROM customers c
WHERE EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id) ORDER BY c.name;     -- Asha, Meena, Ravi
SELECT c.name FROM customers c
WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id) ORDER BY c.name; -- Sam

-- === SECTION 4: Common mistakes (real errors) ===
-- 1) scalar subquery returning many rows:
--    SELECT order_id, (SELECT amount FROM orders) FROM orders;
--    ERROR:  more than one row returned by a subquery used as an expression
--    FIX: return ONE value -> (SELECT max(amount) FROM orders) or ... LIMIT 1
-- 2) NOT IN with a NULL in the inner result can return NOTHING -> prefer NOT EXISTS.
-- 3) correlated subqueries run per row -> on big tables a JOIN is often faster.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. scalar subquery -> average order amount.
-- 2. WHERE amount > (that subquery).
-- 3. correlated subquery -> above the customer's OWN average.
-- 4. EXISTS -> customers with at least one order.
-- 5. NOT EXISTS (no orders); then trigger "more than one row" + fix with an aggregate.

-- ---------- SOLUTIONS ----------
SELECT (SELECT avg(amount) FROM orders) AS avg_order;
SELECT order_id, amount FROM orders WHERE amount > (SELECT avg(amount) FROM orders);
SELECT o.order_id, o.amount FROM orders o
  WHERE o.amount > (SELECT avg(o2.amount) FROM orders o2 WHERE o2.customer_id = o.customer_id);
SELECT c.name FROM customers c WHERE EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id);
SELECT c.name FROM customers c WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id);
-- 5: error then fix
-- SELECT order_id, (SELECT amount FROM orders) FROM orders;   -- ERROR: more than one row...
SELECT order_id, (SELECT max(amount) FROM orders) AS biggest FROM orders;   -- fixed (one value)
