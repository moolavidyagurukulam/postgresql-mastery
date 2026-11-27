# Class 32: Table Definition DDL: CREATE TABLE, ALTER TABLE & Safe Column Additions

**PostgreSQL Mastery** · Phase 2: Data Types, Schema Design & Constraints · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we get fully hands-on and learn the commands that build and reshape your tables, a family called D-D-L. You will master CREATE TABLE to build a table from scratch, ALTER TABLE to safely add, drop, rename, and retype columns on a live system, and the crucial difference between DROP TABLE and TRUNCATE, plus CASCADE versus RESTRICT. Every command runs live on the terminal, with real input and real output.

**Objectives:**

1. CREATE TABLE fully
2. ALTER TABLE safely
3. DROP vs TRUNCATE, CASCADE vs RESTRICT. Navy glassmorphism, cyan glow

## Key Definitions

- **Meta-command** — a backslash (\) shortcut in psql, NOT SQL. \d <table> shows its structure.
- **NOT NULL** — the column can never be empty.
- **USING <expr>** — how to convert each existing value to the new type (a cast).

## Summary (Screenshot This!)

1. DDL = structure commands: CREATE / ALTER / DROP
2. CREATE TABLE = columns + types + defaults + IF NOT EXISTS
3. ALTER TABLE = add/drop/rename/retype columns safely
4. USING = how to convert values on a type change
5. SET/DROP DEFAULT and NOT NULL manage column rules
6. DROP = remove the table | TRUNCATE = empty it, keep it
7. RESTRICT = safe default | CASCADE = also drops dependents

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| column "points" of relation "users" already exists | re-adding -> ADD COLUMN IF NOT EXISTS |
| cannot drop table ... because other objects depend on it | dependents exist -> drop them first, or CASCADE |
| column "x" cannot be cast automatically to type integer | type change not automatic -> add USING x::integer |
| column "name" contains null values | SET NOT NULL with empty rows -> fill rows first, then SET NOT NULL |
| relation "users" already exists | CREATE of existing table -> CREATE TABLE IF NOT EXISTS |

## Practice Exercises

1. BASIC: CREATE members(id, name NOT NULL, join_date DEFAULT today)
2. BASIC: ADD COLUMN tier TEXT DEFAULT
3. MEDIUM: RENAME name -> full_name; ALTER tier TYPE TEXT
4. MEDIUM: SET NOT NULL on full_name; ADD COLUMN IF NOT EXISTS email
5. CHALLENGE: CREATE orders referencing members, DROP TABLE members (read error), then DROP ... CASCADE

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we master Ironclad Constraints, the rules NOT NULL, CHECK, UNIQUE, and DEFAULT that stop bad data from ever entering your tables, and we will trigger each real error live. Thank you for learning with Real Knowledge.

---
*Thank you for learning with Real Knowledge!*
