# Class 120: Physical Base Backups with pg_basebackup

**PostgreSQL Mastery** · Phase 10 — Backup, Restore & Disaster Recovery · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. pg_dump creates logical backups — SQL statements. Today we learn pg_basebackup, which creates physical backups — an exact copy of the data files. Physical backups are the foundation for point-in-time recovery, which we cover in a later class. pg_basebackup copies the entire data directory while Postgres is running, no downtime needed. It is faster than pg_dump for large databases and captures everything — tables, indexes, WAL, configuration, all of it.

## Summary (Screenshot This!)

1. It connects to Postgres using the streaming replication protocol — the same protocol used by standbys
2. It takes a checkpoint to ensure a consistent starting point, then copies every file in the data directory
3. While copying, Postgres continues running — writes are not blocked
4. WAL generated during the backup is also captured
5. The result is a complete data directory that, when started, replays the captured WAL and becomes a consistent Postgres instance
6. You can also use this backup as the starting point for WAL archiving and point-in-time recovery
7. Using pg_basebackup to set up a streaming replica
8. This is one of the most common uses
9. Add dash-R to automatically configure the backup as a standby

## Practice Exercises

1. BASIC: Run and understand: `SHOW wal_level;`
2. BASIC: Run and understand: `ALTER SYSTEM SET summarize_wal = on;`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

After starting, Postgres replays the captured WAL and reaches a consistent state

---
*Thank you for learning with Real Knowledge!*
