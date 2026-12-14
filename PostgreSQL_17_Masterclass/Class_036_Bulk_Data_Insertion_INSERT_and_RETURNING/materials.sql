-- =============================================================
-- PostgreSQL Mastery - Class 36
-- Bulk Data Insertion: INSERT INTO, Multi-Row Batches, and RETURNING
-- Phase 3: Basic & Intermediate SQL Queries
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- Setup for the examples
CREATE TABLE employees (
    emp_id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name   text NOT NULL,
    dept   text,
    salary numeric(10,2)
);
CREATE TABLE customers (customer_id int PRIMARY KEY, name text, city text);
INSERT INTO customers VALUES (1,'Asha Rao','Mumbai'),(2,'Ravi Kumar','Delhi'),(3,'Meena Iyer','Mumbai');

-- === SECTION 1: Multi-row INSERT + RETURNING ===
INSERT INTO employees (name, dept, salary) VALUES
    ('Asha','Sales',55000),
    ('Ravi','Engineering',72000),
    ('Meena','Sales',61000)
    RETURNING emp_id, name;
--  emp_id | name   -> 1 Asha, 2 Ravi, 3 Meena   (INSERT 0 3)

-- === SECTION 2: INSERT ... SELECT (copy rows from a query) ===
INSERT INTO employees (name, dept, salary)
    SELECT name, 'Transfer', 50000 FROM customers
    RETURNING emp_id, name, dept;
--  4 Asha Rao Transfer, 5 Ravi Kumar Transfer, 6 Meena Iyer Transfer

-- === SECTION 3: DEFAULT keyword / omitting columns ===
INSERT INTO employees (name, dept, salary)
    VALUES ('Sam', DEFAULT, DEFAULT)
    RETURNING emp_id, dept, salary;
--  7 | (null) | (null)   -> no default defined => NULL (blank)

-- === SECTION 4: RETURNING variations ===
INSERT INTO employees (name, dept) VALUES ('Gita','Support') RETURNING *;        -- whole row
INSERT INTO employees (name, dept) VALUES ('Omar','Support') RETURNING emp_id;   -- just the id

-- === SECTION 5: Common mistakes (real errors) ===
-- 1) value count != column count:
--    INSERT INTO employees (name, dept) VALUES ('Solo');
--    ERROR:  INSERT has more target columns than expressions
-- 2) missing a NOT NULL column:
--    INSERT INTO employees (dept) VALUES ('Sales');
--    ERROR:  null value in column "name" of relation "employees" violates not-null constraint
--    DETAIL: Failing row contains (..., null, Sales, ...).

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. Create books (id GENERATED ALWAYS AS IDENTITY, title, author).
-- 2. Multi-row INSERT 3 books ... RETURNING id.
-- 3. Insert a 4th book using DEFAULT for one column.
-- 4. INSERT INTO archive SELECT title FROM books.
-- 5. Trigger "more target columns than expressions", read it, then fix it.

-- ---------- SOLUTIONS ----------
CREATE TABLE books (
    id     int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title  text NOT NULL,
    author text DEFAULT 'Unknown'
);
INSERT INTO books (title, author) VALUES
    ('SQL Basics','A. Rao'),
    ('Deep Postgres','R. Kumar'),
    ('Indexing','M. Iyer')
    RETURNING id, title;

INSERT INTO books (title, author) VALUES ('Anonymous Guide', DEFAULT) RETURNING id, author; -- author -> 'Unknown'

CREATE TABLE archive (title text);
INSERT INTO archive SELECT title FROM books;

-- 5: the error, then the fix
-- INSERT INTO books (title, author) VALUES ('Oops');   -- ERROR: more target columns than expressions
INSERT INTO books (title, author) VALUES ('Oops','Nobody') RETURNING id;  -- fixed
