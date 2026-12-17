# Class 124: Cloud Disaster Recovery — S3, GCS & Azure

**PostgreSQL Mastery** · Phase 10 — Backup, Restore & Disaster Recovery · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. Your backups are stored locally. But what if the server room floods, the building catches fire, or the entire data center goes offline? Local backups are gone with the server. Cloud storage solves this. By storing backups in A-W-S S3, Google Cloud Storage, or Azure Blob Storage, your data survives any local disaster. Today you learn how to configure pgBackRest and pg_basebackup to push backups to the cloud.

## Summary (Screenshot This!)

1. Three major cloud storage providers for Postgres backups
2. Supports versioning, lifecycle policies, and cross-region replication
3. Google Cloud Storage — similar to S3 with strong consistency
4. Azure Blob Storage — Microsoft's equivalent
5. All three support the same pattern: upload files via API or CLI, store them redundantly, download when needed
6. pgBackRest has native support for all three
7. You can also use WAL-G, a lightweight tool that handles WAL archiving and backups to cloud storage
8. Cloud storage tiers and lifecycle policies
9. Standard tier — immediate access, highest cost

## Practice Exercises

1. BASIC: Review all SQL commands from this class in materials.sql
2. BASIC: Run each command one by one and observe the output
3. MEDIUM: Modify the examples with your own table/data names
4. MEDIUM: Combine two or more techniques from this class
5. HARD: Apply these concepts to a production-like scenario

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we practice disaster recovery drills — simulating real disasters and recovering under time pressure

---
*Thank you for learning with Real Knowledge!*
