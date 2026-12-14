# Class 62: Advanced Window Framing: ROWS BETWEEN vs RANGE BETWEEN (Running Totals)

**PostgreSQL Mastery** · Phase 4: Advanced SQL, Views, CTEs & Windows · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. Today we complete our window function journey with the most powerful piece, the window frame. The frame decides exactly which rows the function looks at for each row. It is a sliding set that can grow or move as we go through the rows. This is what makes running totals and moving averages possible. We will master the frame clauses, ROWS BETWEEN and RANGE BETWEEN, build a running total and a moving average step by step, and finally understand the default frame that caused the surprise in the navigation class.

**Objectives:**

1. Control the window frame
2. Running totals & moving averages
3. ROWS vs RANGE on ties

## Key Definitions

- **Window frame** — the exact sliding slice of rows a window function inspects for the current row.
- **Frame** — a sub-slice of the window, defined relative to the current row.
- **Default with ORDER BY** — RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW (why LAST_VALUE trapped you!).
- **PARTITION BY** — which group · ORDER BY = sort order · ROWS/RANGE = the frame slice.
- **ROWS** — physical row count; RANGE = value peers (ties grouped).

## ROWS vs RANGE — Physical Rows vs Value Peers

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| ROWS (Physical Step) | Counts strictly physical rows — 2 PRECEDING is literally 2 rows above regardless of ties! | `Step-by-step row count ✓` |
| RANGE (Logical Peers) | Default when ORDER BY is set! Tied equal values are grouped & summed all together. | `Groups tied peer values` |

## Summary (Screenshot This!)

1. Running Total: ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
2. Running Max / Min: Same frame with MAX() or MIN()
3. 3-Period Moving Avg: ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
4. Centered Average: ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING
5. Full Window (LAST_VALUE fix): ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| Running total jumps abruptly on tied values (e.g. two 70k rows) | Default uses RANGE — write explicit ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW |
| Every row displays the identical grand total | Missing ORDER BY + frame inside OVER — add both explicitly |
| Confusing PRECEDING vs FOLLOWING directions | Think timeline: left/earlier = PRECEDING · right/later = FOLLOWING |

## Practice Exercises

1. **BASIC:** Running total via ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
2. **BASIC:** 3-month moving average via ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
3. **MEDIUM:** Running maximum using MAX(revenue) with running frame
4. **MEDIUM:** Partitioned running salary total per department
5. **CHALLENGE:** Compare ROWS vs default frame on tied salaries & explain why

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

in the next class as we begin the deep dive into storage.

---
*Thank you for learning with Real Knowledge!*
