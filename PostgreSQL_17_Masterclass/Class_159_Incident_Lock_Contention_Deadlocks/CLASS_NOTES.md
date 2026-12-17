# Class 159: Incident — Lock Contention & Deadlocks

**PostgreSQL Mastery** · Phase 14 — Capstone Projects & Graduation · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. The application is slow. Queries are piling up. Nothing seems to complete. You check p-g stat activity and see dozens of queries in state 'active' but all waiting on locks. This is lock contention. And when two transactions wait for each other — that is a deadlock. Today you learn to find, fix, and prevent both. These are the most common production incidents after disk full.

## Summary (Screenshot This!)

1. Row-level locks: FOR UPDATE, FOR SHARE — lock individual rows
2. Table-level locks: ACCESS SHARE for reads, ROW EXCLUSIVE for writes, ACCESS EXCLUSIVE for ALTER TABLE and VACUUM FULL
3. The key rule: reads never block reads
4. Writes block writes on the same row
5. DDL operations block everything
6. Most contention comes from long-running transactions holding row locks
7. Keep transactions short — do not hold transactions open while waiting for user input
8. Use lock timeout so queries fail fast instead of waiting forever
9. Use idle in transaction session timeout to kill abandoned transactions

## Practice Exercises

1. BASIC: Run and understand: `SELECT`
2. BASIC: Run and understand: `SELECT pg_cancel_backend(12300);`
3. MEDIUM: Run and understand: `SELECT pg_try_advisory_lock(12345);`
4. MEDIUM: Run and understand: `SET lock_timeout = '5s';`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

the scariest incident of all

---
*Thank you for learning with Real Knowledge!*
