-- ============================================================
-- PostgreSQL Mastery  |  Class 126: Backup Validation & Checksums
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 10 — Backup, Restore & Disaster Recovery
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

-- Verify a pg_basebackup:
$ pg_verifybackup /backup/base_20261212
backup successfully verified
-- Verbose mode shows every file:
$ pg_verifybackup --verbose /backup/base_20261212
pg_verifybackup: verifying checksum for "PG_VERSION
pg_verifybackup: verifying checksum for "base/1/112
pg_verifybackup: verifying checksum for "base/16384/16389
...
pg_verifybackup: all 2847 files verified
backup successfully verified
-- If corrupted:
$ pg_verifybackup /backup/corrupt_backup
pg_verifybackup: error: file "base/16384/16389
has checksum mismatch
pg_verifybackup: error: 1 total errors


-- === Scene 005 ================================================

-- Verify all backups and WAL in repository:
$ pgbackrest --stanza=practice verify
INFO: verify command begin
INFO: backup 20261212-020000F verified
INFO: backup 20261212-140000D verified
INFO: WAL segments verified: 42
INFO: verify command end: completed successfully
-- If issues found:
$ pgbackrest --stanza=practice verify
WARN: backup 20261210-020000F file checksum mismatch:
base/16384/16389
WARN: WAL segment missing:
000000010000000000000025
INFO: verify command end: completed with warnings


-- === Scene 006 ================================================

-- Check if checksums are enabled:
practice=# SHOW data_checksums;
data_checksums
----------------
on
(1 row)
-- For new cluster: enable at creation
$ initdb --data-checksums -D /var/lib/postgresql/17/main
-- For existing cluster: enable offline
$ pg_ctl stop -D /var/lib/postgresql/17/main
$ pg_checksums --enable -D /var/lib/postgresql/17/main
Checksum operation completed
Files scanned: 2847
Blocks scanned: 45231
Data checksum version: 1
$ pg_ctl start -D /var/lib/postgresql/17/main


-- === Scene 008 ================================================

-- Postgres log when corruption detected:
WARNING: page verification failed, calculated checksum 23456
but expected 12345
ERROR: invalid page in block 42 of relation base/16384/16389
-- Check for checksum failures:
practice=# SELECT datname, checksum_failures,
checksum_last_failure
FROM pg_stat_database
WHERE datname = 'practice';
datname  | checksum_failures | checksum_last_failure
----------+-------------------+-----------------------
practice |                 0 |
(1 row)
-- Alert query:
practice=# SELECT datname, checksum_failures
FROM pg_stat_database
WHERE checksum_failures > 0;
-- (0 rows) ← Good! No corruption


-- === Scene 010 ================================================

-- Stop Postgres for offline check:
$ pg_ctl stop -D /var/lib/postgresql/17/main
-- Verify all data pages:
$ pg_checksums --check -D /var/lib/postgresql/17/main
Checksum operation completed
Files scanned: 2847
Blocks scanned: 45231
Bad checksums: 0
Data checksum version: 1
-- If corruption found:
$ pg_checksums --check -D /var/lib/postgresql/17/main
Checksum operation completed
Files scanned: 2847
Blocks scanned: 45231
Bad checksums: 3
pg_checksums: checksum verification failed in file
base/16384/16389", block 42
$ pg_ctl start -D /var/lib/postgresql/17/main


-- === Scene 011 ================================================

-- Enable amcheck extension:
practice=# CREATE EXTENSION amcheck;
CREATE EXTENSION
-- Light check (no lock):
practice=# SELECT bt_index_check('idx_orders_customer_id');
bt_index_check
----------------
(1 row)
-- No output = index is OK
-- Deep check (brief lock):
practice=# SELECT bt_index_parent_check('idx_orders_customer_id');
bt_index_parent_check
-----------------------
(1 row)
-- Check ALL indexes:
practice=# SELECT bt_index_check(c.oid)
FROM pg_index i
JOIN pg_class c ON c.oid = i.indexrelid
WHERE c.relam = (SELECT oid FROM pg_am WHERE amname = 'btree');
