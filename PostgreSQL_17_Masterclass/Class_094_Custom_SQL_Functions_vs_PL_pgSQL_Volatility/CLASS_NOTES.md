# Class 94: Writing Custom SQL Functions vs PL/pgSQL — Volatility (IMMUTABLE, STABLE, VOLATILE)

**PostgreSQL Mastery** · Phase 8: Programmability — PL/pgSQL · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

We have been writing DO blocks — anonymous PL/pgSQL code that runs once and disappears. But what if you need the same logic again tomorrow? You wrap it in a **function**. This class teaches you two kinds of functions — **SQL functions** (simple, inlinable) and **PL/pgSQL functions** (full procedural code) — and the **volatility labels** that tell PostgreSQL how aggressively it can cache and optimize your function.

**Objectives:**

1. SQL functions vs PL/pgSQL functions — when to use which
2. IMMUTABLE, STABLE, VOLATILE — what they mean and why they matter
3. Default parameters and function overloading

## Key Definitions

- **SQL function** — `LANGUAGE SQL`. Holds a single query. Can be inlined by the planner for maximum speed.
- **PL/pgSQL function** — `LANGUAGE plpgsql`. Full procedural code with variables, loops, decisions.
- **IMMUTABLE** — same inputs always give the same output, forever. Safe for indexes and aggressive caching (e.g., a math formula).
- **STABLE** — same output within one query. For functions that read the database but do not modify it.
- **VOLATILE** — output can change anytime (default). For functions that modify data, use `random()`, `now()`, etc.
- **Inlining** — the planner replaces the function call with the SQL inside it. Only works for SQL functions.
- **CREATE OR REPLACE** — creates the function or updates it if it already exists. Always use this.
- **DROP FUNCTION** — removes a function. Must include parameter types if overloaded.

## SQL vs PL/pgSQL — When to Use Which

| | SQL Function | PL/pgSQL Function |
|:---|:---|:---|
| Body | Single query | Variables, IF, FOR, WHILE, RAISE |
| Inlinable | Yes (planner can inline) | No |
| Speed | Fastest (no overhead) | Slight overhead |
| Use when | One SELECT is enough | Multi-step logic needed |

## Volatility Quick Reference

| Label | Meaning | Examples | Can use in INDEX? |
|:---|:---|:---|:---|
| IMMUTABLE | Same inputs → same output forever | `add_tax(100, 18)`, `lower('ABC')` | Yes |
| STABLE | Same output within one query | `get_price('Keyboard')`, reads DB | No |
| VOLATILE | Can change anytime (default) | `random()`, `now()`, INSERTs | No |

**Never lie about volatility** — marking a table-reading function as IMMUTABLE gives stale cached results.

## Summary (Screenshot This!)

1. SQL functions hold a single query, can be inlined — fastest option
2. PL/pgSQL functions hold full procedural code — use when you need variables/loops/decisions
3. IMMUTABLE = same inputs → same output forever (safe for indexes)
4. STABLE = same output within one query (reads DB, no modifications)
5. VOLATILE = can change anytime (default if not specified)
6. Never lie about volatility — stale cache = wrong answers
7. RETURN sends back the value in PL/pgSQL
8. CREATE OR REPLACE to safely update existing functions
9. Default parameters: `price numeric DEFAULT 0`
10. If one SELECT can express it, use a SQL function for maximum performance

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| PL/pgSQL when SQL works | If the body is just `RETURN (SELECT ...)`, make it SQL. You lose inlining for no reason. |
| Table-reading function marked IMMUTABLE | Reads database = at least STABLE. IMMUTABLE lies cause stale cached results. |
| Missing RETURN in PL/pgSQL | ERROR: control reached end of function without RETURN. Every code path must end with RETURN. |
| Not specifying volatility | Default is VOLATILE (safe but slow). Label correctly for better performance. |
| CREATE FUNCTION without OR REPLACE | ERROR if function exists. Always use CREATE OR REPLACE. |

## Practice Exercises

1. BASIC: SQL function `rupees_to_dollars(amount)` — divide by 83, mark IMMUTABLE.
2. BASIC: PL/pgSQL `classify_price(numeric)` — IF ranges → cheap / medium / expensive.
3. MEDIUM: STABLE SQL function — product name → price lookup.
4. MEDIUM: IMMUTABLE function + CREATE INDEX on the expression.
5. MEDIUM: Function with DEFAULT parameter — call with and without the argument.
6. MEDIUM: Function using `random()` inside — what volatility should it be?
7. CHALLENGE: PL/pgSQL `order_summary(customer_id)` — loop through orders, calculate total and count, return formatted text. What volatility?

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

You can now create and optimize reusable functions. In the next class, we learn **stored procedures** — CREATE PROCEDURE and CALL — which are designed for doing work instead of returning values, with a killer feature: they can **COMMIT and ROLLBACK** inside their body. See you in **Stored Procedures**.

---
*Thank you for learning with Real Knowledge!*
