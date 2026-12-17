# Class 144: Audit Logging with pgAudit

**PostgreSQL Mastery** · Phase 12 — Security Hardening · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. When something goes wrong, the first question is: who did what and when? Postgres logs show queries, but they do not distinguish between a SELECT and a DROP TABLE in a structured way. pgAudit is an extension that provides detailed, structured audit logging. It records who executed what query, on which objects, at what time, in a format that satisfies compliance requirements like S-O-C 2, HIPAA, and PCI D-S-S.

## Summary (Screenshot This!)

1. Each entry has: the audit type — session or object
2. The statement I-D and sub-statement I-D
3. The class — READ, WRITE, DDL, ROLE, FUNCTION
4. The command — SELECT, INSERT, CREATE TABLE
5. These fields make it easy to search and filter with grep, pgBadger, or a log management tool
6. S-O-C 2 requires audit logging of data access and changes
7. HIPAA requires tracking who accesses patient data
8. PCI D-S-S requires logging access to cardholder data
9. pgAudit satisfies all three with object-level auditing on sensitive tables

## Practice Exercises

1. BASIC: Run and understand: `ALTER SYSTEM SET`
2. BASIC: Run and understand: `SET pgaudit.role = 'auditor';`
3. MEDIUM: Run and understand: `SELECT * FROM customers WHERE id = 42;`
4. MEDIUM: Run and understand: `CREATE ROLE auditor NOLOGIN;`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Continue to Class 145 for the next topic in this series.

---
*Thank you for learning with Real Knowledge!*
