# Class 80: Reading Execution Plans: EXPLAIN and EXPLAIN (ANALYZE, BUFFERS) Decoded

**PostgreSQL Mastery** · Phase 6: Indexes, Query Planning & Performance Tuning · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This class teaches you the single most valuable skill for fixing slow queries — reading execution plans. When a query is slow, you do not guess. You ask PostgreSQL to show its plan — the exact steps it will take — and you read it like a detective. You will learn what EXPLAIN and EXPLAIN ANALYZE show, how to read a plan from the inside out, what the numbers mean, and how BUFFERS reveals the real disk and memory work behind a query.

**Objectives:**

1. Estimate vs Reality
2. Read inside-out (bottom-up)
3. BUFFERS hit vs disk read

## Key Definitions

- **Buffer** — one 8KB page. hit=1470 from RAM (fast) · read=10 from disk (80 KB read).
- **Execution plan** — the exact steps PostgreSQL will take to run your query.
- **Planner** — the part of PostgreSQL that picks the cheapest plan using statistics.
- **cost** — estimated effort in PostgreSQL units, for comparing plans.

## Asking Directions (EXPLAIN) vs Actually Driving (ANALYZE)

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| EXPLAIN = Route Preview | Prints planned path + estimated cost ("20 min, 15 km") — does NOT run SQL! | `EXPLAIN SELECT ...; -- instant estimate only` |
| EXPLAIN ANALYZE = Drive It | Actually executes SQL and prints ground truth (actual ms, rows, loops & RAM/disk)! | `EXPLAIN (ANALYZE, BUFFERS) -- true runtime stats ✓` |

## Summary (Screenshot This!)

1. EXPLAIN estimates · ANALYZE executes & measures
2. Read inside-out: deepest indented leaves run first
3. cost = arbitrary effort units, NOT ms
4. est=1 vs actual=200 → stale stats → run ANALYZE
5. Multiply actual time × loops for real cost
6. BUFFERS reveals 8KB RAM hits vs disk reads
7. Always wrap write ANALYZE in BEGIN...ROLLBACK
8. Next (Class 81): Nested Loop, Hash & Merge Joins

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| cost=0.42..8.44 rows=1 | Cost Units | cost is work units (NOT ms!) — run ANALYZE for timing |
| estimated=1 vs actual=200 (200x off) | Stale Stats | Planner picks wrong join/index → run ANALYZE table; |
| EXPLAIN ANALYZE DELETE FROM people; | Data Mutated! | Writes actually execute — ALWAYS wrap inside BEGIN ... ROLLBACK |
| Reading plan top-down from Limit | Read Order | Read bottom-up from deepest leaf; check Rows Removed by Filter |

## Practice Exercises

1. **BASIC:** Plain EXPLAIN: read scan type, cost, rows & width
2. **BASIC:** EXPLAIN ANALYZE: compare estimated vs actual rows
3. **MEDIUM:** Add BUFFERS: inspect shared hit vs read
4. **MEDIUM:** Turn a big Seq Scan into an Index Scan & check new cost
5. **MEDIUM:** Read a JOIN plan inside-out & identify slowest node
6. **HARD:** BEGIN; EXPLAIN ANALYZE DELETE; ROLLBACK; safely
7. **CHALLENGE:** Paste FORMAT JSON output into explain.dalibo.com visualizer

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we learn about join strategies — Nested Loop, Hash Join, and Merge Join — why PostgreSQL picks one over another and which is right for your data.

---
*Thank you for learning with Real Knowledge!*
