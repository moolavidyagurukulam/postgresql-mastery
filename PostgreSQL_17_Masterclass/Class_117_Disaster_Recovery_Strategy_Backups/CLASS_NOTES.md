# Class 117: Disaster Recovery Strategy & Backup Fundamentals

**PostgreSQL Mastery** · Phase 10 — Backup, Restore & Disaster Recovery · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. We are starting Phase 10 — Backup, Restore, and Disaster Recovery. In Phase 9 you learned to keep your database running with replication and failover. But replication is not a backup. If someone runs DELETE FROM orders WHERE one equals one on the primary, that delete replicates to every standby instantly. All copies are now empty. Only a backup can save you. Today we learn backup strategy fundamentals — the difference between logical and physical backups, cold versus hot backups, and how to design a disaster recovery plan.

## Summary (Screenshot This!)

1. Think of replication as a mirror
2. If you break the original painting, the mirror shows a broken painting too
3. A backup is a photograph of the painting taken yesterday
4. Even if the painting and all mirrors are destroyed, you can recreate it from the photograph
5. Replication protects against hardware failure — if the server dies, the standby takes over
6. Backups protect against everything else — human errors, software bugs, data corruption, ransomware, and accidental deletion
7. There are two categories of backups
8. Logical backups — pg_dump and p-g dumpall
9. These export your data as SQL statements or as a custom archive format

## Practice Exercises

1. BASIC: Review all SQL commands from this class in materials.sql
2. BASIC: Run each command one by one and observe the output
3. MEDIUM: Modify the examples with your own table/data names
4. MEDIUM: Combine two or more techniques from this class
5. HARD: Apply these concepts to a production-like scenario

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we get hands-on with pg_dump — the most commonly used backup tool in Postgres

---
*Thank you for learning with Real Knowledge!*
