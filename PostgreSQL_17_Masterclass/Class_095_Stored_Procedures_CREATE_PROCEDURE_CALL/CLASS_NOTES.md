# Class 95: Stored Procedures — CREATE PROCEDURE, CALL, and Transaction Control

**PostgreSQL Mastery** · Phase 8: Programmability — PL/pgSQL · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Functions return a value. But what if you need to **do work** — transfer money between accounts, process a batch of orders, run a nightly cleanup — and save progress along the way? Functions cannot COMMIT inside their body. For this, PostgreSQL gives you **procedures**. This class teaches you CREATE PROCEDURE, CALL, transaction control inside procedures, and when to choose a procedure over a function.

**Objectives:**

1. CREATE PROCEDURE and CALL syntax
2. COMMIT and ROLLBACK inside a procedure
3. INOUT parameters to send data back
4. Function vs procedure — when to use which

## Key Definitions

- **Procedure** — a named PL/pgSQL block called with `CALL`. No RETURNS clause. Designed for doing work, not computing values.
- **CALL** — the keyword to run a procedure. Never use SELECT on a procedure.
- **COMMIT inside a procedure** — the killer feature. Saves progress mid-execution. Only works at top level (not inside an explicit transaction block).
- **INOUT parameter** — the only way to get data back from a procedure (since there is no RETURNS).
- **Atomic procedure** — one without internal COMMIT/ROLLBACK. Runs inside the caller's transaction.
- **Non-atomic procedure** — one that COMMIT/ROLLBACKs internally. Must be called at top level.

## Function vs Procedure

| | Function | Procedure |
|:---|:---|:---|
| Called with | SELECT, in expressions | CALL (standalone only) |
| Returns | A value (RETURNS clause) | Nothing (use INOUT for data back) |
| COMMIT/ROLLBACK inside | No (ERROR: invalid transaction termination) | Yes (the killer feature) |
| Use in WHERE/JOIN | Yes | No |
| Use for | Computing values | Doing work, batch processing |

## Summary (Screenshot This!)

1. CREATE PROCEDURE: no RETURNS clause
2. CALL proc_name(): not SELECT
3. COMMIT/ROLLBACK inside: YES (the killer feature)
4. COMMIT only works when called at top level (not inside BEGIN...END block)
5. INOUT: only way to get data back from a procedure
6. Functions = compute + return. Procedures = do work + save progress
7. Batch + COMMIT every N rows = classic procedure pattern
8. RAISE EXCEPTION = stop + rollback uncommitted changes
9. Cannot use procedure in SELECT/WHERE/expressions
10. CALL cannot be part of another statement

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| `SELECT transfer_money(1,2,100)` | ERROR: is a procedure. Use `CALL transfer_money(1,2,100)`. |
| `CREATE PROCEDURE ... RETURNS int` | Procedures have no RETURNS clause. Use INOUT to send data back. |
| CALL inside explicit transaction | `BEGIN; CALL proc_with_commit(); COMMIT;` → ERROR: invalid transaction termination. |
| COMMIT inside a function | Functions cannot commit. If you need to save progress, use a procedure. |
| CALL as part of a statement | `INSERT INTO log SELECT CALL my_proc()` → ERROR. CALL is standalone only. |

## Practice Exercises

1. BASIC: Create procedure `log_message(msg text)` — INSERT into audit_log with current timestamp.
2. BASIC: CALL your procedure and verify the row with SELECT.
3. MEDIUM: Safe transfer procedure with balance checking — RAISE EXCEPTION if funds insufficient.
4. MEDIUM: Test safe transfer — valid and invalid. Verify balances did not change on failure.
5. MEDIUM: Batch discount procedure — loop through products, COMMIT every 5 items.
6. MEDIUM: Try COMMIT inside a function — read and explain the error.
7. CHALLENGE: INOUT procedure — process unpaid orders, mark as paid, COMMIT after each, return total amount via INOUT parameter.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

You now have both tools — functions compute, procedures act. In the next class, we go back to something quick and practical — the **DO block** for one-time admin scripts. Anonymous code that runs once and disappears, perfect for data fixes and migrations. See you in **Anonymous Code Execution**.

---
*Thank you for learning with Real Knowledge!*
