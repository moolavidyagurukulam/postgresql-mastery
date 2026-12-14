# Class 88: Non-Blocking Concurrency — SKIP LOCKED and NOWAIT for Job Queues

**PostgreSQL Mastery** · Phase 7: Transactions, Concurrency & Locking · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

`SELECT ... FOR UPDATE` has a catch: if a row is already locked, your query **waits**. Sometimes waiting is the wrong thing to do — imagine ten workers pulling jobs from one table; you do not want nine of them stuck waiting on the same job. This class teaches two tiny keywords, **`NOWAIT`** and **`SKIP LOCKED`**, that let a query refuse to wait — and turn Postgres into a fast, fair job queue.

**Objectives:**

1. Fail fast with NOWAIT
2. Skip busy rows with SKIP LOCKED
3. Build a job queue

## Key Definitions

- **Non-blocking** — the query refuses to sit and wait for a locked row.
- **`SELECT ... FOR UPDATE NOWAIT`** — if any requested row is locked, fail **instantly** with an error instead of waiting.
- **`SELECT ... FOR UPDATE SKIP LOCKED`** — silently **skip** locked rows and return only the free ones you could lock (no error, no waiting).

Both still lock the rows they *do* return.

## The Real Error (NOWAIT)

```
ERROR:  could not obtain lock on row in relation "jobs"
```

Your code catches this and decides what to do (try another row, or retry later).

## The Job-Queue Pattern (the real-world use)

Every worker runs the **same** query:

```sql
SELECT id, task FROM jobs
WHERE status = 'pending'
ORDER BY id
FOR UPDATE SKIP LOCKED
LIMIT 1;
```

Two workers at the same moment → Worker A gets job 1, Worker B gets job 2 (it skips the locked job 1). Add 10 or 100 workers and each simply takes the next free job — no waiting, no collisions.

## NOWAIT vs SKIP LOCKED

| | NOWAIT | SKIP LOCKED |
|:---|:---|:---|
| When a row is locked | **fail** instantly (error) | **skip** it, return free rows |
| Use for | one **specific** row | **any** free row from a pile |
| Example | editing one record → "busy, try again" | job queues, email outbox, payments |
| Your code handles | catching the error | possibly **zero** rows ("no work now") |

## Summary (Screenshot This!)

1. Plain `FOR UPDATE` waits when a row is locked
2. `NOWAIT` → locked? fail instantly with an error
3. `SKIP LOCKED` → skip locked rows, return only free ones
4. `NOWAIT` → one specific row, fail fast
5. `SKIP LOCKED` → any free row from a pile (job queues)
6. Queue pattern: `FOR UPDATE SKIP LOCKED` + `ORDER BY` + `LIMIT`
7. Many workers grab different jobs in parallel — no collisions
8. Always mark a job done and COMMIT (never run twice)

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| "plain FOR UPDATE for a queue" | All workers wait on row 1 — use SKIP LOCKED. |
| "no ORDER BY needed" | Jobs taken in random order — add ORDER BY. |
| "no LIMIT needed" | One worker grabs the whole pile — add LIMIT. |
| "the job marks itself done" | It doesn't — UPDATE status + COMMIT, or it runs again. |
| "NOWAIT and SKIP LOCKED are the same" | NOWAIT errors (catch it); SKIP LOCKED returns fewer/zero rows (handle empty). |

## Practice Exercises (open TWO psql windows)

1. Create a jobs table with 3 pending rows.
2. A holds job 1 → B: `FOR UPDATE NOWAIT` → instant error.
3. A holds job 1 → B: `FOR UPDATE SKIP LOCKED` → gets jobs 2 and 3.
4. Queue query (`SKIP LOCKED LIMIT 1`) in two sessions → different jobs.
5. CHALLENGE: mark done + COMMIT → prove no job is taken twice.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

There is a darker side to locking: what if two transactions each hold a lock the other wants, and neither will let go? They freeze forever — a **deadlock**. Next you will learn why deadlocks happen, how Postgres detects and breaks them, and the simple habit that prevents them.

---
*Thank you for learning with Real Knowledge!*
