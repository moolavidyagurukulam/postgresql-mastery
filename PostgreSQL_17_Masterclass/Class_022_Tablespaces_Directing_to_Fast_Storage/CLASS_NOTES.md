# Class 22: Tablespaces: Directing Tables to Fast NVMe SSDs vs Low-Cost Storage Disks

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete Postgres DB 17 Masterclass, called postgres-s-q-l Mastery, and it is the final class of Phase 1. Today we reach down to the physical disk and learn about tablespaces. A tablespace is a named location on disk where Postgres stores the files for your tables and indexes. By the end of this class, you will create a tablespace, place a table on a specific drive, move an existing table to faster storage, and fix the real errors that beginners hit along the way.

**Objectives:**

1. What a tablespace is + defaults
2. CREATE TABLESPACE + place a table
3. Move tables + fix real errors. Navy glassmorphism, cyan glow

## Key Definitions

- **Tablespace** — a named disk location where PostgreSQL stores table & index files.
- **NVMe SSD** — a very fast solid-state drive; HDD = a slower, cheaper spinning disk.
- **pg_default** — the built-in default tablespace; pg_global = cluster-wide system catalogs.
- **The postgres user** — the OS account that runs the PostgreSQL server.
- **LOCATION clause** — the absolute path to the prepared, postgres-owned folder.
- **oid** — object id, PostgreSQL

## Summary (Screenshot This!)

1. Tablespace = named disk location for table/index files
2. Built-in: pg_default (your tables) + pg_global (system catalogs)
3. Prepare an EMPTY folder owned by the postgres user first
4. CREATE TABLESPACE <name> LOCATION
5. Place: CREATE TABLE ... TABLESPACE | Move: ALTER TABLE ... SET TABLESPACE
6. Inspect: \db and pg_tablespace_location()
7. Most errors = folder missing / wrong owner / not empty
8. Use only when you have real, separate disks

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| directory "..." does not exist | folder missing -> sudo mkdir -p <path> |
| could not set permissions ... Permission denied | wrong owner -> sudo chown postgres:postgres <path> |
| tablespace "fast_ssd" is not empty | still holds tables -> move/drop its tables first |
| tablespace "fast_ssd" does not exist | never created -> CREATE TABLESPACE first |

## Practice Exercises

1. BASIC: mkdir an empty folder + chown postgres:postgres
2. BASIC: CREATE TABLESPACE archive_space LOCATION ...
3. BASIC: \db and confirm it is listed
4. MEDIUM: CREATE TABLE old_logs (...) TABLESPACE archive_space;
5. CHALLENGE: Move an existing table with ALTER TABLE ... SET TABLESPACE, then prove with pg_tablespace_location()

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we begin Phase 2, data types and schema design, starting with numeric data types. We will learn the difference between SMALLINT, INTEGER, and BIGINT, why NUMERIC is the only safe choice for money, and the dangerous rounding hazards of floating-point numbers.

---
*Thank you for learning with Real Knowledge!*
