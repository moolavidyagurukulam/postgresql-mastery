# Class 125: Disaster Recovery Drills

**PostgreSQL Mastery** · Phase 10 — Backup, Restore & Disaster Recovery · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. You have backups. You have WAL archiving. You have pgBackRest configured. But here is the uncomfortable question — have you ever actually restored from them? A backup you have never tested is not a backup, it is a hope. Today we practice disaster recovery drills. We simulate real disasters — a crashed server, a corrupted data directory, an accidental DROP DATABASE — and recover from them under time pressure. This is the class that turns your backup knowledge into muscle memory.

## Summary (Screenshot This!)

1. Five types of DR drills, ordered by difficulty
2. Drill one — backup verification
3. Restore a backup to a test database and verify the data
4. Restore the entire database from scratch to a clean server
5. Simulate a data corruption, then recover to the second before it happened
6. Restore from your cloud backup repository
7. Measure how long the download takes
8. Drill five — full disaster simulation
9. Destroy the test environment completely, then recover everything from scratch using only your runbook

## Practice Exercises

1. BASIC: Run and understand: `CREATE DATABASE dr_test;`
2. BASIC: Run and understand: `SELECT now();`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we learn backup validation and checksums — detecting data corruption before it becomes a disaster

---
*Thank you for learning with Real Knowledge!*
