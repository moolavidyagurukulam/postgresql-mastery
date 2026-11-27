# Class 30: Database Normalization: 1NF, 2NF & 3NF Explained with a Grocery Shop

**PostgreSQL Mastery** · Phase 2: Data Types, Schema Design & Constraints · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we learn the single most important skill in database design. Normalization. We will take one messy grocery shop orders table and clean it, step by step, into first, second, and third normal form. By the end, you will understand why duplicate data is dangerous, what update, insert, and delete anomalies are, and how to split one ugly table into clean, related tables that you can rejoin at any time.

**Objectives:**

1. Kill duplicate data
2. Fix update/insert/delete anomalies
3. 1NF -> 2NF -> 3NF step by step. Navy glassmorphism, cyan glow

## Key Definitions

- **Anomaly** — data going wrong because the same fact is stored in many places.
- **1NF** — every cell holds ONE atomic (indivisible) value. No lists in a cell.
- **Partial dependency** — a column depends on only PART of a multi-column key.
- **Transitive dependency** — non-key column depends on ANOTHER non-key column (order -> product -> price).

## Summary (Screenshot This!)

1. Normalization = each fact lives in exactly ONE place
2. Redundancy causes update/insert/delete anomalies
3. 1NF = one atomic value per cell (no lists)
4. 2NF = remove partial dependency (whole key)
5. 3NF = remove transitive dependency (nothing but the key)
6. Functional dependency = one column decides another
7. JOIN rebuilds any report from clean tables

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| insert or update ... violates foreign key constraint | linked ID not present -> insert the parent row first |
| comma-separated list in one cell | breaks 1NF -> one value per row |
| every query needs 8+ joins | over-normalized -> stop at 3NF for most apps |
| duplicate key value violates unique constraint "..._pkey" | reused a primary key -> use a new/SERIAL id |
| storing price on the order line | transitive dependency -> move price to products (3NF) |

## Practice Exercises

1. BASIC: Rewrite Milk,Bread cell into 1NF (one product per row)
2. BASIC: Describe the UPDATE anomaly in the fat orders table
3. MEDIUM: CREATE customers + products tables
4. MEDIUM: CREATE orders + order_items with FOREIGN KEYs
5. CHALLENGE: Insert 2 customers, 3 products, 1 order w/ 2 items, then JOIN to print name, product, price, quantity

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we study Intentional Denormalization, when speed trumps academic purity, and the difference between O-L-T-P and O-L-A-P systems. Thank you for learning with Real Knowledge.

---
*Thank you for learning with Real Knowledge!*
