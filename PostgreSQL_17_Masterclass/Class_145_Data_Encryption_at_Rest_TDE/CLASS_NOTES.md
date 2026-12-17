# Class 145: Data Encryption at Rest (TDE)

**PostgreSQL Mastery** · Phase 12 — Security Hardening · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. SSL encrypts data in transit. But what about data at rest — the files on disk? If someone steals the hard drive or gets access to the file system, they can read the raw data files directly without connecting to Postgres. Data encryption at rest makes the files unreadable without the encryption key. Today you learn two approaches: Transparent Data Encryption and operating system level encryption with L-U-K-S.

## Summary (Screenshot This!)

1. Three approaches to encryption at rest
2. First — operating system level encryption with L-U-K-S or BitLocker
3. The entire disk partition is encrypted
4. The database encrypts its own data files
5. Available in some commercial distributions and community patches
6. Third — column-level encryption with pgcrypto
7. Specific sensitive columns are encrypted
8. Most granular but requires application changes
9. Key management is the hardest part

## Practice Exercises

1. BASIC: Run and understand: `SHOW data_directory;`
2. BASIC: Run and understand: `CREATE EXTENSION pgcrypto;`
3. MEDIUM: Run and understand: `SELECT * FROM customers WHERE id = 1;`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we walk through the C-I-S Security Benchmark — the comprehensive checklist for hardening your Postgres installation

---
*Thank you for learning with Real Knowledge!*
