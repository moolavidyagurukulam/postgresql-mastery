# Class 134: Transaction ID Wraparound & Freeze

**PostgreSQL Mastery** · Phase 11 — Routine Maintenance · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is the scariest topic in Postgres maintenance. Transaction I-D wraparound. Every transaction in Postgres gets a number — the transaction I-D. These numbers go up: one, two, three, all the way to about 2 billion. When they reach 2 billion, they wrap around back to zero. If this happens without preparation, Postgres does something drastic — it shuts down the entire database to prevent data loss. No reads. No writes. Complete shutdown. The only way to prevent this is VACUUM with FREEZE.

## Summary (Screenshot This!)

1. Postgres uses a 32-bit counter — about 4.2 billion values
2. At any moment, 2 billion I-Ds are in the past and 2 billion are in the future
3. When a transaction writes a row, it stamps the row with its XID
4. MVCC uses this stamp to decide visibility
5. The problem: as new transactions consume I-Ds, old stamps get closer to the wraparound boundary
6. If they cross it, past rows suddenly look like future rows — invisible
7. Postgres prevents this by shutting down before it happens
8. When VACUUM freezes a row, it marks it with a special frozen transaction I-D
9. A frozen row is visible to ALL transactions, past and future

## Practice Exercises

1. BASIC: Run and understand: `SELECT datname,`
2. BASIC: Run and understand: `VACUUM FREEZE orders;`
3. MEDIUM: Run and understand: `SELECT c.relname,`
4. MEDIUM: Run and understand: `SELECT c.relname,`
5. MEDIUM: Run and understand: `SELECT datname,`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we learn p-g stat activity — the live dashboard of everything happening inside your database right now

---
*Thank you for learning with Real Knowledge!*
