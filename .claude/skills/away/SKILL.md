---
name: away
description: The leaving-and-returning routine for long cluster runs, and the rules for the run ledger. Use when Shai says he's going to sleep, leaving, back in a few days, or similar; when he says he's back or asks for an update; and whenever a run's ledger block needs writing, updating or closing after an sbatch/qsub.
---

# Leaving and coming back while jobs run

Claude Code only acts when something wakes it: my message, or a tool call ending. **When I leave,
anything still running inside the session dies with it** — background SSH waits, Monitor watches,
`/loop` wake-ups. Background Bash and monitor tasks are never restored on resume. So:

1. **Anything that must happen while I'm away has to be a SLURM job.**
2. **Anything you need in order to resume has to be a file on the cluster, not a line in the chat.**

That file is the run ledger. Format: `ledger-format.md` beside this skill.

## Writing the ledger — at submission time, not at handoff
`$CLUSTER_ROOT/CLAUDE_logs/ACTIVE_RUNS.md`, cluster copy only, exempt from the `MD_files/` mirror.

- **Write the block in the same turn as the `sbatch`/`qsub`.** Not at the end of the session, not
  in a handoff note — I can leave at any moment, and a block written later is a block that may
  never be written. (This is the HANDOFF_*.md idea with two fixes: written at submission, and in a
  fixed format a script can read as well as a new session.)
- **Append; never rewrite the file wholesale.** Other sessions may be writing their own blocks.
- **Close a block when its run ends:** move it to `ACTIVE_RUNS_closed.md` with a one-line outcome.
  Never delete a block.
- **The ledger outranks prose.** An ETA or a "still running" in a chat answer, a session log or a
  review is out of date by definition.

## When I say I'm leaving ("going to sleep", "back Thursday")
1. **Read every open job's reason string**, not just its state —
   `squeue -u shaicohen1 -o "%.18i %.9P %.30j %.8T %.10M %R"`. **Held ≠ pending**, and a job held
   at `Priority=0` can sit all night looking exactly like a queued one. (2026-09-30: 19 CARTPT
   tasks sat held and one was preempted; nothing noticed for 6.5 hours.)
2. **Update the ledger** for every open run: current state, revised ETA, what the done-check is.
3. **Check the watcher is alive** if a sentinel job is running — its heartbeat time must have moved
   since the last check. A stale heartbeat means the watcher died, which is the failure mode that
   caused the 09-30 loss. Say so plainly rather than assuming the watch is in place.
4. **Say what happens next, in one line per run**: *"When you're back, say X and I'll do Y."*
5. **Don't start anything new** that I haven't approved, and don't convert `ask` steps into `auto`
   ones because I'm leaving.

## When I say I'm back ("update", "I'm back", "what happened")
1. **Read the ledger and any `STATUS` files FIRST.** Then the real job state from `squeue`/`sacct`.
2. **Treat every ETA and every "running" in the chat as out of date.** Don't repeat them.
3. **Re-run each done-check before claiming a run succeeded.** A job that left the queue is not
   the same as a job that produced its outputs.
4. **Report what actually happened**, then run only the steps the block marks `auto`, saying which
   ones you ran.
5. **List what needs my decision** and stop there.
6. **Close finished blocks.** Provenance should already exist: every chain ends with a provenance
   job, and the session that submitted the run writes its context files in that session, never
   deferring them (`.claude/rules/provenance.md`). So if provenance is **missing** on return, that
   is a failure to report — the provenance job didn't run, usually because an upstream step failed
   and `afterok` never fired. Say so, write the files now from the cluster (never from memory), and
   flag that the chain's provenance job needs looking at. Don't treat writing it on return as the
   normal path.

## The remote-wait command, and its limit
For a wait that will end **while I'm still at the keyboard**, push the loop inside one SSH so a
single connection waits remotely (never a client-side reconnect loop — see `CLAUDE.md`). The
original form was:

```bash
ssh power 'jid=JOBID; while squeue -j $jid -h | grep -q .; do sleep 30; done; \
  sacct -j $jid --format=JobID,State,Elapsed -X; tail -40 logs/$jid.out'
```

**That form waits forever on a held job**, because a held job is still in the queue. Use this
instead, which breaks out and reports the reason rather than hanging:

```bash
ssh power 'jid=JOBID; while :; do \
    line=$(squeue -j $jid -h -o "%T %R") || break; \
    [ -z "$line" ] && break; \
    case "$line" in *Held*|*Dependency*|*Priority*) echo "NOT WAITING: $line"; break;; esac; \
    sleep 30; \
  done; sacct -j $jid --format=JobID,State,ExitCode,Elapsed -X; tail -40 logs/$jid.out'
```

**Anything that may outlast my session does not go here at all** — it goes in the ledger, because a
background wait dies with the session and is never restored on resume.

## `auto` versus `ask`
- **`auto` means only the specific next steps I approved when that block was written.** It is not a
  licence to improvise a fix. If the situation differs from what the block describes, it's `ask`.
- **Always `ask`:** cancelling or requeueing jobs, releasing a hold, deleting or moving outputs,
  resubmitting with changed parameters, anything touching git, anything outside this run.
- When in doubt, do the preparatory read-only work, set out the decision, and stop.

## What does not work for this, and why
Checked against the Claude Code docs, 2026-10:
- **`CronCreate` / `/loop` / Monitor** live in this session and only fire while it is open and
  idle. They don't survive me closing the laptop. A self-paced `/loop` isn't restored on resume,
  and recurring tasks expire after 7 days.
- **Cloud routines** run on Anthropic's servers from a fresh clone, with no VPN into TAU — they
  cannot see the cluster at all.
- **Desktop scheduled tasks** do run locally with file and shell access, and survive restarts, but
  still need the laptop awake and on the VPN. Worth it only if the laptop stays on at the lab.

## Not built yet (2026-10-14)
The **sentinel job** — a 1-CPU job that reads the ledger every ~10 minutes, writes a `STATUS` file
per run plus a heartbeat, and resubmits itself before its walltime ends — is designed but **not
implemented**. The pattern to copy is `orchestrate_cho400.sh` (under `Scripts/`; locate it with
`find $CLUSTER_ROOT/Scripts -name 'orchestrate_cho400.sh'`), which took CHO400 from a dead chain to
six trained models plus the merge with nobody watching (jobs 21909077 → 21922949). It checks every
10 min which output files exist, submits only what's missing, caps retries ("GIVING UP … needs a
human"), and resubmits itself before its time limit runs out.

Until it exists, `STATUS` files won't be there, and the `/day-start` and return routines rely on
`squeue`/`sacct` plus the done-checks. Build it on the cluster where it can be tested against real
jobs: start as a **one-shot, read-only** job (run once, write STATUS, exit) before adding the loop
and the self-resubmit, and agree its constraints with me first.
