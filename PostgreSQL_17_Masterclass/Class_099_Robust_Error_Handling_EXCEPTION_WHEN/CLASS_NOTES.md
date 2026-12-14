# Class 99: Robust Error Handling — BEGIN ... EXCEPTION ... WHEN and Diagnostic Feedback

**PostgreSQL Mastery** · Phase 8: Programmability — PL/pgSQL · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Every program crashes eventually. A division by zero. A duplicate key. A foreign key violation. Without error handling, your PL/pgSQL block stops dead and rolls back everything. This class teaches you to **catch errors**, **log diagnostics**, **continue processing**, and **throw custom errors** — the tools that make your database code production-grade.

**Objectives:**

1. BEGIN ... EXCEPTION WHEN for catching errors
2. SQLSTATE and SQLERRM for error details
3. GET STACKED DIAGNOSTICS for full context
4. RAISE EXCEPTION for custom errors

## Key Definitions

- **EXCEPTION WHEN** — catches errors inside a BEGIN...END block. The inner block's work is rolled back, but the outer block survives.
- **SQLSTATE** — the five-character error code (e.g., `23505` = unique_violation, `22012` = division_by_zero).
- **SQLERRM** — the human-readable error message text.
- **GET STACKED DIAGNOSTICS** — extracts full details: MESSAGE_TEXT, DETAIL_TEXT, HINT_TEXT, CONSTRAINT_NAME, PG_EXCEPTION_CONTEXT.
- **RAISE EXCEPTION** — throws a custom error. Can include `USING HINT`, `USING DETAIL`, `USING ERRCODE`.
- **RAISE** (no arguments) — re-throws the original error after you have logged it.
- **WHEN OTHERS** — catches any error not already caught by a specific handler. Always log before swallowing.

## Common Error Names

| Error Name | SQLSTATE | When It Fires |
|:---|:---|:---|
| `unique_violation` | 23505 | Duplicate key on INSERT/UPDATE |
| `division_by_zero` | 22012 | Divide by zero |
| `no_data_found` | P0002 | SELECT INTO returned no rows |
| `foreign_key_violation` | 23503 | FK constraint broken |
| `not_null_violation` | 23502 | NULL in a NOT NULL column |
| `check_violation` | 23514 | CHECK constraint failed |

## Summary (Screenshot This!)

1. EXCEPTION WHEN catches errors in a BEGIN...END block
2. Inner block rolled back on error, outer block preserved
3. Catch specific errors first (unique_violation, division_by_zero), WHEN OTHERS last
4. SQLSTATE = 5-char code, SQLERRM = error message text
5. GET STACKED DIAGNOSTICS: MESSAGE_TEXT, CONSTRAINT_NAME, PG_EXCEPTION_CONTEXT
6. RAISE EXCEPTION 'msg' USING HINT/DETAIL/ERRCODE = custom errors
7. RAISE; (no arguments) = re-throw the original error
8. Per-row handling: put the EXCEPTION block INSIDE the loop
9. IF checks are faster than EXCEPTION for validation — use exceptions for the unexpected
10. Never silently swallow errors with `WHEN OTHERS THEN NULL`

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| `WHEN OTHERS THEN NULL` | Silently swallows every error. Bugs become invisible. Always log first. |
| EXCEPTION outside the loop | One error stops the entire loop. Put the EXCEPTION block inside the loop for per-row handling. |
| Inner variables survive rollback | Variable changes inside the inner BEGIN are undone. Declare counters in the outer block. |
| Using EXCEPTION for validation | IF checks are faster and clearer. Use exceptions for genuinely unexpected errors. |
| Catching errors you should propagate | Out of memory, permission denied — these should crash loudly. Only catch what you can handle. |

## Practice Exercises

1. BASIC: Catch `division_by_zero` in an EXCEPTION block.
2. BASIC: Catch `unique_violation` + GET STACKED DIAGNOSTICS to print the constraint name.
3. MEDIUM: Loop processing 5 items, one causes an error. Per-row exception handling so the other 4 succeed.
4. MEDIUM: Custom RAISE EXCEPTION with USING HINT and DETAIL, catch in an outer block.
5. MEDIUM: WHEN OTHERS handler — log SQLSTATE, SQLERRM, and context, then re-raise with RAISE.
6. MEDIUM: Safe insert function — tries INSERT, catches unique_violation, does UPDATE instead, returns whether it inserted or updated.
7. CHALLENGE: Batch import simulation — process an array of product names, catch duplicates and null violations separately, log each error type with full diagnostics, report final summary (inserts, duplicates, null errors).

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Your PL/pgSQL code is now production-grade — it handles errors instead of crashing. In the next class, we learn **trigger fundamentals** — automatic code that fires when data changes. Row-level vs statement-level, BEFORE and AFTER. See you in **Trigger Fundamentals**.

---
*Thank you for learning with Real Knowledge!*
