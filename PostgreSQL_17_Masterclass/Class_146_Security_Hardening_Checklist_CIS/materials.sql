-- ============================================================
-- PostgreSQL Mastery  |  Class 146: Security Hardening Checklist — CIS Benchmark
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 12 — Security Hardening
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 003 ================================================

-- Check version (latest minor?):
practice=# SELECT version();
PostgreSQL 17.2 on x86_64-pc-linux-gnu
-- Running as postgres user (not root):
$ ps aux | grep postgres
postgres 12345 ... /usr/lib/postgresql/17/bin/postgres
-- Data directory permissions:
$ ls -la /var/lib/postgresql/17/
drwx------ postgres postgres main/
-- 700 = only postgres can read!
-- Config file permissions:
$ ls -la /etc/postgresql/17/main/
-rw------- postgres postgres postgresql.conf
-rw------- postgres postgres pg_hba.conf


-- === Scene 004 ================================================

-- Logging checklist:
practice=# SELECT name, setting
FROM pg_settings
WHERE name IN (
logging_collector', 'log_connections',
log_disconnections', 'log_min_duration_statement',
log_checkpoints', 'log_lock_waits',
log_temp_files', 'log_line_prefix
) ORDER BY name;
name             | setting
----------------------------+------------------------------------
log_checkpoints            | on       ✓
log_connections            | on       ✓
log_disconnections         | on       ✓
log_line_prefix            | %t [%p]: user=%u,db=%d ...  ✓
log_lock_waits             | on       ✓
log_min_duration_statement | 500      ✓
log_temp_files             | 0        ✓
logging_collector          | on       ✓
-- pgAudit installed?
practice=# SELECT extname FROM pg_extension
WHERE extname = 'pgaudit';
extname
---------
pgaudit  ✓


-- === Scene 005 ================================================

-- Check for unnecessary superusers:
practice=# SELECT rolname FROM pg_roles
WHERE rolsuper AND rolname != 'postgres';
-- Should return 0 rows!
-- Check password encryption:
practice=# SHOW password_encryption;
scram-sha-256  ✓
-- Check for MD5 passwords:
practice=# SELECT rolname FROM pg_authid
WHERE rolpassword LIKE 'md5%';
-- Should return 0 rows!
-- Check public schema:
practice=# SELECT has_schema_privilege('public',
public', 'CREATE');
f  ✓ (CREATE revoked from PUBLIC)
-- Check idle timeout:
practice=# SHOW idle_in_transaction_session_timeout;
10min  ✓
-- Check pg_hba.conf for 'trust':
practice=# SELECT * FROM pg_hba_file_rules
WHERE auth_method = 'trust';
-- Should return 0 rows for network connections!


-- === Scene 006 ================================================

-- SSL enabled?
practice=# SHOW ssl;
on  ✓
-- listen_addresses (not *):
practice=# SHOW listen_addresses;
192.168.1.10  ✓
-- * means ALL interfaces = wider attack surface
-- max_connections reasonable?
practice=# SHOW max_connections;
100  ✓
-- Statement timeout set?
practice=# SHOW statement_timeout;
30s  ✓
-- pg_hba.conf: hostssl enforced?
practice=# SELECT line_number, type, auth_method
FROM pg_hba_file_rules
WHERE type = 'hostnossl
AND auth_method != 'reject';
-- Should return 0 rows (all hostnossl rejected)!
-- Password valid until set?
practice=# SELECT rolname, rolvaliduntil
FROM pg_roles WHERE rolcanlogin
AND (rolvaliduntil IS NULL
OR rolvaliduntil = 'infinity');
-- Should return only service accounts


-- === Scene 009 ================================================

-- Automated CIS security audit query:
practice=# SELECT 'SSL enabled' AS check,
CASE WHEN current_setting('ssl') = 'on
THEN 'PASS' ELSE 'FAIL' END AS result
UNION ALL
SELECT 'Password encryption',
CASE WHEN current_setting('password_encryption') = 'scram-sha-256
THEN 'PASS' ELSE 'FAIL' END
UNION ALL
SELECT 'Log connections',
CASE WHEN current_setting('log_connections') = 'on
THEN 'PASS' ELSE 'FAIL' END
UNION ALL
SELECT 'Log disconnections',
CASE WHEN current_setting('log_disconnections') = 'on
THEN 'PASS' ELSE 'FAIL' END
UNION ALL
SELECT 'Superuser count <= 1',
CASE WHEN (SELECT count(*) FROM pg_roles WHERE rolsuper) <= 1
THEN 'PASS' ELSE 'FAIL' END
UNION ALL
SELECT 'pgAudit loaded',
CASE WHEN 'pgaudit' = ANY(string_to_array(
current_setting('shared_preload_libraries'), ','))
THEN 'PASS' ELSE 'FAIL' END
UNION ALL
SELECT 'Statement timeout set',
CASE WHEN current_setting('statement_timeout') != '0
THEN 'PASS' ELSE 'FAIL' END;
check          | result
------------------------+--------
SSL enabled            | PASS
Password encryption    | PASS
Log connections        | PASS
Log disconnections     | FAIL    ← fix this!
Superuser count <= 1   | PASS
pgAudit loaded         | FAIL    ← fix this!
Statement timeout set  | PASS
(7 rows)
