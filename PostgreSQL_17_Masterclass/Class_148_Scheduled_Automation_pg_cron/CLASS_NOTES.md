# Class 148: Scheduled Automation with pg_cron

**PostgreSQL Mastery** · Phase 13 — Extensions & Ecosystem · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. Every production database needs scheduled maintenance — VACUUM ANALYZE nightly, delete old log entries weekly, refresh materialized views hourly. Traditionally, you use O-S-level cron. pg_cron brings scheduling inside the database. Write cron jobs as SQL. No shell scripts. No file permissions. Everything visible in one place. Today you learn to automate maintenance with pg_cron.

## Summary (Screenshot This!)

1. Nightly at 2 A-M: VACUUM ANALYZE the entire database
2. Hourly: refresh materialized views
3. Weekly Sunday 3 A-M: delete old data, REINDEX CONCURRENTLY
4. Monthly first day 4 A-M: p-g stat statements reset to start fresh statistics
5. Every 5 minutes: check for stuck queries and terminate them
6. pg_cron: jobs are SQL, visible in the database, run as a database user
7. O-S cron: runs shell scripts, can do non-database tasks, requires shell access
8. Use pg_cron for all database maintenance
9. Use O-S cron for tasks that need the filesystem — like pgBadger reports or backup scripts that call pg_dump

## Practice Exercises

1. BASIC: Run and understand: `ALTER SYSTEM SET`
2. BASIC: Run and understand: `SELECT jobid, jobname, schedule, command`
3. MEDIUM: Run and understand: `SELECT cron.schedule(`
4. MEDIUM: Run and understand: `SELECT jobid, jobname, status, return_message,`
5. MEDIUM: Run and understand: `SELECT cron.schedule('nightly-vacuum', '0 2 * * *', 'VACUUM `

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we dive deeper into pgcrypto — hashing, encryption, and secure random generation inside the database

---
*Thank you for learning with Real Knowledge!*
