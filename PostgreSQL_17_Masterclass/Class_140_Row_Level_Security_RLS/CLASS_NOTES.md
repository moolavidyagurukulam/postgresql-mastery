# Class 140: Row-Level Security (RLS)

**PostgreSQL Mastery** · Phase 12 — Security Hardening · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. GRANT controls which tables a user can access. But what if multiple tenants share the same table and each tenant should only see their own data? Row-Level Security, RLS, adds a WHERE clause automatically to every query. Tenant A sees only Tenant A's rows. Tenant B sees only Tenant B's rows. Same table, same queries, different data. No application code needed. The database enforces it.

## Summary (Screenshot This!)

1. PERMISSIVE policies are combined with OR — if ANY permissive policy allows access, the row is visible
2. RESTRICTIVE policies are combined with AND — ALL restrictive policies must allow access
3. Use RESTRICTIVE for additional constraints that must always apply, like a soft-delete filter that hides deleted rows on top of tenant isolation
4. Session variable approach — application sets a variable like app.tenant I-D on each connection
5. Best for connection pooling where many tenants share connections
6. Role-based approach — each tenant has a role, policy uses current user
7. Best when each tenant has a dedicated connection
8. Hybrid — session variable for tenant, role for access level

## Practice Exercises

1. BASIC: Run and understand: `ALTER TABLE orders`
2. BASIC: Run and understand: `CREATE POLICY tenant_isolation ON orders`
3. MEDIUM: Run and understand: `CREATE POLICY tenant_insert ON orders`
4. MEDIUM: Run and understand: `CREATE POLICY role_isolation ON orders`
5. MEDIUM: Run and understand: `SELECT count(*), tenant_id FROM orders GROUP BY tenant_id;`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we strengthen passwords — SCRAM S-HA 256 authentication and password policies

---
*Thank you for learning with Real Knowledge!*
