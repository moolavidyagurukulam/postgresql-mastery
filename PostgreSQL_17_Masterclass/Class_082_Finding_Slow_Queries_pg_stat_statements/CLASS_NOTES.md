# Class 82: Identifying Bottlenecks: pg_stat_statements and the Top-10 Slow Queries

**PostgreSQL Mastery** · Phase 6: Indexes, Query Planning & Performance Tuning · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. You have learned to build the right indexes and read execution plans. But in a real database, hundreds of different queries run every minute. Which ones are actually slowing everything down? You cannot EXPLAIN them one by one. You need PostgreSQL to measure every query for you and rank the worst. That is exactly what pg_stat_statements does — the most important monitoring tool in all of PostgreSQL performance.

**Objectives:**

1. Tracks EVERY query automatically
2. Normalization ($1 placeholders)
3. Measure → Diagnose → Fix loop

## Key Definitions

- **pg_stat_statements** — built-in extension recording calls, total/mean time & buffer I/O for every query.
- **Preloaded library** — a module loaded when the server starts (needs a restart).
- **Normalization** — group queries that differ only in their literal values.

## Silently Recording Every Metric Around the Clock

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Fitness Band = Always Recording | Tracks 8,000 steps & peak heart rate silently all day — zero guessing! | `Peak HR 3pm · 8k steps` |
| pg_stat_statements = DB Tracker | Records 40,000 calls, exact total ms & disk hits across EVERY normalized query! | `40K calls · 90s total ms` |

## Summary (Screenshot This!)

1. pg_stat_statements tracks all queries continuously
2. shared_preload_libraries + restart + CREATE EXTENSION
3. Normalization groups values via $1 placeholders
4. Sort total_exec_time (system) vs mean (per-call)
5. cache_hit_pct spots excessive disk I/O
6. Loop: Rank → EXPLAIN ANALYZE → Fix → Reset & Verify
7. Save the Top-10 bottleneck query forever!

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| CREATE EXTENSION pg_stat_statements fails | Missing Preload | Add to shared_preload_libraries + restart PostgreSQL once |
| Fast 0.1ms query crushing DB ignored | Mean-Only Sort | Sort by total_exec_time DESC (catches high-frequency loops) |
| Benchmark polluted by last week totals | No Reset | Call pg_stat_statements_reset() cleanly before measuring |
| Mixing stats from 5 databases together | Missing Filter | Filter by WHERE dbid = ... and tune top 2–3 culprits first |

## Practice Exercises

1. **BASIC:** Verify SHOW shared_preload_libraries; includes tracker
2. **BASIC:** Reset counters & run 5+ different queries
3. **MEDIUM:** Sort by total_exec_time DESC; inspect calls, total, mean
4. **MEDIUM:** Test normalization with 2 literal values → confirm calls=2 & $1
5. **MEDIUM:** Calculate cache_hit_pct & find worst disk reader
6. **HARD:** Run EXPLAIN (ANALYZE, BUFFERS) on #1 query & spot slow node
7. **CHALLENGE:** Apply fix → reset → re-run & verify speedup

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next phase, we tackle transactions, isolation levels, and locks — keeping data safe when many users hit the database at the same time.

---
*Thank you for learning with Real Knowledge!*
