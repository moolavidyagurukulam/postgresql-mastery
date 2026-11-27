-- ============================================================
-- PostgreSQL Mastery  |  Class 11: Installing PostgreSQL 17 from Scratch
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- This class is the big SETUP class. Most of the "work" is OS
-- install commands (in comments below). The SQL that you RUN is
-- the post-install verification at the bottom of each section.
-- Connect as the superuser (postgres). Prompt looks like: postgres=#
-- ============================================================


-- === SECTION 1: WINDOWS install (EDB installer wizard) =======
-- 1) Go to:  https://www.postgresql.org/download/windows/
--    Click "Download the installer", pick PostgreSQL 17, Win x86-64.
-- 2) Run  postgresql-17.x-windows-x64.exe  -> click "Yes" on the UAC prompt.
-- 3) Wizard screens:
--      Installation Directory -> accept default -> Next
--      Select Components      -> keep ALL (Server, pgAdmin 4, Stack Builder, CLI)
--      Data Directory         -> accept default (this becomes PGDATA)
--      Password               -> set + WRITE DOWN the "postgres" superuser password
--      Port                   -> 5432 (leave default)
-- 4) Finish. PostgreSQL runs as a Windows service named "postgresql-17".
-- Verify: Start menu -> "SQL Shell (psql)" -> press Enter 4x -> type the password.


-- === SECTION 2: UBUNTU LINUX install (apt + PGDG repo) =======
--   $ sudo apt install -y curl ca-certificates
--   $ sudo install -d /usr/share/postgresql-common/pgdg
--   $ sudo curl -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc \
--       --fail https://www.postgresql.org/media/keys/ACCC4CF8.asc
--   $ echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] \
--       https://apt.postgresql.org/pub/repos/apt $(lsb_release -cs)-pgdg main" \
--       | sudo tee /etc/apt/sources.list.d/pgdg.list
--   $ sudo apt update
--   $ sudo apt -y install postgresql-17
-- apt auto-creates the cluster, runs initdb, and starts the service.
-- Verify the service + log in:
--   $ sudo systemctl status postgresql        # look for: active
--   $ sudo -u postgres psql                    # log in as the postgres OS user


-- === SECTION 3: macOS install (Postgres.app OR Homebrew) =====
-- Option A (GUI):  Download Postgres.app from https://postgresapp.com
--   -> drag to Applications -> open -> click "Initialize" (runs initdb).
-- Option B (Homebrew / terminal):
--   $ brew install postgresql@17
--   $ brew services start postgresql@17
-- Verify:
--   $ psql postgres


-- === SECTION 4: POST-INSTALL VERIFICATION (run inside psql) ==
-- Confirm the exact version (must say 17):
SELECT version();
-- Expected (abridged):
--  PostgreSQL 17.x on x86_64-..., compiled by ...

-- See the three default databases and the superuser (meta-commands):
-- \l     -> lists postgres, template0, template1
-- \du    -> lists the superuser "postgres"
-- \conninfo -> shows who/where you are connected as

-- Ask the server WHERE it keeps its files (works on every OS):
SHOW data_directory;      -- the PGDATA folder (all databases live here)
SHOW config_file;         -- full path to postgresql.conf
SHOW hba_file;            -- full path to pg_hba.conf
SHOW port;                -- the door it listens on (default 5432)
-- Example expected output:
--  data_directory
-- ------------------------------------
--  /var/lib/postgresql/17/main
-- (1 row)


-- === SECTION 5: DEFAULT FILE LOCATIONS (reference) ===========
-- Windows : C:\Program Files\PostgreSQL\17\data\
-- Ubuntu  : data   = /var/lib/postgresql/17/main
--           config = /etc/postgresql/17/main  (postgresql.conf, pg_hba.conf)
-- macOS   : /opt/homebrew/var/postgresql@17   (Homebrew, Apple Silicon)
--           /usr/local/var/postgresql@17      (Homebrew, Intel)


-- === SECTION 6: DEBUGGING LAB + common errors & fixes ========
-- ERROR: connection to server ... failed: Connection refused
--   CAUSE: the PostgreSQL service is NOT running.
--   FIX:   Ubuntu  -> sudo systemctl start postgresql
--          Windows -> Services app -> "postgresql-17" -> Start
--          macOS   -> brew services start postgresql@17
--
-- FATAL: password authentication failed for user "postgres"
--   -> wrong superuser password. Re-type the one set during install.
-- FATAL: role "root" does not exist
--   -> ran psql as the wrong OS user. Use:  sudo -u postgres psql
-- FATAL: database "yourname" does not exist
--   -> psql defaulted to a DB named after you. Use:  psql -d postgres
-- psql: command not found
--   -> psql not on PATH. Add the PostgreSQL /bin folder to PATH.


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: Open psql and connect to the "postgres" database.
-- 2. BASIC: Run SELECT version(); and confirm it says PostgreSQL 17.
-- 3. MEDIUM: \du and \l - find the superuser "postgres" and the 3 default DBs.
-- 4. MEDIUM: SHOW data_directory; and SHOW config_file; then FIND those folders on disk.
-- 5. CHALLENGE: Stop the service -> see "connection refused" -> start it -> reconnect.


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1.  (shell)
--     psql -U postgres -d postgres          # Windows/Homebrew
--     sudo -u postgres psql                  # Ubuntu
--
-- 2.
SELECT version();          -- must contain "PostgreSQL 17"
--
-- 3.  (meta-commands in psql)
--     \du        -> postgres | Superuser, Create role, Create DB, ...
--     \l         -> postgres, template0, template1
--
-- 4.
SHOW data_directory;
SHOW config_file;
--     Then open your file manager and browse to the printed path.
--
-- 5.  (shell - the service calls)
--     Ubuntu:   sudo systemctl stop postgresql
--     psql -U postgres          # -> "Connection refused"
--     Ubuntu:   sudo systemctl start postgresql
--     psql -U postgres          # -> connects again (postgres=#)
-- Expected after restart:
--   psql (17.x)
--   postgres=#
