-- ============================================================
-- PostgreSQL Mastery  |  Class 138: Granting & Revoking Privileges
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 12 — Security Hardening
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 003 ================================================

-- Grant read access:
practice=# GRANT SELECT ON orders TO app_readonly;
GRANT
-- Grant read + write:
practice=# GRANT SELECT, INSERT, UPDATE, DELETE
ON orders TO app_readwrite;
GRANT
-- Grant on ALL tables in schema:
practice=# GRANT SELECT ON ALL TABLES
IN SCHEMA public TO app_readonly;
GRANT
-- Grant on specific columns:
practice=# GRANT SELECT (id, name, email)
ON customers TO app_readonly;
GRANT
-- Grant USAGE on sequences (needed for INSERT):
practice=# GRANT USAGE ON ALL SEQUENCES
IN SCHEMA public TO app_readwrite;
GRANT


-- === Scene 004 ================================================

-- Grant schema access:
practice=# GRANT USAGE ON SCHEMA public
TO app_readonly;
GRANT
-- Grant schema + create:
practice=# GRANT USAGE, CREATE ON SCHEMA public
TO app_admin;
GRANT
-- IMPORTANT: Revoke default public CREATE:
practice=# REVOKE CREATE ON SCHEMA public
FROM PUBLIC;
REVOKE
-- Verify:
practice=# SELECT grantee, privilege_type
FROM information_schema.schema_privileges
WHERE schema_name = 'public';
grantee    | privilege_type
--------------+---------------
app_readonly | USAGE
app_admin    | USAGE
app_admin    | CREATE


-- === Scene 005 ================================================

-- Problem: new tables have no grants
practice=# CREATE TABLE new_products (id int);
practice=# -- app_readonly CANNOT read this table!
-- Solution: DEFAULT PRIVILEGES
practice=# ALTER DEFAULT PRIVILEGES
IN SCHEMA public
GRANT SELECT ON TABLES TO app_readonly;
ALTER DEFAULT PRIVILEGES
practice=# ALTER DEFAULT PRIVILEGES
IN SCHEMA public
GRANT SELECT, INSERT, UPDATE, DELETE
ON TABLES TO app_readwrite;
ALTER DEFAULT PRIVILEGES
practice=# ALTER DEFAULT PRIVILEGES
IN SCHEMA public
GRANT USAGE ON SEQUENCES TO app_readwrite;
ALTER DEFAULT PRIVILEGES
-- Now any NEW table automatically gets these grants!
practice=# CREATE TABLE test_table (id int);
-- app_readonly can already SELECT from test_table


-- === Scene 006 ================================================

-- Revoke specific privilege:
practice=# REVOKE INSERT ON orders FROM app_readonly;
REVOKE
-- Revoke all from a role:
practice=# REVOKE ALL PRIVILEGES ON orders
FROM app_readonly;
REVOKE
-- Revoke from PUBLIC (critical for security):
practice=# REVOKE ALL ON SCHEMA public FROM PUBLIC;
practice=# GRANT USAGE ON SCHEMA public TO PUBLIC;
-- Now PUBLIC can see objects but not create them
-- Revoke default privileges:
practice=# ALTER DEFAULT PRIVILEGES
IN SCHEMA public
REVOKE INSERT ON TABLES FROM app_readonly;
ALTER DEFAULT PRIVILEGES


-- === Scene 008 ================================================

-- Table privileges:
practice=# SELECT grantee, table_name, privilege_type
FROM information_schema.table_privileges
WHERE table_schema = 'public
ORDER BY table_name, grantee;
grantee     | table_name | privilege_type
----------------+------------+---------------
app_readonly   | orders     | SELECT
app_readwrite  | orders     | SELECT
app_readwrite  | orders     | INSERT
app_readwrite  | orders     | UPDATE
app_readwrite  | orders     | DELETE
-- Quick psql shortcut:
practice=# \dp orders
Access privileges
Schema | Name   | Type  |     Access privileges
--------+--------+-------+---------------------------
public | orders | table | postgres=arwdDxt/postgres+
|        |       | app_readonly=r/postgres  +
|        |       | app_readwrite=arwd/postgres
-- r=SELECT, a=INSERT, w=UPDATE, d=DELETE
-- D=TRUNCATE, x=REFERENCES, t=TRIGGER
