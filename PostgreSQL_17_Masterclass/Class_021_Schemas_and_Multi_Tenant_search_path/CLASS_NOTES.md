# Class 21: Schemas: Multi-Tenant Architecture, public & Demystifying search_path

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we organize the inside of a database using schemas. A schema is a named folder inside a database that groups your tables and other objects together. By the end of this class you will understand the default public schema, create your own schemas, use fully qualified names, demystify the famous search path, and see how schemas power clean multi-tenant designs where many customers safely share one database.

**Objectives:**

1. What a schema is + public
2. CREATE SCHEMA + qualified names
3. search_path + multi-tenant. Navy glassmorphism, cyan glow

## Key Definitions

- **Schema** — a named folder inside a database that groups tables & objects.
- **Multi-tenant** — one system serving many separate customers (tenants), each isolated.
- **Namespace** — a named container that keeps things separate so names do not collide.
- **public schema** — the default schema that exists in every new database.
- **Unqualified name** — a table name with NO schema in front (customers, not sales.customers).
- **relation** — PostgreSQL

## Summary (Screenshot This!)

1. Schema = a named folder (namespace) inside a database
2. Every DB starts with the default public schema
3. CREATE SCHEMA to make one; \dn to list them
4. Qualified name = schema.table (lets short names coexist)
5. search_path = ordered schema list for UNqualified names
6. SHOW / SET search_path; ALTER ROLE makes it permanent
7. Schema-per-tenant = clean multi-tenant design
8. "relation does not exist" = usually a search_path issue

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| relation "customers" does not exist | table is in a schema not on search_path -> qualify it or SET search_path |
| schema "sales" already exists | name taken -> CREATE SCHEMA IF NOT EXISTS sales |
| permission denied for schema public | PG 17 locked down public -> GRANT CREATE ON SCHEMA public, or use your own schema |
| schema "initech" does not exist | never created -> CREATE SCHEMA initech first |
| app cannot find my table | forgot search_path -> ALTER ROLE ... SET search_path |

## Practice Exercises

1. BASIC: CREATE SCHEMA acme; confirm with \dn
2. BASIC: CREATE TABLE acme.products (id int, title text);
3. MEDIUM: SHOW search_path; then SET search_path TO acme, public;
4. MEDIUM: INSERT into products (short name) and confirm it is in acme.products
5. CHALLENGE: Add schema globex + its products; switch search_path and run the SAME SELECT - get different data

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, the final class of Phase 1, we go down to the physical disk and learn about tablespaces. A tablespace lets you tell Postgres exactly which storage drive to keep certain tables on, so you can put hot, busy tables on a fast N-V-M-e solid state drive, and cold, rarely used data on cheap storage.

---
*Thank you for learning with Real Knowledge!*
