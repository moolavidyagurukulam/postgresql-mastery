# Class 39: Pattern Matching: LIKE, ILIKE, SIMILAR TO, and Regular Expressions

**PostgreSQL Mastery** · Phase 3: Basic & Intermediate SQL Queries · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass. So far we have matched text exactly, checking if a value equals Mumbai. But real questions are often fuzzier. Find every name starting with the letter A. Find every email ending in example dot com. Today we learn pattern matching, the tools that find text by its shape, not its exact value. We will master LIKE and its wildcards, the case-insensitive ILIKE, combining patterns, escaping special characters, and a first taste of regular expressions, the most powerful text matcher of all.

**Objectives:**

1. Match shape with LIKE
2. Ignore case with ILIKE
3. Combine & negate
4. First taste of regex

## Key Definitions

- **Pattern** — a shape description that matching values fit.
- **Wildcard** — placeholder standing for other characters inside single quotes.
- **A%** — starts with A.%@example.com = ends with that.
- **%ar%** — contains ar._a% = 2nd letter is a.___ % = 3 chars before space.
- **ILIKE** — case-insensitive LIKE. Ideal for search boxes!
- **Escape char ()** — tells PostgreSQL treat the next % or _ as plain text.
- **SIMILAR TO** — uses % and _ like LIKE, plus (A|B) for "A or B".
- **Regex** — universal pattern mini-language used across SQL, Python, JS & editors.
- **Pattern matching** — finding text by its shape, not its exact value.

## You Already Search by Shape Every Day

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Phone Contacts: "R" | Typing "R" finds Ravi Kumar & Ravi Nair (starts with R). | `Starts with 'R%' ✓` |
| Inbox Filter: "@gmail" | Finds any sender domain matching %@gmail.com regardless of username! | `Ends with '%@gmail.com' ✓` |

## Summary (Screenshot This!)

1. Pattern matching searches text by its shape
2. LIKE: % = any chars, _ = exactly 1 char
3. LIKE respects case; ILIKE ignores case
4. NOT LIKE / NOT ILIKE exclude shapes
5. SIMILAR TO adds (A|B) alternatives
6. ~ / ~* / !~ match regular expressions
7. NULL LIKE ... = unknown (vanishes)
8. Escape literal % / _ via ESCAPE ''
9. Leading % scans all rows; anchor start
10. Next: Class 40 — ORDER BY, LIMIT & OFFSET

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| Writing LIKE 'A' with no % | Matches only exact string 'A' — append % for starts-with |
| Using LIKE 'ravi%' expecting 'Ravi' | LIKE is case-sensitive — switch to ILIKE |
| Searching literal % or _ unescaped | Add escape char: LIKE '50%' ESCAPE '' |
| NULL rows missing from NOT LIKE | NULL evaluates UNKNOWN — check OR col IS NULL |
| Complex regex for simple prefix match | Prefer LIKE 'A%' — cleaner & B-Tree index friendly! |

## Practice Exercises

1. **BASIC:** SELECT name FROM customers WHERE name LIKE 'M%';
2. **BASIC:** WHERE email LIKE '%@example.com';
3. **MEDIUM:** WHERE name LIKE '_a%'; — observe what _ matches.
4. **MEDIUM:** Find 'ravi' ignoring case using ILIKE.
5. **MEDIUM:** WHERE name NOT LIKE 'A%';
6. **HARD:** WHERE name SIMILAR TO '(A|R)%';
7. **CHALLENGE:** Regex ~ '^[ar]' on email; find literal % email via ESCAPE.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class — **Class 40: Sorting and Pagination: ORDER BY, NULLS FIRST/LAST, LIMIT, and OFFSET Hazards** — We can now pick columns, filter rows, and match text. But our results still come back in whatever order the database happens to return them, which is not guaranteed.

---
*Thank you for learning with Real Knowledge!*
