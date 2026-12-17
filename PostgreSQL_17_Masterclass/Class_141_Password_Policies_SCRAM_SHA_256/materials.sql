-- ============================================================
-- PostgreSQL Mastery  |  Class 141: Password Policies & SCRAM-SHA-256
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 12 — Security Hardening
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 003 ================================================

-- Check current setting:
practice=# SHOW password_encryption;
password_encryption
---------------------
scram-sha-256
-- PG 17 default is already scram-sha-256!
-- If it shows md5, change it:
practice=# ALTER SYSTEM SET password_encryption
= 'scram-sha-256';
practice=# SELECT pg_reload_conf();
-- Update pg_hba.conf:
# Change: host all all 0.0.0.0/0 md5
# To:     host all all 0.0.0.0/0 scram-sha-256
-- Check which roles still have MD5 passwords:
practice=# SELECT rolname,
CASE
WHEN rolpassword LIKE 'md5%' THEN 'MD5 (insecure!)
WHEN rolpassword LIKE 'SCRAM%' THEN 'SCRAM-SHA-256
ELSE 'no password
END AS password_type
FROM pg_authid
WHERE rolcanlogin;


-- === Scene 004 ================================================

-- Set password expiration:
practice=# ALTER ROLE alice
PASSWORD 'new_secure_pass
VALID UNTIL '2027-06-30';
ALTER ROLE
-- Check expiration dates:
practice=# SELECT rolname, rolvaliduntil
FROM pg_roles
WHERE rolcanlogin
ORDER BY rolvaliduntil;
rolname | rolvaliduntil
---------+------------------------
alice   | 2027-06-30 00:00:00+00
bob     | infinity
-- Find expiring within 30 days:
practice=# SELECT rolname, rolvaliduntil
FROM pg_roles
WHERE rolcanlogin
AND rolvaliduntil IS NOT NULL
AND rolvaliduntil < now() + interval '30 days';


-- === Scene 005 ================================================

-- Edit pg_hba.conf:
$ sudo nano /etc/postgresql/17/main/pg_hba.conf
# Before (insecure):
# TYPE  DATABASE  USER  ADDRESS       METHOD
host    all       all   0.0.0.0/0     md5
# After (secure):
host    all       all   0.0.0.0/0     scram-sha-256
-- Reload without restart:
practice=# SELECT pg_reload_conf();
pg_reload_conf
----------------
t
(1 row)
-- Test: user with md5 password FAILS:
$ psql -h localhost -U old_user -d practice
psql: error: connection to server failed:
FATAL: password authentication failed for user "old_user
DETAIL: User has an md5-hashed password, but scram-sha-256 is required
-- Fix: reset their password (now stored as SCRAM):
practice=# ALTER ROLE old_user PASSWORD 'NewSecurePass123!';
ALTER ROLE


-- === Scene 007 ================================================

-- Find users still on md5:
practice=# SELECT rolname,
CASE
WHEN rolpassword LIKE 'md5%' THEN 'md5 (INSECURE)
WHEN rolpassword LIKE 'SCRAM-SHA-256$%' THEN 'scram-sha-256
WHEN rolpassword IS NULL THEN 'no password
ELSE 'unknown
END AS hash_type
FROM pg_authid
WHERE rolcanlogin
ORDER BY hash_type;
rolname   |    hash_type
------------+-----------------
app_user   | md5 (INSECURE)
legacy_svc | md5 (INSECURE)
admin      | scram-sha-256
replicator | scram-sha-256
(4 rows)
-- Bulk reset all md5 users (they must set new passwords):
practice=# DO $$
DECLARE r RECORD;
BEGIN
FOR r IN SELECT rolname FROM pg_authid
WHERE rolpassword LIKE 'md5%' AND rolcanlogin
LOOP
EXECUTE format('ALTER ROLE %I PASSWORD NULL', r.rolname);
RAISE NOTICE 'Cleared password for %', r.rolname;
END LOOP;
END $$;
NOTICE:  Cleared password for app_user
NOTICE:  Cleared password for legacy_svc
DO


-- === Scene 010 ================================================

-- Install credcheck extension:
practice=# CREATE EXTENSION credcheck;
CREATE EXTENSION
-- Configure password rules in postgresql.conf:
-- credcheck.password_min_length = 12
-- credcheck.password_min_upper = 1
-- credcheck.password_min_lower = 1
-- credcheck.password_min_digit = 1
-- credcheck.password_min_special = 1
practice=# ALTER SYSTEM SET credcheck.password_min_length = 12;
ALTER SYSTEM
practice=# SELECT pg_reload_conf();
pg_reload_conf
----------------
t
-- Test: weak password rejected:
practice=# ALTER ROLE app_user PASSWORD 'short';
ERROR:  password length (5) is too short, minimum is 12
practice=# ALTER ROLE app_user PASSWORD 'alllowercase1';
ERROR:  password does not contain an uppercase letter
-- Good password accepted:
practice=# ALTER ROLE app_user PASSWORD 'Str0ng!Pass2026';
ALTER ROLE
