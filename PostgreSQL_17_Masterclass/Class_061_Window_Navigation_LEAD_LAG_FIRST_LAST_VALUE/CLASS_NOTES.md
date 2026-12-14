# Class 61: Window Navigation: LEAD(), LAG(), FIRST_VALUE(), and LAST_VALUE()

**PostgreSQL Mastery** · Phase 4: Advanced SQL, Views, CTEs & Windows · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. So far our window functions looked at a whole group at once, computing averages, sums, and ranks. Today we learn functions that peek at a specific neighbouring row. LAG reaches back to the previous row, LEAD reaches forward to the next row, and FIRST VALUE and LAST VALUE grab the first or last row in a window. These navigation functions are perfect for comparing today to yesterday, computing month-over-month growth, and finding the range from first to last in a group.

**Objectives:**

1. Peek at previous & next rows
2. Compute growth over time
3. Grab first / last in window

## Key Definitions

- **Navigation functions** — window functions reading a neighbouring row (previous, next, first, last).

## Summary (Screenshot This!)

1. Navigation reads neighbour rows (always needs ORDER BY)
2. LAG = previous value · LEAD = next value
3. Optional offset & default: lag(col, 2, 0)
4. Edge values return NULL unless default provided
5. FIRST_VALUE works intuitively out of the box
6. LAST_VALUE default frame stops at current row (TRAP!)
7. Fix via UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
8. NTH_VALUE(col, N) also requires the widened frame

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| LAST_VALUE returns current row instead of last | Widen frame with ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING |
| Edge NULL on row 1 breaks MoM subtraction math | Pass default fallback: lag(revenue, 1, 0) |
| Previous/next rows shuffle across runs | Always include deterministic ORDER BY inside OVER(...) |
| NTH_VALUE(col, 2) shows NULL on rows 1–2 | Same default frame limit — add UNBOUNDED FOLLOWING |

## Practice Exercises

1. **BASIC:** Use lag(revenue) on monthly_sales for previous month
2. **BASIC:** Use lead(revenue) for next month's revenue
3. **MEDIUM:** Compute month-over-month % growth (guard row 1 NULL with CASE)
4. **MEDIUM:** Show each dept's top earner beside every worker via first_value
5. **CHALLENGE:** Run last_value default vs widened frame & explain why it differed

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, the final one of Phase 4, we master window framing, ROWS BETWEEN versus RANGE BETWEEN, and build running totals and moving averages step by step. See you in the next class, Advanced Window Framing.

---
*Thank you for learning with Real Knowledge!*
