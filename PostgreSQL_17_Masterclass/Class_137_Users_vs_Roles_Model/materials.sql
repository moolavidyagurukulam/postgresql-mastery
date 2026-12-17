-- ============================================================
-- PostgreSQL Mastery  |  Class 137: Users vs Roles — The Unified Model
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 12 — Security Hardening
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

-- Login role (user):
practice=# CREATE ROLE alice
LOGIN PASSWORD 'alice_secure_pass
VALID UNTIL '2027-12-31';
CREATE ROLE
-- Group role (no login):
practice=# CREATE ROLE app_readonly;
CREATE ROLE
practice=# CREATE ROLE app_readwrite;
CREATE ROLE
practice=# CREATE ROLE app_admin;
CREATE ROLE
-- Role with specific privileges:
practice=# CREATE ROLE bob
LOGIN PASSWORD 'bob_secure_pass
CREATEDB;
CREATE ROLE
-- List all roles:
practice=# \du
Role name  |           Attributes
-------------+----------------------------------
alice       |
app_admin   | Cannot login
app_readonly| Cannot login
app_readwrit| Cannot login
bob         | Create DB
postgres    | Superuser, Create role, Create DB


-- === Scene 005 ================================================

-- Grant membership:
practice=# GRANT app_readonly TO alice;
GRANT ROLE
practice=# GRANT app_readwrite TO bob;
GRANT ROLE
-- Check membership:
practice=# SELECT r.rolname AS role,
m.rolname AS member
FROM pg_auth_members am
JOIN pg_roles r ON r.oid = am.roleid
JOIN pg_roles m ON m.oid = am.member
ORDER BY r.rolname;
role      | member
---------------+--------
app_readonly  | alice
app_readwrite | bob
-- INHERIT vs SET ROLE:
practice=# ALTER ROLE alice INHERIT;  -- auto-inherit
practice=# ALTER ROLE bob NOINHERIT;  -- must SET ROLE
-- Bob activating readwrite:
practice=# SET ROLE app_readwrite;
-- Now bob has app_readwrite privileges
practice=# RESET ROLE;  -- back to bob


-- === Scene 006 ================================================

-- Find pg_hba.conf location:
practice=# SHOW hba_file;
/etc/postgresql/17/main/pg_hba.conf
-- Example pg_hba.conf:
# TYPE  DATABASE  USER       ADDRESS         METHOD
local   all       postgres                   peer
host    practice  alice      192.168.1.0/24  scram-sha-256
host    practice  bob        192.168.1.0/24  scram-sha-256
host    all       all        0.0.0.0/0       reject
-- After editing, reload:
practice=# SELECT pg_reload_conf();
-- Verify rules:
practice=# TABLE pg_hba_file_rules;
line | type  | database  | user_name  |   address       |   auth_method
------+-------+-----------+------------+-----------------+---------------
1 | local | {all}     | {postgres} |                 | peer
2 | host  | {practice}| {alice}    | 192.168.1.0/24  | scram-sha-256
3 | host  | {practice}| {bob}      | 192.168.1.0/24  | scram-sha-256
4 | host  | {all}     | {all}      | 0.0.0.0/0       | reject


-- === Scene 009 ================================================

-- Change password:
practice=# ALTER ROLE alice PASSWORD 'new_password';
ALTER ROLE
-- Set connection limit:
practice=# ALTER ROLE alice CONNECTION LIMIT 5;
ALTER ROLE
-- Remove login ability:
practice=# ALTER ROLE alice NOLOGIN;
ALTER ROLE
-- Remove a role (must own nothing):
practice=# DROP ROLE alice;
ERROR: role "alice" cannot be dropped because
some objects depend on it
-- Reassign ownership first:
practice=# REASSIGN OWNED BY alice TO postgres;
practice=# DROP OWNED BY alice;
practice=# DROP ROLE alice;
DROP ROLE


-- === Scene 010 ================================================

-- See all roles and their attributes:
practice=# \du
List of roles
Role name  |                   Attributes
-------------+------------------------------------------------
postgres    | Superuser, Create role, Create DB, Replication
app_user    | 5 connections
batch_job   | 2 connections
dev_team    | Create DB
readonly    | Cannot login
-- Create role with specific attributes:
practice=# CREATE ROLE reporting LOGIN
CONNECTION LIMIT 3
VALID UNTIL '2027-06-30
PASSWORD 'SecurePass123';
CREATE ROLE
-- Modify existing role:
practice=# ALTER ROLE app_user CONNECTION LIMIT 10;
ALTER ROLE
practice=# ALTER ROLE dev_team NOCREATEDB;  -- remove privilege
ALTER ROLE
-- Set password expiration:
practice=# ALTER ROLE app_user VALID UNTIL '2027-03-31';
ALTER ROLE
-- Check expired passwords:
practice=# SELECT rolname, rolvaliduntil
FROM pg_roles
WHERE rolvaliduntil < now() + interval '30 days';
rolname   |     rolvaliduntil
------------+------------------------
temp_user  | 2026-12-20 00:00:00+00   ← expires in 7 days!
(1 row)
