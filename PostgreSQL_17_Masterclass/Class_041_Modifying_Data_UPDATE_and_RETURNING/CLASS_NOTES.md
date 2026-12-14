# Class 41: Modifying Data: UPDATE, Conditional Updates, and the RETURNING Clause

**PostgreSQL Mastery** · Phase 3: Basic & Intermediate SQL Queries · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass. So far we have added rows and read them back. Today we learn to change rows that already exist, using the UPDATE statement. We will change a price, mark a customer's email as updated, and update values based on their own current value. Most importantly, we will learn the one habit that separates safe professionals from people who accidentally overwrite a whole table — always controlling exactly which rows an UPDATE touches.

**Objectives:**

1. Change rows safely
2. Vital WHERE belt
3. Verify with RETURNING
4. Preview workflow

## Key Definitions

- **CRUD** — Create, Read, Update, Delete — UPDATE is the U.
- **In place** — modify existing row values cleanly without deleting and re-inserting.
- **No WHERE** — EVERY row changes with zero warnings.
- **price** — price * 1.10 uses the row's existing value. Always read UPDATE 1!
- **Expression** — a formula using current values, built-in functions, or CASE logic.
- **Transaction** — changes you can COMMIT (keep) or ROLLBACK (undo) cleanly as one unit.
- **UPDATE** — the SQL command that changes values in rows that already exist.
- **SET** — the part that assigns new values to columns.
- **RETURNING (on UPDATE)** — hand back the changed rows so you can see what happened.
- **Expression in SET** — a formula for the new value (can use the current value).

## Find the Row First, Then Edit the Cell

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Safe Cursor Edit | WHERE picks row #1 → updates ONLY that cell 1200 → 1320. | `Exact row targeted ✓` |
| Blind Edit (No WHERE) | Selects entire column and pastes 0 into every single cell at once! | `Every cell wiped ❌` |

## Summary (Screenshot This!)

1. UPDATE table SET col = val WHERE cond
2. No WHERE = changes EVERY row!
3. SET accepts expressions & CASE
4. Update multiple columns with commas
5. RETURNING reveals updated rows
6. Preview with SELECT first always
7. Read UPDATE n as your safety check
8. Wrap risky edits in BEGIN ... ROLLBACK
9. Always write IS NULL, never = NULL
10. Next: Class 42 — DELETE vs TRUNCATE

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| UPDATE products SET price = 0; (no WHERE) | No Filter | Updates EVERY row silently — always verify WHERE first |
| invalid input syntax for type numeric | Type Error | Pass numeric/date literals matching column type cleanly |
| WHERE email = NULL hits UPDATE 0 | NULL Logic | Always write IS NULL or IS NOT NULL |
| Ignoring returned UPDATE 5000 tag | Blind Commit | Inspect count + RETURNING before running COMMIT |
| Running risky updates in autocommit | No Undo | Wrap multi-row edits in BEGIN; ... ROLLBACK/COMMIT; |

## Practice Exercises

1. **BASIC:** Update Pen price to 20 with RETURNING.
2. **BASIC:** Give all products a 5% raise & confirm count.
3. **MEDIUM:** Preview the raise with SELECT first.
4. **MEDIUM:** Update 2 customer columns (name + email) in one SET.
5. **HARD:** CASE in SET: 10% off >1000, 5% raise otherwise.
6. **HARD:** Update a missing product & read UPDATE 0.
7. **CHALLENGE:** BEGIN → UPDATE without WHERE → ROLLBACK & prove revert.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class — **Class 42: Deleting Data: DELETE vs TRUNCATE TABLE (Dead Tuples vs Deallocation)** — Today we learn to remove data, and we meet two commands that both delete rows but work in completely different ways — DELETE and TRUNCATE. We will learn when to use each, why DELETE leaves behind what are called dead tuples, why TRUNCATE instantly frees the space instead, and the safety habits that stop you from wiping a whole table by accident.

---
*Thank you for learning with Real Knowledge!*
