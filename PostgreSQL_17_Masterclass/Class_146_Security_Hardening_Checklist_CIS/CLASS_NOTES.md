# Class 146: Security Hardening Checklist — CIS Benchmark

**PostgreSQL Mastery** · Phase 12 — Security Hardening · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is the capstone of Phase 12. The C-I-S Benchmark is a checklist created by the Center for Internet Security. It covers every security setting for Postgres — from installation to configuration to access control. Auditors use this checklist to verify that your database meets security standards. Today we walk through the most important items so you can harden your Postgres installation and pass any security audit.

## Summary (Screenshot This!)

1. The C-I-S Benchmark has 8 categories
2. Two — directory and file permissions
3. Four — user access and authorization
4. We will cover the most important items from each
5. Category six — Postgres settings
6. shared preload libraries should include p-g audit
7. data checksums should be enabled to detect corruption
8. password encryption must be scram-sha-256
9. log statement can be ddl or all for sensitive environments

## Practice Exercises

1. BASIC: Run and understand: `SELECT version();`
2. BASIC: Run and understand: `SELECT name, setting`
3. MEDIUM: Run and understand: `SELECT rolname FROM pg_roles`
4. MEDIUM: Run and understand: `SHOW ssl;`
5. MEDIUM: Run and understand: `SELECT 'SSL enabled' AS check,`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Continue to Class 147 for the next topic in this series.

---
*Thank you for learning with Real Knowledge!*
