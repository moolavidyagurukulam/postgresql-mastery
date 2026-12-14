# Class 100: Trigger Fundamentals — Row-Level vs Statement-Level, BEFORE, AFTER, and INSTEAD OF

**PostgreSQL Mastery** · Phase 8: Programmability — PL/pgSQL · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Functions run when you call them. Procedures run when you CALL them. But what if you want code to run **automatically** whenever someone inserts, updates, or deletes a row? You need a **trigger**. This class teaches you trigger fundamentals — the two-step creation process, BEFORE vs AFTER, row-level vs statement-level, OLD and NEW, TG_OP, and the return value rules that trip up everyone.

**Objectives:**

1. Two-step trigger creation (function + CREATE TRIGGER)
2. BEFORE vs AFTER timing
3. FOR EACH ROW vs FOR EACH STATEMENT
4. OLD, NEW, and TG_OP

## Key Definitions

- **Trigger** — code that fires automatically on INSERT, UPDATE, DELETE, or TRUNCATE.
- **Trigger function** — a function with `RETURNS trigger`. Contains the logic. Created first.
- **CREATE TRIGGER** — attaches the trigger function to a table and event. Created second.
- **BEFORE trigger** — fires before the data is saved. Can validate, modify, or cancel the operation.
- **AFTER trigger** — fires after the data is saved. For logging, notifications, audit trails.
- **FOR EACH ROW** — fires once per affected row. Has access to OLD and NEW.
- **FOR EACH STATEMENT** — fires once per SQL statement, regardless of how many rows. No OLD/NEW.
- **OLD** — the row before the change (available in UPDATE and DELETE, not INSERT).
- **NEW** — the row after the change (available in INSERT and UPDATE, not DELETE).
- **TG_OP** — string telling which operation fired the trigger: `'INSERT'`, `'UPDATE'`, `'DELETE'`.
- **TG_TABLE_NAME** — the name of the table the trigger is attached to.
- **IS DISTINCT FROM** — safely compares values including NULLs (unlike `!=` which fails on NULL).

## BEFORE vs AFTER

| | BEFORE | AFTER |
|:---|:---|:---|
| When | Before data is saved | After data is saved |
| Can modify data | Yes (change NEW before save) | No (too late) |
| Can cancel | Yes (RETURN NULL cancels) | No |
| Use for | Validation, default values, data cleanup | Logging, audit trails, notifications |
| Return value | RETURN NEW to allow, RETURN NULL to cancel | Ignored (but required) |

## Row-Level vs Statement-Level

| | FOR EACH ROW | FOR EACH STATEMENT |
|:---|:---|:---|
| Fires | Once per affected row | Once per SQL statement |
| OLD/NEW | Yes | No |
| Use for | Per-row logic, audit of each change | Aggregate actions, notifications |

## Summary (Screenshot This!)

1. Trigger = automatic code on INSERT/UPDATE/DELETE/TRUNCATE
2. Two steps: CREATE FUNCTION RETURNS trigger + CREATE TRIGGER ON table
3. BEFORE: validate/modify data, RETURN NEW to allow, RETURN NULL to cancel
4. AFTER: react/log after the save, return value ignored
5. FOR EACH ROW: fires per row, has OLD and NEW
6. FOR EACH STATEMENT: fires once, no OLD/NEW
7. TG_OP = 'INSERT'/'UPDATE'/'DELETE'; TG_TABLE_NAME = table name
8. IS DISTINCT FROM = safe comparison including NULLs
9. OLD: row before change (UPDATE, DELETE). NEW: row after (INSERT, UPDATE)
10. Never forget RETURN NEW in a BEFORE trigger — silent data disappearance!

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| Forgetting RETURN NEW in BEFORE trigger | Returns NULL by default → silently cancels every operation. No error, data just vanishes. |
| Wrong return type | `RETURNS void` → ERROR. Trigger functions must have `RETURNS trigger`. |
| Accessing OLD on INSERT | No old row on INSERT. Check TG_OP before accessing OLD. Same: no NEW on DELETE. |
| Recursive triggers | Trigger inserts into the same table → fires itself again → infinite loop. Use `pg_trigger_depth()` to detect. |
| Slow trigger functions | Complex queries in a trigger slow down every write on the table. Keep triggers lean. |

## Practice Exercises

1. BASIC: AFTER INSERT trigger — log every INSERT on products with new name and price.
2. BASIC: BEFORE INSERT — automatically set product names to lowercase.
3. MEDIUM: BEFORE UPDATE — reject price changes greater than 50% (RAISE EXCEPTION).
4. MEDIUM: Universal audit trigger function — handle INSERT, UPDATE, DELETE using TG_OP. Attach to all three events.
5. MEDIUM: Statement-level trigger — fires once after any UPDATE on products, RAISE NOTICE.
6. MEDIUM: Test all triggers — INSERT, UPDATE, DELETE, verify the audit log.
7. CHALLENGE: Trigger system that maintains a `product_count` table automatically — increment on INSERT, decrement on DELETE, log UPDATE if price changes more than 10%.

*Solutions are in [`materials.sql`](materials.sql).*

## Phase Complete!

Congratulations — you have completed **Phase 8: Programmability**. You can now write PL/pgSQL blocks, functions, procedures, DO blocks, set-returning functions, cursors, error handling, and triggers. Your databases can think, decide, repeat, react, and handle errors. See you in **Phase 9**.

---
*Thank you for learning with Real Knowledge!*
