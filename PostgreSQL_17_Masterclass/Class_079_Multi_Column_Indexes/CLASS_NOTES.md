# Class 79: Multi-Column Indexes: Column Ordering and the Leftmost Prefix Law

**PostgreSQL Mastery** · Phase 6: Indexes, Query Planning & Performance Tuning · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass. Here is a mistake that bites almost every developer at least once. You create an index on two columns, you run a query, and the index is ignored — even though both columns are right there in the index. The reason is a rule called the leftmost prefix law, and it is one of the most important ideas in all of indexing. Today you learn how a multi-column index is really organized inside, why the order of columns changes everything, the equality-before-range rule, how to spot redundant indexes, and how to order columns so your index actually gets used.

**Objectives:**

1. Leftmost prefix law
2. Equality before range
3. Spotting redundant indexes

## Key Definitions

- **Composite index** — one index on (col1, col2…) sorted dictionary-style by col1 first, then col2.
- **Leftmost prefix** — contiguous run of index columns starting strictly from column #1.
- **Multi-column (composite) index** — one index on two or more columns together.

## Summary (Screenshot This!)

1. Composite sorts dictionary-style (col1, then col2)
2. Leftmost prefix: seek left-anchored, no gaps
3. Leading col cost 6 vs skipped cost 2,236 (370×!)
4. Equality before range saved 40% (347 vs 491)
5. (A,B) covers (A) — drop redundant (A)
6. (A,B) cannot help (B) alone
7. Design around actual query patterns + verify
8. Next (Class 80): EXPLAIN & BUFFERS

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| 1. Filtering 2nd column alone:Hits Cost 2,236 vs Cost 6 (full index scan!) | Put always-filtered column FIRST (leftmost prefix) |
| 2. Putting range col before equality:(created_at, status) runs 40% costlier | Order strictly: Equality (=) → Range → ORDER BY |
| 3. Keeping standalone (A) beside (A,B):Doubles write overhead & wastes RAM/disk | Drop redundant single-column leading index (A) |
| 4. Indexing every random combo:Slows every INSERT/UPDATE/DELETE unnecessarily | Design minimal indexes targeting hot real queries |

## Practice Exercises

1. **BASIC:** Query leading col last_name on composite index (low cost)
2. **BASIC:** Query first_name alone & see the 370× jump
3. **MEDIUM:** Query both columns together (pinpoint cost ~8)
4. **MEDIUM:** Compare equality-first (status, created_at) vs reversed
5. **HARD:** Identify redundant single-column indexes on leading prefixes
6. **HARD:** Match ORDER BY to composite & verify no Sort node
7. **CHALLENGE:** Explain Leftmost Prefix + Equality-before-Range using phone book analogy

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class — **Class 80: Reading Execution Plans: EXPLAIN and EXPLAIN (ANALYZE, BUFFERS) Decoded** — This class teaches you the single most valuable skill for fixing slow queries — reading execution plans. When a query is slow, you do not guess.

---
*Thank you for learning with Real Knowledge!*
