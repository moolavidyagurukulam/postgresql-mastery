-- ============================================================
-- PostgreSQL Mastery  |  Class 160: Incident — Accidental DROP TABLE & PITR Recovery
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 14 — Capstone Projects & Graduation
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 003 ================================================

-- postgresql.conf:
-- wal_level = replica  (default in PG 17)
-- archive_mode = on
-- archive_command = 'cp %p /backup/wal_archive/%f
-- Restart to enable archiving:
$ sudo systemctl restart postgresql
-- Verify archiving works:
practice=# SELECT * FROM pg_stat_archiver;
archived_count | last_archived_wal
----------------+---------------------------
15 | 00000001000000000000000F
-- Take base backup:
$ pg_basebackup -D /backup/base_backup \
-Ft -z -P -U replication_user
25318/25318 kB (100%)
-- Verify backup:
$ ls -la /backup/base_backup/
-rw------- base.tar.gz
-rw------- pg_wal.tar.gz
-rw------- backup_manifest
-- Schedule daily with cron:
-- 0 2 * * * pg_basebackup -D /backup/daily/$(date +%F)


-- === Scene 004 ================================================

-- THE DISASTER:
practice=# DROP TABLE orders CASCADE;
DROP TABLE
-- ⚠️ 2 million rows GONE
-- Time: 2026-12-12 10:35:22 UTC
-- Step 1: NOTE THE EXACT TIME
-- 10:35:22 UTC ← recovery target = 10:35:00
-- (1 minute before the DROP)
-- Step 2: STOP THE APPLICATION
-- Prevent new writes that would be lost
-- Step 3: CHECK BACKUP EXISTS
$ ls /backup/base_backup/
base.tar.gz  pg_wal.tar.gz  backup_manifest ✓
$ ls /backup/wal_archive/ | tail -5
000000010000000000000025
000000010000000000000026
✓ WAL archives present
-- Step 4: DON'T PANIC
-- PITR can recover to 10:35:00


-- === Scene 005 ================================================

-- Step 5: Restore base backup to NEW directory:
$ mkdir /recovery/data
$ tar xzf /backup/base_backup/base.tar.gz \
-C /recovery/data
-- Step 6: Configure recovery:
$ cat >> /recovery/data/postgresql.conf << 'EOF
restore_command = 'cp /backup/wal_archive/%f %p
recovery_target_time = '2026-12-12 10:35:00 UTC
recovery_target_action = 'pause
EOF
-- Step 7: Create recovery signal:
$ touch /recovery/data/recovery.signal
-- Step 8: Start PostgreSQL on recovery data:
$ pg_ctl -D /recovery/data start
LOG: starting archive recovery
LOG: restored log file from archive
LOG: recovery stopping before commit
of transaction 54321, time 2026-12-12 10:35:00
LOG: recovery has paused
-- Step 9: Verify table exists!
$ psql -p 5433 -d practice
practice=# SELECT count(*) FROM orders;
count
---------
2000000  ✓ ALL DATA RECOVERED!
-- Step 10: Promote to accept writes:
practice=# SELECT pg_wal_replay_resume();


-- === Scene 006 ================================================

# Step 1: PITR to a temporary instance:
$ sudo -u postgres mkdir /tmp/pg_recovery
$ sudo -u postgres cp -r /backup/base/* /tmp/pg_recovery/
$ cat > /tmp/pg_recovery/postgresql.auto.conf << 'EOF
restore_command = 'cp /archive/%f %p
recovery_target_time = '2026-12-10 14:29:55
recovery_target_action = 'promote
EOF
$ sudo -u postgres touch /tmp/pg_recovery/recovery.signal
$ sudo -u postgres pg_ctl -D /tmp/pg_recovery -o '-p 5555' start
LOG:  recovery stopping before commit of transaction 48724
LOG:  database system is ready
# Step 2: Dump ONLY the needed table from temp instance:
$ pg_dump -h localhost -p 5555 -t orders practice > /tmp/orders_rescue.sql
# Step 3: Restore the table into production:
$ psql -h localhost -p 5432 practice < /tmp/orders_rescue.sql
CREATE TABLE
COPY 48723
ALTER TABLE
CREATE INDEX
# Step 4: Verify:
practice=# SELECT count(*) FROM orders;
count
-------
48723   ← all rows restored!
# Step 5: Clean up temp instance:
$ pg_ctl -D /tmp/pg_recovery stop
$ rm -rf /tmp/pg_recovery


-- === Scene 010 ================================================

-- Create a safety net event trigger:
practice=# CREATE OR REPLACE FUNCTION prevent_drop()
RETURNS event_trigger AS $$
BEGIN
IF current_setting('app.allow_drop', true) IS DISTINCT FROM 'yes' THEN
RAISE EXCEPTION 'DROP blocked! Set app.allow_drop = yes first.';
END IF;
END;
$$ LANGUAGE plpgsql;
practice=# CREATE EVENT TRIGGER safety_net_drop
ON sql_drop
EXECUTE FUNCTION prevent_drop();
-- Now accidental DROP is blocked:
practice=# DROP TABLE orders;
ERROR:  DROP blocked! Set app.allow_drop = yes first.
-- Table is SAFE!
-- Intentional DROP (DBA sets the variable first):
practice=# SET app.allow_drop = 'yes';
practice=# DROP TABLE temp_cleanup;
DROP TABLE
practice=# RESET app.allow_drop;
-- Even works for DROP INDEX, DROP SCHEMA etc:
practice=# DROP INDEX idx_orders_customer;
ERROR:  DROP blocked! Set app.allow_drop = yes first.
