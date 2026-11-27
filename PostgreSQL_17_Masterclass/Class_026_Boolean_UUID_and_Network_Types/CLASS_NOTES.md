# Class 26: Boolean, UUID & Network Address Types (INET, CIDR, MACADDR)

**PostgreSQL Mastery** · Phase 2: Data Types, Schema Design & Constraints · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we learn three powerful special types that beginners often fake with plain text, and pay for it later. BOOLEAN for simple true and false flags, U-U-I-D for globally unique identifiers, and the network address types that store I-P and hardware addresses. By the end, you will stop storing yes-no data as text, generate guaranteed-unique I-Ds, and even check whether an I-P address belongs to a network, all with built-in Postgres types.

**Objectives:**

1. True/false done right
2. Globally unique IDs
3. Store & test IP addresses. Navy glassmorphism, cyan glow

## Key Definitions

- **Boolean** — a true/false (or unknown) value.
- **UUID** — a globally unique 128-bit ID, no central counter needed.
- **The << operator** — is this address contained within that subnet?

## Summary (Screenshot This!)

1. BOOLEAN = true/false/NULL; yes/0/true normalize to t/f
2. UUID = globally unique 128-bit ID via gen_random_uuid()
3. INET = one IP | CIDR = a subnet block | MACADDR = hardware address
4. << operator = is this address inside that subnet?
5. These types validate input and reject garbage
6. Stop faking them with TEXT - let Postgres protect your data

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| invalid input syntax for type boolean: "maybe" | not a boolean word -> use true/false/yes/no |
| invalid input syntax for type inet: "999..." | octet over 255 -> use 0-255 in each part |

## Practice Exercises

1. BASIC: tasks(title TEXT, done BOOLEAN); insert using the word no
2. BASIC: SELECT tasks WHERE done IS false
3. MEDIUM: SELECT gen_random_uuid() three times - all different
4. MEDIUM: devices(ip INET); find rows where ip << 10.0.0.0/8
5. CHALLENGE: Force the boolean syntax error with maybe, fix it, explain why UUIDs avoid clashes

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we unlock one of Postgres's most loved features, arrays. We will learn how to store many values in a single column without bloating your design, use one-based subscripts, and search inside arrays with powerful functions.

---
*Thank you for learning with Real Knowledge!*
