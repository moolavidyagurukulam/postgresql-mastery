-- ============================================================
-- PostgreSQL Mastery  |  Class 125: Disaster Recovery Drills
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 10 — Backup, Restore & Disaster Recovery
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

-- Drill 1: Backup Verification
-- Step 1: Create test database
practice=# CREATE DATABASE dr_test;
CREATE DATABASE
-- Step 2: Restore latest backup
$ pg_restore -d dr_test -j 4 --verbose backup_custom.dump
-- Step 3: Verify row counts
dr_test=# SELECT 'orders' AS table_name,
count(*) FROM orders
UNION ALL
SELECT 'customers', count(*) FROM customers;
table_name | count
------------+-------
orders     |  5004
customers  |  2501
-- Step 4: Check most recent data
dr_test=# SELECT max(created_at) FROM orders;
2026-12-12 01:59:45
-- ✅ Backup is from 2 AM — data is current!
-- Step 5: Clean up
practice=# DROP DATABASE dr_test;


-- === Scene 005 ================================================

-- Drill 2: Full Restore (timed)
$ date  # Start timer
2026-12-12 10:00:00
-- Step 1: Fresh Postgres instance
$ docker run -d --name pg_dr_test \
-e POSTGRES_PASSWORD=test postgres:17
-- Step 2: Restore globals (roles)
$ psql -h localhost -p 5434 -U postgres -f globals.sql
-- Step 3: Restore database (parallel)
$ pg_restore -h localhost -p 5434 -U postgres \
-d practice -j 4 --clean --if-exists \
--verbose backup_custom.dump
-- Step 4: Verify
$ psql -h localhost -p 5434 -U postgres -d practice \
-c 'SELECT count(*) FROM orders;
count
-------
5004
$ date  # End timer
2026-12-12 10:08:30
-- RESULT: Full restore = 8 minutes 30 seconds ✅
-- RTO target = 30 minutes → MET with 21.5 min to spare


-- === Scene 006 ================================================

-- Drill 3: PITR Drill
-- Step 1: Insert known data at known time
practice=# SELECT now();
2026-12-12 14:00:00
practice=# INSERT INTO orders VALUES
(99999, 'DR drill marker row');
-- Step 2: Disaster! (at 14:30)
practice=# SELECT now();
2026-12-12 14:30:00
practice=# TRUNCATE TABLE orders;
-- Step 3: PITR to 14:29 (1 min before disaster)
$ pgbackrest --stanza=practice restore \
--type=time --target='2026-12-12 14:29:00' \
--target-action=pause
-- Step 4: Verify marker row exists
practice=# SELECT * FROM orders
WHERE order_id = 99999;
order_id |     description
----------+---------------------
99999 | DR drill marker row
(1 row)
-- ✅ Data recovered! PITR works!
practice=# SELECT pg_wal_replay_resume();


-- === Scene 007 ================================================

#!/bin/bash
# dr-drill-measure-rto.sh
echo "=== DR Drill Started: $(date) ===
START=$(date +%s)
# Step 1: Stop Postgres
echo "[$(date +%T)] Stopping PostgreSQL...
sudo systemctl stop postgresql
S1=$(date +%s); echo "  Stop took $((S1-START))s
# Step 2: Restore from backup
echo "[$(date +%T)] Restoring from pgBackRest...
sudo -u postgres pgbackrest --stanza=main --delta restore
S2=$(date +%s); echo "  Restore took $((S2-S1))s
# Step 3: Start Postgres (WAL replay)
echo "[$(date +%T)] Starting PostgreSQL (WAL replay)...
sudo systemctl start postgresql
S3=$(date +%s); echo "  Start+replay took $((S3-S2))s
# Step 4: Verify
echo "[$(date +%T)] Verifying data...
psql -c "SELECT count(*) FROM orders;" practice
S4=$(date +%s); echo "  Verify took $((S4-S3))s
TOTAL=$((S4-START))
echo 
echo "=== DR Drill Complete ===
echo "Total RTO: ${TOTAL}s ($((TOTAL/60))m $((TOTAL%60))s)
echo "Target RTO: 1800s (30 minutes)
if [ $TOTAL -le 1800 ]; then
echo "RESULT: PASS
else
echo "RESULT: FAIL - optimize restore process
fi


-- === Scene 010 ================================================

# Monthly automated DR drill (cron on throwaway server):
# 0 2 1 * *  /opt/scripts/automated-dr-drill.sh
$ cat /opt/scripts/automated-dr-drill.sh
#!/bin/bash
set -e
LOG=/var/log/dr-drill-$(date +%Y%m).log
exec > $LOG 2>&1
echo "Automated DR Drill: $(date)
# Clean slate:
sudo systemctl stop postgresql
sudo rm -rf /var/lib/postgresql/17/main/*
# Restore latest backup:
START=$(date +%s)
sudo -u postgres pgbackrest --stanza=main restore
sudo systemctl start postgresql
END=$(date +%s)
RTO=$((END-START))
# Verify data:
COUNT=$(psql -t -c "SELECT count(*) FROM orders;" practice)
EXPECTED=48000  # minimum expected rows
# Report:
if [ $COUNT -ge $EXPECTED ] && [ $RTO -le 1800 ]; then
echo "PASS: $COUNT rows, RTO=${RTO}s
mail -s "DR Drill PASSED (RTO: ${RTO}s)" dba@company.com < $LOG
else
echo "FAIL: rows=$COUNT, RTO=${RTO}s
mail -s "DR Drill FAILED" dba-urgent@company.com < $LOG
fi
