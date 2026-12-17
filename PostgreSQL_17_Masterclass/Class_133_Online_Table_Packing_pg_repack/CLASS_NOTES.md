# Class 133: Online Table Packing with pg_repack

**PostgreSQL Mastery** · Phase 11 — Routine Maintenance · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. VACUUM FULL compacts a table but locks it exclusively — no reads, no writes until it finishes. For a 50 gigabyte table, that could mean hours of downtime. pg_repack does the same job — rewrites the table into a compact form — but with minimal locking. Reads and writes continue normally during the entire process. Only a brief lock at the very end, typically 2 to 5 seconds. pg_repack is the production standard for dealing with severe table bloat.

## Summary (Screenshot This!)

1. Step one — it creates a new empty table with the same structure
2. Step two — it creates a trigger on the original table to capture all changes — inserts, updates, deletes
3. Step three — it copies all live rows from the original to the new table
4. Step four — it replays the captured changes from the trigger onto the new table
5. Step five — it takes a brief exclusive lock, swaps the old and new tables, and drops the old one
6. The trigger ensures no data is lost during the copy
7. The table must have a primary key or a unique index with NOT NULL columns — pg_repack uses this to track rows
8. You need disk space roughly equal to the table size — the new copy exists alongside the old one temporarily
9. Long-running transactions can delay the final swap — monitor and cancel long transactions before running pg_repack

## Practice Exercises

1. BASIC: Run and understand: `CREATE EXTENSION pg_repack;`
2. BASIC: Run and understand: `SELECT pid, state, query, wait_event`
3. MEDIUM: Run and understand: `SELECT relname,`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we tackle the scariest topic in Postgres maintenance — transaction I-D wraparound

---
*Thank you for learning with Real Knowledge!*
