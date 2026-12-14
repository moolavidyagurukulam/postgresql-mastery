# Class 83: Transactions in Action: BEGIN, COMMIT, ROLLBACK, and SAVEPOINT

**PostgreSQL Mastery** · Phase 7: Transactions, Concurrency & Locking · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Imagine you send money from one bank account to another. First the money leaves your account. Then it reaches your friend's account. But what if the power goes out right in the middle? The money has left you and reached no one. It is simply gone. A transaction is the one feature that stops this nightmare. In this class you learn four simple words — BEGIN, COMMIT, ROLLBACK, and SAVEPOINT — that let you group many steps into one safe block that happens fully, or not at all.

**Objectives:**

1. Group steps safely into one unit
2. Save or undo a whole block
3. Undo just one part

## Key Definitions

- **Transaction** — a group of steps that all succeed together, or all fail together. Nothing in between.
- **Atomic** — all-or-nothing: the whole group happens, or none of it does. (The "A" in ACID.)
- **ACID** — four promises of a transaction: Atomic, Consistent, Isolated, Durable.
- **BEGIN** — starts a transaction. The psql prompt then shows a star: `p7c=*#`.
- **COMMIT** — saves every step in the block at once, permanently.
- **ROLLBACK** — undoes the whole block; your big "undo" button.
- **Auto-commit** — even without BEGIN, Postgres wraps each lone command in its own tiny BEGIN...COMMIT, so it saves right away.
- **SAVEPOINT** — an undo point *inside* a transaction, like a checkpoint in a video game.

## The Four Commands at a Glance

| Command | Plain meaning |
|:---|:---|
| `BEGIN;` | Start grouping steps. Nothing is final yet. |
| `COMMIT;` | Save the whole group for real. |
| `ROLLBACK;` | Throw the whole group away. |
| `SAVEPOINT sp1;` | Drop a checkpoint you can return to. |
| `ROLLBACK TO SAVEPOINT sp1;` | Undo only the steps after that checkpoint. |

## Summary (Screenshot This!)

1. A transaction is steps that ALL succeed or ALL fail together
2. BEGIN starts it (the prompt shows `p7c=*#`)
3. COMMIT saves the whole block at once
4. ROLLBACK undoes the whole block (big undo button)
5. No BEGIN? Each command auto-commits by itself
6. SAVEPOINT + ROLLBACK TO = undo just one part
7. After an error the block is aborted — type ROLLBACK to recover
8. One word to remember: ATOMIC (all-or-nothing)

## Common Mistakes

| Mistake | What you see / what to do |
|:---|:---|
| A command fails inside a transaction | `ERROR: relation "..." does not exist`, then every next command says `current transaction is aborted, commands ignored until end of transaction block`. Prompt turns to `p7c=!#`. Fix: type `ROLLBACK`, then start again. |
| Forgetting to COMMIT | Your changes are not saved and you may block other users. Always finish with COMMIT or ROLLBACK. |
| Breaking a rule (e.g. balance below zero) | `ERROR: new row for relation "accounts" violates check constraint "accounts_balance_check"`. The whole transaction is undone. Fix the data — do not remove the safety rule. |

## Practice Exercises

1. BASIC: Create a small accounts table with 2 people and balances.
2. BASIC: BEGIN, move 50 from one person to the other, COMMIT, then check balances.
3. MEDIUM: BEGIN, make a wrong change, ROLLBACK, confirm the data went back.
4. MEDIUM: Inside a transaction use a SAVEPOINT, make two changes, ROLLBACK TO the savepoint, keep only the first change.
5. CHALLENGE: Cause a "transaction is aborted" error, recover with ROLLBACK, then redo it correctly.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

A new question appears: what happens when two people run their transactions at the very same moment, on the same rows? Strange things can go wrong — like reading data that was never really saved. Those are called **concurrency anomalies** (Dirty Reads, Non-Repeatable Reads, and Phantom Reads), and they are our next topic.

---
*Thank you for learning with Real Knowledge!*
