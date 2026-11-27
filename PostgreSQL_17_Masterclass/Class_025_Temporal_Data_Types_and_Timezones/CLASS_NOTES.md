# Class 25: Temporal Data Types: DATE, TIME, TIMESTAMP, TIMESTAMPTZ & Timezones

**PostgreSQL Mastery** · Phase 2: Data Types, Schema Design & Constraints · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we master time, the single most bug-prone topic in all of databases. A temporal data type is simply a type that stores a point in time or a span of time, like a calendar date, a clock time, or a duration. We will learn DATE, TIME, TIMESTAMP, the hero type TIMESTAMPTZ, and INTERVAL. By the end, you will understand why storing time in U-T-C saves you from a world of pain, and you will do date math live on the terminal.

**Objectives:**

1. The 5 time types
2. Why TIMESTAMPTZ stores UTC
3. Interval math live. Navy glassmorphism, cyan glow

## Key Definitions

- **Temporal type** — stores a point in time or a span of time.
- **INTERVAL** — a span of time (days, months, hours).

## Summary (Screenshot This!)

1. Temporal type = a point or span of time
2. DATE | TIME | TIMESTAMP (naive) | TIMESTAMPTZ (aware) | INTERVAL
3. UTC = one global clock; timezone = a region
4. TIMESTAMPTZ stores UTC, shows session TZ (same 8 bytes as TIMESTAMP)
5. NOW() -> TIMESTAMPTZ, CURRENT_DATE -> today
6. AT TIME ZONE converts; INTERVAL adds/subtracts time
7. Default to TIMESTAMPTZ for real events

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| date/time field value out of range | impossible date/hour -> use a valid value (Feb 28, hour 0-23) |
| invalid input syntax for type date: "tomorrow" | bad format -> use YYYY-MM-DD |

## Practice Exercises

1. BASIC: users(created_at TIMESTAMPTZ, birthday DATE)
2. BASIC: Insert with NOW(); read the +offset
3. MEDIUM: CURRENT_DATE + INTERVAL 90 days
4. MEDIUM: TIMESTAMP vs TIMESTAMPTZ, SET timezone, see which shifts
5. CHALLENGE: Force Feb 31 out-of-range, fix it, explain why TIMESTAMPTZ stores UTC

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we explore three fascinating special types. BOOLEAN for true and false, U-U-I-D for globally unique I-Ds, and the network address types that store I-P addresses and networks.

---
*Thank you for learning with Real Knowledge!*
