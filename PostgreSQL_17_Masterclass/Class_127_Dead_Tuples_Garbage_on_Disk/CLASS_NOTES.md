# Class 127: Dead Tuples — Garbage on Disk

**PostgreSQL Mastery** · Phase 11 — Routine Maintenance · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. We begin Phase 11 — Routine Maintenance. This phase is about keeping your database healthy, fast, and safe over months and years. The first enemy is dead tuples. When you UPDATE or DELETE a row in Postgres, the old version is not removed from disk. It stays there, taking up space, invisible to queries but still occupying real disk space. Over time, these dead tuples pile up like garbage in a warehouse. Today you learn what dead tuples are, why they exist, and how they affect your database performance.

## Summary (Screenshot This!)

1. When you update a book, the librarian does not erase and rewrite the old copy
2. They write a new copy and put a note on the old one saying — do not read, outdated
3. The old copy stays on the shelf
4. Over time, the shelves fill up with outdated copies
5. The library has the same number of valid books, but takes up three times the space
6. Reading through the shelves takes three times longer because you skip over all the outdated copies
7. VACUUM is the cleanup crew that removes the outdated copies and makes the space available for new books
8. Why does Postgres keep dead tuples? Because of MVCC — Multi-Version Concurrency Control
9. When Transaction A updates a row while Transaction B is reading the table, Transaction B needs to see the old version

## Practice Exercises

1. BASIC: Run and understand: `CREATE TABLE bloat_demo (`
2. BASIC: Run and understand: `CREATE EXTENSION pgstattuple;`
3. MEDIUM: Run and understand: `EXPLAIN (ANALYZE, BUFFERS)`
4. MEDIUM: Run and understand: `SELECT schemaname, relname,`
5. MEDIUM: Run and understand: `CREATE TABLE demo (id int, name text);`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

you learn the solution — VACUUM

---
*Thank you for learning with Real Knowledge!*
