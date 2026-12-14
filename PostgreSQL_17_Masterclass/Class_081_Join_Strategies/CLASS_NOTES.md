# Class 81: Join Strategies: Nested Loop, Hash Join, and Merge Join

**PostgreSQL Mastery** · Phase 6: Indexes, Query Planning & Performance Tuning · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. When you join two tables, PostgreSQL has to physically match rows from one with rows from the other. There is no single way to do that — there are three, and PostgreSQL picks the one it thinks is cheapest for your data. They are the Nested Loop, the Hash Join, and the Merge Join. Today you learn how each one works in plain words, when each is the right choice, and how to recognize them in an execution plan.

**Objectives:**

1. Nested Loop (tiny outer)
2. Hash Join (two big tables)
3. Merge Join (pre-sorted zipper)

## Key Definitions

- **Join strategy** — physical algorithm PostgreSQL picks to match rows across joined tables.
- **work_mem** — per-operation RAM budget; exceeding it spills Batches to temp disk.
- **Hash table** — value-to-bucket map built in memory for fast matching.

## Pairing Socks From Two Baskets — Three Strategies

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| 1. Nested Loop | Pick 1 sock from A → check indexed B. 2 socks = instant! 100K socks = slow. | `10 loops × 0.001ms = 0.12 ms total ✓` |
| 2. Hash Join | Dump smaller basket into RAM hash buckets → scan bigger basket once! | `200K × 200K pass once = 154 ms ✓` |
| 3. Merge Join | Both baskets pre-sorted by B-Tree → walk cleanly together like a zipper! | `Index Only A + B -- zero Sort node ✓` |

## Summary (Screenshot This!)

1. Nested Loop: small outer + indexed inner (10 rows → 0.12ms; 200 → 117ms)
2. Hash Join: two large tables, 1 pass each (Batches=1 ideal)
3. Merge Join: two pre-sorted streams zippered together
4. Batches > 1 means hash disk spill → increase work_mem
5. Keep join FKs indexed & stats fresh via ANALYZE

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| "Nested Loop is always slow" | Myth | With tiny outer + indexed inner, Nested Loop takes 0.035 ms! |
| Hash Join Batches: 2..8 | Disk Spill | Hash spilled to temp files → raise work_mem carefully |
| Wrong join picked (est=1, actual=50k) | Stale Stats | Planner uses stale row counts → run ANALYZE table; |
| Unindexed FK column on huge table | Seq Scan Loop | Index FK columns; never ship enable_hashjoin=off to prod |

## Practice Exercises

1. **BASIC:** Join with 1-row WHERE → confirm Nested Loop
2. **BASIC:** Remove WHERE → confirm Hash Join & note Batches
3. **MEDIUM:** If Batches > 1, test SET work_mem='16MB' then RESET
4. **MEDIUM:** Force Merge Join temporarily & spot Sort nodes, then RESET
5. **MEDIUM:** Compute actual time × loops on Nested Loop
6. **HARD:** Compare 1-row Nested Loop vs full Hash Join execution time
7. **CHALLENGE:** Run ANALYZE & see how estimated join rows update

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we learn about pg_stat_statements — the tool that automatically tracks every query your database runs and ranks the slowest ones for you.

---
*Thank you for learning with Real Knowledge!*
