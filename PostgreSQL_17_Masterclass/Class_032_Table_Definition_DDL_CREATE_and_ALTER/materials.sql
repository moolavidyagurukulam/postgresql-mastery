-- ============================================================
-- PostgreSQL Mastery  |  Class 32: Table Definition DDL
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 2: Data Types, Schema Design & Constraints
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- DDL = Data Definition Language: the commands that define and
-- change the STRUCTURE of tables. Three verbs:
--   CREATE = build | ALTER = change | DROP = destroy
-- Run everything in psql.  Prompt may look like:  shop=#
-- ============================================================


-- === SECTION 1: CREATE TABLE (every clause explained) =======
CREATE TABLE IF NOT EXISTS users (         -- IF NOT EXISTS = no error if it exists
    user_id    SERIAL,                      -- auto-incrementing integer id
    name       TEXT NOT NULL,               -- text, must be filled in
    status     TEXT DEFAULT 'active',       -- DEFAULT = value used when omitted
    created_at DATE DEFAULT CURRENT_DATE     -- auto-fills today's date
);
-- Expected reply: CREATE TABLE

-- Inspect structure (meta-command, psql only, NOT SQL):
-- \d users

-- Copy only the COLUMN STRUCTURE of an existing table:
-- CREATE TABLE users_copy (LIKE users);


-- === SECTION 2: ALTER TABLE - ADD columns ===================
ALTER TABLE users ADD COLUMN points INTEGER DEFAULT 0;   -- fills every row with 0
-- Expected reply: ALTER TABLE
ALTER TABLE users ADD COLUMN IF NOT EXISTS phone TEXT;   -- guard against re-run
-- Expected reply: ALTER TABLE
-- Note (PG 17): a constant DEFAULT is stored as metadata, so
-- ADD COLUMN ... DEFAULT 0 is instant even on huge tables.


-- === SECTION 3: ALTER TABLE - DROP & RENAME columns =========
ALTER TABLE users DROP COLUMN phone;                      -- deletes column + its data
ALTER TABLE users RENAME COLUMN created_at TO joined_on;  -- catalog-only, instant


-- === SECTION 4: ALTER TABLE - DEFAULT & NOT NULL ============
ALTER TABLE users ALTER COLUMN status SET DEFAULT 'inactive';
ALTER TABLE users ALTER COLUMN status DROP DEFAULT;
ALTER TABLE users ALTER COLUMN name   SET NOT NULL;   -- fails if any row is NULL
ALTER TABLE users ALTER COLUMN name   DROP NOT NULL;  -- allow NULLs again


-- === SECTION 5: ALTER TABLE - CHANGE a column's TYPE ========
-- Widening is automatic:
ALTER TABLE users ALTER COLUMN points TYPE NUMERIC(10,2);
-- Non-automatic conversions need USING (a cast per value):
ALTER TABLE users ALTER COLUMN points TYPE INTEGER USING points::INTEGER;


-- === SECTION 6: DROP vs TRUNCATE ============================
-- TRUNCATE empties the table fast but KEEPS it:
-- TRUNCATE users;            -- all rows gone, empty table remains
-- DROP removes DATA + STRUCTURE (table no longer exists):
-- DROP TABLE users;
-- Both are irreversible - no undo.


-- === SECTION 7: CASCADE vs RESTRICT =========================
-- RESTRICT (default) = refuse to drop if anything depends on it.
-- CASCADE            = also drop everything that depends on it.
-- DROP TABLE customers RESTRICT;   -- blocked if orders references it
-- DROP TABLE customers CASCADE;    -- drops customers AND the dependent FK


-- === SECTION 8: DEBUGGING LAB (real errors -> fixes) ========
-- (A) Column already exists:
--   shop=# ALTER TABLE users ADD COLUMN points INTEGER;
--   ERROR:  column "points" of relation "users" already exists
--   FIX:
-- ALTER TABLE users ADD COLUMN IF NOT EXISTS points INTEGER;
--
-- (B) Drop blocked by a dependent:
--   shop=# DROP TABLE customers;
--   ERROR:  cannot drop table customers because other objects depend on it
--   DETAIL: constraint orders_customer_id_fkey on table orders depends on table customers
--   HINT:   Use DROP ... CASCADE to drop the dependent objects too.
--   FIX (knowingly):
-- DROP TABLE customers CASCADE;


-- === SECTION 9: Common errors & fixes (reference) ===========
-- 'column "points" ... already exists'                 -> ADD COLUMN IF NOT EXISTS
-- 'cannot drop table ... other objects depend on it'    -> drop dependents first, or CASCADE
-- 'column "x" cannot be cast automatically to type ...' -> add USING x::<type>
-- 'column "name" contains null values'                  -> fill rows, then SET NOT NULL
-- 'relation "users" already exists'                     -> CREATE TABLE IF NOT EXISTS


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: CREATE members(id, name NOT NULL, join_date DEFAULT today).
-- 2. BASIC: ADD COLUMN tier TEXT DEFAULT 'bronze'.
-- 3. MEDIUM: RENAME name -> full_name; ALTER tier TYPE TEXT.
-- 4. MEDIUM: SET NOT NULL on full_name; ADD COLUMN IF NOT EXISTS email.
-- 5. CHALLENGE: CREATE orders referencing members; DROP TABLE members
--    (read the error); then DROP TABLE members CASCADE.


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1.
CREATE TABLE members (
    id        SERIAL PRIMARY KEY,
    name      TEXT NOT NULL,
    join_date DATE DEFAULT CURRENT_DATE
);

-- 2.
ALTER TABLE members ADD COLUMN tier TEXT DEFAULT 'bronze';

-- 3.
ALTER TABLE members RENAME COLUMN name TO full_name;
ALTER TABLE members ALTER COLUMN tier TYPE TEXT;   -- already text; no-op but valid

-- 4.
ALTER TABLE members ALTER COLUMN full_name SET NOT NULL;
ALTER TABLE members ADD COLUMN IF NOT EXISTS email TEXT;

-- 5.
CREATE TABLE orders (
    order_id  SERIAL PRIMARY KEY,
    member_id INTEGER REFERENCES members(id)
);
-- DROP TABLE members;
--   ERROR:  cannot drop table members because other objects depend on it
--   DETAIL: constraint orders_member_id_fkey on table orders depends on table members
--   HINT:   Use DROP ... CASCADE ...
DROP TABLE members CASCADE;
--   NOTICE: drop cascades to constraint orders_member_id_fkey on table orders
--   DROP TABLE

-- Cleanup
-- DROP TABLE IF EXISTS orders;
