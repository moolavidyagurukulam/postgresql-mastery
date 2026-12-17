# Class 131: Optimizer Statistics & ANALYZE

**PostgreSQL Mastery** · Phase 11 — Routine Maintenance · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. When you run a query, Postgres does not just execute it blindly. The query planner first decides the best way to run it. Should it use an index or scan the whole table? Which join strategy is fastest? These decisions are based on statistics about your data — how many rows the table has, what values are common, how spread out the data is. If the statistics are wrong, the planner makes bad decisions and your query is slow. The ANALYZE command updates these statistics.

## Summary (Screenshot This!)

1. The planner uses these to estimate how many rows a WHERE clause will return
2. If the estimate is wrong, the plan is wrong
3. How to diagnose stale statistics
4. Run EXPLAIN ANALYZE on a slow query
5. Compare the estimated rows to the actual rows
6. If the planner estimated 10 rows but the actual count was 100,000, the statistics are stale or the target is too low
7. Run ANALYZE on the table and try the query again
8. If the estimates improve but are still off, increase the statistics target for the specific columns in the WHERE clause
9. Extended statistics for correlated columns

## Practice Exercises

1. BASIC: Run and understand: `ANALYZE orders;`
2. BASIC: Run and understand: `SELECT attname, n_distinct,`
3. MEDIUM: Run and understand: `SHOW default_statistics_target;`
4. MEDIUM: Run and understand: `EXPLAIN ANALYZE SELECT * FROM orders WHERE status = 'pending`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we learn index maintenance — REINDEX, detecting index bloat, and REINDEX CONCURRENTLY for zero-downtime rebuilds

---
*Thank you for learning with Real Knowledge!*
