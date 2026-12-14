# Class 40: Sorting and Pagination: ORDER BY, NULLS FIRST/LAST, LIMIT, and OFFSET Hazards

**PostgreSQL Mastery** · Phase 3: Basic & Intermediate SQL Queries · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass. We can now pick columns, filter rows, and match text. But our results still come back in whatever order the database happens to return them, which is not guaranteed. Today we take control of order. We master ORDER BY to sort results, we decide exactly where empty values land with NULLS FIRST and NULLS LAST, and we split big result sets into neat pages using LIMIT and OFFSET. We will also uncover a hidden trap that makes deep pages dangerously slow, and learn the professional fix.

**Objectives:**

1. Sort with ORDER BY
2. Place NULLs on purpose
3. Pages: LIMIT/OFFSET
4. OFFSET hazard & keyset

## Key Definitions

- **Pagination** — showing results one page (fixed number of rows) at a time.
- **ASC** — ascending (A→Z, small→large) — the default.
- **DESC** — descending (Z→A, large→small). First column decides; later columns break ties!
- **ORDER BY** — the clause that sorts your result rows.

## Sorting & Paging in Daily Life

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Phone Contacts | Alphabetical A → Z directory. | `ORDER BY name ASC` |
| Photo Gallery | Newest shots right on top. | `ORDER BY date DESC` |
| Social Feed | Scroll page 1, page 2 cleanly. | `LIMIT + Keyset` |

## Summary (Screenshot This!)

1. No ORDER BY = no guaranteed order
2. ASC default; DESC reverses
3. Multi-column + unique tiebreaker = stable order
4. Expressions work in ORDER BY
5. NULLS FIRST / LAST overrides default placement
6. LIMIT caps rows; OFFSET skips rows
7. FETCH FIRST n ROWS ONLY = SQL standard
8. Always pair LIMIT with ORDER BY
9. Deep OFFSET is slow → use keyset seek
10. Next: Class 41 — UPDATE & RETURNING

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| Assuming rows stay in insert order without ORDER BY | Add explicit ORDER BY whenever display order matters |
| Using LIMIT 10 with no ORDER BY | Returns arbitrary rows — pair ORDER BY with LIMIT |
| Surprised by NULLs on top under DESC | Write ORDER BY col DESC NULLS LAST explicitly |
| OFFSET 500000 timing out on deep pages | Switch to keyset pagination (WHERE id > last_id) |
| Rows jumping across pages on tied sort values | Append unique tiebreaker column: ORDER BY date DESC, id |

## Practice Exercises

1. **BASIC:** Products sorted by price ASC (cheapest first).
2. **BASIC:** Products sorted by price DESC (most expensive first).
3. **MEDIUM:** Sort customers by name & inspect the two Ravis.
4. **MEDIUM:** Top 3 priciest products with ORDER BY ... LIMIT 3.
5. **MEDIUM:** Paginate products at page size 2 (page 1 & page 2).
6. **HARD:** email DESC vs email DESC NULLS LAST — explain where NULLs moved.
7. **CHALLENGE:** Sort customers via ORDER BY length(name) DESC.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class — **Class 41: Modifying Data: UPDATE, Conditional Updates, and the RETURNING Clause** — So far we have added rows and read them back. Today we learn to change rows that already exist, using the UPDATE statement.

---
*Thank you for learning with Real Knowledge!*
