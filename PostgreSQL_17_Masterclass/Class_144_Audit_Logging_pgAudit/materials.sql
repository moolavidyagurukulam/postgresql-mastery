-- ============================================================
-- PostgreSQL Mastery  |  Class 144: Audit Logging with pgAudit
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 12 — Security Hardening
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 003 ================================================

# Install (Debian/Ubuntu):
$ sudo apt install postgresql-17-pgaudit
# Add to shared_preload_libraries:
practice=# ALTER SYSTEM SET
shared_preload_libraries = 'pgaudit';
-- Restart required:
-- sudo systemctl restart postgresql
-- Create extension:
practice=# CREATE EXTENSION pgaudit;
CREATE EXTENSION
-- Configure session logging:
practice=# ALTER SYSTEM SET pgaudit.log = 'ddl, role';
practice=# SELECT pg_reload_conf();
-- Options for pgaudit.log:
-- READ  = SELECT, COPY
-- WRITE = INSERT, UPDATE, DELETE, TRUNCATE
-- DDL   = CREATE, ALTER, DROP
-- ROLE  = GRANT, REVOKE, CREATE/ALTER/DROP ROLE
-- ALL   = everything (use carefully — high volume)


-- === Scene 004 ================================================

-- Create auditor role:
practice=# SET pgaudit.role = 'auditor';
-- Audit SELECT on customers table:
practice=# GRANT SELECT ON customers TO auditor;
GRANT
-- Now any SELECT on customers is logged:
practice=# SELECT * FROM customers WHERE id = 1;
-- Log entry:
-- AUDIT: OBJECT,1,1,READ,SELECT,TABLE,public.customers,
--   "SELECT * FROM customers WHERE id = 1
-- Audit all DML on sensitive table:
practice=# GRANT SELECT, INSERT, UPDATE, DELETE
ON customers TO auditor;


-- === Scene 005 ================================================

-- Run some queries:
practice=# SELECT * FROM customers WHERE id = 42;
practice=# UPDATE customers SET email = 'new@test.com' WHERE id = 42;
practice=# DELETE FROM audit_temp WHERE created < '2026-01-01';
-- Check the Postgres log:
$ grep 'AUDIT' /var/log/postgresql/postgresql-17-main.log | tail -5
2026-12-10 15:30:01 UTC [12345]: AUDIT: SESSION,1,1,READ,SELECT,,
SELECT * FROM customers WHERE id = 42
2026-12-10 15:30:05 UTC [12345]: AUDIT: SESSION,2,1,WRITE,UPDATE,,
UPDATE customers SET email = 'new@test.com' WHERE id = 42
2026-12-10 15:30:08 UTC [12345]: AUDIT: SESSION,3,1,WRITE,DELETE,,
DELETE FROM audit_temp WHERE created < '2026-01-01
-- Format: AUDIT: type, statement_id, sub_id, class, command, object, sql
-- type = SESSION or OBJECT
-- class = READ, WRITE, DDL, FUNCTION, MISC


-- === Scene 007 ================================================

-- Create dedicated auditor role:
practice=# CREATE ROLE auditor NOLOGIN;
CREATE ROLE
-- Set as pgAudit role:
practice=# ALTER SYSTEM SET pgaudit.role = 'auditor';
practice=# SELECT pg_reload_conf();
-- Audit ONLY sensitive tables:
practice=# GRANT SELECT, INSERT, UPDATE, DELETE
ON customers, payments, credit_cards
TO auditor;
GRANT
-- Now: queries on customers ARE logged:
practice=# SELECT * FROM customers LIMIT 1;
-- Log: AUDIT: OBJECT,1,1,READ,SELECT,TABLE,public.customers,...
-- But queries on non-sensitive tables are NOT logged:
practice=# SELECT count(*) FROM products;
-- (no audit entry — products not granted to auditor)
-- Check what's being audited:
practice=# SELECT grantee, table_name, privilege_type
FROM information_schema.role_table_grants
WHERE grantee = 'auditor';
grantee | table_name   | privilege_type
---------+--------------+----------------
auditor | customers    | SELECT
auditor | customers    | UPDATE
auditor | payments     | SELECT
auditor | credit_cards | SELECT
(4+ rows)


-- === Scene 010 ================================================

-- Who accessed customers table today?
$ grep 'AUDIT.*customers' /var/log/postgresql/postgresql-17-main.log \
| grep '2026-12-10' | head -5
AUDIT: OBJECT,1,1,READ,SELECT,TABLE,public.customers,"SELECT...
AUDIT: OBJECT,2,1,WRITE,UPDATE,TABLE,public.customers,"UPDATE...
-- Count operations by type:
$ grep 'AUDIT' /var/log/postgresql/postgresql-17-main.log \
| awk -F',' '{print $4}' | sort | uniq -c | sort -rn
1247 READ
356 WRITE
23 DDL
8 FUNCTION
-- After-hours write operations (potential breach):
$ grep 'AUDIT.*WRITE' /var/log/postgresql/postgresql-17-main.log \
| grep -E '2026-12-10 (2[0-3]|0[0-6])' | wc -l
3   ← three writes outside business hours
-- DDL changes (schema modifications):
$ grep 'AUDIT.*DDL' /var/log/postgresql/postgresql-17-main.log
AUDIT: SESSION,1,1,DDL,ALTER TABLE,,"ALTER TABLE customers ADD COLUMN...
AUDIT: SESSION,2,1,DDL,DROP TABLE,,"DROP TABLE temp_export
