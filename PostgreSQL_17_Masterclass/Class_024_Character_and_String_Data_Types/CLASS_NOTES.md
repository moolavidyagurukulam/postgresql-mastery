# Class 24: Character & String Data Types: CHAR(n), VARCHAR(n) & TEXT Footprints

**PostgreSQL Mastery** · Phase 2: Data Types, Schema Design & Constraints · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Today we master text. A string is simply a piece of text, like a name, an email, or a whole paragraph. Postgres gives us three string types, CHAR, VARCHAR, and TEXT, and beginners constantly pick the wrong one out of fear. By the end of this class, you will know their exact storage footprints, why CHAR secretly wastes space, and the surprising truth that in Postgres, TEXT is not one bit slower than VARCHAR.

**Objectives:**

1. CHAR vs VARCHAR vs TEXT
2. Real storage footprints
3. When to set a length limit. Navy glassmorphism, cyan glow

## Key Definitions

- **String** — a piece of text (name, email, paragraph).
- **Footprint** — bytes a value uses on disk.

## Summary (Screenshot This!)

1. String = a piece of text
2. CHAR(n) = fixed, PADS with blanks -> avoid
3. VARCHAR(n) = only what you type, rejects over n
4. TEXT = unlimited variable-length text
5. VARCHAR and TEXT are stored IDENTICALLY - no speed difference
6. Set a VARCHAR limit only for a REAL rule
7. "value too long" = value broke your VARCHAR limit

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| value too long for type character varying(5) | exceeded limit -> widen column or fix input |

## Practice Exercises

1. BASIC: contacts(name TEXT, country_code VARCHAR(2))
2. BASIC: Store Ravi in CHAR(10); confirm length() = 10
3. MEDIUM: Same word in TEXT and VARCHAR(50); compare pg_column_size
4. MEDIUM: Force value too long on VARCHAR(2), then widen it
5. CHALLENGE: One sentence - why is CHAR(100) for a name bad? (use "padding")

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we tackle one of the trickiest topics in all of databases, time. We will master DATE, TIME, TIMESTAMP, and the all-important TIMESTAMPTZ, learn why storing time in U-T-C saves you from timezone nightmares, and do interval math live.

---
*Thank you for learning with Real Knowledge!*
