-- ============================================================
-- PostgreSQL Mastery  |  Class 17: The Interactive Terminal Client (psql)
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- psql = the official command-line CLIENT that ships with
-- PostgreSQL. A "client" is a program that connects to a server
-- to request things. Commands prefixed with "$" are typed in your
-- OS terminal; commands at a "shopdb=#" prompt are inside psql.
-- ============================================================


-- === SECTION 1: The connection flags, one by one ============
-- A "flag" (option) is a small setting after a command, starting
-- with a dash, that changes how the command behaves.
--
--   -h  host      the address of the machine running the server
--                 (localhost = this same computer)
--   -p  port      the numbered "door" on the host (PostgreSQL default = 5432)
--   -U  user      the login name you connect as (controls permissions) [CAPITAL U]
--   -d  database  which database inside the server to enter
--   -W  password  FORCE a password prompt (so it is never visible on screen) [CAPITAL W]


-- === SECTION 2: The full command (run in your OS terminal) ===
--   $ psql -h localhost -p 5432 -U postgres -d shopdb -W
-- Read it as a sentence:
--   connect with psql, to this machine, through door 5432,
--   as user postgres, into database shopdb, and prompt me for my password.
--
-- Expected session:
--   Password for user postgres:
--   psql (17.2)
--   Type "help" for help.
--
--   shopdb=#
-- The changed prompt (shopdb=#) is your proof you are connected.
--   =#  -> connected as a SUPERUSER
--   =>  -> connected as a normal user


-- === SECTION 3: Run your first SQL ==========================
SELECT version();
-- Expected (one row):
--  PostgreSQL 17.2 on x86_64-pc-linux-gnu, compiled by gcc ...

SELECT current_user;   -- who am I connected as?
SELECT current_database();  -- which database am I in?


-- === SECTION 4: The prompt's secret (the semicolon) =========
-- shopdb=#   -> ready for a NEW command
-- shopdb-#   -> your command is NOT finished; psql is waiting
-- The fix for a stuck -# prompt is simply: type a semicolon and Enter.
-- Example:
--   shopdb=# SELECT 1 + 1       <-- forgot the ;
--   shopdb-#    ;               <-- finish it here
--    ?column?
--   ----------
--           2
--   (1 row)


-- === SECTION 5: Quit cleanly ================================
-- Narration says "backslash q"; you TYPE the real characters:  \q
-- In PostgreSQL 17 you can also type:  quit   or   exit
--   shopdb=# \q
--   $            <-- back at your OS shell = exited cleanly


-- === SECTION 6: DEBUGGING LAB (connection errors) ===========
-- 1) Server not running / wrong port:
--    psql: error: connection to server at "localhost" (127.0.0.1), port 5432 failed: Connection refused
--            Is the server running on that host and accepting TCP/IP connections?
--    FIX: start the PostgreSQL service, or correct the -p port.
--
-- 2) Wrong user or password:
--    FATAL:  password authentication failed for user "postgres"
--    FIX: retry carefully - check -U and the password you type.
--
-- 3) Database does not exist:
--    FATAL:  database "shopdb" does not exist
--    FIX: you connected fine, but -d names a missing database - check spelling or create it.


-- === SECTION 7: Common errors & fixes (reference) ===========
-- '-u is not recognized / wrong'      -> flags are case-sensitive; user is CAPITAL -U
-- 'stuck at shopdb-# prompt'          -> command unfinished; type ; and Enter
-- 'connection refused'                -> server not started; start the service
-- 'password visible in shell history' -> use -W to be prompted instead
-- 'exit does nothing as SQL'          -> quit/exit are psql commands, they exit psql (not SQL)


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: Connect to the postgres database on localhost as user postgres
--    using full flags: psql -h localhost -p 5432 -U postgres -d postgres -W
-- 2. BASIC: Inside, run SELECT version(); and read the PostgreSQL 17 build.
-- 3. MEDIUM: Forget the semicolon on a query; watch the prompt become postgres-# ;
--    then finish it with a semicolon.
-- 4. MEDIUM: Quit with \q, reconnect WITHOUT -h, confirm a local connection works.
-- 5. CHALLENGE: Connect with a wrong port (-p 9999), read "connection refused",
--    then reconnect on the correct port 5432.


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1.  (OS terminal)
--     $ psql -h localhost -p 5432 -U postgres -d postgres -W

-- 2.
SELECT version();

-- 3.  (inside psql)
--     postgres=# SELECT 2 * 3      <-- no semicolon; prompt becomes postgres-#
--     postgres-# ;
--      ?column?
--     ----------
--             6
--     (1 row)

-- 4.  (OS terminal)
--     postgres=# \q
--     $ psql -U postgres -d postgres -W     <-- no -h; connects locally by default

-- 5.  (OS terminal)
--     $ psql -h localhost -p 9999 -U postgres -d postgres
--     psql: error: connection ... port 9999 failed: Connection refused
--     $ psql -h localhost -p 5432 -U postgres -d postgres -W    <-- correct door
