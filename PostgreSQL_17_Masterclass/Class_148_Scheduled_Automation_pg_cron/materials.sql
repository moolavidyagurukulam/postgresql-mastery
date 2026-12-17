-- ============================================================
-- PostgreSQL Mastery  |  Class 148: Scheduled Automation with pg_cron
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 13 — Extensions & Ecosystem
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 002 ================================================

-- Install:
practice=# ALTER SYSTEM SET
shared_preload_libraries = 'pg_cron';
practice=# ALTER SYSTEM SET
cron.database_name = 'practice';
-- Restart PostgreSQL
practice=# CREATE EXTENSION pg_cron;
CREATE EXTENSION
-- Schedule VACUUM ANALYZE every night at 2 AM:
practice=# SELECT cron.schedule(
nightly-vacuum',
0 2 * * *',
VACUUM ANALYZE');
schedule
----------
1
-- Delete old logs every Sunday at 3 AM:
practice=# SELECT cron.schedule(
weekly-cleanup',
0 3 * * 0',
$$DELETE FROM app_logs
WHERE created_at < now() - interval '90 days'$$);
-- Refresh materialized view every hour:
practice=# SELECT cron.schedule(
hourly-refresh',
0 * * * *',
REFRESH MATERIALIZED VIEW CONCURRENTLY sales_summary');


-- === Scene 003 ================================================

-- List all scheduled jobs:
practice=# SELECT jobid, jobname, schedule, command
FROM cron.job;
jobid |     jobname      | schedule  |        command
-------+------------------+-----------+------------------------
1 | nightly-vacuum   | 0 2 * * * | VACUUM ANALYZE
2 | weekly-cleanup   | 0 3 * * 0 | DELETE FROM app_logs..
3 | hourly-refresh   | 0 * * * * | REFRESH MATERIALIZED..
-- Check recent runs:
practice=# SELECT jobid, jobname, status,
start_time, end_time,
return_message
FROM cron.job_run_details
ORDER BY start_time DESC
LIMIT 5;
-- Unschedule a job:
practice=# SELECT cron.unschedule('weekly-cleanup');
-- Schedule on another database:
practice=# SELECT cron.schedule_in_database(
other-db-vacuum', '0 2 * * *',
VACUUM ANALYZE', 'other_db');


-- === Scene 004 ================================================

-- Nightly VACUUM ANALYZE (2 AM every day):
practice=# SELECT cron.schedule(
nightly-vacuum',
0 2 * * *',
VACUUM ANALYZE
);
schedule
----------
1
-- Weekly REINDEX (Sunday 3 AM):
practice=# SELECT cron.schedule(
weekly-reindex',
0 3 * * 0',
REINDEX DATABASE practice
);
schedule
----------
2
-- Monthly log cleanup (1st of month, 4 AM):
practice=# SELECT cron.schedule(
monthly-log-purge',
0 4 1 * *',
$$DELETE FROM app_logs WHERE created_at < now() - interval '90 days'$$
);
schedule
----------
3
-- Hourly materialized view refresh:
practice=# SELECT cron.schedule(
refresh-dashboard',
0 * * * *',
REFRESH MATERIALIZED VIEW CONCURRENTLY mv_dashboard
);
schedule
----------
4
-- Verify all jobs:
practice=# SELECT jobid, jobname, schedule, command
FROM cron.job ORDER BY jobid;
jobid |      jobname       |  schedule   |              command
-------+--------------------+-------------+-----------------------------------
1 | nightly-vacuum     | 0 2 * * *   | VACUUM ANALYZE
2 | weekly-reindex     | 0 3 * * 0   | REINDEX DATABASE practice
3 | monthly-log-purge  | 0 4 1 * *   | DELETE FROM app_logs WHERE ...
4 | refresh-dashboard  | 0 * * * *   | REFRESH MATERIALIZED VIEW ...
(4 rows)


-- === Scene 006 ================================================

-- Check recent job runs:
practice=# SELECT jobid, jobname, status, return_message,
start_time, end_time
FROM cron.job_run_details
ORDER BY start_time DESC LIMIT 5;
jobid |    jobname     | status    | return_message | start_time          | end_time
-------+----------------+-----------+----------------+---------------------+--------
1 | nightly-vacuum | succeeded | VACUUM          | 2026-12-10 02:00:00 | 02:00:45
3 | monthly-purge  | failed    | ERROR: permis.. | 2026-12-01 04:00:00 | 04:00:01
4 | refresh-dash   | succeeded | REFRESH ...     | 2026-12-10 15:00:00 | 15:00:12
(3 rows)
-- Unschedule a job:
practice=# SELECT cron.unschedule('monthly-log-purge');
unschedule
------------
t
-- Schedule job in a DIFFERENT database:
practice=# SELECT cron.schedule_in_database(
vacuum-analytics',
0 3 * * *',
VACUUM ANALYZE large_events',
analytics_db
);
schedule
----------
5
-- Clean up old run history (keep 30 days):
practice=# DELETE FROM cron.job_run_details
WHERE end_time < now() - interval '30 days';
DELETE 847


-- === Scene 009 ================================================

# OS cron approach (crontab -e):
# Needs .pgpass or PGPASSWORD, connection can fail silently
0 2 * * *  psql -h localhost -U postgres -d practice -c "VACUUM ANALYZE" >> /var/log/vacuum.log 2>&1
# Problems with OS cron:
# 1. If Postgres is down, psql fails silently
# 2. Need to manage .pgpass or passwords
# 3. No built-in run history
# 4. Hard to manage from SQL
# pg_cron approach (inside Postgres):
practice=# SELECT cron.schedule('nightly-vacuum', '0 2 * * *', 'VACUUM ANALYZE');
# Advantages:
# 1. Runs inside Postgres — no connection needed
# 2. No password management
# 3. Run history in cron.job_run_details
# 4. Manageable via SQL
# Best practice: use BOTH
# pg_cron for SQL tasks:
practice=# SELECT cron.schedule('vacuum', '0 2 * * *', 'VACUUM ANALYZE');
# OS cron for shell tasks:
# 0 3 * * *  /opt/scripts/backup-and-upload.sh
# 0 6 * * 1  /opt/scripts/email-weekly-report.sh
