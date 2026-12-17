# Class 130: Tuning Autovacuum for Production

**PostgreSQL Mastery** · Phase 11 — Routine Maintenance · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. Autovacuum is the automatic cleaner that runs VACUUM in the background. But the default settings are designed for small databases. If you are running a production database with millions of rows, the defaults are too conservative. Autovacuum triggers too late, runs too slowly, and falls behind. Today you learn how to tune autovacuum so it keeps your tables clean and your database fast.

## Summary (Screenshot This!)

1. Autovacuum runs VACUUM when: n dead tuples is greater than autovacuum vacuum threshold plus autovacuum vacuum scale factor times the row count
2. Defaults: threshold equals 50, scale factor equals 0.2
3. For a 1,000 row table, that is 50 plus 200 equals 250 dead tuples
4. For a 50 million row table, that is 50 plus 10 million equals 10 million dead tuples
5. Same formula, very different behavior
6. For ANALYZE: autovacuum analyze threshold plus autovacuum analyze scale factor times the row count
7. Defaults: 50 plus 0.1 times row count
8. Autovacuum does not run at full speed — it throttles itself to avoid overwhelming the I-O system
9. After doing a certain amount of work measured in cost units, it sleeps for autovacuum vacuum cost delay milliseconds

## Practice Exercises

1. BASIC: Run and understand: `SELECT name, setting, short_desc`
2. BASIC: Run and understand: `ALTER TABLE orders SET (`
3. MEDIUM: Run and understand: `SELECT pid, datname, relid::regclass AS table_name,`
4. MEDIUM: Run and understand: `SELECT relname, n_live_tup, n_dead_tup,`
5. MEDIUM: Run and understand: `SELECT relname, n_dead_tup, n_ins_since_vacuum,`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Continue to Class 131 for the next topic in this series.

---
*Thank you for learning with Real Knowledge!*
