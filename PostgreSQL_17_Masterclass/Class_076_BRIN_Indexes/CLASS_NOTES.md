# Class 76: BRIN Indexes: Billion-Row Time-Series on Minimal Disk

**PostgreSQL Mastery** · Phase 6: Indexes, Query Planning & Performance Tuning · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. Here is a number that will surprise you. On a table of two million rows, a B-tree index took forty-three megabytes. A BRIN index on the same column took just twenty-four kilobytes. Nearly two thousand times smaller. And it still speeds up the query. BRIN stands for Block Range Index, and it is the secret to indexing truly enormous tables on almost no disk. Let us see how it works.

**Objectives:**

1. 24 KB vs 43 MB (~1800× smaller!)
2. Min/Max per 128-page block range
3. Requires high correlation

## Key Definitions

- **BRIN (Block Range Index)** — stores tiny min/max summaries per group of pages instead of every row.
- **Block range** — a group of consecutive pages BRIN summarizes together.
- **Summary** — the min and max value stored for each block range.

## Physical Disk Order Is Everything for BRIN

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Ordered Inserts | Each 128-page range holds a narrow slice — reads 1 range out of 100! | `R1:[Jan1..5] R2:[Jan5..9] ✓` |
| Random Inserts | Every range spans Jan 1..Dec 31 — planner CANNOT skip ANY block range! | `Every range overlaps ❌` |

## Summary (Screenshot This!)

1. BRIN stores min/max per block range, not per row
2. 24 KB vs 43 MB on 2M rows (~1,800× smaller!)
3. Skips ranges outside query window
4. Needs physical order (correlation ≈ 1.0)
5. Random columns defeat BRIN (zero skipping)
6. New tail pages need VACUUM summarization
7. Default pages_per_range = 128 (~1 MB)
8. Next (Class 77): Partial & Expression Indexes

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| BRIN placed on a random/UUID column | No Order | Every range spans all values — check pg_stats.correlation first |
| Tail queries slow right after bulk INSERT | Unsummarized | Run VACUUM or brin_summarize_new_values() |
| Using BRIN for pinpoint WHERE id = 42 | Precision | BRIN scans ~128-page ranges — pick B-Tree for point lookups |
| Putting BRIN on small 50K-row tables | Tiny Table | Overhead makes saving pointless — B-Tree is faster & sharper |

## Practice Exercises

1. **BASIC:** Create time-ordered 1M-row events table
2. **BASIC:** Build BRIN & B-Tree on ts and compare pg_relation_size
3. **MEDIUM:** Drop B-Tree & verify narrow window uses BRIN in EXPLAIN
4. **MEDIUM:** Add random col + BRIN & compare pg_stats.correlation
5. **CHALLENGE:** Explain why chronological inserts keep BRIN tiny & sharp

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Next up: two clever ways to make any index smaller and sharper: partial indexes and expression indexes. See you there.

---
*Thank you for learning with Real Knowledge!*
