# Class 37: Retrieving Records: SELECT, Expressions, Column Aliasing, and Formatting

**PostgreSQL Mastery** · Phase 3: Basic & Intermediate SQL Queries · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass. Today we meet the single most used command in all of SQL — the SELECT statement, the command that reads data back out of your tables. We will choose exactly which columns we want, build calculated expressions like price plus tax right inside the query, join text together with concatenation, give every result a clean friendly name using column aliases, handle the NULL trap in concatenation, and even use SELECT as a calculator with no table at all. By the end, SELECT will feel like asking your database a precise question and getting a tidy answer.

**Objectives:**

1. Pick exact columns
2. Computed expressions
3. Friendly names with AS
4. Concatenation
5. NULL trap

## Key Definitions

- **SELECT** — asking your database a precise question and getting a tidy answer.
- **CRUD** — Create, Read, Update, Delete — SELECT is the Read.
- **Expression** — a formula (price * 1.18) computed per row.
- **Alias (AS)** — friendly display heading — never alters stored disk data.
- **DISTINCT** — keep only unique rows (drop duplicates).
- **LIMIT n** — return at most n rows (perfect peek).
- **Concatenation (||)** — glue text values end to end into one string.

## Ask the librarian for only Title & Author

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| You Ask Specifically | "Just Title & Author please — skip ISBN, weight & shelf code!" | `SELECT title, author` |
| Clean 2-Column List | Exact columns in exact order — plus calculated fields computed on the spot! | `title \| author \| book_age ✓` |

## Summary (Screenshot This!)

1. SELECT reads rows (never changes them)
2. SELECT * = every column (quick explore only)
3. Named columns = faster, cleaner, safer code
4. Column order in SELECT = output order
5. Expressions compute per row (price * 1.18)
6. AS gives a clean column or table alias
7. || concatenates text end to end
8. NULL || text = NULL ➜ use COALESCE
9. SELECT without FROM = live calculator
10. DISTINCT drops duplicates · LIMIT caps rows

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| column "naem" does not exist | Typo + HINT | Read PostgreSQL's HINT: Perhaps you meant customers.name |
| SELECT * breaks app after ALTER TABLE | Fragile Star | List explicit column names in production queries & views |
| name \|\| ' ' \|\| email returns blank NULL | NULL Concat | Wrap nullable columns in COALESCE(email, 'no email') |
| Output column titled ugly ?column? | No Alias | Add AS friendly_name after computed expressions |

## Practice Exercises

1. **EASY:** SELECT name, price FROM products;
2. **EASY:** Add computed column price * 1.18 AS price_with_tax.
3. **MEDIUM:** Build name || ' - ' || price AS label with concatenation.
4. **MEDIUM:** SELECT name, email with COALESCE(email, 'no email') for NULLs.
5. **MEDIUM:** Use SELECT DISTINCT name FROM products; for unique names.
6. **HARD:** Calculator mode: 50 * 12, 100 / 3, now() — all with aliases.
7. **CHALLENGE:** Misspell a column ➜ trigger column does not exist ➜ read HINT ➜ fix!

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we learn to be selective — asking only for the rows that matter. We master the WHERE clause, the filter that keeps only rows meeting your conditions, along with comparison operators and boolean logic. I will see you in the next class — Precision Filtering.

---
*Thank you for learning with Real Knowledge!*
