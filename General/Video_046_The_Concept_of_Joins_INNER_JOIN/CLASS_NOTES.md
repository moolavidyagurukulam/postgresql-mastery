# Class 46: The Concept of Joins: Cartesian Products and the INNER JOIN

**PostgreSQL Mastery** · Phase 3: Basic & Intermediate SQL Queries · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. Today we take the single biggest step in all of SQL, combining data from more than one table. Real databases split related information across separate tables, customers in one, their orders in another. A join is how we stitch them back together in a query. We will first understand the raw Cartesian product, the starting point every join is built on, and then master the most important join of all, the INNER JOIN. We will also join three tables at once and combine joins with GROUP BY.

**Objectives:**

1. Why data lives in many tables
2. The Cartesian product
3. INNER JOIN matching
4. Multi-table joins

## Key Definitions

- **Cartesian product** — 4 × 4 = 16 pairs. JOIN keeps only the 4 green matching pairs.
- **4 × 4** — 16 pairs. On real tables: 10k × 100k = 1 BILLION rows!
- **INNER JOIN** — keeps only row pairs where the ON condition matches on both sides.
- **USING (customer_id)** — shorthand when both tables share the exact column name.
- **Join** — combining rows from two tables into one result.
- **Foreign key** — a column in one table that points to a primary key in another, linking them.
- **Relational model** — store facts once in separate tables, linked by keys.
- **Cartesian product (cross join)** — pair every row of table A with every row of table B.
- **Table alias** — a short nickname (o, c) for a table, used to qualify columns.

## Cartesian Guess vs Matched Roll Number

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Blind Pairing (3 × 3 = 9) | Pairing every student with every enrollment creates bogus nonsense rows. | `FROM students, enrollments` |
| INNER JOIN Filter (3 Matches) | Keep ONLY pairs where s.id = e.student_id matches cleanly. | `INNER JOIN ... ON s.id = e.sid ✓` |

## Summary (Screenshot This!)

1. Related data lives split across tables via keys
2. JOIN recombines tables in a query
3. Cartesian product = every row × every row
4. INNER JOIN = Cartesian filtered by ON
5. Almost always join on FK = PK
6. INNER keeps only matches on both sides
7. USING shorthand when column names match
8. N tables need N - 1 JOIN bridges
9. Alias tables & qualify shared columns
10. JOIN + WHERE + GROUP BY = real reports

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| column reference "id" is ambiguous | Ambiguous | Both tables share column id — qualify with alias: c.id / o.id |
| FROM customers, orders (no ON) | Accidental Cross | Missing join predicate produces M×N Cartesian explosion — always use JOIN ... ON |
| Joining unrelated columns (a.id = b.id) | Logic Bug | Match FK to PK deliberately: o.customer_id = c.id |

## Practice Exercises

1. **BASIC:** Cartesian product of customers, orders — count the rows.
2. **BASIC:** INNER JOIN orders + customers showing order_id & name.
3. **MEDIUM:** Add WHERE o.amount > 500 to your join.
4. **MEDIUM:** Rewrite with USING (customer_id) and verify same rows.
5. **MEDIUM:** JOIN + GROUP BY c.name for order_count & total DESC.
6. **CHALLENGE:** 3-table join: orders → order_items → products.
7. **CHALLENGE:** Trigger & fix column reference "customer_id" is ambiguous.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we master exactly that with outer joins, the LEFT, RIGHT, and FULL joins. I will see you in the next class, Outer Joins.

---
*Thank you for learning with Real Knowledge!*
