-- ============================================================
-- PostgreSQL Mastery  |  Class 16: Reading the Black Box (Server Logs)
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Every command below was written for PostgreSQL 17. Connect as
-- a superuser (postgres). Your prompt will look like:  postgres=#
-- A "log file" = a plain text diary where PostgreSQL records
-- every important event, one line at a time, with a timestamp.
-- ============================================================


-- === SECTION 1: Where do my logs live? ======================
-- Ask the server directly - never guess the path.
SHOW data_directory;      -- the folder that holds the whole database cluster
-- Expected (example):
--       data_directory
-- --------------------------
--  /var/lib/postgresql/17/main

SHOW log_directory;       -- folder for log files (often relative to data_directory)
-- Expected (example):
--  log_directory
-- ---------------
--  log

SHOW log_filename;        -- the naming pattern for each day's log file
-- Expected (example):
--        log_filename
-- -------------------------
--  postgresql-%Y-%m-%d.log


-- === SECTION 2: Is logging actually being collected? ========
-- logging_collector = a helper process that captures messages
-- and writes them to neat, rotated files.
SHOW logging_collector;   -- must be 'on' to get tidy files on disk
-- Expected:
--  logging_collector
-- -------------------
--  on


-- === SECTION 3: In what FORMAT are logs written? ============
-- log_destination choices:
--   stderr   = plain text (standard error stream), human-friendly (default)
--   csvlog   = comma-separated rows, load into a spreadsheet/DB
--   jsonlog  = one JSON object per event, great for modern log tools
-- You may list more than one, e.g. 'stderr,csvlog'.
SHOW log_destination;
-- Expected (example):
--  log_destination
-- -----------------
--  stderr

-- VERBOSITY = how much detail per line (terse | default | verbose)
SHOW log_error_verbosity;


-- === SECTION 4: The log line prefix (the "return address") ==
-- Stamps WHEN / WHO / WHERE onto every line.
SHOW log_line_prefix;
-- A great production value (set in postgresql.conf):
--   log_line_prefix = '%m [%p] %q%u@%d '
--   %m -> timestamp with milliseconds
--   %p -> process ID
--   %u -> user name
--   %d -> database name
--   %a -> application name


-- === SECTION 5: How MUCH to log (log levels) ================
-- A "log level" is a severity label on each message.
-- log_min_messages sets the FLOOR: this level and everything
-- more severe is logged. Order (gentle -> severe):
--   DEBUG < INFO < NOTICE < WARNING < ERROR < FATAL < PANIC
SHOW log_min_messages;    -- default is 'warning'


-- === SECTION 6: WHICH statements to log =====================
-- log_statement choices:
--   none = no statements
--   ddl  = structure changes only (CREATE, ALTER, DROP)
--   mod  = data changes (INSERT, UPDATE, DELETE) + ddl
--   all  = every query (HEAVY - use only for short debugging)
SHOW log_statement;

-- Catch ONLY slow queries (best for tuning). Unit = milliseconds.
-- 1000 = log any statement that ran longer than 1 second.
SHOW log_min_duration_statement;


-- === SECTION 7: Change a setting live, then reload ==========
-- Many logging params can be changed without a full restart.
-- 1) Change it for the whole server (writes to config):
ALTER SYSTEM SET log_min_duration_statement = '200ms';
-- 2) Tell the server to re-read its config files:
SELECT pg_reload_conf();
-- Expected:
--  pg_reload_conf
-- ----------------
--  t
-- NOTE: Some params (e.g. logging_collector) are RESTART-ONLY.


-- === SECTION 8: Reading a real log line =====================
-- An actual PostgreSQL 17 ERROR entry looks like this:
--   2026-11-18 03:14:07.221 UTC [4821] app_admin@ecommerce ERROR:  relation "users" does not exist at character 15
--   2026-11-18 03:14:07.221 UTC [4821] app_admin@ecommerce STATEMENT:  SELECT * FROM users;
-- Read left to right:
--   [WHEN]  [process id]  [WHO@WHERE]  [SEVERITY]  [MESSAGE]  [the exact STATEMENT]


-- === SECTION 9: DEBUGGING LAB (diagnose a crash) ============
-- Server refused to start. Read the BOTTOM of the latest log:
--   2026-11-18 03:02:11.004 UTC [3310] LOG:  starting PostgreSQL 17 ...
--   2026-11-18 03:02:11.010 UTC [3310] FATAL:  could not create lock file "postmaster.pid": Permission denied
--   2026-11-18 03:02:11.010 UTC [3310] HINT:  Is the data directory owned by the correct user?
-- FIX: correct the ownership of the data directory, then restart.
-- After the fix the log shows:
--   2026-11-18 03:05:44.700 UTC [3402] LOG:  database system is ready to accept connections
-- Lesson: FATAL named the cause; HINT named the fix. Read the bottom first.


-- === SECTION 10: Common errors & fixes (reference) ==========
-- 'setting changed but no effect'            -> param is restart-only; restart the server
-- 'FATAL: the database system is starting up'-> still recovering; wait a few seconds
-- 'disk full / log files huge'               -> log_statement = all left on; set to none/ddl/mod
-- 'no log files anywhere'                    -> logging_collector = off; turn on + restart
-- 'logs look empty / unhelpful'              -> log_min_messages too high; lower to warning/notice


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: SHOW log_directory; and SHOW data_directory; - where do logs live?
-- 2. BASIC: SHOW logging_collector; and SHOW log_destination; - note the values.
-- 3. MEDIUM: Open the newest log file; read the last 10 lines (timestamp/severity/message).
-- 4. MEDIUM: Cause an error (SELECT * FROM nope;); find that ERROR line in the log.
-- 5. CHALLENGE: Set log_min_duration_statement to 200ms, reload, run a slow query,
--    confirm it appears in the log.


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1.
SHOW log_directory;
SHOW data_directory;

-- 2.
SHOW logging_collector;
SHOW log_destination;

-- 3.  (open the file named by log_filename inside log_directory, e.g.)
--     tail -n 10 /var/lib/postgresql/17/main/log/postgresql-2026-11-18.log

-- 4.  (run the bad query, then look for it in the log)
SELECT * FROM nope;
-- Expected error in psql AND in the log:
-- ERROR:  relation "nope" does not exist
-- LINE 1: SELECT * FROM nope;
--                       ^

-- 5.
ALTER SYSTEM SET log_min_duration_statement = '200ms';
SELECT pg_reload_conf();
SELECT pg_sleep(1);     -- sleeps 1 second = 1000ms > 200ms, so it WILL be logged
-- Expected log line (example):
-- 2026-11-18 03:20:01.500 UTC [4821] app_admin@ecommerce LOG:  duration: 1000.312 ms  statement: SELECT pg_sleep(1);
-- Reset when done:
ALTER SYSTEM RESET log_min_duration_statement;
SELECT pg_reload_conf();
