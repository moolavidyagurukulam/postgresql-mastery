# Class 5: High-Level Architecture Overview: The Big-Picture Blueprint & the 7 Layers

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we open the hood of the Postgres engine and draw its big-picture blueprint. You will see the seven layers that work together every time you ask Postgres for data, how a request flows from your app all the way down to the disk and back. This single diagram is the mental map that makes every future class click into place.

## Key Definitions

- **Executor** — the worker that runs the plan and produces the real rows.
- **Storage layer** — data on disk, organized as databases -> tables -> 8 KB pages.
- **WAL** — Write-Ahead Log: record the change in a log BEFORE applying it, so a crash can be recovered.
- **Background processes** — quiet helper programs that keep Postgres healthy and fast.
- **SELECT version();** — asks Postgres to report its exact version.
- **Daemon** — a background program with no window, always running quietly.

## Summary (Screenshot This!)

1. Client-server model over port 5432
2. One master listens; each client gets a backend
3. Parser (grammar) -> Planner (fastest route) -> Executor (runs it)
4. Shared buffers = hot data in fast memory
5. Storage = permanent data on disk (8 KB pages)
6. WAL logs changes first = crash-safe
7. Background processes keep it clean & fast

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| could not connect to server: Connection refused | Connection/Process layer -> server down or wrong port 5432 |
| syntax error at or near "..." | Query Processing (Parser) -> your SQL grammar is wrong |
| database system was not properly shut down; automatic recovery in progress | WAL layer -> Postgres is replaying the log to recover (this is GOOD) |
| database is not accepting commands to avoid wraparound | Background/Autovacuum -> vacuum was neglected |

## Practice Exercises

1. BASIC: List the 7 layers in order
2. BASIC: What does a backend process do?
3. MEDIUM: Parser vs Planner - the difference
4. MEDIUM: Why does WAL make Postgres crash-safe?
5. CHALLENGE: Slow query - name 2 layers to investigate + why

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we zoom into the very first layer and study it deeply, the process and daemon layer. A daemon is simply a background program that runs with no window, quietly waiting to do work.

---
*Thank you for learning with Real Knowledge!*
