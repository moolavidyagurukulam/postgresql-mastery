# Class 139: SSL/TLS Encrypted Connections

**PostgreSQL Mastery** · Phase 12 — Security Hardening · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. When you connect to Postgres over a network, your data travels as plain text by default. Passwords, queries, results — everything can be intercepted by anyone on the same network. SSL, Secure Sockets Layer, and its modern version TLS, Transport Layer Security, encrypt the connection. Nobody can read the data in transit. Today you learn to configure SSL on Postgres, generate certificates, and enforce encrypted connections.

## Summary (Screenshot This!)

1. allow — try without SSL first, fall back to SSL
2. prefer — try SSL first, fall back to unencrypted
3. require — always use SSL but do not verify the server certificate
4. verify-ca — use SSL and verify the server certificate is signed by a trusted C-A
5. verify-full — use SSL, verify the C-A, and verify the server hostname matches the certificate
6. For production, use verify-full — it prevents man-in-the-middle attacks
7. Client certificate authentication
8. Instead of passwords, clients can present certificates to prove their identity
9. The server verifies the client certificate against a trusted C-A

## Practice Exercises

1. BASIC: Run and understand: `ALTER SYSTEM SET ssl = on;`
2. BASIC: Run and understand: `\conninfo`
3. MEDIUM: Run and understand: `SELECT pg_reload_conf();`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we learn Row-Level Security — making different users see different rows in the same table

---
*Thank you for learning with Real Knowledge!*
