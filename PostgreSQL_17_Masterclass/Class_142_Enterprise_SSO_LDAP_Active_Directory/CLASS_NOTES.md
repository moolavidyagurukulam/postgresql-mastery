# Class 142: Enterprise SSO — LDAP & Active Directory

**PostgreSQL Mastery** · Phase 12 — Security Hardening · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. In a small team, managing passwords in Postgres is simple. But in an enterprise with hundreds of database users, managing individual passwords is a nightmare. Someone leaves the company — you have to find and disable their Postgres password. Enterprise Single Sign-On solves this. Users log in with their corporate credentials from LDAP or Active Directory. When they leave the company, their LDAP account is disabled and they lose database access automatically.

## Summary (Screenshot This!)

1. How LDAP authentication works with Postgres
2. The user connects to Postgres with a username and password
3. Postgres does NOT check its own password store
4. Instead, it sends the username and password to the LDAP server
5. The LDAP server verifies the credentials
6. If valid, Postgres grants access
7. If invalid, connection is rejected
8. The Postgres role must exist — LDAP only verifies the password, not whether the role exists
9. Mapping LDAP groups to Postgres roles

## Practice Exercises

1. BASIC: Run and understand: `CREATE ROLE alice LOGIN;`
2. BASIC: Run and understand: `CREATE ROLE alice LOGIN;`
3. MEDIUM: Run and understand: `ALTER SYSTEM SET log_connections = 'on';`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we tackle the number one database attack — SQL injection

---
*Thank you for learning with Real Knowledge!*
