# Class 87: Row-Level Locks — SELECT ... FOR UPDATE and SELECT ... FOR SHARE

**PostgreSQL Mastery** · Phase 7: Transactions, Concurrency & Locking · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Table locks are the big, heavy tool. Most of the time you do not want the whole table — you just want to safely change **one row** while everyone else keeps working on the others. For that, Postgres has a lighter, sharper tool: the **row-level lock**. This class teaches `SELECT ... FOR UPDATE` and its gentler cousin `SELECT ... FOR SHARE`, shows the famous **lost update** bug, and how row locks make it disappear.

**Objectives:**

1. Lock one row, not the table
2. Stop lost updates
3. FOR UPDATE vs FOR SHARE

## Key Definitions

- **Row-level lock** — a claim on one specific row (or a few), not the whole table. Others keep working on the other rows.
- **Lost update** — two transactions read the same value, both change it, and one write silently overwrites the other.
- **`SELECT ... FOR UPDATE`** — takes a strong row lock early, for rows you are about to change. Blocks others from updating or locking the same row.
- **`SELECT ... FOR SHARE`** — a gentle row lock: many transactions can hold it on the same row at once, but an `UPDATE` must wait for them.

## Two Facts That Make It Simple

1. `UPDATE` and `DELETE` already lock the rows they change, automatically, until the transaction ends.
2. `SELECT ... FOR UPDATE` takes that same lock **early**, on purpose — so no one changes the row in the gap between your read and your write. Plain `SELECT` readers are never blocked.

## The Lost Update (and the Fix)

| | Without FOR UPDATE | With FOR UPDATE |
|:---|:---|:---|
| A reads | 1000 | 1000 (locks row) |
| B reads | 1000 | **waits for A** |
| A writes / commits | 1100 | 1100 |
| B then | writes 1100 (stale) | reads fresh 1100 → writes 1200 |
| **Final** | **1100 (wrong!)** | **1200 (correct)** |

## FOR UPDATE vs FOR SHARE

- **FOR UPDATE** (strong) — use when you *will change* the row. Blocks other UPDATE / FOR UPDATE / FOR SHARE on that row.
- **FOR SHARE** (gentle) — use when the row must *stay the same* while you read it, but you will not change it. Many FOR SHARE coexist on one row; an UPDATE must wait for them.

> Changing it → **FOR UPDATE**. Just protecting it → **FOR SHARE**.

## Summary (Screenshot This!)

1. A row lock claims only the rows you touch, not the whole table
2. UPDATE/DELETE auto-lock their rows until COMMIT/ROLLBACK
3. `SELECT ... FOR UPDATE` takes that lock early
4. It prevents the lost update
5. Only the **same** row waits; different rows + plain reads never collide
6. FOR SHARE is gentle — many coexist, but UPDATE waits
7. Use FOR UPDATE for read-then-write-later in your own code
8. Commit quickly — the lock holds until you do

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| "read then update, no lock is fine" | That is the lost update — use `SELECT ... FOR UPDATE`. |
| "a plain SELECT locks the row" | No — only FOR UPDATE / FOR SHARE do. |
| "I can hold the lock as long as I like" | It holds until COMMIT/ROLLBACK — commit quickly. |
| "`SELECT * ... FOR UPDATE` is harmless" | With no WHERE it locks **every** row — lock only what you need. |
| "FOR SHARE lets me update later" | No — if you will change it, use FOR UPDATE from the start. |

## Practice Exercises (open 2–3 psql windows)

1. Recreate the lost update → final is 1100 (wrong).
2. Add FOR UPDATE to each first read → final is 1200 (right).
3. Same row FOR UPDATE in both → time how long B waits.
4. Different row in B → confirm no wait.
5. CHALLENGE: two FOR SHARE on the same row coexist; a 3rd session's UPDATE waits.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

What if a row is already locked and you do **not** want to wait? Picture a job queue where ten workers all grab tasks — if they all wait on the same locked row, everything crawls. Postgres has two keywords for this: **`SKIP LOCKED`** (skip busy rows) and **`NOWAIT`** (fail fast instead of waiting).

---
*Thank you for learning with Real Knowledge!*
