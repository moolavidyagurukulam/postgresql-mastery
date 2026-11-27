-- ============================================================
-- PostgreSQL Mastery  |  Class 1: What is a Database?
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ============================================================
-- NOTE: Class 1 is a CONCEPT class. We have NOT installed
-- PostgreSQL yet (installation is Class 11). The SQL below is
-- shown ONLY as a preview so the ideas look familiar later.
-- Do not worry if you cannot run it yet.
-- ============================================================


-- === PREVIEW: what the relational model looks like ===========
-- Two related tables linked by a small shared ID.
-- (You will actually CREATE these after installing in Class 11.)

-- customers: who the people are
--   id   -> unique number for each customer
--   name -> the customer's name
CREATE TABLE customers (
    id   INTEGER PRIMARY KEY,
    name TEXT NOT NULL
);

-- orders: what was bought
--   order_id    -> unique number for each order
--   customer_id -> the LINK back to customers.id (shared key)
--   item        -> the product bought
CREATE TABLE orders (
    order_id    INTEGER PRIMARY KEY,
    customer_id INTEGER REFERENCES customers(id),
    item        TEXT NOT NULL
);


-- === PREVIEW: the 4 core actions (C-R-U-D) ===================

-- CREATE: add new data
INSERT INTO customers (id, name) VALUES (1, 'Ravi');
INSERT INTO orders (order_id, customer_id, item) VALUES (101, 1, 'Laptop');

-- READ: get data back (join the two tables by the shared ID)
SELECT c.name, o.item
FROM customers AS c
JOIN orders    AS o ON o.customer_id = c.id;
-- Expected result:
--  name | item
-- ------+--------
--  Ravi | Laptop

-- UPDATE: change existing data
UPDATE orders SET item = 'Gaming Laptop' WHERE order_id = 101;

-- DELETE: remove data
DELETE FROM orders WHERE order_id = 101;


-- ============================================================
-- PRACTICE (5 tasks) - these are THINKING exercises for Class 1
-- ============================================================
-- 1. BASIC: In one sentence, why does paper fail for a busy shop?
-- 2. BASIC: Explain "concurrency" with your own real-life example.
-- 3. MEDIUM: In the library analogy, what are tables, rows, columns?
-- 4. MEDIUM: On paper, draw two tables - Students and Courses -
--           and circle the shared ID that links them.
-- 5. CHALLENGE: List 3 apps you used today. Guess what data each
--           one stores in its database.


-- ============================================================
-- ANSWER KEY
-- ============================================================
-- 1. Paper cannot search instantly, cannot scale, is easily
--    destroyed, and only one person can write at a time.
-- 2. Concurrency = many people changing the same data at the same
--    second (e.g., two people booking the last movie seat together).
-- 3. Library = database, bookshelf = table, one book = one row,
--    the details inside a book = columns.
-- 4. students(id, name) and courses(id, title, student_id) -
--    the shared key is students.id = courses.student_id.
-- 5. Example: Instagram (photos, likes, followers), Swiggy (orders,
--    restaurants, payments), WhatsApp (messages, contacts).
