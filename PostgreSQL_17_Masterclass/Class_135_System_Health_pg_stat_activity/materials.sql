-- ============================================================
-- PostgreSQL Mastery  |  Class 135: System Health — pg_stat_activity
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 11 — Routine Maintenance
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 003 ================================================

practice=# SELECT pid, datname, usename, state,
backend_type,
left(query, 50) AS query_preview,
now() - query_start AS duration
FROM pg_stat_activity
WHERE datname IS NOT NULL
ORDER BY query_start;
pid  | datname  | usename  |   state    | backend_type   |           query_preview            | duration
-------+----------+----------+------------+----------------+------------------------------------+----------
12345 | practice | postgres | active     | client backend | SELECT pid, datname, usename, stat | 00:00:00
12346 | practice | app_user | active     | client backend | SELECT * FROM orders WHERE status  | 00:00:02
12347 | practice | app_user | idle in tr | client backend | UPDATE orders SET status = 'shipp  | 00:45:12
12348 | practice | postgres | idle       | client backend | VACUUM ANALYZE orders              | 00:00:00


-- === Scene 004 ================================================

-- Longest running queries:
practice=# SELECT pid, usename, state,
now() - query_start AS duration,
left(query, 60) AS query
FROM pg_stat_activity
WHERE state = 'active
AND pid != pg_backend_pid()
ORDER BY query_start ASC;
-- Idle in transaction (dangerous!):
practice=# SELECT pid, usename,
now() - xact_start AS txn_duration,
now() - state_change AS idle_duration,
left(query, 60) AS last_query
FROM pg_stat_activity
WHERE state = 'idle in transaction
ORDER BY xact_start ASC;
pid  | usename  | txn_duration | idle_duration |     last_query
-------+----------+--------------+---------------+---------------------
12347 | app_user |   00:45:12   |   00:44:00    | UPDATE orders SET ..


-- === Scene 005 ================================================

-- Sessions waiting for locks:
practice=# SELECT pid, usename,
wait_event_type, wait_event,
now() - query_start AS duration,
left(query, 50) AS query
FROM pg_stat_activity
WHERE wait_event_type = 'Lock';
pid  | usename  | wait_event_type | wait_event |  duration  |  query
-------+----------+-----------------+------------+------------+--------
12349 | app_user | Lock            | relation   | 00:05:30   | SELECT..
12350 | app_user | Lock            | relation   | 00:05:28   | INSERT..
-- Who is blocking whom:
practice=# SELECT blocked.pid AS blocked_pid,
blocker.pid AS blocker_pid,
blocked.query AS blocked_query,
blocker.query AS blocker_query
FROM pg_stat_activity blocked
JOIN pg_locks bl ON bl.pid = blocked.pid
JOIN pg_locks lk ON lk.locktype = bl.locktype
AND lk.relation = bl.relation
AND lk.pid != bl.pid
JOIN pg_stat_activity blocker ON blocker.pid = lk.pid
WHERE NOT bl.granted;


-- === Scene 006 ================================================

-- Cancel a running query (gentle):
practice=# SELECT pg_cancel_backend(12347);
pg_cancel_backend
-------------------
t
-- If cancel doesn't work, terminate (forceful):
practice=# SELECT pg_terminate_backend(12347);
pg_terminate_backend
---------------------
t
-- Cancel all idle-in-transaction over 30 minutes:
practice=# SELECT pg_terminate_backend(pid)
FROM pg_stat_activity
WHERE state = 'idle in transaction
AND now() - state_change > interval '30 minutes';
-- Auto-terminate: set server-level timeout:
practice=# ALTER SYSTEM SET
idle_in_transaction_session_timeout = '10min';
practice=# SELECT pg_reload_conf();


-- === Scene 008 ================================================

-- Connection summary by state:
practice=# SELECT state, count(*)
FROM pg_stat_activity
GROUP BY state
ORDER BY count DESC;
state       | count
------------------+-------
idle             |    45
active           |    12
idle in transact |     3
|     5
-- By user:
practice=# SELECT usename, count(*),
count(*) FILTER (WHERE state = 'active') AS active,
count(*) FILTER (WHERE state = 'idle') AS idle
FROM pg_stat_activity
WHERE backend_type = 'client backend
GROUP BY usename;
usename  | count | active | idle
----------+-------+--------+------
app_user |    50 |     10 |   37
admin    |     5 |      2 |    3
-- Max connections:
practice=# SHOW max_connections;
100
