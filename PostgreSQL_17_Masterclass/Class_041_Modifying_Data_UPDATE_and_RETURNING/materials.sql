-- =============================================================
-- PostgreSQL Mastery - Class 41
-- Modifying Data: UPDATE, Conditional Updates, and the RETURNING Clause
-- Phase 3: Basic & Intermediate SQL Queries
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup
CREATE TABLE products (product_id int PRIMARY KEY, name text, price numeric(10,2), category text, on_sale boolean DEFAULT false);
INSERT INTO products VALUES
 (1,'Keyboard',1200.00,'Electronics',false),
 (2,'Notebook',80.00,'Stationery',false),
 (3,'Desk Lamp',950.00,'Home',false);
CREATE TABLE orders (order_id int PRIMARY KEY, status text, shipped_at timestamptz);
INSERT INTO orders VALUES (1,'paid',NULL),(2,'paid',NULL),(3,'pending',NULL);

-- === SECTION 1: Basic UPDATE + RETURNING ===
UPDATE products SET price = price * 1.10 WHERE category = 'Electronics'
    RETURNING name, price;                 -- Keyboard -> 1320.00   (UPDATE 1)
UPDATE orders SET status = 'shipped' WHERE order_id = 3
    RETURNING order_id, status;            -- 3 | shipped           (UPDATE 1)

-- === SECTION 2: Conditional / multi-column updates ===
-- new value can use the current value; change several columns at once
UPDATE orders SET status = 'shipped', shipped_at = now()
    WHERE status = 'paid' AND order_id = 1 RETURNING order_id, status, shipped_at;

-- === SECTION 3: PREVIEW before you change (safe habit) ===
-- run the WHERE as a SELECT first, to see exactly which rows you will touch:
SELECT * FROM products WHERE product_id = 3;
UPDATE products SET price = 900 WHERE product_id = 3 RETURNING name, price;

-- === SECTION 4: Protect risky changes with a transaction ===
BEGIN;
  UPDATE products SET on_sale = true;      -- NO WHERE: changes EVERY row (demo of the danger)
  -- check the reported count; it will say UPDATE 3 (all rows!) -> wrong, so undo:
ROLLBACK;                                  -- nothing was kept
SELECT product_id, on_sale FROM products;  -- proof: still all false

-- === SECTION 5: Common mistakes ===
-- 1) no WHERE -> every row changes (no error!). Preview with SELECT first.
-- 2) type mismatch:
--    UPDATE products SET price = 'abc' WHERE product_id = 2;
--    ERROR:  invalid input syntax for type numeric: "abc"
-- 3) WHERE email = NULL -> matches nothing silently -> use IS NULL.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. Update one product's price by id ... RETURNING.
-- 2. 10% rise for one category (price * 1.10).
-- 3. Preview that update first with a matching SELECT.
-- 4. Update two columns in one statement.
-- 5. BEGIN; UPDATE; check count; ROLLBACK; prove it reverted with SELECT.

-- ---------- SOLUTIONS ----------
UPDATE products SET price = 1500 WHERE product_id = 1 RETURNING name, price;
SELECT * FROM products WHERE category = 'Home';                 -- preview first
UPDATE products SET price = price * 1.10 WHERE category = 'Home' RETURNING name, price;
UPDATE orders SET status = 'shipped', shipped_at = now() WHERE order_id = 2 RETURNING *;
BEGIN;
  UPDATE products SET price = 0;           -- oops, all rows
ROLLBACK;                                  -- undo
SELECT product_id, price FROM products;    -- prices are back to normal
