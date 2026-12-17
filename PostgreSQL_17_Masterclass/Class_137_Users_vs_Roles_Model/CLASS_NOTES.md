# Class 137: Users vs Roles — The Unified Model

**PostgreSQL Mastery** · Phase 12 — Security Hardening · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. We begin Phase 12, Security Hardening. The first step in securing any database is controlling who can access it. In Postgres, there are no separate concepts of users and groups. Everything is a role. A role can log in like a user, or it can be a group that other roles belong to. This unified model is powerful but confusing for beginners. Today you learn exactly how roles work, how to create them, and how to organize them for security.

## Summary (Screenshot This!)

1. CREATE USER and CREATE ROLE are almost the same command
2. The only difference — CREATE USER adds LOGIN by default, CREATE ROLE does not
3. A role with LOGIN is what other databases call a user
4. A role without LOGIN is what other databases call a group
5. You can grant one role to another — that is membership
6. When role A is granted to role B, role B inherits role A's privileges
7. Create individual login roles for each person
8. Grant the appropriate group role to each person
9. Never give superuser to application roles

## Practice Exercises

1. BASIC: Run and understand: `CREATE ROLE alice`
2. BASIC: Run and understand: `GRANT app_readonly TO alice;`
3. MEDIUM: Run and understand: `SHOW hba_file;`
4. MEDIUM: Run and understand: `ALTER ROLE alice PASSWORD 'new_password';`
5. MEDIUM: Run and understand: `\du`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we learn GRANT and REVOKE — controlling exactly what each role can do

---
*Thank you for learning with Real Knowledge!*
