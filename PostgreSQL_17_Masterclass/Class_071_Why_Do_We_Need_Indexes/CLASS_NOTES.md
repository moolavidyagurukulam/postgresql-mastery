# Class 71: Why Do We Need Indexes? Sequential Scans vs Index Seeks

**PostgreSQL Mastery** · Phase 6: Indexes, Query Planning & Performance Tuning · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. In this class we answer the most important performance question in all of databases. When you search for one row in a table with half a million rows, how does PostgreSQL find it? Without the right tool, it reads every single row. With the right tool, it jumps straight there. That tool is called an index. Let us see it in action.

**Objectives:**

1. O(N) vs O(log N)
2. Cost drops 7821 → 8.44
3. Storage, writes & selectivity

## Key Definitions

- **Index** — sorted side structure with row pointers so PostgreSQL jumps to matches instead of reading all rows.
- **Pointer (TID)** — exact physical address (block, offset) of a tuple on disk.
- **Selectivity** — fraction matched by WHERE. Small slice (10%) → index wins; huge slice (90%) → scan wins.
- **Page** — an 8KB block on disk holding a batch of rows.
- **Pointer** — the exact location of a row, so PostgreSQL can fetch it directly.
- **EXPLAIN** — shows the PLAN PostgreSQL will use, with an estimated cost.

## Shuffled Phone Book vs Sorted With Letter Tabs

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Shuffled Book = Seq Scan | 1,000,000 random entries — must read ~500,000 lines on average for 1 lookup! | `O(N) linear check -- seconds per query!` |
| Letter Tabs = B-Tree Index | Flip straight to exact section & page → ~19 comparisons for 1M rows! | `O(log N) binary jump -- milliseconds ✓` |

## Summary (Screenshot This!)

1. No index → Seq Scan reads every row, O(N)
2. Index = sorted values + row pointers, O(log N)
3. Query cost plunged 7821 → 8.44 (~920× less work!)
4. Indexes use real disk (33MB table → 66MB total)
5. Each index adds 1 write per INSERT/UPDATE/DELETE
6. Selectivity: small slice → index; large → seq scan
7. ANALYZE keeps planner statistics fresh
8. Next (Class 72): B-Tree Indexes inside & out

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| Indexing every column 'to be safe' on Day 1 | Index only frequent WHERE / JOIN / ORDER BY columns (~33→66MB bloat avoided) |
| Thinking 'unused index = PostgreSQL bug' | Low selectivity (e.g. 90% match) makes Seq Scan genuinely faster |
| Loading 1M rows & wondering why plans stay bad | Stale planner histograms — run ANALYZE table; after bulk loads |
| Never auditing old indexes over months | Query pg_stat_user_indexes & drop zero-scan dead indexes |

## Practice Exercises

1. **BASIC:** Create products (100K rows via generate_series) & run ANALYZE
2. **BASIC:** EXPLAIN ANALYZE lookup by name before index (Seq Scan)
3. **MEDIUM:** Add idx_products_name, re-run EXPLAIN & compare costs
4. **MEDIUM:** Run EXPLAIN SELECT * FROM products; & explain why index is skipped
5. **CHALLENGE:** Compare pg_relation_size vs pg_indexes_size for storage overhead

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class we open up the B-tree index, the default type, and see exactly how it is structured inside and which queries it speeds up. See you there.

---
*Thank you for learning with Real Knowledge!*
