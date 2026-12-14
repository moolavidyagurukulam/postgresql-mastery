# Class 57: Materialized Views: Caching Expensive Computations for Real-Time Dashboards

**PostgreSQL Mastery** · Phase 4: Advanced SQL, Views, CTEs & Windows · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. A plain view always shows fresh data, but it pays a price, it re-runs its whole query every single time you read it. For a heavy report run thousands of times a day, that is painfully slow. Today we learn the fix, the materialized view. Unlike a plain view, a materialized view stores its results on disk, like a saved snapshot, so reading it is instant. The trade-off is that it can become stale, and must be refreshed, which we will explore in detail.

**Objectives:**

1. Store results on disk
2. Read instantly
3. Refresh to update

## Key Definitions

- **Materialized view** — a view whose query results are STORED on disk as a cached snapshot.
- **Plain view** — always fresh, recomputed every read (slow)
- **Stale** — showing older data because stored results have not been refreshed yet.
- **Snapshot** — frozen copy at build/refresh time. New base data does NOT appear until REFRESH.
- **REFRESH** — re-run the query and rewrite the stored results.

## Live Window vs Photograph

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Plain VIEW = Live Window | Always shows real-time data right now — but heavy scenes re-render on every look! | `Fresh · Slow on heavy joins` |
| Materialized VIEW = Photo | Instant to glance at anytime! Snap a fresh photo later via REFRESH. | `Fast reads · Periodic refresh ✓` |

## Summary (Screenshot This!)

1. Stores results on disk (plain view stores query)
2. Reads are instant — zero recomputation
3. Trade-off: stale until refreshed
4. REFRESH MATERIALIZED VIEW re-runs query
5. Uses real disk space for stored rows
6. Supports indexes (plain views cannot)
7. Great for heavy dashboards tolerating staleness
8. WITH NO DATA = define now, populate later
9. Not writable directly — edit base tables
10. Remove via DROP MATERIALIZED VIEW

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| Matview keeps showing old numbers after base table writes | Snapshots never auto-update — schedule REFRESH MATERIALIZED VIEW |
| Uses significant disk unlike a normal VIEW | Matviews physically store rows + indexes — size disk accordingly |
| ERROR: has not been populated on SELECT | Created WITH NO DATA — run initial REFRESH first |
| Filtered queries on a matview still do slow Seq Scans | Add indexes directly on the matview (CREATE INDEX ON mv(col)) |
| DROP VIEW mv fails with 'is not a view' | Include full keyword: DROP MATERIALIZED VIEW mv; |

## Practice Exercises

1. **BASIC:** CREATE MATERIALIZED VIEW for sales totals per region
2. **BASIC:** SELECT from it and confirm stored results
3. **MEDIUM:** Insert into base table; confirm matview still shows old data
4. **MEDIUM:** Run REFRESH MATERIALIZED VIEW and see new row appear
5. **MEDIUM:** Inspect initial population state right after creation
6. **MEDIUM:** Add a UNIQUE INDEX preparing for concurrent refresh
7. **CHALLENGE:** Compare EXPLAIN ANALYZE: plain view vs materialized view

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we learn the cure, refreshing concurrently, which rebuilds the data without blocking readers, and the one requirement it needs to work. I will see you in the next class, Refreshing Materialized Views.

---
*Thank you for learning with Real Knowledge!*
