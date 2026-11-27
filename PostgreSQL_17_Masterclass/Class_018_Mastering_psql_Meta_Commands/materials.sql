-- ============================================================
-- PostgreSQL Mastery  |  Class 18: Mastering psql Meta-Commands
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- A META-COMMAND is a shortcut command built into psql that
-- starts with a backslash (\) and is NOT SQL. psql runs it;
-- the server never sees it. Meta-commands take NO semicolon.
-- Below, lines beginning with "--  \" show the meta-command to
-- TYPE at the psql prompt (they are commented so this file can
-- also be run with \i without errors).
-- ============================================================


-- === SECTION 1: List & switch databases =====================
--  \l        -> list all databases (name, owner, encoding, collate)
--  \l+       -> same, plus size and description
--  \c shopdb -> connect/switch INTO database shopdb (prompt changes)
-- Example output of \l :
--    Name    |  Owner   | Encoding |   Collate   |    Ctype
--  ----------+----------+----------+-------------+-------------
--   postgres | postgres | UTF8     | en_US.UTF-8 | en_US.UTF-8
--   shopdb   | postgres | UTF8     | en_US.UTF-8 | en_US.UTF-8


-- === SECTION 2: List & describe tables ======================
-- First, create some objects so there is something to inspect:
CREATE TABLE customers (
    id    integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name  text NOT NULL,
    email text
);
CREATE TABLE orders (
    order_id    integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id integer REFERENCES customers(id),
    amount      numeric(10,2)
);
INSERT INTO customers (name, email) VALUES
    ('Ravi', 'ravi@example.com'),
    ('Meena','meena@example.com');

--  \dt          -> list tables in the current database
--  \d customers -> describe one table (columns, types, indexes)
--  \d+ customers-> describe PLUS storage + table size on disk
-- Example output of \dt :
--   Schema |   Name    | Type  |  Owner
--  --------+-----------+-------+----------
--   public | customers | table | postgres
--   public | orders    | table | postgres


-- === SECTION 3: Inspect schemas, functions, indexes =========
-- Pattern: \d + a letter = describe.  t=tables  n=namespaces(schemas)
--          f=functions  i=indexes
--  \dn  -> list schemas (a schema = a folder inside a database; see Class 21)
--  \df  -> list functions (reusable mini-programs inside PostgreSQL)
--  \di  -> list indexes (lookup structures that make searches fast)


-- === SECTION 4: Daily-comfort toggles =======================
-- Both are TOGGLES: first press = on, second press = off.
--  \timing -> after each query, show how many ms it took
--  \x      -> expanded display: print one field per line (great for wide rows)
-- Example:
--  shopdb=# \timing
--  Timing is on.
--  shopdb=# SELECT count(*) FROM customers;
--   count
--  -------
--       2
--  (1 row)
--  Time: 0.812 ms


-- === SECTION 5: Run a file & get help =======================
--  \i /path/to/materials.sql -> run an entire .sql file, line by line
--  \?                        -> list every meta-command with a description
--  \h CREATE TABLE           -> show SQL syntax help for a command


-- === SECTION 6: DEBUGGING LAB (common confusions) ===========
--  shopdb=# \dt;
--  invalid command \dt;          <-- you added a semicolon
--  FIX: meta-commands take NO semicolon. Type \dt and Enter.
--
--  shopdb=# \dt
--  Did not find any relations.   <-- database/schema has no tables yet
--  FIX: create a table, or check \dn + search_path (Class 21).
--
--  Using a forward slash (/dt) instead of a backslash (\dt) -> does nothing.
--  FIX: it must be a BACKSLASH.


-- === SECTION 7: Common errors & fixes (reference) ===========
-- 'invalid command \dt;'          -> remove the semicolon
-- '/dt does nothing'              -> use a backslash, not a slash: \dt
-- '\dt shows the wrong database'  -> \c otherdb first (only sees current DB)
-- 'table missing from \dt'        -> it is in another schema; check \dn + search_path
-- '\timing / \x seem stuck on'    -> they are toggles; press again to turn off


-- ============================================================
-- PRACTICE (5 tasks - run them yourself at the psql prompt)
-- ============================================================
-- 1. BASIC: Run \l and note how many databases exist.
-- 2. BASIC: Create 2 tables, run \dt, confirm both appear.
-- 3. MEDIUM: Run \d+ on a table; read its columns, types, nullability.
-- 4. MEDIUM: \timing on, run SELECT count(*), note the ms, \timing off.
-- 5. CHALLENGE: \x on, select one wide row, compare readability;
--    then \c postgres and \dn to list its schemas.


-- ============================================================
-- PRACTICE SOLUTIONS  (meta-commands shown as comments to TYPE)
-- ============================================================
-- 1.   \l
-- 2.   (tables created in SECTION 2 above)   then:   \dt
-- 3.   \d+ customers
-- 4.   \timing        (Timing is on.)
SELECT count(*) FROM customers;   -- watch the "Time: x.xxx ms" line
--      \timing        (Timing is off.)
-- 5.   \x             (Expanded display is on.)
SELECT * FROM customers WHERE id = 1;  -- now shown one field per line
--      \c postgres
--      \dn
