-- ============================================================
-- PostgreSQL Mastery  |  Class 121: Continuous WAL Archiving
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 10 — Backup, Restore & Disaster Recovery
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

-- Create archive directory:
$ mkdir -p /archive/wal
-- Configure archiving:
practice=# ALTER SYSTEM SET archive_mode = on;
ALTER SYSTEM
practice=# ALTER SYSTEM SET archive_command =
cp %p /archive/wal/%f';
ALTER SYSTEM
practice=# ALTER SYSTEM SET wal_level = 'replica';
ALTER SYSTEM
-- Restart required for archive_mode:
$ pg_ctl restart -D /var/lib/postgresql/17/main
-- Verify:
practice=# SHOW archive_mode;
archive_mode
--------------
on
(1 row)
practice=# SHOW archive_command;
archive_command
--------------------------
cp %p /archive/wal/%f
(1 row)


-- === Scene 005 ================================================

-- Force a WAL switch to trigger archiving:
practice=# SELECT pg_switch_wal();
pg_switch_wal
---------------
0/3000100
(1 row)
-- Check the archive directory:
$ ls /archive/wal/
000000010000000000000001
000000010000000000000002
000000010000000000000003
-- Check archiver statistics:
practice=# SELECT archived_count, last_archived_wal,
last_archived_time, failed_count
FROM pg_stat_archiver;
archived_count |     last_archived_wal      |   last_archived_time   | failed_count
----------------+----------------------------+------------------------+--------------
3 | 000000010000000000000003   | 2026-12-12 10:30:15+00 |            0
(1 row)


-- === Scene 006 ================================================

-- Using archive_library instead of archive_command:
practice=# ALTER SYSTEM SET archive_library = 'basic_archive';
ALTER SYSTEM
practice=# ALTER SYSTEM SET
basic_archive.archive_directory = '/archive/wal';
ALTER SYSTEM
-- Clear archive_command (library takes precedence):
practice=# ALTER SYSTEM SET archive_command = '';
ALTER SYSTEM
practice=# SELECT pg_reload_conf();
t
-- Verify:
practice=# SHOW archive_library;
archive_library
------------------
basic_archive
(1 row)


-- === Scene 008 ================================================

-- Full archiver stats:
practice=# SELECT * FROM pg_stat_archiver;
archived_count |     last_archived_wal      | last_archived_time
----------------+----------------------------+---------------------
42 | 000000010000000000000042   | 2026-12-12 14:30:00
failed_count | last_failed_wal | last_failed_time | stats_reset
--------------+-----------------+------------------+------------
0 |                 |                  |
-- Check WAL directory size (should be small if archiving works):
practice=# SELECT pg_size_pretty(
sum(size)) AS wal_size
FROM pg_ls_waldir();
wal_size
----------
48 MB
(1 row)
-- Alert query: any failures?
practice=# SELECT CASE WHEN failed_count > 0
THEN 'ALERT: WAL archiving failed!
ELSE 'OK' END AS status
FROM pg_stat_archiver;
status
--------
OK


-- === Scene 009 ================================================

-- Check archiver status:
practice=# SELECT archived_count, failed_count,
last_archived_wal, last_failed_wal,
last_failed_time
FROM pg_stat_archiver;
archived_count | failed_count | last_archived_wal        | last_failed_wal          | last_failed_time
----------------+--------------+--------------------------+--------------------------+-------------------
1247 |            3 | 00000001000000000000004E | 00000001000000000000004F | 2026-12-10 03:15:00
(1 row)
-- 3 failures! Check what went wrong.
-- Test archive command manually:
$ cp /var/lib/postgresql/17/main/pg_wal/00000001000000000000004F \
/archive/00000001000000000000004F
cp: cannot create regular file '/archive/...': No space left on device
-- Found it! Archive disk is full.
-- Check archive disk:
$ df -h /archive
Filesystem      Size  Used Avail Use% Mounted on
/dev/sdb1        50G   50G     0 100% /archive
-- Fix: clean old archives (keep last 100):
$ ls -t /archive/ | tail -n +101 | xargs -I{} rm /archive/{}
$ df -h /archive
/dev/sdb1        50G   32G   18G  64% /archive
-- Reset archiver stats after fixing:
practice=# SELECT pg_stat_reset_shared('archiver');
