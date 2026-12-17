# Class 153: Distributed Sharding with Citus

**PostgreSQL Mastery** · Phase 13 — Extensions & Ecosystem · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. What happens when one Postgres server cannot handle the load? Vertical scaling has limits — you cannot keep buying bigger servers forever. Citus extends Postgres to distribute tables across multiple servers. Data is split into shards. Queries run in parallel across all servers. You get horizontal scaling without leaving Postgres. Same SQL, same tools, same extensions — just distributed. Today you learn how Citus shards tables and parallelizes queries.

## Summary (Screenshot This!)

1. One coordinator node receives all queries
2. Multiple worker nodes store the data shards
3. When you create a distributed table, Citus hashes the distribution column and spreads shards across workers
4. Queries include the distribution column? Citus routes to the right shard
5. Queries scan all data? Citus runs in parallel on all workers and merges results
6. Reference tables are small tables copied to every worker — like lookup tables
7. Multi-tenant S-A-A-S apps: each tenant's data on one shard, queries filter by tenant I-D — perfect fit
8. Real-time analytics: scatter queries across workers for parallel aggregation
9. Very large tables: when one server's storage or I-O is not enough

## Practice Exercises

1. BASIC: Run and understand: `CREATE EXTENSION citus;`
2. BASIC: Run and understand: `SELECT * FROM orders`
3. MEDIUM: Run and understand: `SELECT shard_id, shard_name, nodename, shard_size`
4. MEDIUM: Run and understand: `SELECT citus_add_node('worker4', 5432);`
5. MEDIUM: Run and understand: `SELECT create_distributed_table('orders', 'tenant_id');`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we learn Foreign Data Wrappers — query external databases, C-S-V files, and A-P-Is directly from Postgres

---
*Thank you for learning with Real Knowledge!*
