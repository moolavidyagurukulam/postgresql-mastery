-- ============================================================
-- PostgreSQL Mastery  |  Class 33: Ironclad Constraints
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 2: Data Types, Schema Design & Constraints
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- A CONSTRAINT = a rule PostgreSQL enforces on every INSERT and
-- UPDATE. Break it and the whole row is REJECTED with an error.
-- Four constraints here: NOT NULL, CHECK, UNIQUE, DEFAULT.
-- We deliberately TRIGGER each real error. Run in psql. Prompt: shop=#
-- ============================================================


-- === SECTION 1: NOT NULL ====================================
-- NULL = the absence of a value (NOT 0, NOT empty text).
-- NOT NULL = this column must always have a value.
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name  TEXT         NOT NULL,       -- inline (column) constraint
    price NUMERIC(8,2) NOT NULL
);
-- Expected: CREATE TABLE

-- VIOLATION (deliberate): no name supplied
-- shop=# INSERT INTO products (price) VALUES (25);
-- ERROR:  null value in column "name" of relation "products" violates not-null constraint
-- DETAIL: Failing row contains (1, null, 25.00).
-- FIX:
INSERT INTO products (name, price) VALUES ('Milk', 25);   -- INSERT 0 1


-- === SECTION 2: CHECK =======================================
-- CHECK (condition) = allow the row only if condition is TRUE.
-- Name it so the error is easy to trace.
ALTER TABLE products ADD CONSTRAINT ck_price_positive CHECK (price > 0);
-- Expected: ALTER TABLE

-- VIOLATION (deliberate): price 0 breaks price > 0
-- shop=# INSERT INTO products (name, price) VALUES ('Soap', 0);
-- ERROR:  new row for relation "products" violates check constraint "ck_price_positive"
-- DETAIL: Failing row contains (2, Soap, 0.00).
-- FIX:
INSERT INTO products (name, price) VALUES ('Soap', 40);   -- INSERT 0 1


-- === SECTION 3: UNIQUE ======================================
-- UNIQUE = no two rows share the same value.
-- NOTE: UNIQUE allows multiple NULLs (two unknowns are not equal);
-- add NOT NULL to also forbid blanks.
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    email TEXT UNIQUE NOT NULL
);
INSERT INTO customers (email) VALUES ('ravi@shop.com');    -- INSERT 0 1

-- VIOLATION (deliberate): same email again
-- shop=# INSERT INTO customers (email) VALUES ('ravi@shop.com');
-- ERROR:  duplicate key value violates unique constraint "customers_email_key"
-- DETAIL: Key (email)=(ravi@shop.com) already exists.
-- FIX:
INSERT INTO customers (email) VALUES ('meena@shop.com');   -- INSERT 0 1


-- === SECTION 4: DEFAULT =====================================
-- DEFAULT = value PostgreSQL fills in when you omit the column.
-- Can be a constant OR an expression evaluated at insert time.
CREATE TABLE accounts (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    status TEXT DEFAULT 'active',        -- constant default
    created_at TIMESTAMP DEFAULT now()    -- expression default
);
INSERT INTO accounts (name) VALUES ('Ravi');   -- status/created_at NOT typed
SELECT name, status, created_at FROM accounts;
-- Expected:
--  name | status |         created_at
-- ------+--------+----------------------------
--  Ravi | active | 2026-11-18 09:42:10.12345


-- === SECTION 5: Table-level & named constraints =============
-- Table-level constraint can span MANY columns:
CREATE TABLE enrollments (
    student_id INTEGER NOT NULL,
    course_id  INTEGER NOT NULL,
    grade TEXT CHECK (grade IN ('A','B','C','D','F')),
    CONSTRAINT uq_student_course UNIQUE (student_id, course_id)  -- one enrol per pair
);


-- === SECTION 6: Adding a constraint to EXISTING data ========
-- If old rows break the new rule, the ADD is refused:
--   ERROR:  check constraint "ck_name_len" of relation "products" is violated by some row
-- FIX: clean the rows first ...
-- UPDATE products SET name = 'Unnamed' WHERE name = '';
ALTER TABLE products ADD CONSTRAINT ck_name_len CHECK (char_length(name) > 0);

-- Large tables (PG 17): add NOT VALID now, validate later (avoids a long lock)
ALTER TABLE products ADD CONSTRAINT ck_price_hi CHECK (price < 100000) NOT VALID;
ALTER TABLE products VALIDATE CONSTRAINT ck_price_hi;


-- === SECTION 7: DEBUGGING LAB - read a constraint error =====
-- shop=# INSERT INTO products (name, price) VALUES ('Pen', -3);
-- ERROR:  new row for relation "products" violates check constraint "products_price_check"
-- Step 1: the NAME tells you the table + kind.
-- Step 2: inspect the exact rule:
-- shop=# \d products
--   Check constraints:
--       "ck_price_positive" CHECK (price > 0)
-- Now you know: price must be > 0.


-- === SECTION 8: The 4 constraints & their REAL errors =======
-- NOT NULL -> 'null value in column "x" ... violates not-null constraint'
-- CHECK    -> 'new row ... violates check constraint "<name>"'
-- UNIQUE   -> 'duplicate key value violates unique constraint "<name>"'
-- DEFAULT  -> (no error - it silently fills the value)


-- ============================================================
-- PRACTICE (5 tasks - run them yourself; errors are expected!)
-- ============================================================
-- 1. BASIC: CREATE employees(name NOT NULL, salary CHECK (salary > 0)).
-- 2. BASIC: Insert a row with no name -> read the not-null error.
-- 3. MEDIUM: ADD a UNIQUE named constraint on email; insert the same
--    email twice -> read the duplicate key error.
-- 4. MEDIUM: status TEXT DEFAULT 'active'; insert without status -> confirm default.
-- 5. CHALLENGE: ADD CHECK status IN ('active','inactive','banned');
--    insert status 'pending' -> read the exact error.


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1.
CREATE TABLE employees (
    emp_id SERIAL PRIMARY KEY,
    name   TEXT NOT NULL,
    salary NUMERIC(10,2) CONSTRAINT ck_salary_positive CHECK (salary > 0)
);

-- 2.
-- INSERT INTO employees (salary) VALUES (5000);
-- ERROR:  null value in column "name" of relation "employees" violates not-null constraint

-- 3.
ALTER TABLE employees ADD COLUMN email TEXT;
ALTER TABLE employees ADD CONSTRAINT uq_emp_email UNIQUE (email);
INSERT INTO employees (name, salary, email) VALUES ('Ravi', 5000, 'ravi@co.com');
-- INSERT INTO employees (name, salary, email) VALUES ('Raj', 6000, 'ravi@co.com');
-- ERROR:  duplicate key value violates unique constraint "uq_emp_email"
-- DETAIL: Key (email)=(ravi@co.com) already exists.

-- 4.
ALTER TABLE employees ADD COLUMN status TEXT DEFAULT 'active';
INSERT INTO employees (name, salary, email) VALUES ('Meena', 7000, 'meena@co.com');
SELECT name, status FROM employees WHERE name = 'Meena';   -- status = active

-- 5.
ALTER TABLE employees
  ADD CONSTRAINT ck_status CHECK (status IN ('active','inactive','banned'));
-- INSERT INTO employees (name, salary, email, status)
--   VALUES ('Dev', 8000, 'dev@co.com', 'pending');
-- ERROR:  new row for relation "employees" violates check constraint "ck_status"
-- DETAIL: Failing row contains (..., pending).


-- === CLEANUP ================================================
-- DROP TABLE IF EXISTS employees, enrollments, accounts, customers, products;
