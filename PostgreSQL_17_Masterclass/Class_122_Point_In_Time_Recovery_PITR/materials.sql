-- ============================================================
-- PostgreSQL Mastery  |  Class 122: Point-in-Time Recovery (PITR)
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 10 — Backup, Restore & Disaster Recovery
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 004 ================================================

-- Step 1: Note time, insert data:
practice=# SELECT now();
2026-12-12 14:00:00+00
practice=# INSERT INTO orders VALUES (999, 'Important order');
INSERT 0 1
-- Step 2: DISASTER at 14:30:
practice=# SELECT now();
2026-12-12 14:30:00+00
practice=# TRUNCATE TABLE orders;
TRUNCATE TABLE
-- ALL orders gone!
-- Step 3: Recovery → target = 14:29 (before disaster)
$ cp -r /backup/base/* /recovery/data/
-- postgresql.conf:
restore_command = 'cp /archive/wal/%f %p
recovery_target_time = '2026-12-12 14:29:00+00
$ touch /recovery/data/recovery.signal
$ pg_ctl start -D /recovery/data/
LOG: starting point-in-time recovery to 2026-12-12 14:29:00+00
LOG: restored log file "000000010000000000000005
LOG: recovery stopping before commit of transaction 1234
LOG: pausing at the end of recovery


-- === Scene 005 ================================================

-- Verify the recovered data:
practice=# SELECT count(*) FROM orders;
count
-------
5004
(1 row)
-- Orders are back! (Including order 999)
practice=# SELECT * FROM orders WHERE order_id = 999;
order_id |     description
----------+------------------
999 | Important order
(1 row)
-- Data looks good! Complete the recovery:
practice=# SELECT pg_wal_replay_resume();
pg_wal_replay_resume
----------------------
(1 row)
LOG: selected new timeline ID: 2
LOG: archive recovery complete
LOG: database system is ready to accept connections


-- === Scene 006 ================================================

-- After PITR, verify we recovered correctly:
practice=# SELECT pg_postmaster_start_time();
pg_postmaster_start_time
-------------------------------
2026-12-10 14:35:00.123456+00
(1 row)
-- Check: is the dropped table back?
practice=# SELECT count(*) FROM orders;
count
-------
48723
(1 row)   ← Data restored!
-- What timeline are we on?
practice=# SELECT timeline_id FROM pg_control_checkpoint();
timeline_id
-------------
2   ← New timeline after recovery
(1 row)
-- Check last replayed WAL position:
practice=# SELECT pg_last_wal_replay_lsn(),
pg_last_xact_replay_timestamp();
pg_last_wal_replay_lsn | pg_last_xact_replay_timestamp
------------------------+-------------------------------
0/5000A30              | 2026-12-10 14:29:55+00
(1 row)
-- Recovery stopped at 14:29:55 — before the DROP at 14:30!


-- === Scene 010 ================================================

-- Before a deployment: create a named restore point
practice=# SELECT pg_create_restore_point('before_v2_deploy');
pg_create_restore_point
-------------------------
0/7000100
(1 row)
-- Deploy happens... goes wrong...
-- Recovery: use the named point
-- In postgresql.conf:
restore_command = 'cp /archive/wal/%f %p
recovery_target_name = 'before_v2_deploy
-- Start recovery:
$ touch /recovery/data/recovery.signal
$ pg_ctl start -D /recovery/data/
LOG: recovery stopping at restore point "before_v2_deploy


-- === Scene 011 ================================================

-- Check current timeline:
practice=# SELECT timeline_id FROM pg_control_checkpoint();
timeline_id
-------------
3
(1 row)
-- View timeline history:
$ cat /var/lib/postgresql/17/main/pg_wal/00000003.history
parentTLI  switchpoint        reason
1          0/3000000          before 2026-12-09 backup
2          0/5000A30          before 2026-12-10 14:30:00
-- Timeline 1: original
-- Timeline 2: first PITR (recovered to before DROP)
-- Timeline 3: second PITR (recovered to different point)
-- To recover following a specific timeline:
# In postgresql.conf:
restore_command = 'cp /archive/%f %p
recovery_target_time = '2026-12-10 14:00:00
recovery_target_timeline = '2'   # follow timeline 2
# Or:
recovery_target_timeline = 'latest'  # follow newest
