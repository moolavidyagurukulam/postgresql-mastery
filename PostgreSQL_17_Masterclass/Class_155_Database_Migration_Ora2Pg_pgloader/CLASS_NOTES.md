# Class 155: Database Migration — Ora2Pg & pgloader

**PostgreSQL Mastery** · Phase 13 — Extensions & Ecosystem · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is the Phase 13 finale. Companies migrate to Postgres from Oracle, MySQL, SQL Server, and SQLite every day. The two most popular tools are Ora2Pg for Oracle migrations and pgloader for everything else. Today you learn how to plan a migration, assess complexity, convert schemas, move data, and validate the result. Migration is not just copying data — it is transforming one database dialect into another.

## Summary (Screenshot This!)

1. One — assessment: how big, how complex, what objects exist
2. Two — schema conversion: translate tables, indexes, constraints, views
3. Three — data migration: move the actual data
4. Four — code conversion: translate stored procedures, functions, triggers
5. Five — validation: verify data integrity, run tests, compare counts
6. MySQL INT AUTO INCREMENT becomes serial
7. MySQL DATETIME becomes timestamp
8. MySQL ENUM becomes text with a CHECK constraint
9. These tools handle most conversions automatically, but always review the output

## Practice Exercises

1. BASIC: Run and understand: `ALTER SCHEMA 'olddb' RENAME TO 'public';`
2. BASIC: Run and understand: `SELECT 'orders', count(*) FROM orders;`
3. MEDIUM: Run and understand: `SELECT 'customers', COUNT(*) FROM customers;`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Continue to Class 156 for the next topic in this series.

---
*Thank you for learning with Real Knowledge!*
