# Class 132: Index Maintenance & REINDEX

**PostgreSQL Mastery** · Phase 11 — Routine Maintenance · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. Tables bloat with dead tuples, and so do indexes. When rows are updated or deleted, the index entries pointing to those rows become dead. Over time, indexes grow larger, use more memory, and slow down queries. REINDEX rebuilds the index from scratch, creating a compact, efficient structure. In Postgres 12 and later, REINDEX CONCURRENTLY rebuilds the index without locking the table, so production queries continue normally.

## Summary (Screenshot This!)

1. After heavy UPDATE or DELETE activity — these create dead index entries
2. When index size is significantly larger than expected — use p-g stat index to check density
3. When avg leaf density drops below 50 percent
4. After VACUUM does not improve index scan performance — VACUUM cleans table dead tuples but does not compact indexes
5. Regularly on high-churn indexes — weekly or monthly depending on update frequency
6. REINDEX versus REINDEX CONCURRENTLY
7. Use plain REINDEX during maintenance windows when downtime is acceptable — it is faster
8. Use REINDEX CONCURRENTLY in production when the table must stay available — it takes longer but does not block queries or writes
9. REINDEX CONCURRENTLY needs extra disk space for the temporary new index and can fail if there are long transactions

## Practice Exercises

1. BASIC: Run and understand: `SELECT * FROM pgstatindex('idx_orders_customer_id');`
2. BASIC: Run and understand: `REINDEX INDEX idx_orders_customer;`
3. MEDIUM: Run and understand: `SELECT schemaname, relname, indexrelname,`
4. MEDIUM: Run and understand: `SELECT schemaname, relname, indexrelname,`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we go deeper into pg_repack — the production tool for compacting tables and indexes without locks

---
*Thank you for learning with Real Knowledge!*
