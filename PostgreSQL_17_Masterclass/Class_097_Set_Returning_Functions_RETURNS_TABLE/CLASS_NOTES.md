# Class 97: Set-Returning Functions — RETURNS TABLE and RETURNS SETOF for Multi-Row Results

**PostgreSQL Mastery** · Phase 8: Programmability — PL/pgSQL · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

So far, our functions have returned one value — a number, a text string, a boolean. But what if your function needs to return **multiple rows**, like a table? Find all products above a threshold. List all overdue customers. Generate a daily sales report. This class teaches you **RETURNS TABLE** (custom output columns) and **RETURNS SETOF** (match an existing table), plus the row-emission tools RETURN QUERY and RETURN NEXT.

**Objectives:**

1. RETURNS TABLE for custom output columns
2. RETURNS SETOF for existing table types
3. RETURN QUERY vs RETURN NEXT
4. Set-returning functions as parameterized views

## Key Definitions

- **RETURNS TABLE(col type, ...)** — defines custom output columns. You control exactly what comes out.
- **RETURNS SETOF type** — returns rows matching an existing table or composite type.
- **RETURN QUERY** — emits all rows from a query at once. Simplest approach.
- **RETURN NEXT** — emits one row at a time. For custom row-by-row logic (set output columns, then RETURN NEXT).
- **Bare RETURN** — a plain `RETURN;` with no value at the end signals "done, no more rows."
- **Parameterized view** — a set-returning function is like a view that takes arguments.

## RETURNS TABLE vs RETURNS SETOF

| | RETURNS TABLE | RETURNS SETOF |
|:---|:---|:---|
| Columns | Custom (you define them) | Matches existing table |
| Use when | You want specific output columns | You want all columns from a table |
| Flexibility | Full control | Tied to table structure |

## Summary (Screenshot This!)

1. RETURNS TABLE(col type, ...) = custom output columns
2. RETURNS SETOF type = matches existing table columns
3. RETURN QUERY SELECT ... = emit entire query result at once
4. RETURN NEXT = emit one row (set columns, then RETURN NEXT)
5. Bare RETURN at the end = done, no more rows
6. Called with: `SELECT * FROM my_func()` — in the FROM clause like a table
7. Can WHERE, JOIN, ORDER BY, LIMIT the result
8. Use table aliases inside to avoid column name conflicts
9. SQL RETURNS TABLE = fastest (can be inlined)
10. If you do not need parameters, consider a view instead — simpler

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| Missing bare RETURN at the end | After your last RETURN NEXT, add a plain `RETURN;` to signal done. |
| Column name conflicts | Output column names can clash with table column names. Use table aliases (`p.name`). |
| `SELECT my_func(500)` without FROM | Returns a single composite value, not rows. Write `SELECT * FROM my_func(500)`. |
| Unset output columns | If you define 3 output columns and only set 2 before RETURN NEXT, the third is NULL. |
| Case-sensitive column names | `product_Name` and `product_name` may not match. Be consistent. |

## Practice Exercises

1. BASIC: SQL RETURNS TABLE — products above a price threshold (name, price columns).
2. BASIC: RETURNS SETOF products — filter by name LIKE pattern.
3. MEDIUM: PL/pgSQL + RETURN QUERY — products with a calculated `discounted_price` column.
4. MEDIUM: PL/pgSQL + RETURN NEXT — generate a number sequence with each number and its square.
5. MEDIUM: Use your set-returning function in a JOIN with another table.
6. MEDIUM: Mode parameter — summary mode returns name and price, detail mode returns all columns plus computed fields.
7. CHALLENGE: Daily sales report function (date range) — date, order count, total amount for each day, including days with zero sales.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Your functions can now return entire result sets. In the next class, we learn **cursors** — a way to process massive query results without loading them all into memory at once. See you in **Cursors**.

---
*Thank you for learning with Real Knowledge!*
