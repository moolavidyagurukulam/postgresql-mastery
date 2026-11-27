# Class 6: The Process & Daemon Layer: Postmaster, Dedicated Backends & Auxiliary Workers

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we open the engine and look inside. We answer one question. When Postgres is running on a server, what is actually running? The surprising answer is not one program, but a whole family of cooperating programs called processes. By the end of this class, you will know the boss process, called the postmaster, the dedicated worker that serves your connection, and the silent helper workers that keep everything healthy.

## Key Definitions

- **Process** — a running program the OS manages, with its own private memory and ID number.
- **Daemon** — a background process that runs continuously, waiting for work, with no screen attached.
- **Bind** — claim a network port so clients can knock on it.
- **Auxiliary workers** — background processes that maintain health - you never talk to them directly.
- **PID** — the operating system ID number for one process.
- **View** — a ready-made virtual table you can SELECT from.

## Summary (Screenshot This!)

1. Postgres = a FAMILY of processes, not one program
2. Process = running program + private memory + PID
3. Daemon = silent background process waiting for work
4. postmaster = supervisor, starts first, listens on 5432
5. fork -> backend = one process per connection
6. Background workers: checkpointer, bgwriter, WAL writer, autovacuum
7. Watch it live: ps and pg_stat_activity

## Practice Exercises

1. BASIC: One sentence - what does the postmaster do?
2. BASIC: Daemon vs backend in your own words
3. MEDIUM: From the ps output, which PID is the parent and how do you know?
4. MEDIUM: Why can 100 idle connections still hurt a server?
5. CHALLENGE: Draw the process family tree - postmaster + 5 labeled children

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we go one layer deeper into memory. We will discover how these processes share one big pool of memory called shared buffers, and how each backend also gets its own private scratch memory called work mem.

---
*Thank you for learning with Real Knowledge!*
