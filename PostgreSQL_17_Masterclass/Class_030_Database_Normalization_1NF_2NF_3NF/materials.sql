-- ============================================================
-- PostgreSQL Mastery  |  Class 30: Normalization (1NF, 2NF, 3NF)
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 2: Data Types, Schema Design & Constraints
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Example: a GROCERY SHOP, normalized step by step.
-- Normalization = split one big table so each fact lives in
-- exactly ONE place, killing update/insert/delete anomalies.
-- Run everything in psql. Your prompt may look like:  shop=#
-- ============================================================


-- === STEP 0: THE MESSY TABLE (what we are fixing) ============
-- One fat table. Ravi + phone repeated; price repeated;
-- TWO products jammed into one cell. This is the disease.
--
--  order_id | customer | phone      | products    | price
--  ---------+----------+------------+-------------+-------
--  1        | Ravi     | 9990001111 | Milk, Bread | 25,30
--  2        | Ravi     | 9990001111 | Milk        | 25
--  3        | Meena    | 8882223333 | Milk, Eggs  | 25,60
--
-- Problems (anomalies):
--   UPDATE: Ravi's phone lives in 3 rows -> update one, miss two.
--   INSERT: Cannot add product 'Soap' until someone orders it.
--   DELETE: Delete Meena's row -> the price of Eggs disappears.


-- === STEP 1: FIRST NORMAL FORM (1NF) ========================
-- Rule: every cell holds ONE atomic (indivisible) value.
-- Fix: no 'Milk, Bread' in one cell -> one product per row.
--
--  order_id | customer | phone      | product | price
--  ---------+----------+------------+---------+------
--  1        | Ravi     | 9990001111 | Milk    | 25
--  1        | Ravi     | 9990001111 | Bread   | 30
--  2        | Ravi     | 9990001111 | Milk    | 25


-- === STEP 2: SECOND NORMAL FORM (2NF) =======================
-- Rule: remove PARTIAL dependency (a column that depends on only
-- part of a multi-column key). name/phone depend on the customer,
-- not on the product -> pull customers into their own table.


-- === STEP 3: THIRD NORMAL FORM (3NF) ========================
-- Rule: remove TRANSITIVE dependency (non-key depends on non-key).
-- price depends on the product, not the order -> pull products out.
-- Final clean design = 4 small tables:

CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,   -- unique id for each customer
    name  TEXT NOT NULL,
    phone TEXT
);                                    -- Expected reply: CREATE TABLE

CREATE TABLE products (
    product_id   SERIAL PRIMARY KEY,  -- price stored ONCE, here
    product_name TEXT NOT NULL,
    price        NUMERIC(8,2) NOT NULL
);                                    -- Expected reply: CREATE TABLE

CREATE TABLE orders (
    order_id    SERIAL PRIMARY KEY,
    customer_id INTEGER REFERENCES customers(customer_id),  -- the link
    order_date  DATE DEFAULT CURRENT_DATE
);                                    -- Expected reply: CREATE TABLE

CREATE TABLE order_items (            -- bridge: one order can hold many products
    order_id   INTEGER REFERENCES orders(order_id),
    product_id INTEGER REFERENCES products(product_id),
    quantity   INTEGER NOT NULL,
    PRIMARY KEY (order_id, product_id)
);                                    -- Expected reply: CREATE TABLE


-- === STEP 4: LOAD CLEAN DATA (each fact once) ===============
INSERT INTO customers (name, phone) VALUES ('Ravi','9990001111'), ('Meena','8882223333');
INSERT INTO products (product_name, price) VALUES ('Milk',25),('Bread',30),('Eggs',60);
INSERT INTO orders (customer_id) VALUES (1),(2);
INSERT INTO order_items (order_id, product_id, quantity)
VALUES (1,1,2), (1,2,1), (2,3,1);


-- === STEP 5: REBUILD THE REPORT WITH A JOIN =================
-- JOIN = match rows from different tables using shared IDs.
SELECT c.name, p.product_name, p.price, oi.quantity
FROM order_items oi
JOIN orders    o ON o.order_id    = oi.order_id
JOIN customers c ON c.customer_id = o.customer_id
JOIN products  p ON p.product_id  = oi.product_id;
-- Expected:
--  name  | product_name | price | quantity
-- -------+--------------+-------+----------
--  Ravi  | Milk         | 25.00 |        2
--  Ravi  | Bread        | 30.00 |        1
--  Meena | Eggs         | 60.00 |        1
-- (3 rows)  -- full report, ZERO duplicate data stored


-- === SECTION 6: DEBUGGING LAB ================================
-- The clean design blocks orphan data:
--   shop=# INSERT INTO order_items (order_id, product_id, quantity)
--          VALUES (1, 99, 2);
--   ERROR:  insert or update on table "order_items" violates foreign key
--           constraint "order_items_product_id_fkey"
--   DETAIL: Key (product_id)=(99) is not present in table "products".
--
-- FIX: insert the product first, then the order line.
-- INSERT INTO products (product_name, price) VALUES ('Soap', 40);
-- INSERT INTO order_items (order_id, product_id, quantity) VALUES (1, 4, 1);


-- === SECTION 7: Common errors & fixes (reference) ============
-- 'violates foreign key constraint'                 -> linked ID missing -> insert parent first
-- 'duplicate key value violates unique constraint'   -> reused a PK -> use a new / SERIAL id
-- 'comma list in one cell'                           -> breaks 1NF -> one value per row
-- 'price stored on the order line'                   -> transitive dep -> move to products (3NF)
-- 'every report needs 8+ joins'                      -> over-normalized -> stop at 3NF


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: On paper, rewrite 'Milk, Bread' (one cell) into 1NF rows.
-- 2. BASIC: Describe the UPDATE anomaly in the fat orders table.
-- 3. MEDIUM: CREATE the customers and products tables.
-- 4. MEDIUM: CREATE orders and order_items with FOREIGN KEYs.
-- 5. CHALLENGE: Insert 2 customers, 3 products, 1 order with 2 items,
--    then JOIN to print name, product, price, quantity.


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1. order_id | product | price
--    1        | Milk    | 25
--    1        | Bread   | 30   (one atomic value per cell = 1NF)

-- 2. Ravi's phone is stored on 3 rows; change it on only some rows
--    and the database now holds two different phones for one person.

-- 3. / 4.  (See SECTION 3 above - the four CREATE TABLE statements.)

-- 5.
INSERT INTO customers (name, phone) VALUES ('Asha','7771112222'), ('Dev','6665554444');
INSERT INTO products (product_name, price) VALUES ('Rice',55),('Oil',140),('Sugar',45);
INSERT INTO orders (customer_id) VALUES (1);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (1,1,2), (1,2,1);

SELECT c.name, p.product_name, p.price, oi.quantity
FROM order_items oi
JOIN orders    o ON o.order_id    = oi.order_id
JOIN customers c ON c.customer_id = o.customer_id
JOIN products  p ON p.product_id  = oi.product_id;
-- Expected: Asha | Rice | 55.00 | 2   and   Asha | Oil | 140.00 | 1


-- === CLEANUP (drop in child-before-parent order) ============
-- DROP TABLE order_items, orders, products, customers;
