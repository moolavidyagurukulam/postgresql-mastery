# Class 59: Introduction to Window Functions: The OVER() Clause and PARTITION BY

**PostgreSQL Mastery** · Phase 4: Advanced SQL, Views, CTEs & Windows · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. Today we meet one of the most loved features in all of SQL, window functions. A normal aggregate like SUM or AVG takes many rows and crushes them down into one single result. A window function does the exact same math, but it keeps every single row, and it places that result as a new column beside each row. So you can show, on the same line, an employee's salary and their department average. Plain GROUP BY simply cannot do that. Let us start gently with the two building blocks, the OVER clause and PARTITION BY.

**Objectives:**

1. Aggregate & keep every row
2. OVER() defines the window
3. PARTITION BY per-group calcs

## Key Definitions

- **Window function** — calculation across a set of rows that keeps every row (adds a new column).
- **Window** — the set of rows a window function looks at for each row.
- **PARTITION BY** — the window version of GROUP BY — groups the math without collapsing rows.
- **Any aggregate + OVER()** — a window function that preserves every row.
- **OVER()** — the clause that defines the window; empty () means all rows.

## GROUP BY Collapses · Window Functions Keep

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| GROUP BY Funnels | 6 detail rows merge down into 2 group summary lines — individual records vanish. | `6 rows → 2 summary rows` |
| Window PARTITION BY | All 6 rows stay intact with per-group summaries attached right beside each row! | `6 rows → 6 rows + summary ✓` |

## Summary (Screenshot This!)

1. Window function calculates across rows & keeps every row
2. Add OVER after a function to turn it into a window
3. OVER () = window covers the entire result set
4. PARTITION BY splits rows & restarts per group
5. Rows are NOT collapsed (unlike GROUP BY)
6. SUM, AVG, COUNT, MIN, MAX all work with OVER
7. Cannot filter in WHERE → wrap inside a CTE
8. Next (Class 60): ROW_NUMBER, RANK, DENSE_RANK & NTILE

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| WHERE avg(salary) OVER (...) > 70000 errors out | Windows run AFTER WHERE — compute inside a CTE, then filter outer WHERE |
| OVER () returns grand average instead of dept average | Empty parens cover all rows — add PARTITION BY dept |
| Surprised all detail rows stay visible in the output | Expected! Pick GROUP BY only when collapsing rows |
| Assuming PARTITION BY sorts final output rows | Partitions group math only — add outer ORDER BY at end |

## Practice Exercises

1. **BASIC:** Select every employee with avg(salary) OVER () beside each row
2. **BASIC:** Change it to per-department average using PARTITION BY dept
3. **MEDIUM:** Add sum(salary) OVER (PARTITION BY dept)
4. **MEDIUM:** Calculate each salary as % of dept total
5. **CHALLENGE:** Write a CTE computing salary - dept_avg; keep above-avg rows

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class — **Class 60: Window Ranking: ROW_NUMBER(), RANK(), DENSE_RANK(), and NTILE()** — Now that we understand window functions, let us put them to work for ranking. Today we master four ranking functions.

---
*Thank you for learning with Real Knowledge!*
