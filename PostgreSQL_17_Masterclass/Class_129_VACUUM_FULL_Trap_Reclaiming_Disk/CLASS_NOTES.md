# Class 129: VACUUM FULL — The Trap of Reclaiming Disk

**PostgreSQL Mastery** · Phase 11 — Routine Maintenance · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. Regular VACUUM marks space as reusable but does not shrink the table. After months of bloat, your table file might be ten gigabytes on disk but only contain one gigabyte of real data. VACUUM FULL rewrites the entire table into a new, compact file. The result is a perfectly packed table with zero wasted space. But it comes with a heavy price — an exclusive lock on the table. No reads, no writes, nothing can access the table during VACUUM FULL. Today you learn when to use it, when to avoid it, and what alternatives exist.

## Summary (Screenshot This!)

1. Step one — acquire an exclusive lock on the table
2. Step two — create a new, empty file
3. Step three — copy all live rows from the old file to the new file, compactly packed
4. Step four — rebuild all indexes on the table
5. Step five — replace the old file with the new file
6. The result is a perfectly packed table with no wasted space
7. But the duration is proportional to the table size — a 50 gigabyte table takes 30 to 60 minutes
8. And it needs double the disk space temporarily — the old file exists alongside the new file until the swap
9. pg_repack does the same thing as VACUUM FULL — it rewrites the table into a compact file

## Practice Exercises

1. BASIC: Run and understand: `CREATE EXTENSION IF NOT EXISTS pgstattuple;`
2. BASIC: Run and understand: `SELECT pg_size_pretty(`
3. MEDIUM: Run and understand: `CREATE EXTENSION pg_repack;`
4. MEDIUM: Run and understand: `SELECT pg_size_pretty(pg_total_relation_size('orders'));`
5. MEDIUM: Run and understand: `SELECT pid, state, query, wait_event_type`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we tune autovacuum — making the automatic cleaner fast enough to prevent bloat in the first place

---
*Thank you for learning with Real Knowledge!*
