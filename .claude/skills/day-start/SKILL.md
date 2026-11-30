---
name: day-start
description: The first-session-of-the-day catch-up — which sessions Shai worked in on the last working day, which runs are still open and need addressing, and what is waiting on his decision. Use when the day-start hook says this session owns today's digest, or when Shai asks what he was working on, what's open, or where things stand.
argument-hint: "[optional: a date like 2026-10-13 to review instead of the last working day]"
---

# Day start — what I was working on, and what still needs me

Run this **once a day, in one session only**, before answering the prompt that triggered it. The
`UserPromptSubmit` hook (`.claude/hooks/day-start-check.sh`) decides: the first prompt I type in
*any* session each day claims the digest, and only that session gets the reminder. Every other
session that day hears nothing, so **never run the digest just because it's the first prompt of a
session** — run it only when the hook's reminder is in front of you, or when I ask where things
stand. (Until 2026-11-12 this was a `SessionStart` hook; it fired in every panel VS Code restored,
and five sessions ran the digest that morning.)

Target: **under a minute and one SSH round-trip.** This is a catch-up, not a review — if I want the
full picture for a day, I'll ask for `/daily-review`.

## 1. Gather (one SSH, plus local reads)
Combine the cluster side into a **single** `ssh power "…"` call, per the polling discipline in
`CLAUDE.md`:

Note the **single** outer quotes: everything inside must run on the cluster, so the cluster root is
set as a remote shell variable rather than written as `$CLUSTER_ROOT`. A `$CLUSTER_ROOT` inside
single quotes reaches the remote shell undefined, and the `cd` silently lands in `$HOME`.

```bash
ssh power 'CR=/tamir2/shaicohen1/CRISPR_MAAGAD; cd "$CR" || exit 1; \
  echo "=== LEDGER ===";  cat CLAUDE_logs/ACTIVE_RUNS.md 2>/dev/null || echo "(no ledger yet)"; \
  echo "=== STATUS ===";  ls -t CLAUDE_logs/STATUS*.txt 2>/dev/null | head -5 | xargs -r tail -n 20; \
  echo "=== QUEUE ===";   squeue -u shaicohen1 -o "%.18i %.9P %.30j %.8T %.10M %R"; \
  echo "=== 3 DAYS ===";  sacct -u shaicohen1 -S "$(date -d "3 days ago" +%F)" \
       --format=JobID,JobName%28,State,ExitCode,Elapsed,End -X | tail -40'
```

Separate the sections with `;`, not `&&`: one missing file must not swallow the rest of the report.
An empty `=== STATUS ===` section means there are no status files yet — expected until the sentinel
job exists (see `/away`).

Locally, list the recent session logs to see which sessions I worked in:
`ls -t $LOCAL_ROOT/CLAUDE_logs/*.md | head -20` — the filename carries the date and the topic, so
you usually don't need to open them. Open one only when its topic is unclear or it holds an open
item you need to describe.

Also read the **newest `*research-review*`** log for context (do not write one).

**If the cluster is unreachable:** report the local half, say plainly that job state is unverified,
and follow `.claude/rules/cluster-unreachable.md`. Mark the digest `partial` in step 4.

## 2. Reconcile — the cluster wins
- **A ledger block whose job is no longer in the queue is the thing to look at first.** It either
  finished (run its done-check) or died (`sacct` State/ExitCode). Do not report it as "running"
  because the ledger still lists it.
- **Held ≠ pending.** Read the reason column: `Priority`, `JobHeldUser`, `Dependency`,
  `DependencyNeverSatisfied` (that chain is stuck forever and needs a human).
- **A stale heartbeat means the watcher died**, not that everything is fine.
- Anything a session log claims is running but the cluster contradicts: say so explicitly.

## 3. Report — short, grouped, actionable
Follow the `CLAUDE.md` answer format (question recap, detail, session block, timestamp, nutshell). Keep it to four groups.

**Groups 2 and 3 use the table from `/snapshot`** (`.claude/skills/snapshot/SKILL.md`): every thread
named by its VS Code title, with a one-or-two-sentence "what it's about" column, so the digest and a
snapshot look the same. The digest's version stays short — one row per open thread, no history.

1. **Last working day** (name the date; it may not be yesterday) — one line per session:
   topic, what it was for, where it ended. Flag any session that ended mid-task.
2. **Open runs** — one line each: job id, what it does, current state **with its reason string**,
   and the done-check verdict. Split into *progressing*, *stalled / needs a nudge*, and *finished
   but not closed out*.
3. **Waiting on my decision** — from the ledger's `ask` steps, the newest review's "awaiting my
   decision", and anything you hit that you won't do without me.
4. **What I'd do first**, one line, if anything is auto-approved and ready.

Then **get straight on with my prompt.** Don't wait for me to acknowledge the digest.

If nothing is open and the last working day was quiet, say that in two lines and move on. A
no-news digest should cost me ten seconds to read.

## 4. Write the marker, last
Only after the digest has been delivered, record how it went:

```bash
# complete digest (cluster was reachable)
printf '%s complete\n' "$(date +%F)" > "$LOCAL_ROOT/CLAUDE_logs/.day_start_done"
# or, if the cluster could not be reached and job state is unverified
printf '%s partial\n'  "$(date +%F)" > "$LOCAL_ROOT/CLAUDE_logs/.day_start_done"
```

The hook itself already claimed the day when it sent the reminder, by creating
`$LOCAL_ROOT/CLAUDE_logs/.day_start/<YYYY-MM-DD>` (holding the session id and time), so other
sessions stay silent whatever this marker says. **A `partial` marker no longer re-asks in the next
session:** every session reads the run ledger at start anyway (`CLAUDE.md`), so open runs get
checked there once the cluster is back. If this session dies before the digest is delivered, the
day goes without one; I can type `/day-start` in any session.

Both the marker and the `.day_start/` folder are local-only, gitignored, and not mirrored into
`MD_files/`.

## Scope — what this skill must NOT do
- **Don't write a Research Review.** Offer in one line if the last working day is missing one.
- **Don't fix, resubmit, cancel or clean up anything** as part of the digest. Report, then act only
  on steps the ledger marks `auto`, or after I say so.
- **Don't touch git.**
