# Class 158: Incident — Disk Full Recovery

**PostgreSQL Mastery** · Phase 14 — Capstone Projects & Graduation · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. It is 3 A-M. Your phone rings. The database is down. The disk is full. Postgres has stopped accepting writes. Applications are throwing errors. This happens to every DBA at least once. Today you learn exactly what to do — step by step. How to diagnose, what to delete first, how to recover, and how to prevent it from happening again. This is not theory. This is incident response.

## Summary (Screenshot This!)

1. Set up disk space monitoring with alerts at 70, 80, and 90 percent
2. Configure log rotation to limit log file size
3. Set max WAL size to control WAL accumulation
4. Monitor replication slots — alert if any becomes inactive
5. Schedule VACUUM ANALYZE with pg_cron
6. Set up automated old file cleanup
7. When disk is full, free space in this order
8. First: old log files — always safe, often gigabytes
9. Second: temp files in pgsql tmp — orphaned temp files are safe to remove

## Practice Exercises

1. BASIC: Run and understand: `SELECT slot_name, active,`
2. BASIC: Run and understand: `VACUUM VERBOSE;`
3. MEDIUM: Run and understand: `SELECT relname,`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

another incident — lock contention and deadlocks

---
*Thank you for learning with Real Knowledge!*
