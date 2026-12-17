# Class 147: Extension Architecture & CREATE EXTENSION

**PostgreSQL Mastery** · Phase 13 — Extensions & Ecosystem · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. We begin Phase 13, Extensions and Ecosystem. Extensions are what make Postgres the most versatile database in the world. Need scheduling? pg_cron. Need geospatial? PostGIS. Need time-series? TimescaleDB. Need fuzzy search? pg_trgm. These are not separate products — they plug directly into Postgres. Today you learn how the extension system works, how to install and manage extensions, and which ones every DBA should know.

## Summary (Screenshot This!)

1. Essential extensions every DBA should know
2. p-g stat statements — query performance tracking, the most important monitoring extension
3. p-g stat tuple — table and index bloat analysis
4. pg_trgm — fuzzy text matching and similarity search
5. pgcrypto — encryption functions
6. pgAudit — structured audit logging
7. pg_cron — in-database job scheduling
8. pg_repack — online table compaction
9. auto explain — automatic EXPLAIN for slow queries

## Practice Exercises

1. BASIC: Run and understand: `CREATE EXTENSION pg_trgm;`
2. BASIC: Run and understand: `ALTER EXTENSION pg_trgm UPDATE;`
3. MEDIUM: Run and understand: `CREATE FUNCTION bloat_check(table_name text)`
4. MEDIUM: Run and understand: `ALTER SYSTEM SET`
5. MEDIUM: Run and understand: `SELECT calls,`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we learn pg_cron — scheduling jobs directly inside Postgres

---
*Thank you for learning with Real Knowledge!*
