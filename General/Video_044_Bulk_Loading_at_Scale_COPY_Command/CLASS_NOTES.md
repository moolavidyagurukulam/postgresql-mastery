# Class 44: Bulk Loading at Scale: The COPY Command (CSV, TSV, and High-Speed STDIN)

**PostgreSQL Mastery** · Phase 3: Basic & Intermediate SQL Queries · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. Earlier we learned to insert rows a few at a time. But what if you have a file with a million rows to load, like a spreadsheet exported as a CSV? Running a million INSERT statements would be painfully slow. Today we master COPY, PostgreSQL's high-speed bulk loader built exactly for this. We will load a CSV file, export data back out, handle missing values, load partial columns, and learn the vital difference between the server-side COPY and the client-side backslash copy.

**Objectives:**

1. Load CSV with COPY
2. Export with COPY TO
3. COPY vs copy
4. Staging + upsert

## Key Definitions

- **COPY 3** — 3 rows loaded in one shot. . on its own line ends input.
- **ETL** — Extract, Transform, Load — the 3-step staging pipeline.
- **COPY** — PostgreSQL
- **CSV** — Comma-Separated Values: a plain text file with one row per line, fields split by commas.
- **Delimiter** — the character that separates fields (comma for CSV, tab for TSV).
- **STDIN** — read the data from the input stream right here, not from a file on disk.
- **Server-side** — on the database machine; client-side = on your own computer.
- **STDOUT** — write the output to the stream right here (the screen), not to a file.
- **TSV** — Tab-Separated Values - like CSV but fields are split by a tab.

## Server COPY vs Client \copy

| Concept / Option | When & How It Works | Example / Rule |
|:---|:---|:---|
| Server COPY | Reads path on the DB SERVER host; requires superuser or pg_read_server_files. | `COPY t FROM '/srv/f.csv'` |
| Client copy (psql) | Reads files directly from YOUR local laptop — zero server privileges required! | `copy t FROM 'local.csv' ✓` |

## Summary (Screenshot This!)

1. COPY loads files 10–50× faster than INSERT
2. FROM loads in; TO exports out
3. FORMAT csv + HEADER handles columns
4. DELIMITER E' ' switches CSV ↔ TSV
5. NULL 'NA' turns markers into real NULL
6. List columns to auto-fill serial IDs & defaults
7. Server COPY uses DB server files & privileges
8. Client copy in psql reads local files
9. COPY (SELECT ...) TO exports query extracts
10. Staging temp table + upsert handles duplicates

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| could not open file ... No such file or directory | Host Path | Server COPY looks on DB host — use psql client copy |
| invalid input syntax for type integer: "age" | CSV Header | Column header row parsed as data — add HEADER option! |
| missing data for column "price" | Col List | Match file fields by specifying target columns: COPY t(a,b) FROM ... |

## Practice Exercises

1. **BASIC:** COPY students FROM STDIN WITH (FORMAT csv) — load 3 rows ending with ..
2. **BASIC:** COPY students TO STDOUT WITH (FORMAT csv, HEADER).
3. **MEDIUM:** Use NULL 'NA' to convert NA into real NULL.
4. **MEDIUM:** Staging temp table + ON CONFLICT upsert pipeline.
5. **MEDIUM:** Filtered export: COPY (SELECT ... WHERE ...) TO STDOUT.
6. **MEDIUM:** Load tab-delimited rows via DELIMITER E' '.
7. **CHALLENGE:** Trigger missing-HEADER error on purpose, read it, then fix & reload.

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class, we learn conditional logic inside our queries, choosing values with CASE, filling in missing values with COALESCE, and turning unwanted values into null with NULLIF. I will see you in the next class, Conditional SQL Logic.

---
*Thank you for learning with Real Knowledge!*
