-- =============================================================
-- PostgreSQL Mastery - Class 68
-- Checkpoints & the Background Writer: Flushing Dirty Pages Safely
-- Phase 5: Deep Dive: Internal Storage, MVCC & WAL Internals
-- Channel: MoolaVidya Gurukulam (Real Knowledge)
-- Tested on: PostgreSQL 17
-- =============================================================

-- === SECTION 1: The checkpoint settings ===
SHOW checkpoint_timeout;            -- 5min  (time trigger between automatic checkpoints)
SHOW max_wal_size;                  -- 1GB   (WAL growth that forces a checkpoint early)
SHOW checkpoint_completion_target;  -- 0.9   (spread the writes across 90% of the interval)

-- === SECTION 2: Force a checkpoint by hand (maintenance only) ===
CHECKPOINT;   -- writes all currently dirty pages to disk NOW; returns when done

-- === SECTION 3: Watch checkpoint + background-writer activity (cumulative stats) ===
SELECT num_timed, num_requested, buffers_written FROM pg_stat_checkpointer;
--  num_timed = checkpoints fired on the TIME limit
--  num_requested = checkpoints forced early (by size or a manual CHECKPOINT)
--  buffers_written = dirty pages the checkpoints flushed
SELECT buffers_clean, maxwritten_clean, buffers_alloc FROM pg_stat_bgwriter;
--  buffers_clean = dirty pages the BACKGROUND WRITER trickled out between checkpoints
-- (exact numbers vary by server; the point is being able to READ them)

-- === SECTION 4: Concepts ===
-- Dirty page = a page changed in memory but NOT yet written to disk.
-- Checkpoint = flush ALL dirty pages + write a WAL marker "everything up to here is safe".
--   -> crash recovery starts from that marker (fast restart)
--   -> WAL before the marker can be recycled
-- Triggers: checkpoint_timeout (TIME) OR max_wal_size (SIZE), whichever comes first.
-- completion_target 0.9 spreads the flush so the disk is not hit all at once.
-- Background writer trickles some dirty pages out early so fewer pile up for the checkpoint.

-- === SECTION 5: Tuning trade-off ===
-- Frequent checkpoints (small max_wal_size / short timeout): faster recovery, MORE disk I/O.
-- Rare checkpoints (large max_wal_size): less I/O, SLOWER recovery.
-- Busy system: raise max_wal_size so checkpoints are TIME-driven; keep completion_target ~0.9.
-- High num_requested => checkpoints forced by WAL size => raise max_wal_size.

-- === SECTION 6: Common mistakes ===
-- 1) max_wal_size too small on a busy DB -> constant forced checkpoints (num_requested climbs).
-- 2) running CHECKPOINT repeatedly in production -> each is a full flush + I/O spike.
-- 3) thinking more checkpoints = safer commits -> NO; the WAL protects commits.
--    More checkpoints only buy faster recovery, at the cost of I/O.

-- =============================================================
-- PRACTICE EXERCISES (solutions below)
-- =============================================================
-- 1. SHOW checkpoint_timeout, max_wal_size, checkpoint_completion_target.
-- 2. run CHECKPOINT (no error).
-- 3. pg_stat_checkpointer -> num_timed, num_requested, buffers_written.
-- 4. what is a dirty page, and why must a checkpoint write it?
-- 5. CHALLENGE: why does a bigger max_wal_size reduce I/O spikes, and what does it cost?

-- ---------- SOLUTIONS ----------
SHOW checkpoint_timeout;                 -- 1: 5min
SHOW max_wal_size;                       -- 1: 1GB
SHOW checkpoint_completion_target;       -- 1: 0.9
CHECKPOINT;                              -- 2: returns "CHECKPOINT", no error
SELECT num_timed, num_requested, buffers_written FROM pg_stat_checkpointer;  -- 3
-- 4: A dirty page is a page changed in memory but not yet on disk. A checkpoint must write it
--    so the data is durable on disk and so the WAL before the checkpoint can be recycled.
-- 5: A bigger max_wal_size lets more WAL accumulate before a checkpoint is forced, so
--    checkpoints happen less often and are driven by time (and spread by completion_target),
--    which lowers the I/O spikes. The cost: after a crash there is MORE WAL to replay, so
--    recovery takes longer.
