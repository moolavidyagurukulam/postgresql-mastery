# Class 28: JSON vs JSONB: Why JSONB is the Enterprise King for Semi-Structured Data

**PostgreSQL Mastery** · Phase 2: Data Types, Schema Design & Constraints · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we master the enterprise favorite, storing flexible data with J-S-O-N and J-S-O-N-B. J-S-O-N stands for JavaScript Object Notation, and it is simply a popular text format for storing data as labeled pairs, like a name paired with a value. By the end of this class, you will understand the crucial difference between the two Postgres types, query inside them with powerful operators, and index J-S-O-N-B so searches stay lightning fast.

**Objectives:**

1. JSON vs JSONB difference
2. Query operators
3. GIN index for speed. Navy glassmorphism, cyan glow

## Key Definitions

- **JSON** — JavaScript Object Notation, data stored as labeled key/value pairs.
- **Semi-structured** — has labels/pairs, but no fixed shape per row.
- **Binary form** — pre-processed internal format, not raw text.
- **jsonb_set(col, {path}, newValue)** — change one key, keep the rest.
- **GIN** — Generalized Inverted Index, built for searching INSIDE JSONB/arrays.

## Summary (Screenshot This!)

1. JSON = key:value pairs (key=label, value=data)
2. Semi-structured = labeled, but no fixed shape per row
3. JSON = exact text (slow) | JSONB = clean binary, drops dup keys (fast)
4. Only JSONB is indexable -> GIN (Generalized Inverted Index)
5. Query: -> (json), ->> (text), @> (contains/filter)
6. jsonb_set changes one field, keeps the rest
7. Default to JSONB for real apps

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| invalid input syntax for type json | malformed JSON -> double quotes, no trailing comma |

## Practice Exercises

1. BASIC: events(name TEXT, details JSONB); insert {city, attendees}
2. BASIC: Select details->>\
3. MEDIUM: Filter with details @> {"city":"..."}
4. MEDIUM: jsonb_set to change attendees; confirm
5. CHALLENGE: CREATE GIN index, force the JSON syntax error, fix it, explain why JSONB indexes but JSON does not

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we learn type casting, how to safely convert a value from one data type to another, like turning text into a number or a date, using the cast operator and the CAST function. Thank you for learning with Real Knowledge.

---
*Thank you for learning with Real Knowledge!*
