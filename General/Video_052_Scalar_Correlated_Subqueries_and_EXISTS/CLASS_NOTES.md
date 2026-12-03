# Class 52: Scalar Subqueries, Correlated Subqueries, and the EXISTS Operator

**PostgreSQL Mastery** · Phase 4: Advanced SQL, Views, CTEs & Windows · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. Today we learn to put a query inside another query. This is called a subquery, and it unlocks a whole new level of questions. We will use a scalar subquery, which returns a single value like the average order amount, to compare each row against. We will meet correlated subqueries, which run once for every outer row. And we will master EXISTS, an efficient way to ask, does a matching row exist at all? Subqueries are where SQL starts to feel truly expressive.

**Objectives:**

1. A query inside a query
2. Correlated subqueries
3. EXISTS / NOT EXISTS

## Key Definitions

- **Subquery** — a query nested inside another query, wrapped in parentheses.
- **Asha avg** — 1115 → only 1280 beats her own average!
- **Derived table** — subquery in FROM (...) avg_data. An alias is mandatory in PostgreSQL!
- **Outer query** — the main query; inner query (subquery) = the nested one it uses.
- **Scalar subquery** — a subquery that returns exactly ONE value (one row, one column).
- **Correlated subquery** — an inner query that references the outer row, so it runs once per outer row.
- **EXISTS (subquery)** — TRUE if the subquery returns at least one row (value is ignored).

## Principal, Teacher & Library Check

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Scalar = Principal | Answers once for the whole school (e.g. overall average salary). | `1 value, runs once` |
| Correlated = Teacher | Answers per student/department using a column from the outer row. | `References outer row` |
| EXISTS = Library Check | Stops scanning the instant it finds ONE matching row — blazing fast! | `Short-circuits true ✓` |

## Summary (Screenshot This!)

1. Subquery = query nested inside a query
2. Scalar = 1 value (SELECT or WHERE)
3. >1 row from scalar triggers an error
4. Correlated references outer row (runs per row)
5. EXISTS stops at first matching row
6. NOT EXISTS cleanly finds unmatched gaps
7. NOT IN + NULL breaks silently → use NOT EXISTS
8. IN (subquery) checks list membership
9. Derived table in FROM requires an alias
10. Rewrite slow subqueries as JOINs

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| more than one row returned by a subquery used as an expression | Scalar Overflow | = (SELECT ...) got 2+ rows — switch to IN or add LIMIT 1 |
| NOT IN (SELECT col ...) returns 0 rows silently | NULL Trap | Even 1 NULL poisons NOT IN — rewrite with NOT EXISTS |
| subquery in FROM must have an alias | Missing Alias | Always name derived tables: FROM (SELECT ...) AS sub |
| Unnecessary correlated subquery in SELECT list | N+1 Cost | Prefer JOIN with grouped CTE or window function on big tables |

## Practice Exercises

1. **BASIC:** Write a scalar subquery returning average order amount.
2. **BASIC:** Filter WHERE amount > (SELECT AVG...).
3. **MEDIUM:** Correlated subquery: orders above own customer's average.
4. **MEDIUM:** Use EXISTS for customers with at least 1 order.
5. **MEDIUM:** Use NOT EXISTS & compare with LEFT JOIN IS NULL.
6. **MEDIUM:** Scalar subquery inside SELECT showing overall average.
7. **CHALLENGE:** Correlated subquery finding each customer's most recent order.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class — **Class 53: Common Table Expressions (CTEs): Making Spaghetti SQL Readable with WITH** — In the last class, subqueries let us nest a query inside another. But nest a few of those and your SQL becomes a tangled mess that is painful to read.

---
*Thank you for learning with Real Knowledge!*
