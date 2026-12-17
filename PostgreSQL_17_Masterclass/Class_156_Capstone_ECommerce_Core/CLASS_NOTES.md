# Class 156: Capstone — E-Commerce Database from Scratch

**PostgreSQL Mastery** · Phase 14 — Capstone Projects & Graduation · PostgreSQL 17
**Channel:** MoolaVidya Gurukulam (Real Knowledge)
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. Phase 14 begins — capstone projects. Everything you have learned comes together. In this class, we build an e-commerce database from scratch. Products, customers, orders, payments, inventory — the full system. We will design the schema, write the queries, add indexes, enforce constraints, and handle real business logic. This is not theory. This is building a production-ready database.

## Summary (Screenshot This!)

1. Users table: I-D, email, name, password hash, created at
2. Products table: I-D, name, description, price, stock quantity
3. Orders table: I-D, user I-D, status, total amount, created at
4. Order items: order I-D, product I-D, quantity, unit price
5. Payments: I-D, order I-D, method, amount, status
6. Addresses: I-D, user I-D, type, street, city, state, country, postal code
7. This is 3NF normalized — no duplicated data
8. Schema: all tables in 3NF, foreign keys, CHECK constraints
9. Indexes: foreign keys indexed, partial indexes for hot queries, pg_trgm for search

## Practice Exercises

1. BASIC: Run and understand: `CREATE TABLE users (`
2. BASIC: Run and understand: `CREATE INDEX idx_orders_user`
3. MEDIUM: Run and understand: `BEGIN;`
4. MEDIUM: Run and understand: `SELECT`
5. MEDIUM: Run and understand: `CREATE ROLE ecom_app LOGIN PASSWORD 'AppSecure123`

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

we build a multi-tenant S-A-A-S database with Row Level Security, tenant isolation, and shared infrastructure

---
*Thank you for learning with Real Knowledge!*
