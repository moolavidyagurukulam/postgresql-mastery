# Class 152: TimescaleDB — Hypertables & IoT Time-Series

**PostgreSQL Mastery** · Phase 13 — Extensions & Ecosystem · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. IoT sensors generate millions of readings per day. Application metrics come in every second. Financial tickers update constantly. Standard tables struggle at this scale — inserts slow down, queries on recent data scan everything. TimescaleDB solves this with hypertables. A hypertable looks like a normal table but automatically partitions data into time-based chunks. Inserts stay fast. Queries on recent data touch only recent chunks. Today you learn to use TimescaleDB for time-series data.

## Summary (Screenshot This!)

1. Use it when: data has a timestamp and grows continuously, you query by time ranges, you need time-bucket aggregations, data volume is large
2. Do not use it when: data is not time-based, you mostly do random lookups by I-D, your table is small
3. Standard Postgres handles small time-based tables fine
4. TimescaleDB shines at millions to billions of rows

## Practice Exercises

1. BASIC: Run and understand: `CREATE EXTENSION timescaledb;`
2. BASIC: Run and understand: `INSERT INTO sensor_data`
3. MEDIUM: Run and understand: `CREATE MATERIALIZED VIEW hourly_stats`
4. MEDIUM: Run and understand: `SELECT chunk_name,`
5. MEDIUM: Run and understand: `ALTER TABLE sensor_data SET (`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we learn Citus — the extension that distributes your Postgres tables across multiple servers

---
*Thank you for learning with Real Knowledge!*
