-- ============================================================
-- PostgreSQL Mastery  |  Class 3: PostgreSQL vs Other Databases
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 1: Foundations, Architecture & Server Control
-- Target version: PostgreSQL 17
-- ============================================================
-- NOTE: Class 3 is a CONCEPT / COMPARISON class. We have NOT
-- installed PostgreSQL yet (installation is Class 11). There are
-- NO commands to run today. This file is a reference comparison
-- plus thinking exercises with an answer key.
-- ============================================================


-- === THE TWO DATABASE FAMILIES ==============================
-- Relational (tables + SQL):  PostgreSQL, MySQL, Oracle, SQL Server
-- Document   (flexible docs):  MongoDB
-- (PostgreSQL ALSO stores documents via JSONB - best of both worlds.)


-- === KEY TERMS (plain language) =============================
-- ACID  = Atomicity, Consistency, Isolation, Durability
--         -> guarantees your data stays correct even on a crash
-- MVCC  = Multi-Version Concurrency Control
--         -> many users read/write at once without blocking
-- JSON  = a common text format for structured data
-- JSONB = PostgreSQL storing JSON efficiently (indexed, binary form)


-- === QUICK COMPARISON (reference table) =====================
--  DB          | License        | Model              | Shines at
-- -------------+----------------+--------------------+----------------------------
--  PostgreSQL  | Free (OSS)     | Relational + JSONB | Features + integrity, free
--  MySQL       | Free (OSS)     | Relational         | Simple, fast read-heavy web
--  Oracle      | Paid (costly)  | Relational         | Legacy enterprise systems
--  SQL Server  | Paid           | Relational         | All-Microsoft shops (.NET/Azure)
--  MongoDB     | Free/Paid      | Document           | Fast-changing, non-tabular data


-- === SIMPLE DECISION RULE ===================================
-- Default to PostgreSQL (free, powerful, tables AND documents).
-- MySQL      -> simplest read-heavy website
-- Oracle/SQLS -> already locked into that vendor
-- MongoDB    -> data is truly document-shaped and changes constantly


-- ============================================================
-- PRACTICE (5 tasks) - thinking exercises for Class 3
-- ============================================================
-- 1. BASIC: Name the 4 relational databases and the 1 document database.
-- 2. BASIC: In one sentence, the biggest difference between Postgres and Oracle?
-- 3. MEDIUM: Explain ACID in your own simple words.
-- 4. MEDIUM: A startup wants a free DB that handles tables AND flexible JSON.
--           Which one fits, and why?
-- 5. CHALLENGE: A company is moving off expensive Oracle. List 2 benefits
--           and 1 risk of switching to PostgreSQL.


-- ============================================================
-- ANSWER KEY
-- ============================================================
-- 1. Relational: PostgreSQL, MySQL, Oracle, SQL Server. Document: MongoDB.
-- 2. Oracle is powerful but a paid, costly, vendor-locked product;
--    PostgreSQL offers comparable power for free with no lock-in.
-- 3. ACID = a set of guarantees (Atomicity, Consistency, Isolation,
--    Durability) that keep your data correct and complete even if the
--    system crashes in the middle of an operation.
-- 4. PostgreSQL - it is free, stores strict tables, AND stores flexible
--    JSON documents via JSONB, so one engine covers both needs.
-- 5. Benefits: no license fees (big savings) and no vendor lock-in.
--    Risk: migration effort - some Oracle-specific features/syntax must
--    be rewritten and the move must be tested carefully.
