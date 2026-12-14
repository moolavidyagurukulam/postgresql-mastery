# Class 51: Set Operations: UNION, UNION ALL, INTERSECT, and EXCEPT

**PostgreSQL Mastery** · Phase 4: Advanced SQL, Views, CTEs & Windows · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. A join combines tables side by side, adding columns. Today we learn the opposite move, stacking the results of two queries on top of each other, adding rows. These are called set operations. We will master UNION and UNION ALL to combine two result lists, INTERSECT to find the rows that appear in both, and EXCEPT to find the rows in one list but not the other. By the end, you will have four clean tools for merging and comparing any two result sets.

**Objectives:**

1. Stack results with UNION
2. Common rows with INTERSECT
3. Differences with EXCEPT

## Key Definitions

- **Set operation** — stack ROWS vertically, rather than adding columns horizontally.
- **Shaded region** — rows returned. All four need identical column counts & compatible types.
- **JOIN** — more COLUMNS about the same rows. Set op = more ROWS of the same shape.

## Two Wedding Guest Lists Compared

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| UNION | Merge both lists & erase duplicate names. | `Deduped merge` |
| UNION ALL | Dump both lists together — keep every copy fast! | `No sort/hash` |
| INTERSECT | Guests invited by BOTH sides. | `Shared only` |
| EXCEPT | On Bride’s list, NOT on Groom’s list. | `A minus B` |

## Summary (Screenshot This!)

1. Set ops stack ROWS; joins add COLUMNS
2. UNION merges & removes duplicates
3. UNION ALL keeps dupes & runs faster
4. INTERSECT keeps rows in BOTH queries
5. EXCEPT = first minus second (direction!)
6. Same column count + compatible types required
7. Column names come from the FIRST query
8. One ORDER BY at end sorts the combined set
9. UNION ALL + literal tag tracks row source
10. Default to UNION ALL for speed

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| each UNION query must have the same number of columns | Shape Mismatch | Pad missing fields with NULL::text or align column counts |
| Slow query using UNION instead of UNION ALL | Perf Tax | Switch to UNION ALL when branches cannot overlap |
| Swapped operands in A EXCEPT B | Order Sensitive | EXCEPT is NOT symmetric: A − B ≠ B − A |
| Putting ORDER BY inside top branch | Syntax Error | Place final ORDER BY once at the very end (or parenthesize branches) |

## Practice Exercises

1. **BASIC:** UNION two email lists & note duplicates vanish.
2. **BASIC:** UNION ALL the same lists & count duplicates.
3. **MEDIUM:** Use INTERSECT for common emails in both lists.
4. **MEDIUM:** Use EXCEPT for first-list-only emails.
5. **MEDIUM:** Reverse the EXCEPT and compare outputs.
6. **MEDIUM:** Add ORDER BY and LIMIT to a UNION result.
7. **CHALLENGE:** Combine 3 filtered SELECTs on orders with UNION.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class — **Class 52: Scalar Subqueries, Correlated Subqueries, and the EXISTS Operator** — Today we learn to put a query inside another query. This is called a subquery, and it unlocks a whole new level of questions.

---
*Thank you for learning with Real Knowledge!*
