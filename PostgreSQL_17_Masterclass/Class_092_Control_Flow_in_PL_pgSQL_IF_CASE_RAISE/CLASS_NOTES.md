# Class 92: Control Flow in PL/pgSQL — IF ... THEN ... ELSE, CASE, and RAISE NOTICE

**PostgreSQL Mastery** · Phase 8: Programmability — PL/pgSQL · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

In the last class, we wrote our first PL/pgSQL blocks with variables and RAISE NOTICE. But those blocks ran straight through — every line in order, no decisions. Real code needs to choose: if this, do that; otherwise, do something else. This class teaches you PL/pgSQL's decision-making tools — **IF**, **ELSIF**, **CASE**, and **RAISE** at different levels.

**Objectives:**

1. Branch with IF / THEN / ELSIF / ELSE / END IF
2. Match values with CASE / WHEN / END CASE
3. Use RAISE NOTICE with % placeholders

## Key Definitions

- **IF ... THEN ... END IF** — the basic decision: run a block of code only if the condition is true.
- **ELSIF** — one word (E-L-S-I-F, not ELSEIF, not ELSE IF). Adds extra conditions after IF.
- **ELSE** — the fallback when no IF or ELSIF matched.
- **END IF;** — two words with a semicolon. Closes the IF block.
- **CASE variable WHEN ... THEN ... END CASE** — exact value matching on one variable.
- **IS NULL** — the correct way to check for NULL. Never use `= NULL` (it is never true).
- **RAISE NOTICE** — informational message with `%` placeholders, filled left to right.
- **RAISE WARNING** — a warning that shows but does not stop execution.
- **RAISE EXCEPTION** — stops execution and rolls back changes.

## Summary (Screenshot This!)

1. IF / THEN / ELSIF / ELSE / END IF = PL/pgSQL's decision maker
2. First true branch wins, rest skipped
3. ELSIF = one word (E-L-S-I-F) — not ELSEIF or ELSE IF
4. END IF; = two words + semicolon
5. CASE statement: exact value matching, closed with END CASE;
6. IS NULL (never `= NULL` — it is never true)
7. RAISE NOTICE with % placeholders, filled left to right
8. Use IF for ranges, complex conditions, and null checks
9. Use CASE for one variable with exact matches
10. Nesting: two levels max, then break into separate functions

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| `ENDIF;` as one word | ERROR: syntax error. It is two words: `END IF;` |
| `ELSEIF` or `ELSE IF` | Both are syntax errors. The keyword is `ELSIF` — one word. |
| Forgetting `END CASE;` | ERROR: syntax error at or near "END". Always close with `END CASE;` |
| `= NULL` instead of `IS NULL` | `= NULL` is never true. Use `IS NULL` for null checks. |

## Practice Exercises

1. BASIC: IF THEN ELSE — check if a number is positive, negative, or zero; print the result.
2. BASIC: ELSIF grade chain — assign letter grades (A ≥ 90, B ≥ 70, C ≥ 50, D ≥ 30, F below).
3. MEDIUM: CASE — map day names (Monday–Friday → weekday, Saturday/Sunday → weekend).
4. MEDIUM: Fetch a product price with SELECT INTO, use IF to print cheap / medium / expensive.
5. MEDIUM: IS NULL check — fetch an email, print different messages for null vs not null.
6. MEDIUM: RAISE NOTICE with three `%` placeholders — formatted order summary (name, count, total).
7. CHALLENGE: Fetch a customer by name, check FOUND, fetch their total orders, nested IF to classify as premium (> 1000) / regular (> 0) / inactive (0 or null).

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Your PL/pgSQL blocks can now think and decide. In the next class, we add repetition — **WHILE loops**, **FOR loops** that count through ranges, and **FOR IN** loops that walk through query results row by row. See you in **Iteration and Loops**.

---
*Thank you for learning with Real Knowledge!*
