# Class 89: Deadlocks — Why They Occur, Detection, and How to Prevent Them

**PostgreSQL Mastery** · Phase 7: Transactions, Concurrency & Locking · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

A **deadlock** happens when two transactions get stuck in a hopeless hug: each holds a lock the other needs, and neither will let go. Left alone they would wait forever. This class shows exactly how a deadlock forms, how Postgres detects and breaks it automatically, and the one simple habit that prevents almost every deadlock you will ever meet.

**Objectives:**

1. How a deadlock forms
2. How Postgres detects it
3. The one habit that prevents them

## Key Definitions

- **Deadlock** — two or more transactions each waiting for a lock another holds, in a circle, so none can continue.
- **Circular wait** — A waits for B, and B waits for A. (Normal waiting is a straight line with a front; a deadlock is a loop with no front.)
- **deadlock_timeout** — how long a transaction waits before Postgres checks for a deadlock (default **1 second**).
- **Victim** — the one transaction Postgres cancels to break the circle.

## How a Deadlock Forms (4 steps)

1. A: `UPDATE row 1` → A locks row 1
2. B: `UPDATE row 2` → B locks row 2
3. A: `UPDATE row 2` → A **waits** (B holds it)
4. B: `UPDATE row 1` → B **waits** (A holds it) → **deadlock**

Root cause: **A took 1→2, B took 2→1 — opposite order.**

## The Real Error

```
ERROR:  deadlock detected
DETAIL:  Process 429 waits for ShareLock on transaction 863; blocked by process 437.
Process 437 waits for ShareLock on transaction 862; blocked by process 429.
HINT:  See server log for query details.
CONTEXT:  while updating tuple (0,2) in relation "accounts"
```

The victim is **rolled back**; the other transaction **commits** normally. This is Postgres self-healing — **not a crash**.

## How Postgres Breaks It

1. A transaction waits for a lock ~1 second (`deadlock_timeout = 1s`)
2. Postgres checks the wait graph for a **circle**
3. Circle found → pick a **victim** (cheapest to undo)
4. Cancel + `ROLLBACK` the victim → `deadlock detected`
5. Everyone else is freed instantly

## The Golden Rule (Prevention)

> **Always acquire locks in the same consistent order in every transaction (e.g. lowest id first).**

If both transactions touch the smaller id before the larger one, whoever gets the first row also gets the second — the other simply waits in a normal line. No circle can form.

## Summary (Screenshot This!)

1. Deadlock = a circle of waiting (A↔B)
2. Cause: locking the same rows in different orders
3. Postgres auto-detects it (~1s, `deadlock_timeout`)
4. It cancels one victim → `deadlock detected` → frees the rest
5. Never lasts forever; not a crash
6. Golden rule: lock rows in the same order (lowest id first)
7. Keep transactions short
8. Catch the error and retry (it usually works)

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| "`deadlock detected` = crash" | No — Postgres self-healed; only the victim was undone. |
| "Postgres has a bug" | No — your code locked rows in opposite orders. |
| "just let the victim fail" | Retry it — the retry usually succeeds. |
| "long transactions are fine" | They hold locks longer → more deadlocks → keep them short. |
| "any lock order is OK" | Different orders are the root cause — pick one order everywhere. |

## Practice Exercises (open TWO psql windows)

1. Set up an accounts table with two rows.
2. Cause a deadlock (A: 1 then 2 ; B: 2 then 1) → see `deadlock detected`.
3. Read the error → which process was the victim, which survived?
4. Prevent it → both update id=1 first, then id=2 → both COMMIT.
5. CHALLENGE: `SHOW deadlock_timeout;` — explain what a very high value would do.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

So far every lock has been on rows or tables — on real data. Sometimes you want to lock an *idea* instead: a task, a section of your own code, so only one server runs it at a time. For that, Postgres gives you **advisory locks** (`pg_advisory_lock`) — locks you control entirely, for your own purposes.

---
*Thank you for learning with Real Knowledge!*
