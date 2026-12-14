# Class 85: Transaction Isolation Levels — READ COMMITTED vs REPEATABLE READ vs SERIALIZABLE

**PostgreSQL Mastery** · Phase 7: Transactions, Concurrency & Locking · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Last class you met three silent problems — the dirty, non-repeatable, and phantom reads — and saw that Postgres allows the last two by default. This class gives you the cure: a single setting called the **isolation level**. Think of it as a safety dial. Turn it up, and Postgres protects your transaction from more timing problems. You will learn the three levels you actually use, exactly what each one stops, and what it costs.

**Objectives:**

1. What each level stops
2. The cost of each
3. Which to pick

## Key Definitions

- **Isolation level** — how strongly Postgres protects your transaction from other transactions' timing.
- **READ COMMITTED** (default) — each statement sees only data already saved when that statement began. Fast; still allows non-repeatable and phantom reads.
- **REPEATABLE READ** — takes one frozen **snapshot** at your first query; the whole transaction reads from it. Blocks non-repeatable and phantom reads.
- **SERIALIZABLE** — strictest; makes concurrent transactions behave as if they ran one after another. Also blocks write-skew.
- **Snapshot** — a frozen "photo" of the data, taken at your first query.
- **Write-skew** — two changes that are each fine alone but wrong together (e.g. both doctors sign off when the rule needs one on call).
- **Serialization error** — Postgres cancels a transaction to protect your data and asks you to retry.

## The Master Table (Screenshot This!)

| Level | Dirty | Non-repeatable | Phantom | Write-skew | Cost |
|:---|:---:|:---:|:---:|:---:|:---|
| READ COMMITTED | blocked | allowed | allowed | allowed | fastest |
| REPEATABLE READ | blocked | **blocked** | **blocked** | allowed | medium |
| SERIALIZABLE | blocked | blocked | blocked | **blocked** | may retry |

*Down = safer, but more chance of a retry.*

## Real Errors You Will See

- REPEATABLE READ, two writers on one row →
  `ERROR: could not serialize access due to concurrent update`
- SERIALIZABLE write-skew →
  `ERROR: could not serialize access due to read/write dependencies among transactions`
  `HINT: The transaction might succeed if retried.`

Both are **protection, not bugs**. The fix is always the same: catch the error and run the transaction again.

## Summary

1. The isolation level sets how strongly Postgres protects your transaction
2. Three you use: READ COMMITTED, REPEATABLE READ, SERIALIZABLE
3. READ COMMITTED (default, fast) blocks dirty reads only
4. REPEATABLE READ takes a frozen snapshot → blocks non-repeatable + phantom
5. SERIALIZABLE also blocks write-skew → acts like one-by-one
6. More safety → you may get a serialization error
7. For REPEATABLE READ / SERIALIZABLE writes, always add retry logic
8. Match the level to the job: loose for lookups, strict for money and rules

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| "SERIALIZABLE everywhere is safest" | It adds overhead and retries — use it only where needed. |
| "I don't need retry logic" | RR/SERIALIZABLE writes can fail with a serialization error — always retry. |
| "REPEATABLE READ stops write-skew" | No — only SERIALIZABLE catches that hidden clash. |
| "I can set the level any time" | Set it right after BEGIN, before the first query (snapshot time). |
| "READ COMMITTED can stop non-repeatable reads" | No — raise the level. |

## Practice Exercises (open TWO psql windows)

1. REPEATABLE READ: read a row, have the other window update + commit, read again → value unchanged.
2. Same with `COUNT(*)` → phantom gone.
3. Two REPEATABLE READ writers on one row → `could not serialize access due to concurrent update`.
4. Build the doctors table and reproduce write-skew at SERIALIZABLE.
5. CHALLENGE: write your retry rule in plain words (roll back and run the whole transaction again).

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

There is a second way Postgres keeps data safe when many users write at once: **locks**. Every update quietly takes a lock on something, and sometimes those locks make others wait. Next you will open that hidden world — **table-level locks**, from the gentle ones that let readers through to the strict ones that block everything.

---
*Thank you for learning with Real Knowledge!*
