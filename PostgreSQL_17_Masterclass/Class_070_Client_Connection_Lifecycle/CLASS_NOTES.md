# Class 70: The Client Connection Lifecycle: One Process Per Connection & Why Pooling Matters

**PostgreSQL Mastery** · Phase 5: Deep Dive: Internal Storage, MVCC & WAL Internals · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. In this class we look at what actually happens on the server every time you connect to PostgreSQL. One whole operating system process just for you. Let us see why that matters and what to do about it.

**Objectives:**

1. Postmaster fork() model
2. Connection memory & limits
3. PgBouncer pooling

## Key Definitions

- **Backend** — the OS process PostgreSQL starts to serve ONE connection.
- **Process** — a running program with its own slice of memory.
- **Fork** — the OS creates a new child process (here, your backend).
- **pg_stat_activity** — a live view of every server process and what it is doing.
- **Connection pool** — a few reusable connections shared by many requests.

## Process-Per-Connection vs Thread-Per-Connection

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Process-Per-Conn (PostgreSQL) | Full memory isolation — a segfault stays local; higher 5–10 MB cost solved by pooling. | `Safe isolation + PgBouncer ✓` |
| Thread-Per-Conn (MySQL) | Lightweight threads share memory & fast start, but one bug risks crashing whole process. | `Shared process threads` |

## Summary (Screenshot This!)

1. 1 connection = 1 OS backend forked by Postmaster
2. pg_stat_activity reveals every live connection
3. max_connections = 100 (3 superuser reserved)
4. States: active → idle → idle in transaction (danger!)
5. PgBouncer transaction mode solves connection scaling

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| Cranking SET max_connections = 1000 | RAM / CPU | Crashes or thrashes locks — keep 100–200 + add PgBouncer |
| Leaking unclosed connections in app code | Exhaustion | Close inside try/finally or pooled clients |
| Leaving BEGIN open idle over lunch | VACUUM Stall | Configure idle_in_transaction_session_timeout |
| Setting PgBouncer pool_size = 500 | Defeats Pool | Right-size backend pool near cores × 2–4 (20–50) |

## Practice Exercises

1. **BASIC:** Find your own PID, state & start time in pg_stat_activity
2. **BASIC:** Calculate available regular slots from max_connections - superuser_reserved
3. **MEDIUM:** Open a 2nd psql window, count 2 client backends, close & verify 1 left
4. **MEDIUM:** Check statement_timeout & idle_in_transaction_session_timeout defaults

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class we start a whole new chapter: indexes and query plans. We will learn how PostgreSQL can find a row among millions without reading every single one. See you there.

---
*Thank you for learning with Real Knowledge!*
