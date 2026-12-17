# Class 116: Zero-Downtime Rolling Upgrades with Logical Replication

**PostgreSQL Mastery** · Phase 9 — High Availability & Replication · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is the final class of Phase 9 — High Availability and Replication. Throughout this phase you learned physical streaming replication, logical replication, connection pooling, monitoring, failover, and Patroni. Today we put logical replication to a unique use — zero-downtime Postgres version upgrades. Upgrading Postgres usually means downtime. The old server goes down, pg_upgrade runs, the new server starts. With logical replication, we can upgrade without any downtime. The old and new versions run side by side, data flows from old to new, and we switch over when ready.

## Summary (Screenshot This!)

1. The traditional way — pack everything, move, unpack
2. You cannot live in either house during the move
3. The zero-downtime way — set up the new house while still living in the old one
4. When the new house is ready, walk across and start living there
5. The old house is still standing if you need to go back
6. That is logical replication for upgrades
7. The new server receives data while the old one is still running
8. The upgrade procedure has eight steps
9. One — set up a new Postgres 17 server alongside the old Postgres 15

## Practice Exercises

1. BASIC: Run and understand: `SELECT count(*) FROM information_schema.tables`
2. BASIC: Run and understand: `CREATE PUBLICATION upgrade_pub FOR ALL TABLES;`
3. MEDIUM: Run and understand: `SELECT 'SELECT setval(' || quote_literal(schemaname || '.' |`
4. MEDIUM: Run and understand: `ALTER SYSTEM SET default_transaction_read_only = on;`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Continue to Class 117 for the next topic in this series.

---
*Thank you for learning with Real Knowledge!*
