# Class 23: Numeric Data Types: SMALLINT, INTEGER, BIGINT, NUMERIC & Float Hazards

**PostgreSQL Mastery** · Phase 2: Data Types, Schema Design & Constraints · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we master numbers. Before we use any term, let me define it. A data type is simply the kind of value a column is allowed to hold, like whole numbers, decimals, or text. In this class we learn the whole numeric family, SMALLINT, INTEGER, and BIGINT for whole numbers, NUMERIC for exact money, and the two floating point types that quietly cause rounding bugs in real software. By the end, you will always pick the right number type, and never lose a cent to a rounding error.

## Key Definitions

- **pg_column_size(value)** — how many bytes that value takes on disk.
- **Floating point** — a fast binary APPROXIMATION of a number.

## Summary (Screenshot This!)

1. Data type = the kind of value a column holds
2. SMALLINT 2B | INTEGER 4B | BIGINT 8B
3. Overflow = value exceeds range -> widen the type
4. NUMERIC(p,s) is EXACT -> use for money (p=total digits, s=after point)
5. REAL/DOUBLE are fast but APPROXIMATE -> never for money
6. pg_column_size shows real bytes on disk
7. ID might pass 2.1B? Use BIGINT now

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| integer out of range | value over ~2.1B -> use BIGINT |
| smallint out of range | value over 32767 -> use INTEGER |
| numeric field overflow | too many digits before the point -> raise precision, e.g. NUMERIC(12,2) |
| invalid input syntax for type integer: "ten" | text given, not a number -> insert a digit like 10 |

## Practice Exercises

1. BASIC: CREATE TABLE employees (id INTEGER, age SMALLINT)
2. BASIC: Insert a row, confirm pg_column_size(age) = 2
3. MEDIUM: invoices(amount NUMERIC(10,2)); insert 12345.67
4. MEDIUM: Force numeric field overflow with 100000000, then ALTER to fix it
5. CHALLENGE: Compare 0.1+0.2 as double precision vs NUMERIC - explain the tail

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we move from numbers to words. We will master the character and string types, CHAR, VARCHAR, and TEXT, learn why TEXT is not slower than VARCHAR in Postgres, and see exactly when to set a length limit.

---
*Thank you for learning with Real Knowledge!*
