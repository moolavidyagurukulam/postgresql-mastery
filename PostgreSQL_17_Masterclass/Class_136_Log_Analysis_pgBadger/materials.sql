-- ============================================================
-- PostgreSQL Mastery  |  Class 136: Log Analysis with pgBadger
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 11 — Routine Maintenance
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 003 ================================================

practice=# ALTER SYSTEM SET log_destination = 'stderr';
practice=# ALTER SYSTEM SET logging_collector = on;
practice=# ALTER SYSTEM SET log_directory = 'log';
practice=# ALTER SYSTEM SET log_filename =
postgresql-%Y-%m-%d.log';
practice=# ALTER SYSTEM SET log_min_duration_statement
= 500;
practice=# ALTER SYSTEM SET log_line_prefix =
%t [%p]: user=%u,db=%d,app=%a,client=%h ';
practice=# ALTER SYSTEM SET log_checkpoints = on;
practice=# ALTER SYSTEM SET log_connections = on;
practice=# ALTER SYSTEM SET log_disconnections = on;
practice=# ALTER SYSTEM SET log_lock_waits = on;
practice=# ALTER SYSTEM SET log_temp_files = 0;
-- Restart required for logging_collector:
-- sudo systemctl restart postgresql


-- === Scene 004 ================================================

# Install (Debian/Ubuntu):
$ sudo apt install pgbadger
# Install (RHEL/CentOS):
$ sudo yum install pgbadger
# Generate report from one log file:
$ pgbadger /var/log/postgresql/postgresql-2026-12-12.log \
-o report.html
[========================>] Parsed 150000 lines
LOG: report written to report.html
# Generate from multiple days:
$ pgbadger /var/log/postgresql/postgresql-2026-12-*.log \
-o weekly_report.html
# For CSV logs:
$ pgbadger -f csv /var/log/postgresql/*.csv \
-o report.html
# Open in browser:
$ open report.html  # macOS
$ xdg-open report.html  # Linux


-- === Scene 006 ================================================

# Open the pgBadger report:
$ firefox /tmp/pgbadger_report.html &
# Or extract key stats from the command line:
$ pgbadger -f stderr /var/log/postgresql/postgresql-17-main.log \
--top 5 --format text --outfile -
Top 5 Slowest Queries (avg duration):
1. [2847ms avg, 142 calls] SELECT o.*, c.name FROM orders o
JOIN customers c ON ... WHERE o.created > $1
2. [1523ms avg, 89 calls]  SELECT * FROM events
WHERE tenant_id = $1 AND created BETWEEN $2 AND $3
3. [987ms avg, 2341 calls] UPDATE inventory SET qty = qty - $1
WHERE product_id = $2
4. [456ms avg, 15678 calls] SELECT count(*) FROM sessions
WHERE active = true
5. [234ms avg, 45123 calls] INSERT INTO app_logs (level, msg) ...
Error Summary:
ERROR:  deadlock detected          : 3 occurrences
ERROR:  duplicate key value         : 47 occurrences
FATAL:  too many connections        : 12 occurrences
Connection Stats:
Peak connections: 247 (at 14:30)
Avg connections:  85


-- === Scene 007 ================================================

# Top 50 queries instead of default 20:
$ pgbadger --top 50 postgresql.log -o report.html
# Analyze specific time window:
$ pgbadger --begin '2026-12-12 14:00:00' \
--end '2026-12-12 16:00:00' \
postgresql.log -o afternoon_report.html
# Parallel parsing (4 cores):
$ pgbadger -j 4 postgresql*.log -o report.html
# Incremental reports (daily → weekly):
$ pgbadger --incremental \
-o /var/www/pgbadger/ \
/var/log/postgresql/postgresql-2026-12-12.log
# Exclude known slow queries:
$ pgbadger --exclude-query 'VACUUM' \
postgresql.log -o report.html


-- === Scene 009 ================================================

# Daily cron job for pgBadger reports:
# /etc/cron.d/pgbadger-daily
0 6 * * *  postgres  /opt/scripts/daily-pgbadger.sh
$ cat /opt/scripts/daily-pgbadger.sh
#!/bin/bash
YESTERDAY=$(date -d yesterday +%Y-%m-%d)
LOGDIR=/var/log/postgresql
OUTDIR=/var/www/pgbadger
# Generate HTML report (incremental = only new entries):
pgbadger -f stderr \
$LOGDIR/postgresql-17-main.log \
--incremental \
--outdir $OUTDIR \
--outfile $OUTDIR/report_${YESTERDAY}.html
# Also generate JSON for Grafana:
pgbadger -f stderr \
$LOGDIR/postgresql-17-main.log \
--format json \
--outfile $OUTDIR/report_${YESTERDAY}.json
echo "pgBadger report ready: http://dbmon.internal/pgbadger/report_${YESTERDAY}.html
# Rotate: keep 90 days of reports
find $OUTDIR -name 'report_*.html' -mtime +90 -delete
find $OUTDIR -name 'report_*.json' -mtime +90 -delete
