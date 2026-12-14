# Class 78: Covering Indexes (INCLUDE): Answering a Query from the Index Alone

**PostgreSQL Mastery** · Phase 6: Indexes, Query Planning & Performance Tuning · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass. In this class, we learn a powerful trick — the covering index. Remember when PostgreSQL does an index-only scan and never touches the table? Today you learn how to make that happen on purpose, for any query you want. The secret is the INCLUDE clause, which lets you tuck extra columns inside the index so the index holds everything the query needs. We will build one live, prove zero table visits with EXPLAIN, compare sizes, understand why INCLUDE columns are not searchable, and learn when this is worth the trade-off.

**Objectives:**

1. INCLUDE payload columns
2. Zero table visits proof
3. KEY vs INCLUDE & sizing

## Key Definitions

- **Covering index** — an index carrying extra INCLUDE payload columns so PostgreSQL never visits the heap.
- **Heap visit** — one extra jump from an index leaf back to the table heap page.
- **Heap** — the table itself; an index-only scan avoids reading it.
- **INCLUDE** — carry extra columns in the index as payload, only to be returned.

## Page Number List vs Index With Inline Summaries

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Regular Index = Page List | Lists page numbers (p.12, 45, 91) — you still flip to every page to read its text. | `database → pages 12, 45, 91 -- must visit pages!` |
| Covering = Inline Summary | Stores summary right beside the term — answered straight off the index page! | `database → p.12 (col1, col2) -- zero page flips ✓` |

## Summary (Screenshot This!)

1. Covering index holds all columns a query needs
2. Add returned columns via INCLUDE (...)
3. KEY = searchable · INCLUDE = returned payload
4. Heap Fetches: 0 = zero heap page trips
5. 6× larger than plain index — pick columns carefully
6. VACUUM keeps visibility map fresh
7. INCLUDE + WHERE = partial covering powerhouse
8. Next (Class 79): Multi-Column Indexes & Leftmost Law

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| Filter: (name = ?) — not in Index Cond! | INCLUDE Trap | Move filtered/sorted columns into leading KEY tuple |
| Covering index swells 6x–15x larger | Bloated Leaf | Only INCLUDE 2–4 small columns returned by hot endpoints |
| Index Only Scan shows Heap Fetches: 520 | Stale VM | Run VACUUM ANALYZE table; so Visibility Map marks all-visible |
| Adding INCLUDE to rare monthly report | Write Tax | Reserve covering indexes strictly for high-frequency hot queries |

## Practice Exercises

1. **BASIC:** Create emp(dept) INCLUDE (name, salary) + VACUUM ANALYZE
2. **BASIC:** Confirm Index Only Scan + Heap Fetches: 0
3. **MEDIUM:** Drop covering index → confirm fallback to Bitmap Heap Scan
4. **MEDIUM:** Query WHERE dept=99 AND name=? → confirm INCLUDE not searchable
5. **MEDIUM:** Compare sizes with pg_relation_size
6. **HARD:** Build a Partial + Covering index & verify with EXPLAIN
7. **CHALLENGE:** Explain KEY vs INCLUDE & when covering isn't worth the cost

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class — **Class 79: Multi-Column Indexes: Column Ordering and the Leftmost Prefix Law** — Here is a mistake that bites almost every developer at least once. You create an index on two columns, you run a query, and the index is ignored — even though both columns are right there in the index.

---
*Thank you for learning with Real Knowledge!*
