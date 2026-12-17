# Class 123: Enterprise Backup with pgBackRest

**PostgreSQL Mastery** · Phase 10 — Backup, Restore & Disaster Recovery · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. So far you have used pg_dump for logical backups, pg_basebackup for physical backups, and manual WAL archiving for PITR. These tools work but require you to manage each piece separately. pgBackRest is an enterprise-grade backup tool that combines everything into one package — base backups, WAL archiving, compression, encryption, parallel processing, and PITR, all configured in one place. It is the most popular backup solution for production Postgres deployments.

## Summary (Screenshot This!)

1. pgBackRest supports three backup types
2. Full backup — copies the entire data directory
3. Differential backup — copies only files changed since the last full backup
4. Faster than full, but needs the full backup to restore
5. Incremental backup — copies only files changed since the last backup of any type
6. But to restore, you need the full backup plus all incrementals in order
7. A common schedule: weekly full, daily differential
8. Or: weekly full, daily incremental
9. pgBackRest handles the chain automatically during restore

## Practice Exercises

1. BASIC: Review all SQL commands from this class in materials.sql
2. BASIC: Run each command one by one and observe the output
3. MEDIUM: Modify the examples with your own table/data names
4. MEDIUM: Combine two or more techniques from this class
5. HARD: Apply these concepts to a production-like scenario

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we learn cloud disaster recovery — storing backups in S3, Google Cloud Storage, and Azure Blob

---
*Thank you for learning with Real Knowledge!*
