# Class 96: Anonymous Code Execution — The DO $$ ... $$ Block for Admin Scripts

**PostgreSQL Mastery** · Phase 8: Programmability — PL/pgSQL · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Functions are saved and called by name. Procedures do work with transaction control. But what if you need to run a quick script once and throw it away? Clean up orphan data, generate test rows, check every table for nulls. For this, you use the **DO block** — anonymous PL/pgSQL code that runs immediately without saving anything. This class teaches you when and how to use DO blocks, dynamic SQL with EXECUTE, and when to upgrade to a function or procedure.

**Objectives:**

1. Write DO blocks for one-time admin tasks
2. Use EXECUTE and format() for dynamic SQL
3. Know the three limitations: no parameters, no RETURN, no COMMIT

## Key Definitions

- **DO block** — `DO $$ BEGIN ... END; $$` runs PL/pgSQL anonymously. No name, no saving, no cleanup.
- **EXECUTE** — runs a SQL string built at runtime (dynamic SQL).
- **format()** — builds safe SQL strings. `%I` for identifiers (table/column names), `%L` for literals (values).
- **SQL injection** — when user input becomes part of a SQL command. EXECUTE with format prevents it.

## The Three Limitations

| DO block CANNOT... | Alternative |
|:---|:---|
| Accept parameters | Hardcode values, read from a table, or upgrade to a function |
| RETURN a value | Use RAISE NOTICE for output, or upgrade to a function |
| COMMIT/ROLLBACK | Runs in the caller's transaction; upgrade to a procedure |

## Summary (Screenshot This!)

1. DO $$ BEGIN ... END; $$ = anonymous PL/pgSQL execution
2. Same body as a function: variables, IF, FOR, WHILE, RAISE
3. No parameters, no RETURN, no COMMIT/ROLLBACK
4. Use RAISE NOTICE for output
5. EXECUTE format('...%I...%L...', var) = safe dynamic SQL
6. %I = identifier quoting (table/column names), %L = literal quoting (values)
7. Never concatenate variables directly into EXECUTE (SQL injection!)
8. DO = one-time admin: data fixes, schema checks, test data generation
9. Run the same code more than twice? → upgrade to function/procedure
10. The upgrade path is smooth — the body is identical

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| Passing parameters to DO | `DO (100) $$ ... $$` → syntax error. DO blocks have no parameters. |
| RETURN in a DO block | `RETURN 42` → ERROR. Use RAISE NOTICE for output. |
| COMMIT in a DO block | ERROR: invalid transaction termination. Upgrade to a procedure. |
| Using DO for repeated work | Copy-pasting the same DO block every week? Make it a function or procedure. |

## Practice Exercises

1. BASIC: DO block that prints "Hello from a DO block" with RAISE NOTICE.
2. BASIC: DO + FOR query — loop through all products, print each name and price.
3. MEDIUM: DO + EXECUTE — count rows in each table in the public schema using format().
4. MEDIUM: DO + FOR range — generate 20 test customers with names like "Customer 1" through "Customer 20".
5. MEDIUM: DO + FOR + IF — find products over 1000, apply 10% discount, log each change.
6. MEDIUM: DO + FOREACH — iterate over an array of table names, check if each exists in public schema.
7. CHALLENGE: Full schema report — for each table in public, count rows, find table size in bytes, print formatted report with totals at the end.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

You now know when to use DO blocks (one-time scripts) vs functions (reusable computations) vs procedures (work with transaction control). In the next class, we learn **set-returning functions** — RETURNS TABLE and RETURNS SETOF — functions that return multiple rows like a virtual table. See you in **Set-Returning Functions**.

---
*Thank you for learning with Real Knowledge!*
