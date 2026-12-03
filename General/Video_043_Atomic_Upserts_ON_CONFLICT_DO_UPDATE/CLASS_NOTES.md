# Class 43: Atomic Upserts: INSERT ... ON CONFLICT DO UPDATE (Idempotent Ingestion)

**PostgreSQL Mastery** · Phase 3: Basic & Intermediate SQL Queries · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass. Today we solve one of the most common real-world data problems — insert this row, but if it already exists, update it instead, all in one safe step. This is called an upsert, a blend of the words update and insert. We will use PostgreSQL's powerful INSERT ON CONFLICT feature, meet the special EXCLUDED table, see how to upsert many rows at once, and learn how upserts make your data loads repeatable, so running the same import twice does no harm.

**Objectives:**

1. Insert-or-update in 1 step
2. The EXCLUDED table
3. Bulk upserts
4. Repeatable data loads

## Key Definitions

- **Upsert** — insert a row, or update it instead if it already exists.
- **Unique constraint** — rule that values in a column must all be different.
- **Atomic** — the entire insert-or-update happens as one all-or-nothing step.
- **Idempotent** — running an operation once or many times gives the exact same result.
- **Conflict target** — UNIQUE/PK column deciding what counts as a clash.
- **DO NOTHING** — on a clash, skip that row quietly (no error, no change).
- **EXCLUDED** — a special table holding the row you tried to insert (the new values).

## New person ➜ save · Same person ➜ update

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| New Contact Seen | Ravi, 9876543210 → not in contacts yet → inserts cleanly as new row! | `INSERT new row ✓` |
| Existing Key Collides | Ravi, 1234567890 → conflict on key → refreshes existing number instead! | `UPDATE existing row ✓` |

## Summary (Screenshot This!)

1. Upsert = insert, or update if already exists
2. Syntax: INSERT ... ON CONFLICT (target)
3. Conflict target must be UNIQUE / PRIMARY KEY
4. DO NOTHING skips clash cleanly (no error)
5. DO UPDATE SET updates existing row
6. EXCLUDED holds incoming row values
7. Plain col = existing · EXCLUDED.col = incoming
8. Update multiple columns in one SET
9. Add WHERE in DO UPDATE for conditional updates
10. Bulk upsert many rows in 1 statement
11. Idempotent loads: safe to retry anytime! ➜ Next Class 44: Bulk Loading at Scale with COPY

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| no unique/exclusion constraint matching ON CONFLICT | Target Key | Conflict target column MUST have a UNIQUE or PK index |
| SET qty = qty ignores incoming value | Missing Prefix | Use EXCLUDED.qty to reference new incoming values |
| Writing bare ON CONFLICT DO UPDATE | Missing Target | Specify exact column(s): ON CONFLICT (sku) DO UPDATE |
| DO UPDATE written without SET | Syntax Error | Must follow with SET col = EXCLUDED.col |
| Unable to tell inserted vs updated rows | Visibility | Add RETURNING *, (xmax = 0) AS inserted! |

## Practice Exercises

1. **EASY:** Create inventory (sku UNIQUE/PK) & insert 3 products.
2. **EASY:** Try plain INSERT of existing sku & read duplicate key error.
3. **MEDIUM:** Repeat with ON CONFLICT DO NOTHING ➜ confirm INSERT 0 0.
4. **MEDIUM:** Use DO UPDATE SET qty = inventory.qty + EXCLUDED.qty ... RETURNING.
5. **HARD:** Bulk upsert 3 rows (2 existing + 1 new) in one statement.
6. **HARD:** Add a WHERE clause to DO UPDATE to cap the quantity.
7. **CHALLENGE:** Run the same upsert 3× in a row & prove table stays identical (idempotence)!

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class — **Class 44: Bulk Loading at Scale: The COPY Command (CSV, TSV, and High-Speed STDIN)** — Earlier we learned to insert rows a few at a time. But what if you have a file with a million rows to load, like a spreadsheet exported as a CSV?

---
*Thank you for learning with Real Knowledge!*
