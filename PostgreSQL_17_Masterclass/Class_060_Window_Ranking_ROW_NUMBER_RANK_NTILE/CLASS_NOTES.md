# Class 60: Window Ranking: ROW_NUMBER(), RANK(), DENSE_RANK(), and NTILE()

**PostgreSQL Mastery** · Phase 4: Advanced SQL, Views, CTEs & Windows · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. Now that we understand window functions, let us put them to work for ranking. Today we master four ranking functions. ROW NUMBER simply numbers rows one, two, three with no ties ever. RANK and DENSE RANK both rank rows, but they handle ties differently. And NTILE splits rows into equal buckets, like halves or quartiles. These answer everyday questions. Who is the top earner in each department? Give me the top three products per category. Which quarter of performers is this student in?

**Objectives:**

1. Number rows uniquely
2. Rank with & without gaps
3. Equal buckets with NTILE

## Key Definitions

- **Ranking functions** — window functions that assign an ordered position or bucket to each row.
- **No ORDER BY** — unpredictable order! PostgreSQL raises no error, but ranks can shift between runs. Always add ORDER BY!
- **PERCENT_RANK** — (rank-1)/(total-1) (0..1) · CUME_DIST = fraction of rows ≤ this value.
- **First 4** — daily SQL tools · Last 2 = statistical & percentile reports.
- **ORDER BY (inside OVER)** — the sort order used to assign ranks within the window.
- **NTILE(n)** — split the window rows into n roughly equal buckets (halves, quartiles...).

## Summary (Screenshot This!)

1. Ranking needs ORDER BY inside OVER
2. ROW_NUMBER = unique numbers (arbitrary ties)
3. RANK = ties share, then GAP: 1, 1, 3
4. DENSE_RANK = ties share, NO gap: 1, 1, 2
5. NTILE(n) splits rows into n equal buckets
6. PARTITION BY ranks independently per group
7. Top-N per group = CTE + rn <= N
8. Add a tiebreaker column for deterministic order

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| row_number() OVER () gives random numbers | Missing ORDER | Always supply ORDER BY col inside OVER(...) |
| WHERE row_number() OVER (...) = 1 fails | Eval Order | Compute rank in a CTE, filter outer WHERE rn = 1 |
| Surprising #3 after two tied #1 rows | RANK Gap | Use DENSE_RANK() when tied positions need no gaps |
| Tied rows assigned unequal 1 and 2 numbers | Tie Splitting | Switch from ROW_NUMBER to RANK / DENSE_RANK |

## Practice Exercises

1. **BASIC:** Run ROW_NUMBER, RANK, DENSE_RANK on emp by salary DESC
2. **BASIC:** Add PARTITION BY dept to rank inside each department
3. **MEDIUM:** Use NTILE(2) per department for performance bands
4. **MEDIUM:** Rank sales by amount within each region using RANK
5. **CHALLENGE:** CTE top earner per dept + JOIN back to show top name beside each worker

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we master the navigation functions, LAG and LEAD, which peek at the previous and next row, perfect for calculating changes over time. And FIRST VALUE and LAST VALUE, which grab the first or last value in a window. These make trends and comparisons incredibly easy. See you in the next class, Window Navigation.

---
*Thank you for learning with Real Knowledge!*
