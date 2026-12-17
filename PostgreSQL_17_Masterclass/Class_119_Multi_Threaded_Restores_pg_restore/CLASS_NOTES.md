# Class 119: Multi-Threaded Restores with pg_restore

**PostgreSQL Mastery** · Phase 10 — Backup, Restore & Disaster Recovery · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. In the previous class you created backups with pg_dump in custom and directory formats. Today we learn pg_restore — the tool that brings those backups back to life. pg_restore can restore entire databases, specific tables, or just the schema. And with parallel restore using dash-j, it can restore multiple tables simultaneously, cutting restore time dramatically for large databases.

## Summary (Screenshot This!)

1. pg_restore reads a pg_dump archive and either generates SQL statements to run against a database, or runs them directly
2. It works with custom format, directory format, and tar format
3. It does NOT work with plain text dumps — those use psql
4. The restore order matters: schema first, then data, then indexes and constraints
5. With parallel restore, pg_restore loads data into multiple tables at the same time, and builds multiple indexes at the same time
6. But it respects dependencies — a child table waits for the parent table to finish first
7. Three restore strategies depending on the situation
8. Strategy one — full restore to a new database
9. Create an empty database, restore everything

## Practice Exercises

1. BASIC: Run and understand: `CREATE DATABASE shop_restored;`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we move to physical backups with pg_basebackup

---
*Thank you for learning with Real Knowledge!*
