---
name: daily-review
description: Write the Daily Research Review — the per-working-day summary across all sessions, and the one moment git is committed, pulled and pushed. Use ONLY when Shai explicitly asks for it ("write the daily review", "that's it for today", "good night"). Never write one unprompted.
disable-model-invocation: true
---

# Daily Research Review — one per working day (IMPORTANT)

Every day I work gets a "Research Review": a summary of that day across all sessions. It lets me
see later what I did, and it's a key input to `/day-start` when picking up context.
(First one: `CLAUDE_logs/2026-09-15_15-9-26-research-review_d536b83f.md`.)

## When — ON REQUEST ONLY, never automatic
- **Write a Research Review only when I ask for it** — "write the daily review", "that's it for
  today", "good night", or any explicit request. **Never write one unprompted**, and never write
  one at the start of a session just because it looks missing.
- At the start of a session, `/day-start` still **reads** the newest review for context. If the most
  recent working day has no review, say so in ONE line, offer to write it, and then get straight on
  with my request — don't write it and don't wait.
- **Only one review per day.** If it already exists and more happened after it was written, append
  an update block to the same log. Never start a second one.
- The review is the ONE moment git is written to — see below.

## Where / name
Its own session log: `CLAUDE_logs/YYYY-MM-DD_<d-m-yy>-research-review_<short-id>.md`
(local + cluster), where the date prefix is **the day being reviewed**. The session title is
"<d.m.yy> Research Review". Normal `/session-log` rules apply to the blocks.

## How to gather it — don't answer from memory
- The transcripts `~/.claude/projects/<project>/*.jsonl`. Their timestamps are UTC; Israel time is
  UTC+3 in summer, UTC+2 in winter.
- Every `CLAUDE_logs/*.md` with blocks from that day.
- **The run ledger** `CLAUDE_logs/ACTIVE_RUNS.md` and `ACTIVE_RUNS_closed.md` — the authoritative
  list of what was running and what closed.
- `sacct -u shaicohen1 -S <day>` + `squeue` for job states, checked on the cluster.
- Check result folders/checkpoints directly for anything a session *claimed* was running.

**Flag anything a session reported that the cluster contradicts.** Where a session log and the
ledger or `sacct` disagree, the cluster wins and the discrepancy goes in the review.

## Structure — nutshell FIRST here
This is a document read top-down, so unlike chat answers the nutshell stays at the top.

1. **In a nutshell**, at the top: 4–8 bullets that alone tell me the day —
   - which sessions I worked in and on what
   - the key results (with numbers)
   - what's still running
   - what's stalled
   - what needs my decision
   - the top future direction
2. **In detail**, in this order:
   1. **Sessions worked in.** One sub-section per session: id, log file, goal (what I asked for),
      what got done (key numbers + output paths), where it stands at end of day.
   2. **Sessions not touched but with jobs that finished/failed** that day (loose ends).
   3. **The day in short**, a few lines.
   4. **Open items**, in three groups:
      - *running* (job ids + ETA)
      - *stalled / needs a nudge* (a failed gate, a timed-out shard, a crashed session, a dead
        watcher, a `DependencyNeverSatisfied` chain, a held job)
      - *awaiting my decision*
   5. **Future directions**: what I said explicitly I want to do next, or was clearly working
      toward. Label each as *said* (quote or paraphrase me, with the session) or *inferred*.
   6. **Notes**, only if needed (disk, cross-session conflicts like concurrent `MD_files/INDEX.md`
      edits).

Keep it concise, and **give paths and job ids rather than prose**.

## Git — the one daily write
This is the only moment `commit`, `pull` and `push` happen (see `CLAUDE.md`). Commit the day's
work, pull, then push — **locally only**. The cluster folder has no `.git` (it was never a
repository), so there is no cluster commit; the old cluster line was removed on 2026-10-20. The
branch is `master` — there is no `main`.

```bash
git add -A && git commit -m 'msg' && git pull origin master && git push origin master        # local
```

Report in the review what was committed and pushed, or that there was nothing.

- Never force-push, never delete branches without asking.
- **On merge conflict: STOP and ask me** — do not auto-resolve.
- Check that `STATUS*.txt`, heartbeat files and `ACTIVE_RUNS*.md` are gitignored before committing;
  they churn and don't belong in history.
