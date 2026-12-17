# Class 160: Incident — Accidental DROP TABLE & PITR Recovery

**PostgreSQL Mastery** · Phase 14 — Capstone Projects & Graduation · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. Someone runs DROP TABLE orders on production. The table is gone. 2 million rows. Gone. No confirmation dialog. No undo button. Just gone. This is every DBA's nightmare. But if you have Point-in-Time Recovery set up — PITR — you can get it back. Today you learn how PITR works, how to recover a dropped table, and how to protect yourself before disaster strikes.

## Summary (Screenshot This!)

1. A base backup is a complete copy of the data directory at a specific moment
2. WAL archiving continuously saves every change that happens after
3. To recover, you restore the base backup, then replay WAL files up to the moment before the disaster
4. The result is an exact copy of the database as it was at that moment
5. This way production keeps running and you only add back the missing table
6. First — automated daily base backups with pg_basebackup
7. Second — continuous WAL archiving with archive mode on
8. Third — test your recovery procedure monthly
9. A backup you have never tested is not a backup

## Practice Exercises

1. BASIC: Run and understand: `SELECT * FROM pg_stat_archiver;`
2. BASIC: Run and understand: `SELECT count(*) FROM orders;`
3. MEDIUM: Run and understand: `CREATE TABLE`
4. MEDIUM: Run and understand: `CREATE OR REPLACE FUNCTION prevent_drop()`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Continue to Class 161 for the next topic in this series.

---
*Thank you for learning with Real Knowledge!*
