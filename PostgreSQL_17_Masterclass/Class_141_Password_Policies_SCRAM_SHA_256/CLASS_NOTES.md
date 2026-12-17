# Class 141: Password Policies & SCRAM-SHA-256

**PostgreSQL Mastery** · Phase 12 — Security Hardening · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. Passwords are the first line of defense. If the password is weak or stored insecurely, your database is vulnerable. Postgres supports two password storage methods: M-D-5 and SCRAM S-HA 256. M-D-5 is old and insecure. SCRAM S-HA 256 is the modern standard that protects passwords even if the pg_hba dot conf file is stolen. Today you learn to enforce strong passwords and use SCRAM S-HA 256 for all authentication.

## Summary (Screenshot This!)

1. Postgres itself does not enforce password complexity — no built-in rules for length, uppercase, special characters
2. For complexity enforcement, use the passwordcheck module that comes with Postgres
3. It checks minimum length and prevents simple passwords
4. For stricter rules, use the credcheck extension or enforce complexity in the application layer
5. Step one — set password encryption to scram-sha-256
6. Step two — update pg_hba dot conf to scram-sha-256
7. Step three — reset each user's password
8. The new password will be stored as SCRAM
9. Step four — verify no M-D-5 passwords remain

## Practice Exercises

1. BASIC: Run and understand: `SHOW password_encryption;`
2. BASIC: Run and understand: `ALTER ROLE alice`
3. MEDIUM: Run and understand: `SELECT pg_reload_conf();`
4. MEDIUM: Run and understand: `SELECT rolname,`
5. MEDIUM: Run and understand: `CREATE EXTENSION credcheck;`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we integrate with enterprise identity systems — LDAP and Active Directory

---
*Thank you for learning with Real Knowledge!*
