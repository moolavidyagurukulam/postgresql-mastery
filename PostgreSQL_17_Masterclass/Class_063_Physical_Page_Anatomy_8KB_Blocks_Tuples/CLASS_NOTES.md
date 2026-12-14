# Class 63: Physical Page Anatomy: 8KB Blocks, Page Headers, Item IDs, and Tuples

**PostgreSQL Mastery** · Phase 5: Deep Dive: Internal Storage, MVCC & WAL Internals · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. Welcome to Phase 5, where we go under the hood and learn how PostgreSQL actually stores your data on disk. Today we open up a single data page. PostgreSQL stores every table as a series of fixed-size blocks, called pages, each exactly eight kilobytes. Inside a page sits a small header, a list of pointers, and your actual rows, called tuples. Understanding this layout explains performance, storage bloat, and the mysterious row address called a ctid. Let us crack a page open and look inside, live.

**Objectives:**

1. The 8KB page layout
2. Item pointers & tuples
3. Inspect live with pageinspect

## Key Definitions

- **Page (block)** — fixed 8KB unit (8,192 bytes); every table is stored as a series of 8KB pages.
- **pageinspect** — built-in extension that reads the raw binary contents of any PostgreSQL page.
- **block_size** — 8192 bytes = 8KB. Small tables have 1–3 pages; huge tables have millions.
- **ctid** — (page, item) = physical address on disk. All 3 rows sit on page 0, slots 1, 2, 3.
- **xmin** — creating transaction ID · xmax = deleting/updating transaction (0 = alive).
- **fillfactor** — the % of a page PostgreSQL fills, leaving room for future updates.

## Do Diagnose With Internals · Never Hardcode Physicals

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Use For Diagnosis | Inspect bloat with pageinspect, check physical slots via ctid, count pages via pg_relation_size. | `Inspect & measure safely ✓` |
| Never Hardcode | Never store ctid as a permanent ID; use fillfactor 80–90 on hot update tables! | `ctid moves on every UPDATE ❌` |

## Summary (Screenshot This!)

1. Tables are arrays of fixed 8KB (8,192B) pages
2. Layout: header + pointers down + free space + tuples up
3. ctid = (page, item) = physical disk address
4. ctid changes on UPDATE (never use as PK!)
5. Updates write new tuples, leaving old ones dead
6. Dead tuples occupy disk until VACUUM clears them
7. fillfactor reserves page space for updates
8. pageinspect reads raw page headers & tuples

## Common Mistakes

| Misconception / Trap | Best-Practice Fix |
|:---|:---|
| Treating ctid as a permanent row ID | ctid shifts on UPDATE/VACUUM — always use a surrogate/natural PRIMARY KEY |
| Assuming reading 1 row touches only 1 row on disk | PostgreSQL loads entire 8KB pages — physical row clustering cuts random I/O |
| Thinking one tuple can exceed an 8KB page directly | Rows cannot span pages; oversized fields compress & spill to TOAST |
| Assuming UPDATE overwrites bytes cleanly for free | PostgreSQL writes a new tuple version & leaves a dead tuple until VACUUM |

## Practice Exercises

1. **BASIC:** Run SHOW block_size and confirm 8192 bytes
2. **BASIC:** Select ctid, * from a small table to view page & item slot
3. **MEDIUM:** Divide pg_relation_size by 8192 to compute page count
4. **MEDIUM:** Run page_header & heap_page_items on page 0 via pageinspect
5. **CHALLENGE:** UPDATE 1 row, spot the dead tuple forward pointer & explain ctid shift

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we master the TOAST engine, which compresses and slices oversized values into a separate storage area, completely invisibly. See you in the next class, The TOAST Engine.

---
*Thank you for learning with Real Knowledge!*
