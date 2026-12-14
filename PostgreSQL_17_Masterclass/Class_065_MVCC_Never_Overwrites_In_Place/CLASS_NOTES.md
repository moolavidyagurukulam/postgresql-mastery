# Class 65: MVCC: Why PostgreSQL Never Overwrites Data in Place

**PostgreSQL Mastery** · Phase 5: Deep Dive: Internal Storage, MVCC & WAL Internals · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. Today we meet one of the most important ideas in all of PostgreSQL. It is called MVCC, which stands for Multi-Version Concurrency Control. Here is the surprising core of it. When you update a row, PostgreSQL does not change it in place. It does not erase the old value and write the new one over it. Instead, it creates a brand new copy of the row with the new values, and keeps the old copy around for a while. This is how many users can read and write at the same time, without blocking each other, and without anyone seeing half-finished changes. It sounds strange, but it is beautiful once you see it. Today we prove it, live, on a real page.

**Objectives:**

1. UPDATE writes a NEW version
2. xmin / xmax track visibility
3. Readers never block writers
4. Dead tuples → VACUUM

## Key Definitions

- **MVCC** — Multi-Version Concurrency Control: multiple row versions let readers & writers work concurrently.
- **Transaction** — unit of work that commits or rolls back atomically.
- **Concurrency** — many users safely reading and writing the same tables simultaneously.
- **Dead tuple** — invisible old row version still sitting on disk waiting for VACUUM.
- **Snapshot** — frozen view of which transactions had committed when your query started.
- **DELETE** — the first half of an UPDATE (stamps xmax) with no new tuple added.
- **Bloat** — wasted disk space when dead tuples accumulate faster than VACUUM cleans them.
- **idle in transaction** — ran BEGIN without COMMIT/ROLLBACK. Always keep transactions short!
- **Row version** — one physical tuple representing the row at a point in time.
- **Visibility** — the snapshot rule that decides which row version a transaction sees.

## Lock-Based Databases vs PostgreSQL MVCC

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Lock-Based Engine | Writer locks row → Reader WAITS idle until COMMIT completes! | `Readers block on writes ❌` |
| PostgreSQL MVCC | Writer adds new tuple version while Reader scans its consistent snapshot simultaneously! | `Zero read-write blocking ✓` |

## Summary (Screenshot This!)

1. MVCC = Multi-Version Concurrency Control
2. UPDATE = new version, NEVER in-place edit
3. xmin = creator txn · xmax = killer txn (0=alive)
4. UPDATE sets old xmax + writes new tuple
5. Consistent snapshots → zero read locks
6. Old versions become dead tuples on disk
7. Dead tuples = bloat; autovacuum cleans them
8. DELETE marks dead; doesn't erase right away
9. Long transactions stall VACUUM — keep SHORT

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| Assuming UPDATE overwrites bytes cleanly in place | PostgreSQL ALWAYS appends a new tuple version & leaves a dead tuple |
| Turning off autovacuum 'to save CPU' | Dead tuples & bloat explode + risks XID wraparound — keep it ON |
| Leaving transactions idle in transaction after BEGIN | Open snapshots stall VACUUM DB-wide — COMMIT/ROLLBACK promptly |
| Thinking DELETE immediately shrinks table size on disk | DELETE only sets xmax; run VACUUM to reuse freed slots |

## Practice Exercises

1. **BASIC:** Query ctid, xmin, xmax on a 1-row table
2. **BASIC:** UPDATE the row & verify both ctid and xmin changed
3. **MEDIUM:** Use pageinspect to view both dead and live tuples on page 0
4. **MEDIUM:** Run 3 more updates & count dead tuples on the page
5. **MEDIUM:** Run VACUUM, re-inspect page, & explain cleared slots
6. **CHALLENGE:** Compare n_live_tup vs n_dead_tup before & after VACUUM

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we study all the hidden system columns in detail. xmin, xmax, c-min, c-max, ctid, and tableoid. You will learn exactly what each one means, how to read them, and how to use them to understand and debug MVCC behavior in real situations. I will see you in the next class.

---
*Thank you for learning with Real Knowledge!*
