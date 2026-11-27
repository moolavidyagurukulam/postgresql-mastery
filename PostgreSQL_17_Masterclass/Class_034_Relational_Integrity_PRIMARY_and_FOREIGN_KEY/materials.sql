-- ============================================================
-- PostgreSQL Mastery  |  Class 34: PRIMARY KEY & FOREIGN KEY
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 2: Data Types, Schema Design & Constraints (FINALE)
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Connect to a test database first:  \c shop
-- Prompt will look like:  shop=#
-- PRIMARY KEY = UNIQUE + NOT NULL (the row's identity)
-- FOREIGN KEY = a child value that must exist in a parent table
-- ============================================================


-- === SECTION 1: PRIMARY KEY ==================================
CREATE TABLE customers (id INT PRIMARY KEY, name TEXT NOT NULL);
-- CREATE TABLE
INSERT INTO customers VALUES (1, 'Ravi');     -- INSERT 0 1

-- Reusing a primary key value is blocked:
--   INSERT INTO customers VALUES (1, 'Meena');
--   ERROR:  duplicate key value violates unique constraint "customers_pkey"
--   DETAIL:  Key (id)=(1) already exists.


-- === SECTION 2: FOREIGN KEY ==================================
-- orders.customer_id must exist in customers.id (the parent).
CREATE TABLE orders (
  order_id    INT PRIMARY KEY,
  customer_id INT REFERENCES customers(id),
  item        TEXT);
-- CREATE TABLE
INSERT INTO orders VALUES (101, 1, 'Laptop');  -- INSERT 0 1 (customer 1 exists)

-- Pointing at a customer that does not exist is blocked:
--   INSERT INTO orders VALUES (102, 99, 'Phone');
--   ERROR:  insert or update on table "orders" violates foreign key constraint "orders_customer_id_fkey"
--   DETAIL:  Key (customer_id)=(99) is not present in table "customers".


-- === SECTION 3: ON DELETE policies ==========================
-- What happens to CHILD rows when you delete the PARENT:
--   RESTRICT / NO ACTION -> block the delete (default, safest)
--   CASCADE              -> delete the children too
--   SET NULL             -> keep children, blank their link

-- CASCADE demo (children auto-deleted):
DROP TABLE IF EXISTS orders;
CREATE TABLE orders (
  order_id    INT PRIMARY KEY,
  customer_id INT REFERENCES customers(id) ON DELETE CASCADE,
  item        TEXT);
INSERT INTO orders VALUES (101, 1, 'Laptop'), (102, 1, 'Mouse');
DELETE FROM customers WHERE id = 1;           -- DELETE 1
SELECT * FROM orders WHERE customer_id = 1;    -- (0 rows) -> orders gone too

-- RESTRICT demo (delete blocked):
INSERT INTO customers VALUES (1, 'Ravi');
DROP TABLE IF EXISTS orders;
CREATE TABLE orders (
  order_id    INT PRIMARY KEY,
  customer_id INT REFERENCES customers(id) ON DELETE RESTRICT,
  item        TEXT);
INSERT INTO orders VALUES (101, 1, 'Laptop');
--   DELETE FROM customers WHERE id = 1;
--   ERROR:  update or delete on table "customers" violates foreign key constraint
--           "orders_customer_id_fkey" on table "orders"
--   DETAIL:  Key (id)=(1) is still referenced from table "orders".
-- FIX: remove/reassign the child orders first:
DELETE FROM orders WHERE customer_id = 1;
DELETE FROM customers WHERE id = 1;            -- now succeeds


-- === SECTION 4: Common errors & fixes (reference) ===========
-- 'duplicate key value violates unique constraint'       -> reused a PK -> use a new unique value
-- 'violates foreign key constraint ... is not present'    -> parent missing -> insert the parent first
-- 'violates foreign key constraint ... still referenced'  -> parent has children (RESTRICT) -> handle children or use CASCADE
-- table has NO primary key                                -> design mistake -> always add one
-- slow deletes on a big child table                       -> unindexed FK column -> CREATE INDEX on it


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: authors(id INT PRIMARY KEY, name TEXT NOT NULL).
-- 2. BASIC: Insert two authors with the SAME id; read the duplicate key error.
-- 3. MEDIUM: books with author_id REFERENCES authors; insert a book for a
--            missing author; read the foreign key error.
-- 4. MEDIUM: Rebuild books ON DELETE CASCADE; add an author with 2 books;
--            delete the author; confirm the books vanished too.
-- 5. CHALLENGE: Rebuild books ON DELETE RESTRICT; try to delete an author
--    who has books (blocked); delete the books first; show the author delete works.


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1.
CREATE TABLE authors (id INT PRIMARY KEY, name TEXT NOT NULL);

-- 2.
INSERT INTO authors VALUES (1, 'Tolkien');
-- INSERT INTO authors VALUES (1, 'Rowling');  -- ERROR: duplicate key value ...

-- 3.
CREATE TABLE books (
  book_id   INT PRIMARY KEY,
  author_id INT REFERENCES authors(id),
  title     TEXT);
-- INSERT INTO books VALUES (10, 99, 'Ghost');  -- ERROR: ... (99) is not present

-- 4.
DROP TABLE IF EXISTS books;
CREATE TABLE books (
  book_id   INT PRIMARY KEY,
  author_id INT REFERENCES authors(id) ON DELETE CASCADE,
  title     TEXT);
INSERT INTO books VALUES (10, 1, 'The Hobbit'), (11, 1, 'LOTR');
DELETE FROM authors WHERE id = 1;             -- DELETE 1
SELECT * FROM books WHERE author_id = 1;       -- (0 rows)

-- 5.
INSERT INTO authors VALUES (1, 'Tolkien');
DROP TABLE IF EXISTS books;
CREATE TABLE books (
  book_id   INT PRIMARY KEY,
  author_id INT REFERENCES authors(id) ON DELETE RESTRICT,
  title     TEXT);
INSERT INTO books VALUES (10, 1, 'The Hobbit');
-- DELETE FROM authors WHERE id = 1;  -- ERROR: still referenced
DELETE FROM books   WHERE author_id = 1;
DELETE FROM authors WHERE id = 1;              -- now succeeds
