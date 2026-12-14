# Class 98: Cursors — Fetching Massive Datasets Without Blowing Up Memory

**PostgreSQL Mastery** · Phase 8: Programmability — PL/pgSQL · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

When you run `SELECT * FROM` a ten-million-row table, PostgreSQL loads all ten million rows into memory before giving you the first one. If the table is large enough, your application runs out of memory. The solution is a **cursor** — a pointer that lets you read rows in controlled batches. This class teaches you PL/pgSQL cursors, SQL cursors, bound and unbound cursors, and SCROLL for backwards navigation.

**Objectives:**

1. PL/pgSQL cursors — DECLARE, OPEN, FETCH, CLOSE
2. SQL cursors in transactions
3. Bound vs unbound cursors
4. SCROLL for backwards movement

## Key Definitions

- **Cursor** — a pointer into a query result. Lets you read rows one at a time or in batches.
- **Unbound cursor** — declared as `refcursor`, query given at OPEN time (`OPEN cur FOR SELECT ...`).
- **Bound cursor** — query written in DECLARE (`cur CURSOR FOR SELECT ...`). Just `OPEN cur` to run it.
- **FETCH INTO** — reads the next row into a variable. Check `NOT FOUND` to detect the end.
- **SCROLL cursor** — allows backwards movement (FETCH PRIOR, FIRST, LAST, ABSOLUTE). Uses more memory.
- **NO SCROLL** — forward only (the default). Less memory.
- **FOR record IN cursor LOOP** — auto-opens, auto-fetches, auto-closes. The simplest form.
- **SQL cursor** — `DECLARE name CURSOR FOR SELECT ...` inside a transaction. `FETCH N FROM name` retrieves N rows at a time.

## PL/pgSQL vs SQL Cursors

| | PL/pgSQL Cursor | SQL Cursor |
|:---|:---|:---|
| Where | Inside DO blocks / functions | In a transaction (BEGIN...COMMIT) |
| Syntax | OPEN, FETCH INTO, CLOSE | DECLARE CURSOR, FETCH N FROM, CLOSE |
| Transaction | Automatic (DO block is a transaction) | Must be inside explicit BEGIN |
| Batch size | One row at a time (or FOR loop) | FETCH N (batch of N rows) |

## Summary (Screenshot This!)

1. Cursor = pointer into query result, read rows in batches
2. PL/pgSQL: DECLARE refcursor → OPEN FOR → FETCH INTO → CLOSE
3. Bound cursor: query in DECLARE, just OPEN (can reference variables)
4. SQL cursor: BEGIN; DECLARE CURSOR; FETCH N FROM; CLOSE; COMMIT;
5. SCROLL: FETCH PRIOR, FIRST, LAST, ABSOLUTE N (more memory)
6. NO SCROLL (default): forward only, less memory
7. FOR rec IN cursor LOOP = auto OPEN, FETCH, CLOSE (simplest)
8. FOUND = false after last row fetched
9. Use cursors only for genuinely large results with batch control
10. For everything else, FOR IN query is simpler and faster

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| SQL cursor outside a transaction | ERROR: DECLARE CURSOR can only be used in transaction blocks. Need BEGIN first. |
| Forgetting to CLOSE | Open cursors hold server memory + possible locks. Always CLOSE. FOR IN cursor auto-closes. |
| Cursor for small results | 100 rows? Just SELECT them all. Cursors add overhead — use only for genuinely large results. |
| FETCH without checking FOUND | After FETCH, check `NOT FOUND`. Without it, you process a NULL row → wrong results. |

## Practice Exercises

1. BASIC: Manual cursor — OPEN, FETCH loop, CLOSE, print all products one by one.
2. BASIC: Bound cursor with a price threshold parameter — loop through matching products.
3. MEDIUM: SQL cursor in a transaction — FETCH 2 at a time.
4. MEDIUM: SCROLL cursor — practice FETCH FIRST, FETCH LAST, FETCH PRIOR, FETCH ABSOLUTE.
5. MEDIUM: Cursor + counting — how many expensive vs cheap products?
6. MEDIUM: Compare cursor vs FOR IN query — time both with `clock_timestamp()`.
7. CHALLENGE: Function that accepts a refcursor parameter, opens a cursor, returns the cursor name so the caller can fetch from it.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

You can now handle datasets of any size. In the next class, we learn **robust error handling** — BEGIN EXCEPTION WHEN blocks that catch errors, log them, and keep your code running instead of crashing. See you in **Error Handling**.

---
*Thank you for learning with Real Knowledge!*
