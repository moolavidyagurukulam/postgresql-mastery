# Class 33: Ironclad Constraints: NOT NULL, CHECK, UNIQUE & DEFAULT

**PostgreSQL Mastery** · Phase 2: Data Types, Schema Design & Constraints · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we build the walls that keep bad data out, a feature called constraints. You will master four ironclad rules, NOT NULL, CHECK, UNIQUE, and DEFAULT. And here is the special promise of this class. For every single constraint, we will deliberately insert data that breaks it, so you see the exact real error Postgres throws, and learn to read it with confidence. Rules that protect your data, demonstrated by breaking them live.

**Objectives:**

1. What each constraint enforces
2. Inline vs table-level syntax
3. Trigger every real error live. Navy glassmorphism, cyan glow

## Key Definitions

- **NULL** — the absence of a value (unknown/blank) - NOT the same as 0 or empty text.

## Summary (Screenshot This!)

1. Constraint = a rule enforced on every INSERT/UPDATE
2. NOT NULL = must always have a value
3. CHECK = allow row only if condition is TRUE
4. UNIQUE = no duplicates (allows NULLs unless NOT NULL)
5. DEFAULT = auto-fill when omitted (constant or expression)
6. Inline (1 col) vs table-level (many) - always NAME them
7. Error names the constraint; \d <table> shows its rule

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| null value in column "x" ... violates not-null constraint | required column empty -> provide a value |
| new row ... violates check constraint "..." | broke a business rule -> \d table, fix the value |
| duplicate key value violates unique constraint "..." | value already exists -> new value / UPDATE |
| check constraint "..." ... is violated by some row | old data breaks new rule -> clean rows first (or NOT VALID) |
| (duplicates still allowed) | forgot UNIQUE -> ALTER TABLE ... ADD CONSTRAINT ... UNIQUE (col) |

## Practice Exercises

1. BASIC: CREATE employees(name NOT NULL, salary CHECK (salary > 0))
2. BASIC: Insert with no name -> read the not-null error
3. MEDIUM: ADD UNIQUE on email -> insert twice -> read duplicate key error
4. MEDIUM: status DEFAULT
5. CHALLENGE: CHECK status IN (active,inactive,banned) -> insert

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we master Relational Integrity, the PRIMARY KEY that uniquely identifies every row, and the FOREIGN KEY that links tables and enforces referential integrity, including the powerful ON DELETE CASCADE versus RESTRICT. This is the last class of Phase 2.

---
*Thank you for learning with Real Knowledge!*
