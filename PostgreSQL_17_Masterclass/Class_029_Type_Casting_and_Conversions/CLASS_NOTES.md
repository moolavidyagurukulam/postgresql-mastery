# Class 29: Type Casting: Implicit, Explicit & the :: Operator

**PostgreSQL Mastery** · Phase 2: Data Types, Schema Design & Constraints · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we tackle a skill you will use in almost every query you ever write. Type casting. By the end of this class, you will clearly understand what casting is, the difference between automatic casting and manual casting, how to use the two casting tools Postgres gives you, and how to fix the scary looking invalid input syntax error, live on the terminal.

## Key Definitions

- **The :: operator (double colon)** — PostgreSQL shorthand for CAST. Same result.
- **numeric** — exact decimal type; date = a real calendar value you can sort and add days to.
- **Lossy cast** — the target type cannot hold the whole value; part is lost or an error is raised.

## Summary (Screenshot This!)

1. Casting = convert a value from one type to another
2. Type decides which operations are legal
3. Implicit = automatic (safe) | Explicit = you write it
4. Two tools: CAST(value AS type) and value::type
5. Common casts: text->int, text->date, int->numeric
6. Safe = lossless | Lossy = silently drops data
7. invalid input syntax = not a valid value - clean/filter first

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| invalid input syntax for type integer: "abc" | text is not a number -> clean/filter, or pg_input_is_valid() |
| integer out of range | value too big for int4 -> cast to BIGINT instead |
| date/time field value out of range: "15-03-2026" | wrong date order -> use 'YYYY-MM-DD' or set datestyle |
| (no error) totals look wrong | lossy numeric->integer dropped decimals -> cast to NUMERIC, not INTEGER |

## Practice Exercises

1. BASIC: Cast text 250 to integer using ::
2. BASIC: Cast text 250 using CAST(... AS INTEGER) - same result?
3. MEDIUM: Cast text 2026-12-25 to DATE and SELECT it
4. MEDIUM: Cast 9.9 to INTEGER - what happened to .9?
5. CHALLENGE: A text column holds 10, 20, nope - cast only the numbers to integer, skip nope without an error

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we begin the heart of good database design, Database Normalization. We will take one messy grocery shop orders table and clean it step by step into first, second, and third normal form, killing duplicate data and the anomalies it causes.

---
*Thank you for learning with Real Knowledge!*
