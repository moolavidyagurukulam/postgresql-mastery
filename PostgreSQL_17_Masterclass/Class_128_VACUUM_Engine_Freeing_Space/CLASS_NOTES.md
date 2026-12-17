# Class 128: The VACUUM Engine — Freeing Space

**PostgreSQL Mastery** · Phase 11 — Routine Maintenance · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. In the previous class you learned that UPDATE and DELETE leave dead tuples on disk. Now you learn the cleanup crew — VACUUM. VACUUM scans the table, identifies dead tuples, and marks their space as reusable. It does this without locking the table, so reads and writes continue normally during VACUUM. It is the most important maintenance operation in Postgres.

## Summary (Screenshot This!)

1. How VACUUM works in three steps
2. Step one — scan the table page by page
3. For each page, identify dead tuples that no running transaction needs
4. Step two — remove dead tuples and update the free space map
5. The free space map tells Postgres which pages have room for new rows
6. Step three — update the visibility map
7. Pages where all tuples are visible to all transactions are marked as all-visible
8. Index-only scans skip these pages entirely
9. Throughout all three steps, the table is NOT locked

## Practice Exercises

1. BASIC: Run and understand: `SELECT n_dead_tup FROM pg_stat_user_tables`
2. BASIC: Run and understand: `SHOW autovacuum;`
3. MEDIUM: Run and understand: `SELECT relid::regclass AS table_name,`
4. MEDIUM: Run and understand: `CREATE TABLE vacuum_test AS`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Continue to Class 129 for the next topic in this series.

---
*Thank you for learning with Real Knowledge!*
