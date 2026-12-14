# Class 66: Hidden System Columns: xmin, xmax, cmin, cmax, and ctid Unmasked

**PostgreSQL Mastery** · Phase 5: Deep Dive: Internal Storage, MVCC & WAL Internals · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. Every table you create secretly has extra columns you never defined. These are hidden system columns that PostgreSQL uses for its own bookkeeping. In the MVCC class we met xmin and xmax. Today we unmask all of them: xmin, xmax, c-min, c-max, the ctid, and tableoid. You will learn exactly what each one means, how to read them in a SELECT, and how they help you understand and debug what PostgreSQL is doing behind the scenes. These columns are your window into how the engine really sees your rows.

**Objectives:**

1. 6 hidden columns on every table
2. Read them live in SELECT
3. Debug MVCC & partitions

## Key Definitions

- **System columns** — hidden bookkeeping columns PostgreSQL automatically stores on every row.
- **cmin** — 0-based command number inside one transaction so later commands see earlier ones.
- **backend_xid** — active transaction ID currently running in a backend process.
- **Freezing** — replacing aging xmin values with a special frozen marker so they survive wraparound.
- **Hidden column** — exists on the table but is not shown by SELECT *; name it to see it.
- **cmin/cmax** — command id - which statement inside one transaction created/removed the row.
- **regclass** — a cast that turns a table OID into its readable table name.

## Summary (Screenshot This!)

1. Every table has 6 hidden system columns
2. SELECT * hides them — name explicitly
3. ctid = (page, item) changes on UPDATE
4. xmin = creator · xmax = killer (0=alive)
5. cmin / cmax = command order in txn
6. tableoid::regclass = table / partition name
7. Diagnose MVCC, bloat & partitions
8. Never use as app IDs — use PRIMARY KEY
9. XIDs wrap at ~4B → VACUUM freezes old xmins

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| Running SELECT * expecting system columns | Visibility | Hidden by design — name ctid, xmin, tableoid explicitly |
| Saving ctid as a permanent application foreign key | Mutates | ctid changes on UPDATE/VACUUM — always use PRIMARY KEY |
| Treating xmin like a wall-clock timestamp | Transaction ID | It is an XID counter — add real timestamptz columns |
| Assuming xmin never wraps around or changes | 32-bit XID | VACUUM FREEZE replaces old XIDs near ~2B–4B |

## Practice Exercises

1. **BASIC:** Insert 2 rows in 1 statement; select ctid, xmin, xmax (shared xmin!)
2. **BASIC:** Query tableoid::regclass to see table name
3. **MEDIUM:** BEGIN → 2 inserts → select cmin (confirm 0 & 1)
4. **MEDIUM:** Update 1 row & confirm its xmin bumped
5. **MEDIUM:** Create 2 partitions & trace each row via tableoid::regclass
6. **CHALLENGE:** Explain why ctid, xmin, and tableoid are not permanent app IDs

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we learn how PostgreSQL writes every change to a log before applying it to the actual data, and how that log enables crash recovery. I will see you in the next class.

---
*Thank you for learning with Real Knowledge!*
