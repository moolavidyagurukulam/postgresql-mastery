-- ============================================================
-- PostgreSQL Mastery  |  Class 19: Graphical Management - pgAdmin 4
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- pgAdmin 4 = the official, free, GRAPHICAL tool for PostgreSQL.
-- A GUI (graphical user interface) is a point-and-click screen
-- instead of typed commands. pgAdmin is a CLIENT (like psql); it
-- connects to your running server, it does not replace it.
-- This class is mostly point-and-click. The SQL below is what
-- pgAdmin runs for you behind the scenes - you can run it in the
-- Query Tool, or type it in psql; both reach the same server.
-- ============================================================


-- === SECTION 1: Install & register a server (clicks) ========
-- 1. Download pgAdmin 4 from the OFFICIAL pgAdmin site; run installer.
-- 2. First launch -> set a MASTER PASSWORD
--    (protects the connections you SAVE inside pgAdmin - NOT the DB password).
-- 3. Left panel: right-click "Servers" -> Register -> Server.
-- 4. General tab:  Name = Local Postgres 17   (a friendly label for you)
-- 5. Connection tab (same values as psql flags):
--      Host name/address = localhost     (psql: -h)
--      Port              = 5432          (psql: -p)
--      Maintenance database = postgres   (psql: -d)
--      Username          = postgres      (psql: -U)
--      Password          = ********  [x] Save password
-- 6. Click Save -> pgAdmin connects.


-- === SECTION 2: The object tree (Browser) ===================
-- Expand like folders:
--   Servers -> Local Postgres 17 -> Databases -> postgres
--           -> Schemas -> public -> Tables -> (your tables)
-- Click an item to see its details on the right.


-- === SECTION 3: Query Tool (write & run SQL) ================
-- Select a database -> click the Query Tool (lightning) button
-- (or right-click the database -> Query Tool). Then run:
SELECT version();
-- Expected (one row in the Data Output grid):
--  PostgreSQL 17.2 on x86_64-pc-linux-gnu, compiled by gcc ...

-- Press F5 (or the Run button) to execute.
-- TIP: if some text is highlighted, pgAdmin runs ONLY the highlighted text.


-- === SECTION 4: What "Create -> Table" generates ============
-- Right-click Tables -> Create -> Table, fill the dialog, Save.
-- The "SQL" tab shows pgAdmin is really running this for you:
CREATE TABLE public.products (
    id    integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title text NOT NULL
);
-- Expected reply:
-- CREATE TABLE


-- === SECTION 5: View / Edit Data (point-and-click) ==========
-- Right-click a table -> View/Edit Data -> All Rows opens an editable grid.
-- Double-click a cell, type a new value, THEN click Save Data Changes (F6).
-- The equivalent SQL that an edit performs:
INSERT INTO public.products (title) VALUES ('Keyboard'), ('Mouse');
UPDATE public.products SET title = 'Wireless Mouse' WHERE title = 'Mouse';
-- Reminder: grid edits are NOT saved until you click Save Data Changes (F6).


-- === SECTION 6: The Dashboard (live monitoring) =============
-- Select a server/database -> Dashboard tab. You will see LIVE:
--   Server sessions, Transactions per second, Tuples in/out/updated,
--   and a "Server activity" table (PID, User, Database, State, Query).
-- Reproduce a long-running query to watch it appear there:
--   SELECT pg_sleep(10);
-- The same information in SQL (what the Dashboard reads):
SELECT pid, usename, datname, state, query
FROM pg_stat_activity
WHERE state = 'active';


-- === SECTION 7: DEBUGGING LAB (setup problems) ==============
-- 'Unable to connect ... port 5432 failed: Connection refused'
--     -> server not running / wrong host or port. Start PostgreSQL; recheck localhost + 5432.
-- 'FATAL: password authentication failed for user "postgres"'
--     -> wrong DATABASE password in the Connection tab; re-enter carefully.
-- 'Please enter your master password' (forgotten)
--     -> this is pgAdmin's OWN master password, not the database one; if lost, reset pgAdmin config.


-- === SECTION 8: Common errors & fixes (reference) ===========
-- 'grid edit disappeared'       -> click Save Data Changes (F6)
-- 'two passwords confusion'     -> master = protects pgAdmin; database password = connects to server
-- 'query returns nothing'       -> missing ; or only partial text selected (pgAdmin runs highlighted text)
-- 'new table not in tree'       -> right-click -> Refresh (tree can be stale)
-- 'suspicious installer'        -> download ONLY from the official pgAdmin site


-- ============================================================
-- PRACTICE (5 tasks - do them in pgAdmin 4)
-- ============================================================
-- 1. BASIC: Register a server (host localhost, port 5432, user postgres).
-- 2. BASIC: Expand Server->Databases->postgres->Schemas->public->Tables.
-- 3. MEDIUM: Query Tool -> run SELECT version(); read the grid.
-- 4. MEDIUM: Create -> Table products(id int PK, title text); read the SQL tab.
-- 5. CHALLENGE: Open Dashboard; run SELECT pg_sleep(10); in another Query Tool;
--    watch it appear in Server activity.


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1.  (clicks - see SECTION 1)
-- 2.  (clicks - see SECTION 2)
-- 3.
SELECT version();
-- 4.
CREATE TABLE public.products (
    id    integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title text NOT NULL
);
-- 5.  (Query Tool A:)
SELECT pg_sleep(10);
--     (Dashboard tab / or Query Tool B:)
SELECT pid, usename, datname, state, query
FROM pg_stat_activity
WHERE query LIKE '%pg_sleep%' AND pid <> pg_backend_pid();
