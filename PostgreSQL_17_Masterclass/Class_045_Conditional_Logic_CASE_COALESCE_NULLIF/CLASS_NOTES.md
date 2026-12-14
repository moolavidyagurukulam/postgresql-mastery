# Class 45: Conditional SQL Logic: CASE ... WHEN, COALESCE, and NULLIF

**PostgreSQL Mastery** · Phase 3: Basic & Intermediate SQL Queries · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. Today we add decision-making to our queries. We will learn three tools that let SQL choose values on the fly. CASE, which works like if-then-else inside a query, to label or bucket rows. COALESCE, which fills in the first value that is not missing, perfect for replacing blanks with a friendly default. And NULLIF, which turns an unwanted value into null, with a neat trick for avoiding divide-by-zero errors. These three make your results smarter and cleaner.

**Objectives:**

1. If-then-else: CASE
2. Fill blanks: COALESCE
3. Safe zero guard: NULLIF

## Key Definitions

- **COALESCE** — returns the first argument that is NOT NULL.
- **NULLIF(a, b)** — returns NULL if a = b; otherwise returns a.
- **Conditional logic** — letting the query choose different values depending on the data.
- **NULL** — a missing or unknown value.
- **CASE** — if-then-else inside a query; always close it with END.
- **COALESCE(a, b, c)** — returns the first value that is NOT null.

## Counter, Pocket Check & Bouncer

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| CASE = Ticket Counter | Walks signs top-to-bottom; first matching window handles your row & stops. | `First WHEN true wins ✓` |
| COALESCE = Pocket Check | Tries Wallet → Pocket → Reserve; takes the very first non-empty one. | `COALESCE(a, b, 'default')` |
| NULLIF = Door Bouncer | Sees a dangerous value (like 0) and politely swaps it to NULL before math crashes. | `NULLIF(x, 0) → NULL` |

## Summary (Screenshot This!)

1. CASE = if-then-else: WHEN/THEN/ELSE/END
2. Searched vs Simple CASE forms
3. First true WHEN top-to-bottom wins
4. No match & no ELSE = NULL
5. COALESCE = first non-null value
6. Multi-arg COALESCE builds fallback chains
7. COALESCE skips NULL only (not '')
8. NULLIF(a, b) = NULL if equal, else a
9. Safe divide: x / NULLIF(divisor, 0)
10. CASE works in SELECT, UPDATE, ORDER, GROUP

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| Forgetting END at the end of CASE | Always close every CASE with END (syntax error otherwise) |
| Omitting ELSE when a default is expected | Unmatched rows become NULL — add explicit ELSE 'Other' |
| Expecting NULLIF(a, b) to coalesce | NULLIF returns NULL when a=b; pair with COALESCE if needed |
| Passing empty string '' to COALESCE | '' is NOT NULL — use COALESCE(NULLIF(col,''), 'fallback') ✓ |

## Practice Exercises

1. **BASIC:** Searched CASE → premium / mid / budget.
2. **BASIC:** Simple CASE → friendly order status labels.
3. **MEDIUM:** Multi-value COALESCE(email, phone, 'no contact info').
4. **MEDIUM:** Safe division with NULLIF(divisor, 0).
5. **MEDIUM:** Run CASE without ELSE (observe NULL), then add ELSE.
6. **MEDIUM:** Skip empty strings via COALESCE(NULLIF(col, ''), 'fallback').
7. **CHALLENGE:** Combine CASE + GROUP BY for a price-tier summary report.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class — **Class 46: The Concept of Joins: Cartesian Products and the INNER JOIN** — Today we take the single biggest step in all of SQL, combining data from more than one table. Real databases split related information across separate tables, customers in one, their orders in another.

---
*Thank you for learning with Real Knowledge!*
