-- ============================================================
-- PostgreSQL Mastery  |  Class 21: Schemas, public & search_path
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Run as a superuser (postgres). Connect to a test database first:
--   \c shopdb
-- Your prompt will look like:  shopdb=#
-- ============================================================


-- === SECTION 1: Create your own schemas =====================
-- A schema is a named folder (namespace) inside a database.
CREATE SCHEMA sales;
-- Expected reply:  CREATE SCHEMA

-- Create a schema owned by a specific role (AUTHORIZATION = owner):
CREATE SCHEMA billing AUTHORIZATION app_admin;
-- Expected reply:  CREATE SCHEMA

-- List all schemas (\dn = list namespaces):
-- \dn
--       List of schemas
--    Name   |       Owner
-- ----------+-------------------
--  billing  | app_admin
--  public   | pg_database_owner
--  sales    | postgres
-- (3 rows)


-- === SECTION 2: Fully qualified names (schema.table) =========
-- The schema. prefix puts a table inside that schema.
CREATE TABLE sales.customers (id INT, name TEXT);
-- Two schemas can hold the SAME short table name - no clash:
CREATE TABLE billing.customers (id INT, amount NUMERIC);
-- \dt sales.*   -> shows only sales.customers


-- === SECTION 3: The search_path =============================
-- search_path = ordered list of schemas PostgreSQL searches
-- when you use a table name WITHOUT a schema prefix.
-- See the current list:
SHOW search_path;
--    search_path
-- -----------------
--  "$user", public

-- Change it for THIS session only:
SET search_path TO sales, public;
-- Now an unqualified name resolves to sales first:
SELECT * FROM customers;   -- reads sales.customers

-- Make it PERMANENT for a role (applies on each new connection):
ALTER ROLE app_admin SET search_path TO sales, public;


-- === SECTION 4: Multi-tenant (schema-per-tenant) pattern =====
-- One database, one schema per client, identical table shapes.
CREATE SCHEMA acme;
CREATE SCHEMA globex;
CREATE TABLE acme.orders   (id INT, total NUMERIC);
CREATE TABLE globex.orders (id INT, total NUMERIC);
-- Route each tenant's user to THEIR schema:
--   ALTER ROLE acme_user   SET search_path TO acme,   public;
--   ALTER ROLE globex_user SET search_path TO globex, public;
-- Same query "SELECT * FROM orders;" now hits a different schema per user.


-- === SECTION 5: DEBUGGING LAB ================================
-- The #1 schema error:
--   ERROR:  relation "customers" does not exist
-- Cause: the table is in a schema that is NOT on your search_path.
-- (relation = PostgreSQL's formal word for a table.)
--
-- FIX 1 - use the fully qualified name:
SELECT * FROM sales.customers;
-- FIX 2 - add the schema to your search_path:
SET search_path TO sales, public;
SELECT * FROM customers;   -- now found


-- === SECTION 6: Common errors & fixes (reference) ===========
-- 'relation "customers" does not exist'   -> wrong search_path -> qualify it or SET search_path
-- 'schema "sales" already exists'          -> CREATE SCHEMA IF NOT EXISTS sales;
-- 'permission denied for schema public'    -> PG 17 locked public -> GRANT CREATE ON SCHEMA public TO <role>; or use your own schema
-- 'schema "initech" does not exist'        -> CREATE SCHEMA initech; first
-- app cannot find my table                 -> forgot search_path -> ALTER ROLE ... SET search_path


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: Create a schema named acme, then confirm it with \dn.
-- 2. BASIC: Create a table acme.products with columns id and title.
-- 3. MEDIUM: Run SHOW search_path, then SET search_path TO acme, public.
-- 4. MEDIUM: INSERT a row into products using the SHORT name (no prefix)
--            and confirm it landed in acme.products.
-- 5. CHALLENGE: Create a 2nd schema globex with its own products table,
--    give each a different row, then switch search_path between acme and
--    globex and run the SAME "SELECT * FROM products" - get different data.


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1.
CREATE SCHEMA acme;
-- \dn

-- 2.
CREATE TABLE acme.products (id INT, title TEXT);

-- 3.
SHOW search_path;
SET search_path TO acme, public;

-- 4.
INSERT INTO products (id, title) VALUES (1, 'Acme Widget');   -- lands in acme.products
SELECT * FROM acme.products;

-- 5.
CREATE SCHEMA globex;
CREATE TABLE globex.products (id INT, title TEXT);
INSERT INTO acme.products   (id, title) VALUES (2, 'Acme Gadget');
INSERT INTO globex.products (id, title) VALUES (1, 'Globex Gizmo');
SET search_path TO acme, public;
SELECT * FROM products;    -- Acme rows
SET search_path TO globex, public;
SELECT * FROM products;    -- Globex rows (SAME query, different data)
