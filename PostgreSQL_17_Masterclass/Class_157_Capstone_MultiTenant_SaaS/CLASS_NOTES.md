# Class 157: Capstone — Multi-Tenant SaaS Database

**PostgreSQL Mastery** · Phase 14 — Capstone Projects & Graduation · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. Capstone two. Every S-A-A-S product serves multiple customers — tenants — from one database. Slack, Notion, Jira — they all do this. The challenge: tenant A must never see tenant B's data. Today we build a multi-tenant database using Row Level Security. One schema. One set of tables. Complete data isolation. And we do it without the application needing to add WHERE tenant I-D equals X to every query.

## Summary (Screenshot This!)

1. Three approaches to multi-tenancy
2. One — separate databases per tenant
3. Full isolation but hard to manage at scale
4. Two — separate schemas per tenant
5. Good isolation, easier management
6. Three — shared tables with a tenant I-D column
7. Most efficient, easiest to manage, but requires RLS for isolation
8. We build approach three — the most common in modern S-A-A-S
9. Always put tenant I-D first in composite indexes

## Practice Exercises

1. BASIC: Run and understand: `CREATE TABLE tenants (`
2. BASIC: Run and understand: `ALTER TABLE users`
3. MEDIUM: Run and understand: `CREATE ROLE app_user LOGIN`
4. MEDIUM: Run and understand: `INSERT INTO tenants (name, slug, plan)`
5. MEDIUM: Run and understand: `SET ROLE app_user;`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Continue to Class 158 for the next topic in this series.

---
*Thank you for learning with Real Knowledge!*
