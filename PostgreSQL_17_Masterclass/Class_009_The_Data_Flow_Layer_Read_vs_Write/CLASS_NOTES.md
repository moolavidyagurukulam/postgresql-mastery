# Class 9: The Data Flow Layer: Lifecycle of a Read (SELECT) vs a Write (INSERT/UPDATE)

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we follow the data itself. We trace the full lifecycle of a read, a SELECT, and compare it with the lifecycle of a write, an INSERT or an UPDATE. Along the way you will finally understand the most important safety rule in all of Postgres, called write-ahead logging, the trick that guarantees your saved data survives even a sudden power cut. By the end, reads and writes will feel completely clear.

**Objectives:**

1. How a SELECT travels
2. How a write travels
3. Why WAL-first means durability. Dark navy glassmorphism, cyan glow

## Key Definitions

- **Durability** — once the DB says saved, the data survives crashes and power cuts.
- **WAL** — Write-Ahead Log: log the change first, apply it after.
- **Cache hit** — page already in memory; cache miss = fetched from disk.
- **Dirty page** — modified in memory, not yet written to the data files on disk.
- **Checkpoint** — flush all dirty pages from memory to the data files on disk.
- **Crash recovery** — on restart, replay WAL records to rebuild all confirmed changes.
- **LSN** — Log Sequence Number: the exact address of a position in the WAL.

## Summary (Screenshot This!)

1. Memory fast+forgetful | disk slow+permanent; write path bridges them
2. Reads check shared_buffers first; no WAL
3. A write makes a DIRTY page in memory
4. Golden rule: flush the WAL record BEFORE confirming success
5. Checkpoint later flushes dirty pages to data files
6. Crash -> replay WAL -> rebuild confirmed changes = DURABILITY
7. Never disable WAL safety or delete WAL files by hand

## Practice Exercises

1. BASIC: State the WAL golden rule in one sentence
2. BASIC: What is a dirty page, in your own words?
3. MEDIUM: Why does a pure SELECT not need the WAL?
4. MEDIUM: Power dies 1s after a confirmed INSERT - what happens on restart?
5. CHALLENGE: Draw the SELECT path and the UPDATE path side by side, label every hop

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we go all the way down to the disk itself. We will open the PGDATA directory and see where your databases physically live, how tables are stored as eight-kilobyte pages full of tuples, how huge values are handled by a mechanism called TOAST, and where the W-A-L files sit.

---
*Thank you for learning with Real Knowledge!*
