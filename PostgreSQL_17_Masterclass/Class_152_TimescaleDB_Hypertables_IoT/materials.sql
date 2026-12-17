-- ============================================================
-- PostgreSQL Mastery  |  Class 152: TimescaleDB — Hypertables & IoT Time-Series
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 13 — Extensions & Ecosystem
-- Target version: PostgreSQL 17
-- ============================================================


-- === Scene 002 ================================================

-- Install:
-- $ sudo apt install timescaledb-2-postgresql-17
-- Add to shared_preload_libraries = 'timescaledb
-- Restart PostgreSQL
practice=# CREATE EXTENSION timescaledb;
CREATE EXTENSION
-- Create a normal table:
practice=# CREATE TABLE sensor_data (
time timestamptz NOT NULL,
sensor_id int NOT NULL,
temperature double precision,
humidity double precision
);
-- Convert to hypertable:
practice=# SELECT create_hypertable(
sensor_data', 'time');
create_hypertable
--------------------------
(1,public,sensor_data,t)
-- It looks like a normal table:
practice=# \d sensor_data
Column    |           Type
---------------+--------------------------
time          | timestamp with time zone
sensor_id     | integer
temperature   | double precision
humidity      | double precision
-- But it has chunks:
practice=# SELECT show_chunks('sensor_data');
-- (empty until data is inserted)


-- === Scene 003 ================================================

-- Insert sensor readings:
practice=# INSERT INTO sensor_data
SELECT
time,
(random() * 10)::int AS sensor_id,
20 + random() * 15 AS temperature,
40 + random() * 40 AS humidity
FROM generate_series(
now() - interval '30 days',
now(),
interval '1 minute
) AS time;
INSERT 0 43201
-- Normal query (last hour):
practice=# SELECT time, sensor_id, temperature
FROM sensor_data
WHERE time > now() - interval '1 hour
ORDER BY time DESC LIMIT 5;
-- time_bucket: average temperature per hour:
practice=# SELECT
time_bucket('1 hour', time) AS hour,
avg(temperature)::numeric(5,1) AS avg_temp,
avg(humidity)::numeric(5,1) AS avg_hum
FROM sensor_data
WHERE time > now() - interval '7 days
GROUP BY hour
ORDER BY hour DESC
LIMIT 5;
hour          | avg_temp | avg_hum
-----------------------+----------+---------
2026-12-12 10:00:00+00|     27.3 |    59.8
2026-12-12 09:00:00+00|     27.1 |    60.2


-- === Scene 004 ================================================

-- Create continuous aggregate:
practice=# CREATE MATERIALIZED VIEW hourly_stats
WITH (timescaledb.continuous) AS
SELECT
time_bucket('1 hour', time) AS hour,
sensor_id,
avg(temperature) AS avg_temp,
min(temperature) AS min_temp,
max(temperature) AS max_temp,
count(*) AS readings
FROM sensor_data
GROUP BY hour, sensor_id;
-- Query the aggregate (fast!):
practice=# SELECT * FROM hourly_stats
WHERE hour > now() - interval '24 hours
AND sensor_id = 1
ORDER BY hour DESC;
-- Refresh policy (auto-update):
practice=# SELECT add_continuous_aggregate_policy(
hourly_stats',
start_offset => interval '3 days',
end_offset => interval '1 hour',
schedule_interval => interval '1 hour');


-- === Scene 006 ================================================

-- See chunks and their size:
practice=# SELECT chunk_name,
range_start, range_end,
pg_size_pretty(total_bytes)
FROM timescaledb_information.chunks
WHERE hypertable_name = 'sensor_data
ORDER BY range_start;
-- Add retention policy (drop data older than 90 days):
practice=# SELECT add_retention_policy(
sensor_data',
drop_after => interval '90 days');
-- Manual chunk drop:
practice=# SELECT drop_chunks(
sensor_data',
older_than => interval '90 days');
-- Compression (reduce storage):
practice=# ALTER TABLE sensor_data
SET (timescaledb.compress,
timescaledb.compress_segmentby = 'sensor_id');
practice=# SELECT add_compression_policy(
sensor_data',
compress_after => interval '7 days');


-- === Scene 007 ================================================

-- Enable compression:
practice=# ALTER TABLE sensor_data SET (
timescaledb.compress,
timescaledb.compress_segmentby = 'sensor_id',
timescaledb.compress_orderby = 'time DESC
);
ALTER TABLE
-- Add compression policy (compress after 7 days):
practice=# SELECT add_compression_policy('sensor_data',
interval '7 days');
add_compression_policy
------------------------
1001
(1 row)
-- Or compress manually:
practice=# SELECT compress_chunk(c)
FROM show_chunks('sensor_data',
older_than => interval '7 days') AS c;
compress_chunk
----------------------------------
_timescaledb_internal._hyper_1_1
_timescaledb_internal._hyper_1_2
(2 rows)
-- Check compression results:
practice=# SELECT pg_size_pretty(before_compression_total_bytes) AS before,
pg_size_pretty(after_compression_total_bytes) AS after,
ROUND((1 - after_compression_total_bytes::numeric /
before_compression_total_bytes) * 100, 1) AS savings_pct
FROM hypertable_compression_stats('sensor_data');
before  | after  | savings_pct
---------+--------+-------------
2400 MB | 180 MB |        92.5    ← 92.5% smaller!
(1 row)
