# Class 31: Intentional Denormalization: When Speed Trumps Academic Purity (OLTP vs OLAP)

**PostgreSQL Mastery** · Phase 2: Data Types, Schema Design & Constraints · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Last class we worked hard to normalize our data into clean, separate tables. Today we learn when to deliberately break those rules, a technique called denormalization. We will see why sometimes speed beats academic purity, meet the two great families of database workloads, O-L-T-P and O-L-A-P, and build a materialized view live on the terminal. This is how real companies make giant reports run fast.

**Objectives:**

1. Why deliberately break normalization
2. OLTP vs OLAP
3. Summary tables & materialized views. Navy glassmorphism, cyan glow

## Key Definitions

- **Materialized view** — a saved, physically-stored snapshot of a query result.

## Summary (Screenshot This!)

1. Denormalization = add duplicate data back for faster reads
2. Write-heavy -> normalize | Read-heavy -> denormalize
3. OLTP = many small fast transactions (normalized)
4. OLAP = few huge analytical queries (denormalized)
5. Star schema = 1 fact table + many dimension tables
6. Materialized view = stored snapshot; REFRESH to update
7. Normalize first, denormalize later (after measuring)

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| report shows old numbers | matview not refreshed -> REFRESH MATERIALIZED VIEW |
| cannot refresh materialized view "..." concurrently | no unique index -> CREATE UNIQUE INDEX first |
| two copies of price disagree | accepted duplication drifted -> keep a single source, refresh/sync |
| denormalized with no measured problem | premature optimization -> measure (EXPLAIN) first |
| relation "product_sales" already exists | re-created -> DROP MATERIALIZED VIEW ... first |

## Practice Exercises

1. BASIC: Define OLTP and OLAP in one sentence each
2. BASIC: Name the fact table + dimensions in a star schema
3. MEDIUM: CREATE a materialized view of revenue per customer
4. MEDIUM: Insert an order -> view is stale -> REFRESH -> confirm update
5. CHALLENGE: One risk of denormalizing + one way to reduce it

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we master Table Definition D-D-L, the commands CREATE TABLE and ALTER TABLE, and how to add and change columns safely without breaking a live system. Thank you for learning with Real Knowledge.

---
*Thank you for learning with Real Knowledge!*
