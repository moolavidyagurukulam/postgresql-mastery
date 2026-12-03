# Class 47: Outer Joins: LEFT JOIN, RIGHT JOIN, and FULL OUTER JOIN Demystified

**PostgreSQL Mastery** · Phase 3: Basic & Intermediate SQL Queries · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. In the previous class, the INNER JOIN silently dropped any row without a match. Our customer Sam, who had placed no orders, simply vanished from the result. Today we fix that. We master outer joins, which deliberately keep unmatched rows, filling the missing side with null. We will learn the LEFT JOIN, the RIGHT JOIN, and the FULL OUTER JOIN. By the end, you will know exactly how to find the gaps in your data, like customers with no orders, or orders with no customer.

**Objectives:**

1. Keep unmatched rows
2. LEFT / RIGHT / FULL
3. Find the gaps

## Key Definitions

- **Outer join** — a join that KEEPS unmatched rows, filling the missing side with NULL.
- **LEFT JOIN** — your complete attendance sheet — every left row survives!
- **Anti-join** — LEFT JOIN + WHERE right_col IS NULL.
- **Bonus Anti-Join: Left crescent only** — LEFT JOIN + WHERE right IS NULL.
- **Unmatched row** — a row with no matching partner in the other table.

## Summary (Screenshot This!)

1. Outer join keeps unmatched rows (NULL pad)
2. LEFT JOIN keeps all of first table
3. RIGHT JOIN = swapped LEFT JOIN
4. FULL OUTER JOIN keeps both sides
5. OUTER keyword is always optional
6. Anti-join: LEFT JOIN + WHERE right IS NULL
7. Put right filters in ON, never WHERE
8. COUNT(col) skips NULLs; COUNT(*) does not
9. COALESCE(..., 0) replaces blanks cleanly
10. Chain LEFT JOINs all the way down

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| Filtering right table in WHERE r.col = 'x' | Turns LEFT into INNER JOIN — move filter into ON ... AND r.col = 'x' |
| Confusing LEFT vs RIGHT join order | Stick to LEFT JOIN consistently for clean top-down reading |
| Using COUNT(*) after LEFT JOIN | Counts NULL right rows as 1 — count child PK COUNT(o.id) instead |
| Mixing an INNER JOIN after a LEFT JOIN | Downstream INNER can drop preserved NULL rows — keep chain LEFT |
| Printing raw NULL totals in reports | Wrap right-side sums with COALESCE(SUM(o.total), 0) ✓ |

## Practice Exercises

1. **BASIC:** LEFT JOIN customers → orders; confirm Sam appears with NULLs.
2. **BASIC:** Add COALESCE so Sam shows 0 spent.
3. **MEDIUM:** Anti-join: find customers with NO orders via WHERE IS NULL.
4. **MEDIUM:** FULL OUTER JOIN — spot unmatched rows on both sides.
5. **MEDIUM:** Use COUNT(o.order_id) not COUNT(*); verify Sam = 0.
6. **HARD:** Move right filter from WHERE into ON to restore Sam.
7. **CHALLENGE:** Chain 3 LEFT JOINs (customers → orders → order_items).

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class — **Class 48: Specialized Joins: CROSS JOIN, SELF JOIN, and NATURAL JOIN (Why Avoid?)** — We have mastered inner and outer joins, which cover almost every real query. Today we round out the join family with three specialized joins.

---
*Thank you for learning with Real Knowledge!*
