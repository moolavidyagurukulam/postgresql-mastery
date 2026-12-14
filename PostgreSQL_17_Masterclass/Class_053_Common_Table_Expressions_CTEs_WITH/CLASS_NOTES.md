# Class 53: Common Table Expressions (CTEs): Making Spaghetti SQL Readable with WITH

**PostgreSQL Mastery** · Phase 4: Advanced SQL, Views, CTEs & Windows · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. In the last class, subqueries let us nest a query inside another. But nest a few of those and your SQL becomes a tangled mess that is painful to read. Today we learn the cure, the Common Table Expression, or CTE. Written with the WITH keyword, a CTE lets you name a query step, then use that name like a table. You build your query in clear, labelled stages, from top to bottom, and suddenly complex SQL reads like plain English.

**Objectives:**

1. Name a step with WITH
2. Layer steps top to bottom
3. Replace nested subqueries

## Key Definitions

- **CTE** — a named, temporary result you define with WITH and use like a table.
- **WITH** — the keyword that starts a CTE, naming a query step.
- **Maintainable** — easy for you (or the next person) to read and change later.

## Wall of Text vs Numbered Recipe Steps

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Giant Run-On Paragraph | One 40-line formula jammed inside parentheses — lose your place on every edit. | `Where does ) end?` |
| Numbered Prep Steps | WITH prep AS (...), cooked AS (...) makes every stage clear & testable. | `Inspect each step cleanly ✓` |

## Summary (Screenshot This!)

1. CTE = temporary named result defined with WITH
2. Use its name like a table in the main query
3. Chain CTEs with commas; later uses earlier
4. Turns tangled SQL into a top-down recipe
5. Reuse intermediate steps without copy-paste
6. WITH name(c1, c2) AS ... renames outputs
7. DML CTEs: INSERT/UPDATE/DELETE RETURNING
8. Lives for 1 query only (use VIEW across queries)
9. PG 12+ inlines simple single-use CTEs
10. Gateway to recursion (next class!)

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| Trying to query a CTE in the NEXT semicolon statement | CTEs vanish at ; — save as a VIEW if needed later |
| Referencing step2 inside step1 | Non-recursive CTEs only see earlier CTEs above them |
| Repeating WITH before the second CTE | Write WITH once, then separate CTEs with commas: WITH a AS (...), b AS (...) |
| Wrapping a 1-line check in a giant CTE | Keep trivial filters simple — use CTEs where steps clarify logic ✓ |

## Practice Exercises

1. **BASIC:** Write CTE order_totals and join to customers.
2. **BASIC:** Add WHERE total > 500 on the main query.
3. **MEDIUM:** Define 2 comma-separated CTEs in one query & join them.
4. **MEDIUM:** Rewrite a nested subquery as a clean CTE.
5. **MEDIUM:** Use a CTE inside a DELETE removing rows below a threshold.
6. **MEDIUM:** Chain Step 2 CTE referencing Step 1 CTE.
7. **CHALLENGE:** 3-step CTE pipeline building a complete customer summary report.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we master recursive C-T-Es, the tool for navigating hierarchies and trees, like an employee org chart, a category tree, or any parent-child structure, no matter how many levels deep it goes. I will see you in the next class, Recursive Common Table Expressions.

---
*Thank you for learning with Real Knowledge!*
