-- ============================================================
-- PostgreSQL Mastery  |  Class 12: The Server Lifecycle (pg_ctl & systemctl)
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Most lifecycle control happens in the OS SHELL ( $ / C:\> ),
-- not inside psql. Those commands are shown in comments.
-- The SQL you RUN (health checks) is at the bottom. Prompt: postgres=#
-- ============================================================


-- === SECTION 1: systemctl (Ubuntu Linux - the everyday way) ==
--   $ sudo systemctl start   postgresql     # turn ON now
--   $ sudo systemctl stop    postgresql     # turn OFF (uses -m fast)
--   $ sudo systemctl restart postgresql     # stop + start
--   $ sudo systemctl status  postgresql     # running? look for "active"
--   $ sudo systemctl reload  postgresql     # re-read config (Class 15)
-- Auto-start at boot:
--   $ sudo systemctl enable  postgresql     # start automatically at boot
--   $ sudo systemctl disable postgresql     # do NOT start at boot
--   $ systemctl is-enabled postgresql       # -> enabled / disabled
-- REMEMBER: "active" = running now ; "enabled" = starts at boot (independent).


-- === SECTION 2: pg_ctl (PostgreSQL built-in, cross-platform) =
-- pg_ctl needs -D <data directory> every time (or set PGDATA once).
--   $ pg_ctl -D /var/lib/postgresql/17/main start
--   $ pg_ctl -D /var/lib/postgresql/17/main stop
--   $ pg_ctl -D /var/lib/postgresql/17/main restart
--   $ pg_ctl -D /var/lib/postgresql/17/main status
--   -> pg_ctl: server is running (PID: 12345)
-- Skip -D by exporting PGDATA:
--   $ export PGDATA=/var/lib/postgresql/17/main    # Linux/macOS
--   C:\> set PGDATA=C:\Program Files\PostgreSQL\17\data   (Windows)


-- === SECTION 3: Windows service control ======================
-- GUI : Win+R -> services.msc -> find "postgresql-17" -> Start/Stop/Restart
-- CLI (Command Prompt as Administrator):
--   C:\> net start postgresql-17
--   C:\> net stop  postgresql-17


-- === SECTION 4: The three SHUTDOWN MODES (pg_ctl -m) =========
--   $ pg_ctl -D $PGDATA stop -m smart      # graceful: wait for all clients
--   $ pg_ctl -D $PGDATA stop -m fast       # DEFAULT: disconnect + clean flush
--   $ pg_ctl -D $PGDATA stop -m immediate  # EMERGENCY: instant -> crash recovery
-- Expected (fast):
--   waiting for server to shut down.... done
--   server stopped
-- RULE: normal = smart or fast ; immediate only in an emergency.


-- === SECTION 5: HEALTH CHECKS (run inside psql) ==============
-- When did the server last start? (reveals reboots)
SELECT pg_postmaster_start_time();
-- Expected:
--  2026-11-18 09:14:02.113+00

-- How long has it been up?
SELECT current_timestamp - pg_postmaster_start_time() AS uptime;
-- Expected:
--  02:47:35.4

-- Is it accepting connections? (shell tool, not SQL)
--   $ pg_isready
--   /tmp:5432 - accepting connections


-- === SECTION 6: DEBUGGING LAB (stale lock file) ==============
-- ERROR on start:
--   FATAL:  lock file "postmaster.pid" already exists
--   HINT:   Is another postmaster (PID 999) running in data directory ...?
-- SAFE FIX (in order):
--   1) $ pg_ctl -D /var/lib/postgresql/17/main status   # confirm NOTHING runs
--   2) if 'no server running', remove the STALE lock:
--      $ sudo rm /var/lib/postgresql/17/main/postmaster.pid
--   3) $ sudo systemctl start postgresql
-- NEVER delete postmaster.pid while a server is truly running.


-- === SECTION 7: Common errors & fixes (reference) ============
-- 'pg_ctl: no database directory specified ... PGDATA unset' -> add -D <path> or export PGDATA
-- 'Unit postgresql.service not found'                        -> try postgresql@17-main / reinstall
-- 'pg_ctl: another server might be running'                  -> check status; clear stale lock only
-- 'FATAL: the database system is starting up'                -> recovery in progress; wait + retry
-- 'Permission denied' controlling the service               -> use sudo / Run as Administrator


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: Check service status (systemctl status postgresql / Services app).
-- 2. BASIC: Stop the server, confirm it is stopped, then start it again.
-- 3. MEDIUM: Connect with psql and run SELECT pg_postmaster_start_time();.
-- 4. MEDIUM: Restart, re-run the query, confirm the start time CHANGED.
-- 5. CHALLENGE: pg_ctl -D ... stop -m fast, then start. Explain why fast > immediate.


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1.  (shell)
--     sudo systemctl status postgresql        # Linux
--     (Windows) services.msc -> postgresql-17
--
-- 2.  (shell)
--     sudo systemctl stop postgresql
--     sudo systemctl status postgresql        # -> inactive (dead)
--     sudo systemctl start postgresql
--
-- 3.
SELECT pg_postmaster_start_time();
--
-- 4.  (shell)  sudo systemctl restart postgresql
--     then in psql:
SELECT pg_postmaster_start_time();   -- the timestamp is now newer
--
-- 5.  (shell)
--     pg_ctl -D /var/lib/postgresql/17/main stop -m fast
--     pg_ctl -D /var/lib/postgresql/17/main start
--     WHY: fast safely rolls back open transactions and flushes data to
--     disk before stopping (clean). immediate stops instantly like pulling
--     the plug, forcing crash recovery on the next startup.
