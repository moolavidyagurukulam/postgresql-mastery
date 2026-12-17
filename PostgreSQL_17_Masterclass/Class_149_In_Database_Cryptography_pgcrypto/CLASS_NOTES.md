# Class 149: In-Database Cryptography with pgcrypto

**PostgreSQL Mastery** · Phase 13 — Extensions & Ecosystem · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. Some data is too sensitive to store as plain text — credit card numbers, medical records, personal I-D numbers. Even if someone gets access to the database, they should not be able to read these values. pgcrypto gives you encryption and hashing functions right inside Postgres. No external tools. No application-layer complexity. Today you learn to encrypt columns, hash passwords, and generate secure random values — all in SQL.

## Summary (Screenshot This!)

1. Password storage: always bcrypt with crypt and gen salt
2. Sensitive column data: pgp sym encrypt with a key from a vault
3. Data integrity checks: S-HA-256 with digest
4. Tokens and I-Ds: gen random bytes or gen random uuid
5. Never use M-D-5 for anything security-related

## Practice Exercises

1. BASIC: Run and understand: `CREATE EXTENSION pgcrypto;`
2. BASIC: Run and understand: `CREATE TABLE sensitive_data (`
3. MEDIUM: Run and understand: `SELECT encode(`
4. MEDIUM: Run and understand: `SELECT crypt('MyP@ssw0rd', gen_salt('bf', 12));`
5. MEDIUM: Run and understand: `SELECT encode(gen_random_bytes(32), 'hex') AS token;`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we learn pg_trgm — fuzzy text matching, similarity search, and trigram indexes

---
*Thank you for learning with Real Knowledge!*
