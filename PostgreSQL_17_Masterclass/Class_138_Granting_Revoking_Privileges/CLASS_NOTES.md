# Class 138: Granting & Revoking Privileges

**PostgreSQL Mastery** · Phase 12 — Security Hardening · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. Roles control who can connect. Privileges control what they can do after connecting. Can they SELECT from a table? INSERT rows? CREATE tables? Drop a schema? Every action in Postgres requires a specific privilege. The GRANT command gives privileges. The REVOKE command takes them away. Today you learn the complete privilege system and how to implement the principle of least privilege.

## Summary (Screenshot This!)

1. Table privileges: SELECT, INSERT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER
2. Schema privileges: USAGE, CREATE
3. Database privileges: CONNECT, CREATE, TEMP
4. Sequence privileges: USAGE, SELECT, UPDATE
5. Most roles need only SELECT, INSERT, UPDATE, DELETE on tables and USAGE on schemas and sequences
6. Complete setup script for a new database
7. Step one — revoke CREATE on public schema from PUBLIC
8. Step three — GRANT schema USAGE
9. Step four — GRANT table privileges

## Practice Exercises

1. BASIC: Run and understand: `GRANT SELECT ON orders TO app_readonly;`
2. BASIC: Run and understand: `GRANT USAGE ON SCHEMA public`
3. MEDIUM: Run and understand: `CREATE TABLE new_products (id int);`
4. MEDIUM: Run and understand: `REVOKE INSERT ON orders FROM app_readonly;`
5. MEDIUM: Run and understand: `SELECT grantee, table_name, privilege_type`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we encrypt the connection itself — SSL and TLS

---
*Thank you for learning with Real Knowledge!*
