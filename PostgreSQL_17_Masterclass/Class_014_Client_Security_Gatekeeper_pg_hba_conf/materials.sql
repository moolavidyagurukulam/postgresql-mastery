-- ============================================================
-- PostgreSQL Mastery  |  Class 14: Client Security Gatekeeper (pg_hba.conf)
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Connect as the superuser (postgres). Prompt: postgres=#
-- pg_hba.conf = the connection rulebook. Apply changes with a
-- RELOAD (never a restart). HBA = Host-Based Authentication.
-- ============================================================


-- === SECTION 1: Find the file (ask the server) ==============
SHOW hba_file;            -- full path to pg_hba.conf
-- Typical paths:
--   Ubuntu : /etc/postgresql/17/main/pg_hba.conf
--   Windows: C:\Program Files\PostgreSQL\17\data\pg_hba.conf
--   macOS  : /opt/homebrew/var/postgresql@17/pg_hba.conf


-- === SECTION 2: The line format (5 fields, fixed order) =====
-- # TYPE   DATABASE   USER   ADDRESS         METHOD
--   host    all        all    127.0.0.1/32    scram-sha-256
--   TYPE    = local (same machine) / host (network) / hostssl / hostnossl
--   DATABASE= which DB  ('all' = every database)
--   USER    = which role ('all' = everyone)
--   ADDRESS = IP range, host lines only (local ignores it)
--   METHOD  = trust / peer / md5 / scram-sha-256


-- === SECTION 3: A sensible example file =====================
-- # TYPE  DATABASE  USER  ADDRESS         METHOD
-- local   all       all                   peer            # same machine, OS identity
-- host    all       all   127.0.0.1/32    scram-sha-256   # this computer (loopback)
-- host    all       all   10.0.0.0/24     scram-sha-256   # office subnet
-- NOTE: 127.0.0.1/32 = this computer only. /24 = a whole subnet.
-- RULE: PostgreSQL uses the FIRST matching line, top-to-bottom.
--       Put SPECIFIC rules ABOVE general ones.


-- === SECTION 4: Authentication methods (reference) ==========
-- trust          -> no password at all   (DANGEROUS except private local dev)
-- peer           -> OS username must equal the role name (local only, Linux/Mac)
-- md5            -> password via MD5 hash (legacy / weak)
-- scram-sha-256  -> strong password, never crosses the wire (DEFAULT in PG 17)


-- === SECTION 5: Apply changes with a RELOAD (3 ways) ========
-- In psql:
SELECT pg_reload_conf();            -- returns t
-- Shell:   $ sudo systemctl reload postgresql
-- Direct:  $ pg_ctl -D $PGDATA reload
-- pg_hba.conf NEVER needs a restart.

-- Verify the parsed rules and spot per-line errors:
SELECT line_number, type, database, user_name, address, auth_method, error
FROM pg_hba_file_rules;
-- A non-NULL 'error' column means that line failed to load.


-- === SECTION 6: DEBUGGING LAB - "no pg_hba.conf entry" ======
-- ERROR seen by the client:
--   FATAL: no pg_hba.conf entry for host "10.0.0.5", user "app_user",
--          database "shop", no encryption
-- CAUSE: no rule matches that host + user + database.
-- FIX: add a matching host line, then reload.
--   # TYPE  DATABASE  USER       ADDRESS       METHOD
--   host    shop      app_user   10.0.0.0/24   scram-sha-256
SELECT pg_reload_conf();            -- t  (then reconnect)


-- === SECTION 7: Setting a password so scram works ===========
-- A role must HAVE a password for scram-sha-256 to succeed.
CREATE ROLE app_user LOGIN PASSWORD 'StrongPass_123';
-- Switching an existing user to scram? Just reset the password;
-- PostgreSQL re-hashes it with the current password_encryption:
SHOW password_encryption;           -- scram-sha-256 (default in 17)
ALTER ROLE app_user PASSWORD 'StrongPass_123';
-- Connect over the network to prove it:
--   $ psql -h 127.0.0.1 -U app_user -d shop


-- === SECTION 8: Common errors & fixes (reference) ===========
-- 'no pg_hba.conf entry for host ...'          -> add a matching host line + reload
-- 'password authentication failed for user x'  -> wrong/empty password -> ALTER ROLE x PASSWORD '...'
-- edited file, nothing changed                 -> forgot to reload -> SELECT pg_reload_conf();
-- switched to scram but login fails            -> old hash -> reset password with ALTER ROLE
-- broad 'trust'/all rule too high              -> first-match hijack -> move specific rules ABOVE it


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: SHOW hba_file; open pg_hba.conf and name the 5 fields of a line.
-- 2. BASIC: SELECT * FROM pg_hba_file_rules; - list the active rules.
-- 3. MEDIUM: Add  host all all 127.0.0.1/32 scram-sha-256  and reload.
-- 4. MEDIUM: Create a user WITH a password, connect with  psql -h 127.0.0.1 .
-- 5. CHALLENGE: Put a broad rule on TOP (watch first-match hijack a login),
--    then move it BELOW your specific rule and observe the change.


-- ============================================================
-- PRACTICE SOLUTIONS
-- ============================================================
-- 1.
SHOW hba_file;
--    Line  host all all 127.0.0.1/32 scram-sha-256  ->
--    TYPE=host DATABASE=all USER=all ADDRESS=127.0.0.1/32 METHOD=scram-sha-256
--
-- 2.
SELECT line_number, type, database, user_name, address, auth_method
FROM pg_hba_file_rules;
--
-- 3.  (edit pg_hba.conf, add the line, then:)
SELECT pg_reload_conf();     -- t
--
-- 4.
CREATE ROLE demo LOGIN PASSWORD 'StrongPass_123';
--    (shell)  psql -h 127.0.0.1 -U demo -d postgres   # prompts for password (scram)
--
-- 5.  Order experiment in pg_hba.conf:
--    FIRST (hijacks everything):
--      host  all  all  127.0.0.1/32  trust          # too broad, on TOP
--      host  shop demo 127.0.0.1/32  scram-sha-256   # never reached
--    After reload, demo logs in with NO password (first-match = trust).
--    Move the specific scram line ABOVE the broad trust line, reload again:
SELECT pg_reload_conf();     -- t   now the scram rule wins -> password required
