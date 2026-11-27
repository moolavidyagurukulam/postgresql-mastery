-- ============================================================
-- PostgreSQL Mastery  |  Class 13: Master Configuration (postgresql.conf)
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Connect as the superuser (postgres). Prompt: postgres=#
-- THE PATTERN FOR EVERY CHANGE:  CHANGE -> APPLY -> VERIFY
-- ============================================================


-- === SECTION 1: Find the config file (ask the server) ========
SHOW config_file;        -- full path to postgresql.conf
SHOW data_directory;     -- the data directory (PGDATA)
SHOW hba_file;           -- pg_hba.conf (covered in Class 14)
-- Typical paths:
--   Ubuntu : /etc/postgresql/17/main/postgresql.conf
--   Windows: C:\Program Files\PostgreSQL\17\data\postgresql.conf
--   macOS  : /opt/homebrew/var/postgresql@17/postgresql.conf


-- === SECTION 2: Key parameters by topic (read them) ==========
-- Connections & ports:
SHOW listen_addresses;   -- which addresses accept connections ('localhost' default, '*' = all)
SHOW port;               -- 5432 default
SHOW max_connections;    -- 100 default (RESTART to change)
-- Memory:
SHOW shared_buffers;        -- cache shared by all connections (128MB default, RESTART)
SHOW work_mem;              -- memory per sort/hash op (4MB default, reload) - PER op PER connection!
SHOW maintenance_work_mem;  -- memory for index builds / VACUUM (64MB default, reload)
-- Write safety:
SHOW wal_level;             -- WAL detail (replica default, RESTART) - WAL = Write-Ahead Log


-- === SECTION 3: The modern way to CHANGE - ALTER SYSTEM ======
-- ALTER SYSTEM writes to postgresql.auto.conf (read LAST, so it wins).
-- Never edit postgresql.auto.conf by hand.

-- CHANGE:
ALTER SYSTEM SET work_mem = '8MB';
-- Expected reply:  ALTER SYSTEM

-- APPLY (reload = re-read config, no disconnects):
SELECT pg_reload_conf();
-- Expected:  t   (true)

-- VERIFY:
SHOW work_mem;
-- Expected:  8MB


-- === SECTION 4: reload vs restart - how to tell =============
-- The context column in pg_settings is the rule:
--   context = user / superuser / sighup  -> a RELOAD is enough
--   context = postmaster                 -> needs a full RESTART
SELECT name, setting, context
FROM pg_settings
WHERE name IN ('work_mem','shared_buffers','max_connections');
-- Expected:
--       name       | setting |  context
-- -----------------+---------+------------
--  max_connections | 100     | postmaster   <- RESTART
--  shared_buffers  | 16384   | postmaster   <- RESTART
--  work_mem        | 8192    | user         <- reload/instant

-- See WHICH file line actually won:
SELECT sourcefile, name, setting, applied
FROM pg_file_settings
WHERE name = 'work_mem';
--  sourcefile                 | name     | setting | applied
-- ----------------------------+----------+---------+---------
--  .../postgresql.auto.conf   | work_mem | 8MB     | t


-- === SECTION 5: A restart-only change (example) =============
-- max_connections has context = postmaster, so reload is NOT enough.
ALTER SYSTEM SET max_connections = 200;   -- recorded
SELECT pg_reload_conf();                   -- t, but SHOW still says 100
-- Now RESTART (shell), then verify:
--   $ sudo systemctl restart postgresql
SHOW max_connections;                      -- 200 (only after restart)

-- Undo an ALTER SYSTEM setting (back to the file/default):
-- ALTER SYSTEM RESET max_connections;  then reload or restart.


-- === SECTION 6: DEBUGGING LAB - "my change did not apply" ====
-- SYMPTOM: ALTER SYSTEM + reload, but SHOW is unchanged.
-- CAUSE:   the parameter's context = postmaster (needs a RESTART).
-- FIX:     $ sudo systemctl restart postgresql   then  SHOW ...;
-- Verify the context first:
--   SELECT context FROM pg_settings WHERE name = '<your_param>';


-- === SECTION 7: Common errors & fixes (reference) ============
-- 'unrecognized configuration parameter "work_memm"' -> typo in name -> fix spelling
-- 'invalid value for parameter "work_mem": "8MBB"'   -> bad unit     -> use 8MB
-- SHOW unchanged after reload                         -> needs RESTART or reload was skipped
-- 'FATAL: sorry, too many clients already'            -> max_connections too low -> raise + RESTART
-- edited postgresql.conf but auto.conf overrides it   -> auto.conf wins -> use ALTER SYSTEM


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: SHOW config_file; and locate postgresql.conf on disk.
-- 2. BASIC: SHOW work_mem, shared_buffers, max_connections.
-- 3. MEDIUM: ALTER SYSTEM SET work_mem = '8MB'; reload; verify with SHOW.
-- 4. MEDIUM: Find the context of shared_buffers in pg_settings (reload or restart?).
-- 5. CHALLENGE: Set max_connections = 150, reload (no change), then RESTART and confirm.


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1.
SHOW config_file;
--
-- 2.
SHOW work_mem;
SHOW shared_buffers;
SHOW max_connections;
--
-- 3.
ALTER SYSTEM SET work_mem = '8MB';
SELECT pg_reload_conf();     -- t
SHOW work_mem;               -- 8MB
--
-- 4.
SELECT name, context FROM pg_settings WHERE name = 'shared_buffers';
--  shared_buffers | postmaster   -> needs a RESTART
--
-- 5.
ALTER SYSTEM SET max_connections = 150;
SELECT pg_reload_conf();     -- t, but SHOW max_connections still 100
-- (shell)  sudo systemctl restart postgresql
SHOW max_connections;        -- 150 (after restart)
