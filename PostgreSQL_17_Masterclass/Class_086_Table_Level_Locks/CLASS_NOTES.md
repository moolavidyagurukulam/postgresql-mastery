# Class 86: Table-Level Locks — From ACCESS SHARE to ACCESS EXCLUSIVE (What Blocks What)

**PostgreSQL Mastery** · Phase 7: Transactions, Concurrency & Locking · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

You run a simple `SELECT` and it just hangs — no error, no result, frozen. Almost always, the answer is a **lock**: another transaction is holding the table and yours must wait. This class walks the full ladder of table locks, from the gentlest one that lets everyone through, to the strongest one that blocks the whole table — even simple reads. Once you understand locks, those mysterious freezes make perfect sense.

**Objectives:**

1. Why queries hang
2. The lock ladder
3. Avoid blocking others

## Key Definitions

- **Lock** — a claim a transaction places on a table, saying how it will use it, so changes stay safe.
- **Compatible locks** — both can be held at once.
- **Conflicting locks** — the second one must **wait** until the first is released.
- **Lock release** — a lock is released only when its transaction ends (COMMIT or ROLLBACK), not when the statement finishes.
- **pg_locks** — a view that shows every lock; `granted = f` means a transaction is waiting.

## The Lock Ladder (gentle → strong)

| Lock mode | Taken by | Effect |
|:---|:---|:---|
| ACCESS SHARE | `SELECT` | gentlest — barely bothers anyone |
| ROW EXCLUSIVE | `INSERT` / `UPDATE` / `DELETE` | normal writing lock |
| SHARE | `CREATE INDEX` | lets reads continue, pauses writes |
| ACCESS EXCLUSIVE | `ALTER` / `DROP` / `TRUNCATE` / `LOCK` | **strongest — blocks everyone, even SELECT** |

## The One Rule That Explains Every Freeze

> **Reads never block reads. Only `ACCESS EXCLUSIVE` (schema changes) can block a plain `SELECT`.**

A `SELECT` takes `ACCESS SHARE`, which conflicts with only one thing — `ACCESS EXCLUSIVE`. So your everyday reads and writes get along fine; it is the strong schema-change locks that stop the world.

## Summary (Screenshot This!)

1. A lock is a claim a transaction puts on a table so changes stay safe
2. Every statement takes a lock automatically — you rarely type `LOCK`
3. Ladder: ACCESS SHARE (SELECT) … up to … ACCESS EXCLUSIVE (ALTER/DROP/TRUNCATE)
4. Reads never block reads; only ACCESS EXCLUSIVE blocks a SELECT
5. ACCESS EXCLUSIVE conflicts with everything — it stops the world
6. A lock is released only at COMMIT or ROLLBACK
7. Use `pg_locks` to see every lock; `granted = f` means waiting
8. Keep strong schema-change locks short and off-peak

## Common Mistakes

| Misconception | Reality |
|:---|:---|
| "A schema change is instant and safe" | ALTER/DROP/TRUNCATE take ACCESS EXCLUSIVE and can freeze the app — run off-peak. |
| "Holding a strong lock a while is fine" | Everyone waits — COMMIT quickly. |
| "A SELECT can never be blocked" | It can — by ACCESS EXCLUSIVE. |
| "Kill the stuck query" | That is the victim — end the **holder** (`granted=t`) instead. |
| "The lock frees when the statement ends" | No — only at COMMIT / ROLLBACK. |

## Practice Exercises (open 2–3 psql windows)

1. Run a `SELECT` and an `UPDATE` in one transaction; read their lock modes in `pg_locks`.
2. Session A: `LOCK TABLE accounts IN ACCESS EXCLUSIVE MODE` (hold it). Session B: `SELECT` → watch it freeze.
3. Session A: `COMMIT` → Session B unblocks instantly.
4. While A holds + B waits, use a 3rd window to find the waiting row in `pg_locks` (`granted = f`).
5. CHALLENGE: write the safe way to run an `ALTER TABLE` on a busy table (off-peak, tiny fast transaction).

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

Table locks are the big, coarse tool. What if two people only want to change the same **single row**, not the whole table? For that, Postgres has **row-level locks** and a special command — `SELECT ... FOR UPDATE` — that lets you safely claim just one row while others keep working.

---
*Thank you for learning with Real Knowledge!*
