# Run ledger format

`$CLUSTER_ROOT/CLAUDE_logs/ACTIVE_RUNS.md` — one block per open run, appended at submission time.
Closed blocks move to `ACTIVE_RUNS_closed.md`. Cluster copy only; not mirrored into `MD_files/`.

The format is fixed so that **a script can read it as well as a new session**. Keep the field names
and the ordering exactly as below; put prose in `notes`, not in the field lines.

## Template

```markdown
## [RUN] <run-id>
- goal: <one line — what this run is for, in my words>
- opened: <YYYY-MM-DD HH:MM>
- session: <full session id> | log: CLAUDE_logs/<session log filename>
- jobs:
  - <jobid>: <what this job does> | <partition or gpu type> | walltime <HH:MM:SS>
  - <jobid>: <…>  [depends on <jobid>]
- eta: <YYYY-MM-DD HH:MM>  (<how it was estimated>)
- done-check: <type> | <argument>
- stuck-check: <type> | <argument>
- next-steps:
  - auto: <a step I approved when this block was written>
  - ask: <a step that needs my decision>
- notes: <anything a returning session needs, free text, one line>
```

## Field rules

**`<run-id>`** — kebab-case, unique, and the same label used in the session log and the result
folder (e.g. `cartpt-oas-shards`, `utr19-w20`). Not a job id: a run outlives its jobs.

**`jobs`** — every job id the run submitted, in submission order, each with what it does. Note
dependencies explicitly, because a broken chain is the most common silent failure
(`DependencyNeverSatisfied` never clears on its own).

**`eta`** — an absolute timestamp, plus how it was estimated in parentheses (e.g.
`(2.5 h/shard × 6 shards + 40 min queue)`). "Tomorrow morning" is not an ETA.

**`done-check` and `stuck-check`** — one of these fixed types, never a free-form shell command. A
script must be able to evaluate them without running arbitrary text from a markdown file:

| Type | Argument | Passes when |
| :- | :- | :- |
| `file-exists` | a path | the path exists |
| `file-count` | `<glob>` `>=` `<n>` | at least n files match |
| `log-contains` | `<logfile>` `::` `<literal text>` | the text appears in the file |
| `log-lacks` | `<logfile>` `::` `<literal text>` | the text does not appear |
| `sacct-state` | `<jobid>` `==` `<STATE>` | `sacct` reports that state |
| `manual` | a sentence | only I can judge it — always treated as `ask` |

Examples:
```
- done-check: file-count | Data/oas/processed/shards/*.sha256 >= 200
- done-check: log-contains | logs/21909077.out :: TRAINING COMPLETE
- stuck-check: log-contains | errors/21909077.err :: CUDA out of memory
- stuck-check: sacct-state | 21909077 == PREEMPTED
```

**`next-steps`** — each prefixed `auto:` or `ask:`.
- `auto:` is a step I approved **for this block, as described**. If the situation differs from the
  block, it becomes `ask`.
- `ask:` is anything needing my decision. Cancelling, requeueing, releasing a hold, deleting or
  moving outputs, changing parameters, and anything touching git are **always** `ask`.

## Closing a block
Move it to `ACTIVE_RUNS_closed.md` unchanged, with two lines appended:

```markdown
- closed: <YYYY-MM-DD HH:MM>
- outcome: <done | failed | abandoned> — <one line, with the result path or the failure reason>
```

Before closing: re-run the done-check, and **verify the run's provenance files exist**. They should
already — the chain's provenance job writes them, and the submitting session writes its own context
files without deferring (`.claude/rules/provenance.md`). If they're missing, that's a failure to
report, not routine cleanup: write them from the cluster and flag that the provenance job didn't
fire. **Never delete a block.**

## Worked example

```markdown
## [RUN] cartpt-oas-shards
- goal: build the 200 OAS heavy-chain shards for the CARTPT eval set
- opened: 2026-09-30 17:41
- session: 7f3c9a21-... | log: CLAUDE_logs/2026-09-30_cartpt-oas-shards_7f3c9a21.md
- jobs:
  - 21884101: shard builder, array 1-200 | tamirtul-pool,engineering-pool | walltime 02:00:00
  - 21884102: merge + manifest | engineering-pool | walltime 00:30:00  [depends on 21884101]
  - 21884103: provenance (_CONTEXT.txt + run_info.json) | engineering-pool | walltime 00:10:00  [depends on 21884102]
- eta: 2026-09-30 19:30  (200 tasks / ~40 concurrent × 20 min + queue)
- done-check: file-count | Data/oas/processed/shards/*.sha256 >= 200
- stuck-check: sacct-state | 21884101 == PREEMPTED
- next-steps:
  - auto: if the done-check passes, report the shard count and the manifest path
  - ask: if any task failed, whether to resubmit only the missing shards
- notes: array tasks were held at Priority=0 for ~6 h on the first attempt; submitted with
  positional args rather than --export this time
```
