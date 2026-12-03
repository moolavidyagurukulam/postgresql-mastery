# Class 38: Precision Filtering: The WHERE Clause, Boolean Logic, and IN

**PostgreSQL Mastery** · Phase 3: Basic & Intermediate SQL Queries · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass. So far our queries have returned every row in the table. Today we learn to be selective — to ask for only the rows that matter. We master the WHERE clause, the filter that keeps rows meeting your conditions, comparison operators, boolean logic with AND, OR, and NOT, the handy IN and BETWEEN operators, the dangerous NULL trap with equals, the NOT versions of each operator, and the precedence trap when mixing AND and OR. By the end, you will slice any table down to exactly the rows you want.

**Objectives:**

1. Filter rows with WHERE
2. Comparison operators
3. AND / OR / NOT
4. IN & BETWEEN
5. IS NULL trap
6. Precedence ( )

## Key Definitions

- **WHERE** — the row filter that keeps only rows passing your condition.
- **Condition** — a TRUE/FALSE test each row must pass to be kept in the result.
- **Operator** — the symbol that compares two values (returns TRUE or FALSE).
- **AND** — all true | OR = at least one true | NOT = flips TRUE ↔ FALSE.
- **IN (a, b, c)** — matches any item in list.
- **BETWEEN x AND y** — within range (both ends inclusive!).
- **Boolean** — true/false logic (AND, OR, NOT) that combines conditions.
- **NULL** — unknown value. Nothing equals NULL - use IS NULL / IS NOT NULL.

## “Class 10-B, above 90 marks — stand up!”

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| State the Rule Once | Announce condition cleanly instead of inspecting every student manually. | `WHERE class='10-B' AND marks>90` |
| Only Matches Stand | Everyone else stays seated! Selective conditions run fastest with indexes. | `3 rows stand up ✓` |

## Summary (Screenshot This!)

1. WHERE keeps rows where condition is TRUE
2. Operators: =, <>/!=, >, <, >=, <=
3. Text in 'single quotes' · numbers bare
4. Combine with AND, OR, NOT
5. Always use ( ) when mixing AND + OR
6. IN (a, b, c) matches any item in list
7. BETWEEN x AND y = inclusive range
8. NOT IN / NOT BETWEEN = exclusion
9. NULL = unknown ➜ IS NULL / IS NOT NULL
10. NEVER = NULL (silently returns 0 rows)

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| WHERE email = NULL returns 0 rows silently | 3-Val Logic | NULL = NULL is UNKNOWN — always write IS NULL |
| ERROR: column "shipped" does not exist | Missing Quotes | Single-quote strings ('shipped'); bare words mean columns |
| a OR b AND c returns unexpected rows | Precedence | AND binds tighter — wrap groups: (a OR b) AND c |
| BETWEEN 100 AND 200 includes endpoints | Inclusive | BETWEEN is >= 100 AND <= 200 — beware timestamp midnight! |

## Practice Exercises

1. **EASY:** SELECT all products where price > 500.
2. **EASY:** SELECT all test_orders where status = 'shipped'.
3. **MEDIUM:** Use IN for test_orders with status 'shipped' or 'pending'.
4. **MEDIUM:** Use BETWEEN 80 AND 1000 on products — verify both ends included.
5. **HARD:** Run email = NULL (0 rows), fix with IS NULL & explain why #1 failed.
6. **HARD:** Mix AND/OR without ( ) ➜ see wrong result ➜ fix with parentheses.
7. **CHALLENGE:** Use NOT IN & NOT BETWEEN on products & explain what each excludes!

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we master pattern matching with LIKE, case-insensitive ILIKE, and the full power of regular expressions. I will see you in the next class — Pattern Matching.

---
*Thank you for learning with Real Knowledge!*
