# Class 84: Concurrency Anomalies: Dirty Reads, Non-Repeatable Reads, and Phantom Reads

**PostgreSQL Mastery** · Phase 7: Transactions, Concurrency & Locking · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

In the last class you learned to group steps into one safe transaction. But what happens when two people run their transactions at the very same moment, on the same rows? Strange things can happen: you might read data that was never really saved, or read the same row twice and get two different answers. These surprises have names. This class introduces the three most famous ones — the **dirty read**, the **non-repeatable read**, and the **phantom read** — so you can spot them before they corrupt your data.

**Objectives:**

1. Dirty read
2. Non-repeatable read
3. Phantom read

## Key Definitions

- **Concurrency** — many transactions running at the same time on the same data.
- **Anomaly** — a wrong or surprising result caused by timing between transactions.
- **Dirty read** — reading a change another transaction made but has not saved yet. If they cancel, you read a "ghost". **Postgres always prevents this.**
- **Non-repeatable read** — you read a row, someone else changes and commits it, and reading that *same row* again gives a *different value*. Possible at the default level.
- **Phantom read** — you run a search, someone else adds a matching row and commits, and running the *same search* again shows a *new row*. Possible at the default level.

## Memory Hook

> **Dirty = unsaved data · Non-repeatable = a changed row · Phantom = a new row**

## The Three at the Default Level (READ COMMITTED)

| Anomaly | What goes wrong | Happens by default? |
|:---|:---|:---|
| Dirty read | read UNSAVED data | **No** — always prevented |
| Non-repeatable read | a row's VALUE changes under you | **Yes** — possible |
| Phantom read | a NEW row appears in a repeated search | **Yes** — possible |

## Summary (Screenshot This!)

1. Concurrency = many transactions at once on the same data
2. Anomalies are SILENT — no error, just a wrong answer
3. Dirty read = unsaved data → Postgres ALWAYS prevents it
4. Non-repeatable read = same row, different value → possible by default
5. Phantom read = a new row appears → possible by default
6. Hook: dirty = unsaved, non-repeatable = changed row, phantom = new row
7. A plain `BEGIN` does NOT stop the last two
8. The real fix = isolation levels (next class)

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| "I'll get an error message" | No — the query succeeds; the answer is silently wrong. That is the danger. |
| "READ UNCOMMITTED enables dirty reads" | Postgres accepts it but still behaves as READ COMMITTED, so dirty reads never happen. |
| "Just wrapping in BEGIN fixes it" | The default level still allows non-repeatable and phantom reads. |
| "It worked in my one test" | These appear only on unlucky timing — test with real concurrency (two windows). |

## Practice Exercises (open TWO psql windows)

1. BASIC: In both sessions run `SHOW transaction_isolation;`
2. BASIC: Recreate the dirty-read test — confirm Session B sees the OLD value.
3. MEDIUM: Recreate the non-repeatable read — the value changes between A's two reads.
4. MEDIUM: Recreate the phantom read — a new row appears in A's second count.
5. CHALLENGE: Write which ONE anomaly Postgres prevented, and which TWO still need isolation levels.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Two anomalies — the non-repeatable read and the phantom read — are still waiting to bite. How do we stop them? We turn a single dial called the **isolation level**. Next you will learn the three levels you will actually use — READ COMMITTED, REPEATABLE READ, and SERIALIZABLE — which problems each one removes, and what it costs in speed.

---
*Thank you for learning with Real Knowledge!*
