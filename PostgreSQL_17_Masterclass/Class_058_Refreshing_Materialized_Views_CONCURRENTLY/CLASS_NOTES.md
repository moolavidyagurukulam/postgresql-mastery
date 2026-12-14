# Class 58: Refreshing Materialized Views: Full Lock vs REFRESH ... CONCURRENTLY

**PostgreSQL Mastery** · Phase 4: Advanced SQL, Views, CTEs & Windows · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. In the last class, we cached an expensive query in a materialized view and kept it current with REFRESH. But there is a hidden problem. A normal refresh locks the whole materialized view while it rebuilds, so anyone trying to read it during that time is blocked, your dashboard freezes. Today we master the cure, REFRESH CONCURRENTLY, which rebuilds the data without blocking readers, plus the one requirement it needs, and how to schedule refreshes automatically.

**Objectives:**

1. Why full REFRESH blocks readers
2. CONCURRENTLY = zero reader block
3. The UNIQUE INDEX requirement

## Key Definitions

- **Lock** — temporary hold preventing other sessions from accessing an object simultaneously.
- **Downtime** — the freeze window when an exclusive lock blocks every dashboard reader.
- **Unique index** — the label on each photo so PostgreSQL knows which parts changed.
- **pg_cron** — PostgreSQL extension that runs scheduled SQL jobs directly inside PostgreSQL.
- **Small/off-peak** — Full. Busy/always-on = Concurrent (slight extra cost is worth zero downtime).
- **CONCURRENTLY** — refresh without blocking readers (needs a unique index).

## Closing the Gallery vs Swapping on a Second Wall

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Plain REFRESH = Doors Locked | Closes gallery & clears wall while printing the new photo — visitors locked out! | `Readers stall completely ❌` |
| CONCURRENTLY = Second Wall | Visitors admire old photo uninterrupted while new copy diffs & swaps live! | `Zero downtime ✓` |

## Summary (Screenshot This!)

1. Matviews never refresh themselves — you trigger them
2. Plain REFRESH rebuilds all & blocks readers
3. CONCURRENTLY rebuilds WITHOUT blocking readers
4. CONCURRENTLY requires a UNIQUE INDEX
5. Unique index lets PostgreSQL diff old vs new rows
6. Schedule via cron, pg_cron, or app triggers
7. Full = small/off-peak; Concurrent = busy dashboards
8. Run REFRESH standalone (not long transactions)
9. pg_matviews shows populated status
10. Pattern: Matview + Unique Index + Scheduled Concurrent

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| cannot refresh materialized view concurrently | No Unique Index | Add unconditional CREATE UNIQUE INDEX matching group keys |
| Dashboard freezes every 10 minutes | Plain Lock | Switch scheduled command to REFRESH ... CONCURRENTLY |
| Cached metrics stay stale indefinitely | No Schedule | Schedule via pg_cron, OS cron, or post-ETL hook |
| Readers wait behind long BEGIN wrapper | Long Txn | Run REFRESH standalone outside multi-step blocks |

## Practice Exercises

1. **BASIC:** Create matview over grouped data & run plain REFRESH
2. **BASIC:** Insert base rows, full refresh, confirm totals update
3. **MEDIUM:** Try CONCURRENTLY without index & read the hint
4. **MEDIUM:** Create UNIQUE INDEX, then run CONCURRENTLY
5. **MEDIUM:** Time both refresh methods with EXPLAIN ANALYZE
6. **MEDIUM:** Drop the unique index & observe CONCURRENTLY fail again
7. **CHALLENGE:** Prove concurrent readers keep seeing old data during refresh

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we introduce them gently, learning the OVER clause and PARTITION BY, which let you run calculations across related rows while still keeping every individual row in the output. I will see you in the next class, Introduction to Window Functions.

---
*Thank you for learning with Real Knowledge!*
