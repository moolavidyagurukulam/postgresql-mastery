# Class 122: Point-in-Time Recovery (PITR)

**PostgreSQL Mastery** · Phase 10 — Backup, Restore & Disaster Recovery · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is the class you have been building toward. You have a base backup. You have continuous WAL archiving. Now we combine them for Point-In-Time Recovery — PITR. This is the ability to restore your database to any specific moment in time — the second before a bad query ran, the minute before a table was dropped, the exact instant before a disaster. PITR is the most powerful recovery technique in Postgres. Today you perform it hands-on.

## Summary (Screenshot This!)

1. How PITR works in four steps
2. One — restore the base backup to a new data directory
3. Two — configure restore command to tell Postgres where to find the archived WAL files
4. Three — set recovery target time to the moment you want to recover to
5. Four — create a recovery.signal file and start Postgres
6. Everything after the target time is discarded
7. recovery target time — recover to a specific timestamp
8. recovery target xid — recover to a specific transaction I-D
9. Useful when you know the exact transaction that caused the problem

## Practice Exercises

1. BASIC: Run and understand: `SELECT now();`
2. BASIC: Run and understand: `SELECT count(*) FROM orders;`
3. MEDIUM: Run and understand: `SELECT pg_postmaster_start_time();`
4. MEDIUM: Run and understand: `SELECT pg_create_restore_point('before_v2_deploy');`
5. MEDIUM: Run and understand: `SELECT timeline_id FROM pg_control_checkpoint();`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Continue to Class 123 for the next topic in this series.

---
*Thank you for learning with Real Knowledge!*
