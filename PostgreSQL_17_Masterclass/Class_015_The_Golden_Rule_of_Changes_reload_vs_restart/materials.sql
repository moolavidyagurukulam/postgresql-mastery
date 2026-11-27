-- ============================================================
-- PostgreSQL Mastery  |  Class 15: reload (SIGHUP) vs full restart
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Connect as the superuser (postgres). Prompt: postgres=#
-- GOLDEN RULE: reload if you can, restart only when you must.
--   reload  = send SIGHUP, re-read config, NO disconnects
--   restart = full stop + start, ALL connections dropped
-- ============================================================


-- === SECTION 1: How to TELL - the context column ============
-- Every parameter's context is the official rule for when it applies:
--   user / superuser -> changes instantly (even per session)
--   sighup           -> a RELOAD is enough
--   postmaster       -> needs a full RESTART
SELECT name, context, setting
FROM pg_settings
WHERE name IN ('work_mem','shared_buffers','max_connections',
               'listen_addresses','port','wal_level','log_statement');
-- Expected (abridged):
--       name        |  context   | setting
-- ------------------+------------+---------
--  listen_addresses | postmaster | localhost   <- RESTART
--  log_statement    | superuser  | none        <- reload/instant
--  max_connections  | postmaster | 100         <- RESTART
--  port             | postmaster | 5432        <- RESTART
--  shared_buffers   | postmaster | 16384       <- RESTART
--  wal_level        | postmaster | replica     <- RESTART
--  work_mem         | user       | 4096        <- reload/instant


-- === SECTION 2: The pending_restart flag ====================
-- After changing a postmaster parameter + reloading, it is PARKED:
SELECT name, setting, pending_restart
FROM pg_settings
WHERE pending_restart;
-- Empty result = everything is live. A row with t = waiting for restart.


-- === SECTION 3: The three ways to RELOAD (all send SIGHUP) ==
-- In psql:
SELECT pg_reload_conf();              -- returns t
-- Shell:   $ sudo systemctl reload postgresql
-- Direct:  $ pg_ctl -D $PGDATA reload
-- RESTART (drops connections - plan a window):
--   $ sudo systemctl restart postgresql
--   $ pg_ctl -D $PGDATA restart
--   Windows: net stop postgresql-17 && net start postgresql-17


-- === SECTION 4: DEMO - a RELOAD-only parameter (work_mem) ===
SELECT context FROM pg_settings WHERE name = 'work_mem';   -- user
ALTER SYSTEM SET work_mem = '16MB';   -- CHANGE
SELECT pg_reload_conf();              -- APPLY -> t
SHOW work_mem;                        -- VERIFY -> 16MB  (zero disconnects)


-- === SECTION 5: DEMO - a RESTART-only parameter (buffers) ===
SELECT context FROM pg_settings WHERE name = 'shared_buffers';  -- postmaster
ALTER SYSTEM SET shared_buffers = '256MB';   -- CHANGE
SELECT pg_reload_conf();                     -- t, but NOT applied yet
SHOW shared_buffers;                         -- still old value
SELECT name FROM pg_settings WHERE pending_restart;   -- shared_buffers
-- Now RESTART (shell):  sudo systemctl restart postgresql
SHOW shared_buffers;                         -- 256MB (applied after restart)


-- === SECTION 6: DEBUGGING LAB - the silent no-op ============
-- SYMPTOM: changed max_connections + reloaded, app still "too many clients".
-- CLUE:
SELECT name, setting, pending_restart
FROM pg_settings WHERE name = 'max_connections';
--  max_connections | 100 | t     <- parked, reload could not apply it
-- FIX: restart in a maintenance window, then:
SHOW max_connections;             -- new value now live


-- === SECTION 7: Reload-only vs Restart-required (reference) ==
-- RELOAD (context sighup/user/superuser):
--   work_mem, maintenance_work_mem, log_min_duration_statement,
--   log_statement, autovacuum*, statement_timeout, all pg_hba.conf rules
-- RESTART (context postmaster):
--   shared_buffers, max_connections, listen_addresses, port,
--   wal_level, max_wal_senders, shared_preload_libraries


-- === SECTION 8: Common mistakes & fixes =====================
-- reloaded but SHOW unchanged              -> postmaster param parked -> RESTART
-- 'cannot be changed without restarting ...'-> ALTER SYSTEM + restart (not SET)
-- ALTER SYSTEM but nothing happened        -> never applied -> reload/restart
-- restarted when reload was enough         -> needless downtime -> check context first
-- hand-edited postgresql.conf, no signal   -> file unread -> SELECT pg_reload_conf();


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: Find the context of work_mem and shared_buffers; predict reload/restart.
-- 2. BASIC: ALTER SYSTEM work_mem -> reload -> SHOW (zero downtime).
-- 3. MEDIUM: ALTER SYSTEM shared_buffers -> reload -> confirm pending_restart = t.
-- 4. MEDIUM: Restart -> verify shared_buffers is live and the pending list is empty.
-- 5. CHALLENGE: Make one reload-only + one restart-only change; write the correct
--    command order a careful admin would run to apply both safely.


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1.
SELECT name, context FROM pg_settings WHERE name IN ('work_mem','shared_buffers');
--  work_mem       | user        -> reload/instant
--  shared_buffers | postmaster  -> restart
--
-- 2.
ALTER SYSTEM SET work_mem = '12MB';
SELECT pg_reload_conf();          -- t
SHOW work_mem;                    -- 12MB
--
-- 3.
ALTER SYSTEM SET shared_buffers = '512MB';
SELECT pg_reload_conf();          -- t
SELECT name, pending_restart FROM pg_settings WHERE name='shared_buffers';  -- t
--
-- 4.  (shell)  sudo systemctl restart postgresql
SHOW shared_buffers;              -- 512MB
SELECT name FROM pg_settings WHERE pending_restart;   -- (0 rows)
--
-- 5.  Correct order for both:
--     a) ALTER SYSTEM SET work_mem = '16MB';          -- reload-only
--     b) ALTER SYSTEM SET max_connections = 200;      -- restart-only
--     c) SELECT pg_reload_conf();                     -- applies work_mem now
--     d) SHOW work_mem;                               -- 16MB (live)
--     e) (maintenance window) sudo systemctl restart postgresql
--     f) SHOW max_connections;                        -- 200 (live after restart)
--  One restart covers the parked change; the reload change is already live.
