# Class 135: System Health — pg_stat_activity

**PostgreSQL Mastery** · Phase 11 — Routine Maintenance · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. When your database feels slow, the first place to look is p-g stat activity. It is the dashboard of everything happening inside Postgres right now. Every connection, every running query, every waiting lock, every idle session. Today you learn to read p-g stat activity like a DBA — find the problem and fix it. This is the most important troubleshooting view in Postgres.

## Summary (Screenshot This!)

1. p-g stat user tables — table-level statistics, dead tuples, last vacuum
2. p-g stat user indexes — index usage statistics
3. p-g stat database — database-wide statistics, commits, rollbacks, blocks read
4. p-g stat bgwriter — background writer and checkpoint stats
5. p-g stat statements — query performance statistics, requires the extension
6. p-g stat progress vacuum — live progress of running VACUUM
7. Together with p-g stat activity, these views give you complete visibility into your database
8. Database slow? Check p-g stat activity
9. Many queries in active state with Lock wait? Find the blocker and cancel or terminate it

## Practice Exercises

1. BASIC: Run and understand: `SELECT pid, datname, usename, state,`
2. BASIC: Run and understand: `SELECT pid, usename, state,`
3. MEDIUM: Run and understand: `SELECT pid, usename,`
4. MEDIUM: Run and understand: `SELECT pg_cancel_backend(12347);`
5. MEDIUM: Run and understand: `SELECT state, count(*)`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Continue to Class 136 for the next topic in this series.

---
*Thank you for learning with Real Knowledge!*
