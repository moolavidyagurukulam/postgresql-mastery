# Class 143: SQL Injection Defense

**PostgreSQL Mastery** · Phase 12 — Security Hardening · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. SQL injection is the number one database attack in the world. It happens when an attacker puts SQL code into an input field, and the application runs it as a real query. The attacker can read all your data, delete tables, or even take over the server. Today you learn exactly how it works, why it works, and how to prevent it completely with parameterized queries.

## Summary (Screenshot This!)

1. Types of SQL injection attacks
2. Data theft — UNION SELECT to extract data from other tables
3. Data modification — injecting UPDATE or DELETE statements
4. Authentication bypass — bypassing login with OR 1 equals 1
5. Privilege escalation — injecting ALTER ROLE to give themselves superuser
6. Blind injection — extracting data one bit at a time through true or false responses
7. All of these are prevented by one technique — parameterized queries
8. Defense in depth — multiple layers
9. Layer one — parameterized queries in all application code

## Practice Exercises

1. BASIC: Run and understand: `CREATE FUNCTION find_user_bad(uname text) RETURNS SETOF user`
2. BASIC: Run and understand: `CREATE FUNCTION find_user(p_name text)`
3. MEDIUM: Run and understand: `SELECT quote_literal('admin'' --');`
4. MEDIUM: Run and understand: `PREPARE find_user(text) AS`
5. MEDIUM: Run and understand: `CREATE ROLE app_readonly LOGIN PASSWORD 'secret';`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we set up audit logging with pgAudit — tracking who did what, when, for compliance and security investigations

---
*Thank you for learning with Real Knowledge!*
