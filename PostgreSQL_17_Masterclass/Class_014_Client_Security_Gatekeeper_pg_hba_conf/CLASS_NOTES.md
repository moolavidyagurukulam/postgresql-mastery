# Class 14: Client Security Gatekeeper (pg_hba.conf): Host, Local, Trust, MD5 & SCRAM-SHA-256

**PostgreSQL Mastery** · Phase 1: Foundations, Architecture & Server Control · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we guard the front door of your database. We study pg h-b-a dot conf, the client security gatekeeper that decides exactly who is allowed to connect, from where, to which database, and how they must prove their identity. You will learn the line format, the connection types local and host, and the authentication methods trust, m-d-5, and S-C-R-A-M-S-H-A-two-five-six. This is where security begins.

**Objectives:**

1. local vs host + auth methods
2. First-match rule + reload. Navy glassmorphism, cyan glow

## Key Definitions

- **Authentication** — proving you are who you claim to be (usually with a password).
- **SCRAM** — Salted Challenge Response Authentication Mechanism - your real password never crosses the network.
- **127.0.0.1/32** — this computer (loopback). /24 = a whole office subnet.

## Summary (Screenshot This!)

1. pg_hba.conf = connection rulebook (HBA = Host-Based Authentication)
2. 5 fields: TYPE  DATABASE  USER  ADDRESS  METHOD
3. local = same machine | host = over the network
4. Methods: trust (none) | peer (OS id) | md5 (weak) | scram-sha-256 (strong default)
5. FIRST matching rule wins, top-to-bottom - order matters
6. Apply with a RELOAD (never a restart)
7. "no entry for host" -> add a matching host line + reload

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| no pg_hba.conf entry for host ... | no matching rule -> add a host line + reload |
| password authentication failed for user "x" | wrong/empty password -> ALTER ROLE x PASSWORD '...' |

## Practice Exercises

1. BASIC: SHOW hba_file; open pg_hba.conf and label the 5 fields of a line
2. BASIC: SELECT * FROM pg_hba_file_rules; - list active rules
3. MEDIUM: add  host all all 127.0.0.1/32 scram-sha-256  -> reload
4. MEDIUM: CREATE a user with a password, connect with  psql -h 127.0.0.1
5. CHALLENGE: put a broad rule on TOP (see first-match hijack), move it below, observe the change

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we bring together everything about configuration with one golden rule. We answer the question that trips up every administrator, which changes need only a gentle reload with S-I-G-H-U-P, and which demand a full server restart.

---
*Thank you for learning with Real Knowledge!*
