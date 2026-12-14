# Class 68: Checkpoints & the Background Writer: Flushing Dirty Pages Safely

**PostgreSQL Mastery** · Phase 5: Deep Dive: Internal Storage, MVCC & WAL Internals · PostgreSQL 17  
**Channel:** MoolaVidya Gurukulam (Real Knowledge)  
**Companion SQL:** [`materials.sql`](materials.sql)

---

## What You Will Learn

Welcome to Real Knowledge. This is part of our complete PostgreSQL 17 Masterclass, called PostgreSQL Mastery. In the last class, the Write-Ahead Log promised that your committed data is safe. But that log keeps growing, and your changed pages are still sitting in memory. So when does PostgreSQL actually write those pages to disk? And when can it reuse the WAL space? The answer is the checkpoint. A checkpoint is the moment when PostgreSQL flushes all changed pages to disk and marks a new safe starting point for crash recovery. Today you will learn what a checkpoint is, what triggers it, the background writer that helps smooth things out, and how to tune them so your database stays fast and recovers quickly.

**Objectives:**

1. What a checkpoint does
2. Time vs Size triggers
3. Background writer helper
4. I/O smoothing & tuning

## Key Definitions

- **Checkpoint** — flushing all dirty pages to disk & marking a safe recovery start point.
- **Control file** — records last checkpoint LSN so crash recovery knows exactly where to begin.
- **checkpoint_completion_target** — 0.9 spreads dirty page writes across 90% of the interval.
- **33 timed vs 1 requested** — healthy! If num_requested >> num_timed, raise max_wal_size.
- **Background writer** — continuous small tidy-up between checkpoints so big flushes spike less.
- **Dirty page** — modified in memory, not yet on disk.
- **Checkpoint marker** — the safe point crash recovery replays from.

## Summary (Screenshot This!)

1. Dirty page = changed in RAM, not yet on disk
2. Checkpoint flushes dirty pages + marks safe point
3. Keeps recovery fast & lets old WAL recycle
4. Triggers: 5min OR 1GB, whichever comes first
5. completion_target=0.9 smooths disk I/O
6. Background writer trickles between checkpoints
7. WAL = data safety · Checkpoint = recovery speed
8. full_page_writes = on guards against torn pages
9. High num_requested → raise max_wal_size

## Common Mistakes

| Error / Symptom | Layer | Root Cause & Fix |
|:---|:---|:---|
| Tiny max_wal_size causing high num_requested | I/O Spikes | Raise max_wal_size to 2–4 GB on busy OLTP DBs |
| Running manual CHECKPOINT; during peak traffic | Write Burst | Triggers immediate unthrottled flush — save for maintenance windows |
| Thinking 'shorter checkpoints make COMMIT safer' | Myth | WAL fsync already protects COMMIT; checkpoints only bound recovery time |
| Disabling full_page_writes = off in prod | Corruption | Power cut mid-write tears 8KB pages — NEVER disable in prod |

## Practice Exercises

1. **BASIC:** Inspect checkpoint_timeout, max_wal_size, checkpoint_completion_target
2. **BASIC:** Execute CHECKPOINT; cleanly in psql
3. **MEDIUM:** Query pg_stat_checkpointer & inspect timed vs requested
4. **MEDIUM:** Query pg_stat_bgwriter for buffers_clean
5. **MEDIUM:** Summarize what WAL protects vs what Checkpoints protect
6. **CHALLENGE:** Explain trade-offs of raising max_wal_size from 1GB to 4GB

*Solutions are in [`materials.sql`](materials.sql).*

## Next Class

In the next class we open them both up. See you in the next class.

---
*Thank you for learning with Real Knowledge!*
