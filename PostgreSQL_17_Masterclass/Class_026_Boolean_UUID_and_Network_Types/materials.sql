-- ============================================================
-- PostgreSQL Mastery  |  Class 26: Boolean, UUID & Network Types
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Phase 2: Data Types, Schema Design & Constraints
-- Target version: PostgreSQL 17
-- ------------------------------------------------------------
-- Tested on PostgreSQL 17. Connect to a practice database first:
--   \c shop        (prompt becomes shop=#)
-- gen_random_uuid() is built in to PostgreSQL 17 (no extension needed).
-- ============================================================
-- DEFINITIONS USED IN THIS CLASS
--   boolean     = a true/false (or unknown=NULL) value
--   UUID        = a globally unique 128-bit ID (no central counter)
--   IP address  = a device's numeric address on a network
--   subnet      = a block of addresses in one network (the /24 part)
--   MAC address = the permanent hardware address of a network card
--   INET/CIDR/MACADDR = Postgres types for IP, subnet, hardware addr
--   <<          = operator: is this address contained in that subnet?
-- ============================================================


-- === SECTION 1: BOOLEAN normalizes many words to t/f =========
-- TRUE  accepts: true, t, yes, y, on, 1
-- FALSE accepts: false, f, no, n, off, 0
CREATE TABLE users (name TEXT, is_active BOOLEAN);
INSERT INTO users VALUES ('Ravi','yes'), ('Meena',0), ('Anil',true);

SELECT name, is_active FROM users;
-- Expected output:
--  name  | is_active
-- -------+-----------
--  Ravi  | t
--  Meena | f
--  Anil  | t

SELECT name FROM users WHERE is_active;   -- no "= TRUE" needed
-- Expected output:
--  name
-- ------
--  Ravi
--  Anil


-- === SECTION 2: UUID - globally unique IDs ===================
SELECT gen_random_uuid();
-- Expected (example - different every time):
--            gen_random_uuid
-- --------------------------------------
--  3f2b7c8a-9e14-4a6d-b2c1-7d5e0f8a1b22

CREATE TABLE accounts (
    id   UUID DEFAULT gen_random_uuid(),   -- auto-fills a unique id
    name TEXT
);
INSERT INTO accounts (name) VALUES ('Ravi'), ('Meena');
SELECT id, name FROM accounts;             -- each row has a distinct UUID


-- === SECTION 3: Network types + subnet containment (<<) ======
CREATE TABLE logins (ip INET);
INSERT INTO logins VALUES ('192.168.1.10'), ('10.0.0.5');

SELECT ip FROM logins WHERE ip << inet '192.168.1.0/24';
-- Expected output:
--       ip
-- --------------
--  192.168.1.10
-- 192.168.1.10 is inside 192.168.1.0/24; 10.0.0.5 is not.

-- CIDR (a subnet block) and MACADDR (hardware address) examples:
CREATE TABLE nets (block CIDR, hw MACADDR);
INSERT INTO nets VALUES ('192.168.1.0/24', '08:00:2b:01:02:03');
SELECT * FROM nets;


-- === SECTION 4: DEBUGGING LAB (real PG 17 errors -> fixes) ===
INSERT INTO users (name, is_active) VALUES ('Sam','maybe');
--   ERROR:  invalid input syntax for type boolean: "maybe"
-- FIX: use a real boolean word
INSERT INTO users (name, is_active) VALUES ('Sam', false);   -- succeeds

INSERT INTO logins VALUES ('999.999.999.999');
--   ERROR:  invalid input syntax for type inet: "999.999.999.999"
-- FIX: each octet must be 0-255
INSERT INTO logins VALUES ('192.168.1.55');                  -- succeeds


-- === SECTION 5: Common mistakes & fixes (reference) ==========
-- 'invalid input syntax for type boolean: "maybe"' -> use true/false/yes/no
-- 'invalid input syntax for type inet: "999..."'    -> use 0-255 per octet
-- (DESIGN) yes/no stored as TEXT                     -> use BOOLEAN
-- (DESIGN) counter integer IDs across servers        -> use UUID


-- ============================================================
-- PRACTICE (5 tasks - run them yourself)
-- ============================================================
-- 1. BASIC: CREATE TABLE tasks (title TEXT, done BOOLEAN); insert using the word 'no'.
-- 2. BASIC: Query only tasks WHERE done IS false.
-- 3. MEDIUM: SELECT gen_random_uuid() three times - confirm all are different.
-- 4. MEDIUM: devices(ip INET); insert two IPs; find rows where ip << 10.0.0.0/8.
-- 5. CHALLENGE: Trigger the boolean syntax error with 'maybe', fix it, and explain
--            in one sentence why UUIDs avoid clashes across servers.


-- ============================================================
-- PRACTICE SOLUTIONS / ANSWER KEY
-- ============================================================
-- 1.
CREATE TABLE tasks (title TEXT, done BOOLEAN);
INSERT INTO tasks VALUES ('Write report', 'no');   -- stored as f

-- 2.
SELECT title FROM tasks WHERE done IS false;

-- 3.
SELECT gen_random_uuid();
SELECT gen_random_uuid();
SELECT gen_random_uuid();   -- three different values

-- 4.
CREATE TABLE devices (ip INET);
INSERT INTO devices VALUES ('10.1.2.3'), ('172.16.0.9');
SELECT ip FROM devices WHERE ip << inet '10.0.0.0/8';   -- returns 10.1.2.3

-- 5.
-- INSERT INTO tasks VALUES ('X', 'maybe');   -- ERROR: invalid input syntax for type boolean
-- Fix: use true/false (or yes/no).
-- UUIDs are random 128-bit values, so two servers generate different IDs
-- independently - there is no shared counter to collide on.
