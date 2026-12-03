# Class 49: Aggregating Data: COUNT, SUM, AVG, MIN, MAX, GROUP BY, and HAVING

**PostgreSQL Mastery** · Phase 3: Basic & Intermediate SQL Queries · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. So far our queries returned individual rows. Today we learn to summarize them, turning many rows into a single meaningful number. This is called aggregation. We will master the five core aggregate functions, COUNT, SUM, AVG, MIN, and MAX. Then we will slice our data into groups with GROUP BY, to get one summary per customer or per category. And finally we will filter those groups with HAVING. This is the foundation of every report and dashboard you will ever build.

**Objectives:**

1. Summarize with aggregates
2. One result per GROUP BY
3. Filter groups with HAVING

## Key Definitions

- **Aggregation** — collapsing many rows into a single meaningful summary value.
- **Aggregate function** — a function that computes one value from many rows (COUNT, SUM, ...).
- **GROUP BY** — split rows into buckets by a column, then aggregate ONCE per bucket.
- **HAVING** — a WHERE clause for groups; it can test aggregates like SUM.

## Filter Fruit → Pack Baskets → Inspect Baskets

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| 1. WHERE (Row Level) | Toss bruised fruit BEFORE packing baskets — happens first. | `WHERE status = 'paid'` |
| 2. GROUP BY (Buckets) | Sort fruit into Apples / Mangoes baskets & weigh each basket. | `GROUP BY city` |
| 3. HAVING (Group Level) | Keep ONLY baskets weighing over 10 kg AFTER counting. | `HAVING SUM(total) > 500 ✓` |

## Summary (Screenshot This!)

1. Aggregation collapses many rows into 1 summary
2. Core 5: COUNT, SUM, AVG, MIN, MAX
3. COUNT(*) vs COUNT(col) vs DISTINCT
4. GROUP BY runs aggregates once per bucket
5. Golden rule: SELECT col must be agg or grouped
6. HAVING after group; WHERE before group
7. Order: FROM→WHERE→GROUP→Agg→HAVING→ORDER
8. Wrap LEFT JOIN totals with COALESCE
9. STRING_AGG merges text rows into 1 line
10. Next (Phase 4): ROLLUP, CUBE & GROUPING SETS

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| column "c.name" must appear in the GROUP BY clause | Un-grouped Col | Every non-aggregated SELECT column must appear in GROUP BY |
| aggregate functions are not allowed in WHERE | Stage Mismatch | Move SUM/COUNT conditions into HAVING after grouping |
| COUNT(email) vs COUNT(*) mismatch | NULL Skip | COUNT(col) skips NULLs; COUNT(*) counts every row |
| NULL total on zero-order LEFT JOIN | Report Gap | Wrap outer-joined aggregates in COALESCE(SUM(o.amt), 0) |

## Practice Exercises

1. **BASIC:** Five aggregates (COUNT, SUM, AVG, MIN, MAX) on orders.
2. **BASIC:** LEFT JOIN + GROUP BY for per-customer orders & totals.
3. **MEDIUM:** Rank customers via ORDER BY total DESC.
4. **MEDIUM:** Use HAVING COUNT(...) > 1 for repeat buyers.
5. **MEDIUM:** GROUP BY two columns (customer & status) for sub-groups.
6. **HARD:** Combine WHERE and HAVING in the same query.
7. **CHALLENGE:** Find customer with highest average order using GROUP BY + HAVING + ORDER BY.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class — **Class 50: Advanced Grouping: GROUPING SETS, ROLLUP, CUBE, and the FILTER Clause** — Welcome to Phase 4, advanced SQL. We begin by supercharging GROUP BY.

---
*Thank you for learning with Real Knowledge!*
