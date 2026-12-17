-- ============================================================
-- PostgreSQL Mastery  |  Class 120: Physical Base Backups with pg_basebackup
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 10 — Backup, Restore & Disaster Recovery
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

-- Check wal_level:
practice=# SHOW wal_level;
wal_level
-----------
replica
(1 row)
-- Check max_wal_senders:
practice=# SHOW max_wal_senders;
max_wal_senders
-----------------
10
(1 row)
-- Create replication user (if needed):
practice=# CREATE USER replicator
WITH REPLICATION LOGIN PASSWORD 'rep_pass';
CREATE ROLE
-- pg_hba.conf entry (if needed):
-- host  replication  replicator  0.0.0.0/0  scram-sha-256


-- === Scene 005 ================================================

-- Basic pg_basebackup:
$ pg_basebackup -h localhost -p 5433 -U replicator \
-D /backup/base_backup \
--checkpoint=fast \
-P
32769/32769 kB (100%), 1/1 tablespace
-- Examine the backup:
$ ls /backup/base_backup/
base/           global/         pg_commit_ts/
pg_dynshmem/    pg_hba.conf     pg_ident.conf
pg_logical/     pg_multixact/   pg_notify/
pg_replslot/    pg_serial/      pg_snapshots/
pg_stat/        pg_stat_tmp/    pg_subtrans/
pg_tblspc/      pg_twophase/    PG_VERSION
pg_wal/         pg_xact/        postgresql.auto.conf
postgresql.conf postmaster.opts


-- === Scene 006 ================================================

-- Plain format (default) — directory copy:
$ pg_basebackup -h localhost -p 5433 -U replicator \
-D /backup/plain_backup -P
-- Tar format — archive files:
$ pg_basebackup -h localhost -p 5433 -U replicator \
-Ft -D /backup/tar_backup -P
$ ls /backup/tar_backup/
base.tar        pg_wal.tar
-- Tar + zstd compression (PG 17):
$ pg_basebackup -h localhost -p 5433 -U replicator \
-Ft --compress=server-zstd:3 \
-D /backup/compressed_backup -P
$ ls /backup/compressed_backup/
base.tar.zst    pg_wal.tar.zst
Size comparison (500 GB database):
Plain:          500 GB
Tar:            500 GB
Tar + gzip:     150 GB
Tar + zstd:     120 GB (fastest + smallest!)


-- === Scene 008 ================================================

-- Enable WAL summarization (required for incremental):
practice=# ALTER SYSTEM SET summarize_wal = on;
ALTER SYSTEM
practice=# SELECT pg_reload_conf();
t
-- Take the first FULL backup:
$ pg_basebackup -h localhost -p 5433 -U replicator \
-D /backup/full_20261212 --checkpoint=fast -P
-- Later: take INCREMENTAL backup:
$ pg_basebackup -h localhost -p 5433 -U replicator \
-D /backup/incr_20261213 \
--incremental=/backup/full_20261212/backup_manifest \
--checkpoint=fast -P
Size comparison:
Full backup:         500 GB
Incremental (day 1): 10 GB (only changed blocks!)
Incremental (day 2): 12 GB
-- Combine for restore:
$ pg_combinebackup /backup/full_20261212 \
/backup/incr_20261213 -o /backup/combined


-- === Scene 009 ================================================

-- Restore from plain backup:
$ pg_ctl stop -D /var/lib/postgresql/17/main
$ rm -rf /var/lib/postgresql/17/main/*
$ cp -r /backup/base_backup/* /var/lib/postgresql/17/main/
$ rm /var/lib/postgresql/17/main/postmaster.pid
$ pg_ctl start -D /var/lib/postgresql/17/main
-- Restore from tar backup:
$ pg_ctl stop -D /var/lib/postgresql/17/main
$ rm -rf /var/lib/postgresql/17/main/*
$ tar xf /backup/tar_backup/base.tar \
-C /var/lib/postgresql/17/main/
$ tar xf /backup/tar_backup/pg_wal.tar \
-C /var/lib/postgresql/17/main/pg_wal/
$ pg_ctl start -D /var/lib/postgresql/17/main


-- === Scene 010 ================================================

-- Create a streaming replica with one command:
$ pg_basebackup -h localhost -p 5433 -U replicator \
-D /var/lib/postgresql/standby \
-R -C -S standby1_slot \
--checkpoint=fast -P
-- What -R creates:
$ cat /var/lib/postgresql/standby/standby.signal
-- (empty file — its presence triggers standby mode)
$ cat /var/lib/postgresql/standby/postgresql.auto.conf
primary_conninfo = 'user=replicator host=localhost port=5433
-- Just start it:
$ pg_ctl start -D /var/lib/postgresql/standby
-- Now streaming from the primary!


-- === Scene 011 ================================================

-- Verify a backup:
$ pg_verifybackup /backup/base_backup
backup successfully verified
-- If corrupted:
$ pg_verifybackup /backup/corrupt_backup
pg_verifybackup: error: file "base/16384/16389" has
checksum mismatch
pg_verifybackup: error: 1 total errors
-- View the manifest:
$ head -20 /backup/base_backup/backup_manifest
{ "PostgreSQL-Backup-Manifest-Version": 2,
System-Identifier": 7445035082969...,
Files": [
{ "Path": "PG_VERSION",
Size": 3,
Checksum-Algorithm": "CRC32C",
Checksum": "d1b4b55f" },
...
