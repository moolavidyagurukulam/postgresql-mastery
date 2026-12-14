# Class 36: Bulk Data Insertion: INSERT INTO, Multi-Row Batches, and RETURNING

**PostgreSQL Mastery** · Phase 3: Basic & Intermediate SQL Queries · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass. Today we learn to get data into our tables, properly and at speed. We will write the INSERT statement, add one row, then many rows in a single fast batch, copy rows from one query straight into a table, use the RETURNING clause to capture exactly what the database generated, and see what happens when one bad row sneaks into a batch. By the end, you will load data the way professionals do — in clean, efficient, all-or-nothing batches.

**Objectives:**

1. Single-row INSERT
2. Multi-row batches
3. INSERT ... SELECT
4. RETURNING values
5. Atomicity proof

## Key Definitions

- **Batch INSERT** — loading rows in clean, fast, all-or-nothing statements.
- **IDENTITY column** — auto-numbers itself via a managed sequence.
- **Round trip** — one full request-and-reply back-and-forth between your client and the DB server.
- **Atomic** — happens as one indivisible, all-or-nothing unit — all rows go in, or none do.
- **DEFAULT** — use whatever the column is configured to use when omitted.
- **NULL** — absence of any value (shown blank in psql).
- **Set-based** — operate on the entire query result at once, no row-by-row loop.
- **INSERT** — the SQL command that adds new rows to a table.
- **RETURNING** — hand back values from the rows just inserted (like the new id).

## Drive 100 separate trips — or fill one full cart?

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| 1 Item Per Trip | Drive to store, buy 1 item, drive home, repeat 100× — leaves half-loaded state on errors! | `Slow + partial failures ❌` |
| One Full Cart (Atomic) | Everything loads in 1 trip — if anything fails, all rows roll back cleanly together! | `All-or-nothing commit ✓` |

## Summary (Screenshot This!)

1. INSERT INTO tbl (cols) VALUES adds rows
2. Comma-separate rows for multi-row batch
3. Value count matches column count in order
4. Multi-row INSERT is atomic (all or none)
5. INSERT ... SELECT copies query rows
6. DEFAULT or omit col uses default value
7. NULL violates NOT NULL constraints
8. RETURNING echoes IDs & expressions
9. Massive CSV file loads ➜ use COPY

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| INSERT has more target columns than expressions | Arity | Match column list length and row tuple values identically |
| null value in column "name" violates not-null | NOT NULL | Check DETAIL line and supply every required column |
| Syntax error between parenthesized value rows | Comma | Separate every row tuple (...), (...) with commas |
| Semicolon placed right after Row #1 | Premature End | Use commas between rows; put semicolon ONLY at the end |

## Practice Exercises

1. **EASY:** CREATE TABLE books (book_id IDENTITY, title & author NOT NULL).
2. **EASY:** Single-row INSERT 1 book with RETURNING * to inspect the full row.
3. **MEDIUM:** Multi-row INSERT 3 more books with RETURNING book_id, title.
4. **MEDIUM:** Insert with DEFAULT for author ➜ read NOT NULL error ➜ fix it.
5. **MEDIUM:** CREATE TABLE archive (title text) & INSERT ... SELECT titles.
6. **HARD:** Batch 3 rows with NULL title in row #2 ➜ prove 0 rows inserted (atomicity).
7. **CHALLENGE:** RETURNING book_id, title, length(title) AS title_length in 1 statement!

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Now that our tables have data in them, it is finally time to read it back. In the next class, we master the most used command in all of SQL — the SELECT statement. We will retrieve columns, build calculated expressions, and give our results friendly names with column aliases. I will see you in the next class — Retrieving Records.

---
*Thank you for learning with Real Knowledge!*
