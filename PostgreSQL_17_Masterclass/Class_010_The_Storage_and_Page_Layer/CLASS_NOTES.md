# Class 10: The Storage & Page Layer: Anatomy of PGDATA, 8KB Pages, Tuples, TOAST & WAL

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we reach the very bottom of the engine, the physical disk. We will open the master directory where Postgres keeps everything, called PGDATA, and discover how a table is really stored, as a stack of eight-kilobyte pages, each packed with rows called tuples. We will see how Postgres handles values too big to fit, using a clever mechanism called TOAST, and where the write-ahead-log files live. This is the foundation under everything.

**Objectives:**

1. Inside the PGDATA directory
2. Pages, tuples & TOAST
3. Find a table file on disk. Dark navy glassmorphism, cyan glow

## Key Definitions

- **Page (a.k.a. block)** — the fixed 8KB unit PostgreSQL reads and writes at a time.
- **Page / block** — the fixed 8KB unit Postgres reads & writes as one piece.
- **PGDATA** — the one top-level folder that IS your server on disk.
- **Cluster** — one whole Postgres server and ALL the databases it runs, as one unit.
- **OID** — Object Identifier: Postgres internal ID number for an object (like a database or table).
- **TOAST** — The Oversized-Attribute Storage Technique: auto compress + store large values in a hidden side table.
- **pg_relation_filepath()** — the on-disk path of a table, relative to PGDATA.
- **Bloat** — dead leftover row versions still occupying pages.

## Summary (Screenshot This!)

1. PGDATA = the whole server on disk
2. base = DBs by OID | pg_wal = WAL | *.conf = settings
3. Each table = files named by its relfilenode
4. Big tables split into 1GB segment files
5. Data stored in fixed 8KB pages
6. Page = header + item pointers + tuples (rows)
7. TOAST = auto compress/off-load oversized values
8. Inspect with pg_relation_filepath / pg_size_pretty; never hand-edit PGDATA

## Practice Exercises

1. BASIC: What is PGDATA, in one sentence?
2. BASIC: Why split a big table into 1GB segment files?
3. MEDIUM: Name the 3 parts of an 8KB page and each job
4. MEDIUM: What does TOAST do, and when does it kick in?
5. CHALLENGE: Draw the path: customers -> PGDATA -> base -> DB OID -> relfilenode -> page -> tuple

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, the real fun begins, we stop drawing diagrams and finally install postgres-s-q-l 17 on your own machine, step by step, so you can start typing real commands. Thank you for learning with Real Knowledge.

---
*Thank you for learning with Real Knowledge!*
