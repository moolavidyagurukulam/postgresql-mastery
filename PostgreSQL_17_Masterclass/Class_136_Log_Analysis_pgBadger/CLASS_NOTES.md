# Class 136: Log Analysis with pgBadger

**PostgreSQL Mastery** · Phase 11 — Routine Maintenance · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. Postgres logs contain a treasure of information. Every slow query, every error, every connection, every lock wait is recorded. But reading raw log files is painful — thousands of lines, mixed formats, hard to spot patterns. pgBadger is a tool that reads your Postgres logs and generates beautiful H-T-M-L reports. Slow queries ranked by time. Error frequency charts. Connection patterns over the day. All in one report you can open in a browser.

## Summary (Screenshot This!)

1. The overview shows total queries, errors, and connections over time
2. The queries section ranks slow queries by total time, mean time, and call count
3. The most time-consuming queries section shows which queries are using the most database time overall
4. The errors section shows error frequency and types
5. The sessions section shows connection patterns — when users connect, how long they stay
6. The checkpoints section shows checkpoint frequency and duration
7. Each section has charts you can zoom into
8. Set up a cron job to run pgBadger every night
9. Use incremental mode so each day's report adds to a web-accessible directory

## Practice Exercises

1. BASIC: Run and understand: `ALTER SYSTEM SET log_destination = 'stderr';`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Continue to Class 137 for the next topic in this series.

---
*Thank you for learning with Real Knowledge!*
