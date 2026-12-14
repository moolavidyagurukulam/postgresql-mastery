# Class 64: The TOAST Engine (Oversized-Attribute Storage Technique): Compression & Slicing

**PostgreSQL Mastery** · Phase 5: Deep Dive: Internal Storage, MVCC & WAL Internals · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. In the page anatomy class, we learned a key rule: a single row must fit inside one eight-kilobyte page. But think about this. A blog article could be fifty kilobytes. A JSON document could be a megabyte. How does PostgreSQL store something that is ten times or a hundred times bigger than a page? The answer is a brilliant automatic system called TOAST. That stands for The Oversized-Attribute Storage Technique. When a value is too big, PostgreSQL compresses it, and if it is still too big, it slices the value into small pieces and stores them in a separate hidden table. You never call TOAST. You never configure it. It just works. Today we open it up and see exactly what happens inside.

**Objectives:**

1. Compress + slice into chunks
2. See bytes via pg_column_size
3. Storage strategies & toast_tuple_target

## Key Definitions

- **TOAST** — The Oversized-Attribute Storage Technique: automatic storage for values too big for an 8KB page.
- **Tuple** — physical row stored inside a page.
- **bytea** — column type for raw binary data. Without TOAST, inserting any of these would fail!
- **Detoasting** — fetching chunks & decompressing back to full value on read.
- **pg_column_size(value)** — actual stored bytes on disk after compression.
- **pg_toast** — hidden schema holding one TOAST table per table with variable-length columns.
- **Out-of-line** — stored outside the main table, in a separate TOAST table.
- **TOAST strategy** — per-column rule for compressing / moving big values.

## Summary (Screenshot This!)

1. Row must fit 8KB → huge values trigger TOAST
2. TOAST is automatic (compress + slice out-of-line)
3. Step 1: compress via pglz (or lz4)
4. Step 2: slice into ~2KB chunks in TOAST table
5. Main row holds just an 18-byte pointer
6. Use pg_total_relation_size for true disk size
7. 4 strategies: PLAIN / EXTENDED / EXTERNAL / MAIN
8. toast_tuple_target sets per-table threshold
9. Avoid SELECT * to skip needless detoasting

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| Trusting pg_relation_size alone (shows 1 MB, hides 99 MB TOAST) | Use pg_total_relation_size('tbl') to include TOAST + indexes |
| Running SELECT * across wide JSON/text tables | Name only needed columns so PostgreSQL skips detoasting chunks |
| Running SHOW toast_tuple_target; expecting server setting | It is a per-table storage option — inspect pg_class.reloptions |
| Trying to manually shard huge strings across tables | Trust automatic EXTENDED strategy & tune only if profiled |

## Practice Exercises

1. **BASIC:** Create text column & inspect pg_column_size of short value
2. **BASIC:** Insert big random text & measure pg_column_size
3. **BASIC:** Insert big repeat() value & explain compression difference
4. **MEDIUM:** Verify TOAST table OID via pg_class.reltoastrelid
5. **MEDIUM:** Calculate gap between pg_relation_size & pg_total_relation_size
6. **CHALLENGE:** Switch column to EXTERNAL, insert repetitive text, explain result, restore

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Excellent work. You now understand how PostgreSQL stores values of any size, by compressing and slicing them with TOAST. You know how to measure the real storage, how to avoid detoasting, and what the four strategies mean. Next, we tackle one of the most important ideas in all of PostgreSQL. How does the database let many users read and write at the same time, without blocking each other, and without anyone seeing half-finished changes? The answer is MVCC, Multi-Version Concurrency Control. It is the reason PostgreSQL never overwrites a row in place, and it connects directly to the xmin and xmax fields we saw in the page anatomy class. I will see you in the next class.

---
*Thank you for learning with Real Knowledge!*
