# Class 93: Iteration and Loops — WHILE, FOR ... IN, and Traversing Query Result Sets

**PostgreSQL Mastery** · Phase 8: Programmability — PL/pgSQL · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

We have variables and decisions. Now we add repetition. What if you need to do the same thing a hundred times? Send a reminder to every overdue customer? Apply a discount to every product in a category? This class teaches you PL/pgSQL's three loop types — **WHILE**, **FOR IN range**, and **FOR IN query** — plus the control tools **EXIT** and **CONTINUE**.

**Objectives:**

1. WHILE loops for condition-based repetition
2. FOR IN range loops for counting
3. FOR IN query loops for processing rows
4. EXIT and CONTINUE for loop control

## Key Definitions

- **WHILE condition LOOP ... END LOOP** — repeats while the condition is true; checks before each pass.
- **FOR i IN start..end LOOP** — counts through a range. The loop variable `i` is auto-declared (do NOT put it in DECLARE).
- **FOR i IN REVERSE big..small** — counts backwards. The bigger number comes first.
- **BY step** — custom increment (`FOR i IN 1..20 BY 2` gives 1, 3, 5, ...).
- **FOR record IN SELECT ... LOOP** — walks through query results row by row; the most common loop in real PL/pgSQL.
- **EXIT** — breaks out of the current loop immediately.
- **CONTINUE** — skips to the next iteration.
- **EXIT WHEN / CONTINUE WHEN** — conditional versions (combine the check and action in one line).
- **%ROWTYPE** — type-safe loop variable for a known table's rows.

## Summary (Screenshot This!)

1. WHILE condition LOOP ... END LOOP = repeat while true
2. FOR i IN start..end LOOP = count through range (i auto-declared)
3. FOR i IN REVERSE big..small = count backwards (big number first)
4. FOR i IN start..end BY step = custom increment
5. FOR rec IN SELECT ... LOOP = walk query results row by row
6. EXIT = break out of loop; CONTINUE = skip to next iteration
7. EXIT WHEN / CONTINUE WHEN = conditional loop control
8. %ROWTYPE = typed loop variable for known tables
9. Golden rule: if plain SQL can do the job in one statement, do NOT loop

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| Declaring the FOR variable | `DECLARE i integer; FOR i IN 1..5` → conflict. FOR auto-declares `i`. |
| Single dot `1.5` instead of `1..5` | `1.5` is a decimal number, not a range. Use two dots: `1..5` |
| REVERSE with wrong order | `FOR i IN REVERSE 1..5` → zero iterations. Put the big number first: `REVERSE 5..1` |
| Infinite WHILE loop | Forgetting to change the variable the WHILE checks → runs forever. Always move toward false. |
| Looping when SQL can do it | `UPDATE ... WHERE` is faster than a row-by-row loop. Loop only when each row needs different logic. |

## Practice Exercises

1. BASIC: WHILE loop — print numbers from 1 to 10.
2. BASIC: FOR IN 2..20 BY 2 — print even numbers.
3. BASIC: FOR REVERSE 10..1 — countdown.
4. MEDIUM: FOR IN query — loop through all products, print each name and price.
5. MEDIUM: FOR + IF — classify products as cheap (< 100) or expensive (> 100).
6. MEDIUM: CONTINUE WHEN to skip multiples of 3; EXIT WHEN to stop at 15.
7. CHALLENGE: Loop through products, apply 5% discount to items over 500, log old and new price, count how many were updated.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Your PL/pgSQL blocks now have decisions and repetition. In the next class, we wrap all of this into reusable packages — **custom SQL functions vs PL/pgSQL functions**, and the **volatility labels** (IMMUTABLE, STABLE, VOLATILE) that tell PostgreSQL how to optimize them. See you in **Custom Functions and Volatility**.

---
*Thank you for learning with Real Knowledge!*
