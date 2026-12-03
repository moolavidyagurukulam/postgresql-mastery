# Class 50: Advanced Grouping: GROUPING SETS, ROLLUP, CUBE, and the FILTER Clause

**PostgreSQL Mastery** · Phase 4: Advanced SQL, Views, CTEs & Windows · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. Welcome to Phase 4, advanced SQL. We begin by supercharging GROUP BY. In the last class, GROUP BY gave us one total per group. But real reports also want subtotals and grand totals. Sales per region per category, plus a subtotal for each region, plus one grand total at the bottom, all in a single query. Today we master ROLLUP, CUBE, and GROUPING SETS, which build those subtotals automatically. And we learn the FILTER clause for conditional totals. This is how you build real spreadsheet-style reports straight from the database.

**Objectives:**

1. Subtotals + grand totals automatically
2. Pick exact groupings
3. Conditional totals with FILTER

## Key Definitions

- **Subtotal** — total for part of data (e.g. one region); grand total = everything.
- **NULL category** — region subtotal; both NULL = 22,500 grand total — 10 rows in 1 pass!
- **GROUPING(col)** — 1 means rolled up (subtotal); 0 means real row data.
- **Aggregate** — a value computed from many rows (SUM, COUNT, AVG...).
- **ROLLUP (a, b)** — detail rows + a subtotal per a + a grand total.
- **agg(...) FILTER (WHERE cond)** — aggregate only the rows matching cond.

## Bookshop Hierarchy, Cross-Grid & Custom List

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| ROLLUP = Bookshop Tree | Genre + Month → Genre Subtotal → Grand Total top-to-bottom. | `(a, b) ➜ (a) ➜ ()` |
| CUBE = All 2ⁿ Angles | Every combination: by Genre, by Month, both, and overall total. | `Cross-tab pivot power` |
| GROUPING SETS = Exact | Pick ONLY the exact subtotal slices your report needs — skip the rest. | `Zero wasted slices ✓` |

## Summary (Screenshot This!)

1. Subtotals & grand totals in one query
2. ROLLUP peels right to left + grand total
3. CUBE gives every combination (2^n)
4. GROUPING SETS picks exact breakdowns
5. NULL in rolled column = all values
6. GROUPING() = 1 subtotal, 0 real data
7. COALESCE gives friendly subtotal labels
8. FILTER (WHERE ...) = per-aggregate filter
9. FILTER is cleaner than SUM(CASE...)
10. ORDER BY ... NULLS LAST keeps totals tidy

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| Confusing real NULL data with a subtotal row | Use GROUPING(col) (=1 on subtotal) + COALESCE labels |
| Running CUBE across 5+ high-card columns | 2ⁿ explodes fast — list needed combinations via GROUPING SETS |
| Verbose SUM(CASE WHEN cond THEN 1 ELSE 0 END) | Use PG COUNT(*) FILTER (WHERE cond) — cleaner & faster |
| Subtotals sorting randomly into detail rows | Sort with ORDER BY GROUPING(col), col NULLS LAST ✓ |

## Practice Exercises

1. **BASIC:** Baseline plain GROUP BY region, category with SUM.
2. **BASIC:** Switch to ROLLUP (region, category) & spot subtotals + grand total.
3. **MEDIUM:** Run CUBE and find the extra category rows vs ROLLUP.
4. **MEDIUM:** Use GROUPING SETS for only category totals + grand total.
5. **MEDIUM:** Use GROUPING() to flag subtotal rows vs detail rows.
6. **MEDIUM:** Use COUNT(*) FILTER (WHERE status = ...) side by side.
7. **CHALLENGE:** Build a ROLLUP + COALESCE(..., 'Total') report.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class — **Class 51: Set Operations: UNION, UNION ALL, INTERSECT, and EXCEPT** — A join combines tables side by side, adding columns. Today we learn the opposite move, stacking the results of two queries on top of each other, adding rows.

---
*Thank you for learning with Real Knowledge!*
