# Class 91: Intro to PL/pgSQL — Language Structure, Blocks, Declarations & Context

**PostgreSQL Mastery** · Phase 8: Programmability — PL/pgSQL · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Up until now, every command you have typed into PostgreSQL has been a single instruction — one SELECT, one INSERT, one UPDATE. But what if you need a recipe? A series of steps with variables, decisions, and loops? For this, Postgres provides **PL/pgSQL** — a procedural language that lives inside the database. This class teaches you the foundation: blocks, variables, dollar quoting, SELECT INTO, FOUND, and RAISE.

**Objectives:**

1. Write your first PL/pgSQL DO block
2. Declare variables with types and defaults
3. Fetch query results into variables with SELECT INTO
4. Check FOUND and use %ROWTYPE

## Key Definitions

- **PL/pgSQL** — Procedural Language for PostgreSQL. Adds variables, conditions, loops, and error handling to SQL.
- **DO block** — `DO $$ BEGIN ... END; $$` runs anonymous PL/pgSQL code immediately without saving it.
- **Dollar quoting** — `$$` delimiters that avoid single-quote conflicts inside code blocks.
- **DECLARE** — the section where you create variables (name, type, optional default using `:=`).
- **`:=`** — the assignment operator (puts a value into a variable). `=` compares, `:=` assigns.
- **SELECT ... INTO** — fetches a query result into a variable. Must return exactly one row.
- **FOUND** — built-in boolean; `true` if the last SELECT INTO returned a row, `false` if it returned nothing.
- **%ROWTYPE** — creates a variable that holds an entire table row, accessed with dot notation (`r.name`, `r.price`).
- **RAISE NOTICE** — prints a message to the console (for debugging and output).
- **RAISE EXCEPTION** — stops the block and rolls back all changes.

## Summary (Screenshot This!)

1. PL/pgSQL = Procedural Language for PostgreSQL (variables + conditions + loops + errors)
2. Block structure: DECLARE → BEGIN → END; (DECLARE is optional)
3. DO $$ ... $$ = run anonymous block immediately
4. $$ dollar quoting = clean string delimiters (no quote escaping)
5. Variables: `name type := value;` (`:=` assigns, `=` compares)
6. SELECT ... INTO variable = fetch query result into a variable
7. FOUND = built-in boolean (true if SELECT INTO returned a row)
8. %ROWTYPE = typed variable for an entire table row (dot notation)
9. RAISE NOTICE prints messages; RAISE EXCEPTION stops and rolls back
10. Use PL/pgSQL when you need a multi-step recipe — plain SQL when one statement is enough

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| Forgetting semicolon after END | `END` without `;` → ERROR: syntax error at end of input. Every PL/pgSQL statement needs `;`. |
| Using `=` for assignment | `=` compares; `:=` assigns. `counter = 1` is a comparison, `counter := 1` puts 1 into counter. |
| Variable not declared | `x` used in BEGIN without being in DECLARE → ERROR: "x" is not a known variable. |
| RAISE without level keyword | `RAISE 'hello'` → syntax error. Must be `RAISE NOTICE 'hello'` or `RAISE EXCEPTION 'hello'`. |

## Practice Exercises

1. BASIC: DO block — declare a text variable with your name, print it with RAISE NOTICE.
2. BASIC: Declare two integers, add them into a third variable, print the sum.
3. MEDIUM: SELECT count(*) INTO a variable from any table, print the row count.
4. MEDIUM: SELECT INTO to find a product by name. Check FOUND — print different messages for found vs not found.
5. MEDIUM: Declare a variable using `products%ROWTYPE`. Fetch one row with SELECT * INTO. Print two columns with dot notation.
6. MEDIUM: Use a named dollar tag `$body$ ... $body$` instead of `$$ ... $$` — confirm it works the same.
7. CHALLENGE: Fetch the product with the highest price into a ROWTYPE variable. Check FOUND. If found, print name and price. If not, print an error.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Your PL/pgSQL blocks can now store data and print results. In the next class, we add the brain — **IF THEN ELSE** for decisions, **ELSIF** for multi-way branching, and **CASE** for clean value matching. See you in **Control Flow in PL/pgSQL**.

---
*Thank you for learning with Real Knowledge!*
