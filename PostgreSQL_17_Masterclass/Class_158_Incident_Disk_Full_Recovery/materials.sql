-- ============================================================
-- PostgreSQL Mastery  |  Class 158: Incident — Disk Full Recovery
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 14 — Capstone Projects & Graduation
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 002 ================================================

-- Check disk usage:
$ df -h /var/lib/postgresql
Filesystem  Size  Used Avail Use% Mounted
/dev/sda1   100G  100G    0  100% /
-- 100% full!
-- Find biggest directories:
$ du -sh /var/lib/postgresql/17/main/*
| sort -rh | head -10
45G  /var/lib/postgresql/17/main/base
35G  /var/lib/postgresql/17/main/pg_wal
8G  /var/lib/postgresql/17/main/pg_log
5G  /var/lib/postgresql/17/main/pg_replslot
3G  /var/lib/postgresql/17/main/pgsql_tmp
-- Count WAL files:
$ ls /var/lib/postgresql/17/main/pg_wal/ | wc -l
2200  ← Should be ~20-100, 2200 is a problem!
-- Check Postgres error:
$ tail -5 /var/log/postgresql/postgresql-17-main.log
PANIC: could not write to file
pg_wal/xlog": No space left on device


-- === Scene 003 ================================================

-- 1. Delete old log files (safe):
$ find /var/lib/postgresql/17/main/pg_log \
-name '*.log' -mtime +7 -delete
-- Freed 6 GB!
-- 2. Remove temp files:
$ rm -f /var/lib/postgresql/17/main/pgsql_tmp/*
-- Freed 3 GB!
-- 3. Check for inactive replication slots:
practice=# SELECT slot_name, active,
pg_size_pretty(
pg_wal_lsn_diff(pg_current_wal_lsn(),
restart_lsn)) AS wal_retained
FROM pg_replication_slots;
slot_name    | active | wal_retained
---------------+--------+--------------
old_replica   | f      | 30 GB  ← inactive!
-- Drop inactive slot (frees WAL):
practice=# SELECT pg_drop_replication_slot(
old_replica');
-- Postgres will now recycle 30 GB of WAL!
-- 4. Force a checkpoint to recycle WAL:
practice=# CHECKPOINT;
-- Verify space freed:
$ df -h /var/lib/postgresql
Used: 62G  Avail: 38G  Use: 62%


-- === Scene 004 ================================================

-- Restart Postgres:
$ sudo systemctl start postgresql
-- Check it started successfully:
$ sudo systemctl status postgresql
● postgresql.service - PostgreSQL 17
Active: active (running)
-- Check logs:
$ tail -20 /var/log/postgresql/postgresql-17-main.log
LOG: database system was shut down
LOG: database system is ready
-- Reclaim dead rows:
practice=# VACUUM VERBOSE;
-- This reclaims space from dead tuples
-- Check table bloat:
practice=# SELECT schemaname, relname,
n_dead_tup,
pg_size_pretty(pg_total_relation_size(
relid)) AS size
FROM pg_stat_user_tables
ORDER BY n_dead_tup DESC LIMIT 10;


-- === Scene 005 ================================================

#!/bin/bash
# /opt/scripts/disk-monitor.sh (cron: */5 * * * *)
USAGE=$(df /var/lib/postgresql --output=pcent | tail -1 | tr -d ' %')
if [ $USAGE -ge 90 ]; then
echo "CRITICAL: Disk at ${USAGE}%" | \
mail -s "[CRITICAL] DB disk ${USAGE}%" dba-urgent@company.com
# Auto-cleanup: remove old WAL files
pg_archivecleanup /var/lib/postgresql/17/main/pg_wal \
$(pg_controldata | grep 'REDO WAL file' | awk '{print $NF}')
elif [ $USAGE -ge 80 ]; then
echo "WARNING: Disk at ${USAGE}%" | \
mail -s "[WARNING] DB disk ${USAGE}%" dba@company.com
fi
# postgresql.conf settings to cap growth:
max_wal_size = '4GB'          # cap WAL files
min_wal_size = '1GB
log_rotation_age = '1d'       # rotate logs daily
log_rotation_size = '100MB'   # or at 100MB
log_truncate_on_rotation = on # overwrite old log files
# Check current disk usage breakdown:
$ du -sh /var/lib/postgresql/17/main/pg_wal/
2.3G    /var/lib/postgresql/17/main/pg_wal/
$ du -sh /var/lib/postgresql/17/main/base/
8.1G    /var/lib/postgresql/17/main/base/
$ du -sh /var/log/postgresql/
456M    /var/log/postgresql/


-- === Scene 008 ================================================

-- Top space consumers in Postgres:
practice=# SELECT relname,
pg_size_pretty(pg_total_relation_size(oid)) AS total,
pg_size_pretty(pg_relation_size(oid)) AS table_only,
pg_size_pretty(pg_indexes_size(oid)) AS indexes
FROM pg_class
WHERE relkind = 'r
ORDER BY pg_total_relation_size(oid) DESC
LIMIT 10;
relname    |  total   | table_only | indexes
---------------+----------+------------+---------
events        | 12 GB    | 8.5 GB     | 3.5 GB   ← biggest!
orders        | 5.2 GB   | 3.1 GB     | 2.1 GB
app_logs      | 4.8 GB   | 4.2 GB     | 600 MB
sessions      | 2.1 GB   | 1.4 GB     | 700 MB
audit_trail   | 1.8 GB   | 1.5 GB     | 300 MB
(5 rows)
-- Check for bloat in the biggest table:
practice=# SELECT n_dead_tup, n_live_tup,
ROUND(100.0 * n_dead_tup / NULLIF(n_live_tup + n_dead_tup, 0), 1)
AS bloat_pct
FROM pg_stat_user_tables
WHERE relname = 'events';
n_dead_tup | n_live_tup | bloat_pct
------------+------------+-----------
8500000  |  12000000  |      41.5   ← 41% bloat!
(1 row)
-- Fix: VACUUM FULL to reclaim disk:
practice=# VACUUM FULL events;
-- events went from 8.5 GB to 5.0 GB = 3.5 GB freed!
