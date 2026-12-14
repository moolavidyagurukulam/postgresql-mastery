# Class 42: Deleting Data: DELETE vs TRUNCATE TABLE (Dead Tuples vs Deallocation)

**PostgreSQL Mastery** · Phase 3: Basic & Intermediate SQL Queries · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass. Today we learn to remove data, and we meet two commands that both delete rows but work in completely different ways — DELETE and TRUNCATE. We will learn when to use each, why DELETE leaves behind what are called dead tuples, why TRUNCATE instantly frees the space instead, and the safety habits that stop you from wiping a whole table by accident. We will even measure the speed difference live. Removing data is powerful, so we will do it carefully and deliberately.

**Objectives:**

1. DELETE chosen rows
2. TRUNCATE table fast
3. Dead tuples & VACUUM
4. ~40× speed comparison

## Key Definitions

- **CRUD** — Create, Read, Update, Delete — DELETE is the D!
- **Staging table** — temporary holding table filled during loads, then wiped clean.
- **No WHERE** — deletes EVERY row with zero warnings.
- **Dead tuple** — a deleted row version still occupying disk space until cleanup.
- **Deallocation** — returning ALL table storage pages to the OS in one step (0 dead tuples).
- **Soft delete** — reversible removal keeping full audit history.
- **RESTART IDENTITY** — also reset the table

## Erasing Specific Words vs Flipping the Board

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| DELETE = Hand Eraser | Erases targeted rows row-by-row, leaving dead tuples until VACUUM cleans them. | `Per-row · dead tuples left` |
| TRUNCATE = Flip Board | Flips instantly to a spotless clean board — reclaims disk space immediately! | `Zero bloat · instant reset ✓` |

## Summary (Screenshot This!)

1. DELETE removes chosen rows via WHERE
2. No WHERE wipes every row silently
3. DELETE leaves dead tuples → VACUUM cleans
4. TRUNCATE frees all storage pages instantly
5. TRUNCATE is ~40× faster on 100k+ rows
6. RESTART IDENTITY resets auto IDs
7. FK refs require joint truncate or CASCADE
8. Both DELETE & TRUNCATE support ROLLBACK
9. Soft delete uses deleted_at for undo/audit
10. Always preview with SELECT first
11. CRUD complete: Create Read Update Delete ✓
12. Next: Class 43 — ON CONFLICT DO UPDATE

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| DELETE FROM orders; with no WHERE | Wipes EVERY row silently — preview with SELECT & wrap in BEGIN |
| TRUNCATE parent blocked by Foreign Key | Include referencing child tables or CASCADE deliberately |
| Writing TRUNCATE t WHERE id < 10 | Syntax error — TRUNCATE never takes WHERE; use DELETE |
| Table stays huge after heavy DELETE | Deleted rows stay as dead tuples until VACUUM reclaims them |
| Deleting without BEGIN in production | Always start a transaction so wrong row counts can ROLLBACK |

## Practice Exercises

1. **BASIC:** DELETE cancelled order with RETURNING.
2. **BASIC:** Preview that delete first with matching SELECT.
3. **MEDIUM:** Fill a test table → TRUNCATE → confirm count is 0.
4. **MEDIUM:** TRUNCATE RESTART IDENTITY → verify next ID is 1.
5. **HARD:** BEGIN → DELETE without WHERE → ROLLBACK.
6. **HARD:** Benchmark DELETE 100k rows vs TRUNCATE 100k rows.
7. **CHALLENGE:** Add deleted_at → soft-delete 1 row → query active rows.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class — **Class 43: Atomic Upserts: INSERT ... ON CONFLICT DO UPDATE (Idempotent Ingestion)** — Today we solve one of the most common real-world data problems — insert this row, but if it already exists, update it instead, all in one safe step. This is called an upsert, a blend of the words update and insert.

---
*Thank you for learning with Real Knowledge!*
