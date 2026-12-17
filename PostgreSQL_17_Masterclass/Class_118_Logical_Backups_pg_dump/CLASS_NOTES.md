# Class 118: Logical Backups with pg_dump

**PostgreSQL Mastery** · Phase 10 — Backup, Restore & Disaster Recovery · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. In the previous class you learned the backup strategy fundamentals. Today we get hands-on with pg_dump — the most commonly used backup tool in Postgres. pg_dump exports your database as SQL statements or as a compressed custom-format archive. By the end of this class, you will know every important flag, when to use plain text versus custom format, how to backup specific tables, and how to compress and speed up your dumps.

## Summary (Screenshot This!)

1. pg_dump has four output formats
2. Plain text, the default — produces a file of SQL statements that you can read and edit
3. Good for small databases and when you need to edit the dump
4. Custom format with dash-F-c — produces a compressed binary file
5. Supports parallel restore with pg_restore
6. Directory format with dash-F-d — produces a directory with one file per table, all compressed
7. Supports parallel dump and restore
8. Tar format with dash-F-t — produces a tar archive
9. Can be used with pg_restore but does not support parallel restore

## Practice Exercises

1. BASIC: Review all SQL commands from this class in materials.sql
2. BASIC: Run each command one by one and observe the output
3. MEDIUM: Modify the examples with your own table/data names
4. MEDIUM: Combine two or more techniques from this class
5. HARD: Apply these concepts to a production-like scenario

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

A quick preview — pg_restore dash-h localhost dash-p 5433 dash-U postgres dash-d target db backup

---
*Thank you for learning with Real Knowledge!*
