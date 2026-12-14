# Class 90: Advisory Locks — pg_advisory_lock for Application Coordination

**PostgreSQL Mastery** · Phase 7: Transactions, Concurrency & Locking · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Every lock so far protects *data* — a row or a table. Sometimes you need to lock something that is not data at all. Imagine five copies of your app running, and a nightly report that must run **only once**. How do you make sure only one copy runs it? For this, Postgres gives you the **advisory lock**: a lock on a *number you choose*, with a meaning only your application knows. This class teaches you to coordinate many servers with one function call.

**Objectives:**

1. Lock an idea, not data
2. Session vs transaction locks
3. The single-runner pattern

## Key Definitions

- **Advisory lock** — a lock identified by a number (a *key*) you choose. Postgres only tracks who holds the key; the meaning is your application's agreement.
- **User-space** — you control it, for your own purposes (it does not protect any row or table).
- **`pg_advisory_lock(key)`** — session lock; held until you `pg_advisory_unlock(key)` or the connection closes.
- **`pg_advisory_xact_lock(key)`** — transaction lock; auto-released at COMMIT/ROLLBACK (safer, nothing to forget).
- **`pg_try_advisory_lock(key)`** — tries **without waiting**; returns `true` if you got it, `false` if someone else holds it.

## Session vs Transaction Locks

| | `pg_advisory_lock` (session) | `pg_advisory_xact_lock` (transaction) |
|:---|:---|:---|
| Released when | you call `pg_advisory_unlock` or disconnect | the transaction ends (COMMIT/ROLLBACK) |
| Risk | forget to unlock → key stays held | none — auto-released |
| Use when | you must hold across many transactions | **most jobs (the default choice)** |

## The Single-Runner Pattern (run a job once across many servers)

```
IF pg_try_advisory_lock(job_key) THEN      -- try, do not wait
    -- I am the one winner
    ... run the nightly report ...
    pg_advisory_unlock(job_key);
ELSE
    -- someone else is running it -> skip
END IF
```

Five servers call `pg_try_advisory_lock(99)` → one gets `true` (runs the job), four get `false` (skip). The job runs **exactly once**.

## Summary (Screenshot This!)

1. An advisory lock is a lock on a number you choose, not on any row or table
2. Postgres only tracks who holds the key — the meaning is your app's agreement
3. `pg_advisory_lock` = session lock (unlock or disconnect)
4. `pg_advisory_xact_lock` = auto-released at COMMIT/ROLLBACK (safer)
5. `pg_try_advisory_lock` = no waiting; returns true/false
6. Use them for coordination, **not** to protect data
7. Single-runner: try the lock → one winner runs, the rest skip
8. Prefer the transaction version; plan your key numbers

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| "session lock, forgot to unlock" | Key stays held — prefer xact lock, or always unlock. |
| "it protects my data" | No — rows can still be edited; it only coordinates code that checks the key. |
| "any key number is fine" | Two features sharing a key block each other — plan your keys. |
| "`try_advisory_lock` waits" | It returns `false` instantly — handle the false. |
| "hold it a long time" | Everyone needing that key stalls — hold briefly. |

## Practice Exercises (open TWO psql windows)

1. A: `pg_advisory_lock(42)` → B: `pg_try_advisory_lock(42)` = false.
2. A: `pg_advisory_unlock(42)` → B: try again = true.
3. View it in `pg_locks` (`locktype = 'advisory'`).
4. `pg_advisory_xact_lock` in a transaction → gone after COMMIT (no unlock).
5. CHALLENGE: write the single-runner logic with `pg_try_advisory_lock`.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Phase

You have completed the entire **Concurrency** phase — transactions, isolation levels, anomalies, table and row locks, non-blocking queues, deadlocks, and advisory locks. Next we open an exciting new door: **programming inside the database itself** with **PL/pgSQL** — functions, loops, and logic that live in Postgres.

---
*Thank you for learning with Real Knowledge!*
