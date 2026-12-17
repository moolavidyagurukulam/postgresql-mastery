# Class 154: Foreign Data Wrappers (FDW)

**PostgreSQL Mastery** · Phase 13 — Extensions & Ecosystem · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. Imagine querying a MySQL database from inside Postgres. Or reading a C-S-V file on disk as if it were a table. Or joining data from two completely different databases in one SQL query. Foreign Data Wrappers make this possible. An F-D-W is a bridge that lets Postgres talk to external data sources. Today you learn to set up F-D-Ws, query remote databases, and access file-based data — all from your P-SQL prompt.

## Summary (Screenshot This!)

1. F-D-W architecture has four pieces
2. One — the F-D-W extension that knows how to talk to the external source
3. Two — a foreign server definition with connection details
4. Three — a user mapping that maps your local user to the remote credentials
5. Four — foreign tables that map to remote tables
6. When you query a foreign table, Postgres sends the query through the F-D-W to the remote source, gets the results, and returns them to you
7. postgres fdw for remote Postgres — the most mature
8. mysql fdw for MySQL and MariaDB
9. ogr fdw for geospatial files through GDAL

## Practice Exercises

1. BASIC: Run and understand: `CREATE EXTENSION postgres_fdw;`
2. BASIC: Run and understand: `CREATE EXTENSION file_fdw;`
3. MEDIUM: Run and understand: `EXPLAIN (VERBOSE) SELECT * FROM remote_orders`
4. MEDIUM: Run and understand: `SELECT c.name,`
5. MEDIUM: Run and understand: `IMPORT FOREIGN SCHEMA public`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

— the Phase 13 finale — we learn database migration tools

---
*Thank you for learning with Real Knowledge!*
