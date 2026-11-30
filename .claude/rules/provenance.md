---
paths:
  - "Results/**"
  - "Graphs/**"
  - "Models/**"
  - "Data/**"
  - "Scripts/**"
---

# Provenance — write a `_CONTEXT.txt` with every output group (IMPORTANT)

`CLAUDE.md` carries the one-paragraph version of this rule in every session. This file loads when
you touch `Results/`, `Graphs/`, `Models/`, `Data/` or `Scripts/`, and holds the full requirements.

Whenever you generate a coherent group of files for a task — a trained model, an eval/result set, a
processed dataset, a graph, or a set of scripts written for a task — **you MUST drop a
`_CONTEXT.txt` in that folder** (cluster is enough; it need not be local) that records:

- **What** the files are.
- **Purpose / task** — what I asked for and *why* (the context of the request).
- **When** — absolute date.
- **Claude session** — the Claude Code session id that produced them (I can give it to you; it also
  appears in your scratchpad path).
- **Inputs used** — the exact data + model + scripts used, as paths. Examples:
  - model: "trained from `Data/CHO/processed/windows/CHO50` with `Scripts/codon_bart/CHO50.sh`"
  - eval: "eval of `Models/mine/lorna_trained/finetune/CHO50_best_model` on
    `Data/CHO/processed/windows/CHO50/test`"
  - graph: "built from `Results/codon_bart/2026-07-20_run/…csv` by
    `Scripts/plotting/plot_accuracy_by_expression.py`"
- **How to reproduce / settings** — the command + any non-default settings, so the same logic can
  be re-run later on different data or settings.

## Graphs specifically — spell out the DATA and the SCRIPTS, not just model/purpose
- **Data used** — every input file the plot was actually built from, as full paths, one per line:
  the results `.csv`(s), plus any CAI / expression-rank / metadata file and every `EXTRA_SERIES`
  overlay. For each, say **which column(s)** became which series / axis, and any filtering,
  binning, smoothing or normalization applied. "The CHO results" is NOT enough — write the path.
- **Script(s) used** — the exact plotting script that produced the PNG, as a path (e.g.
  `Scripts/plotting/plot_accuracy_by_expression.py`), **and** the upstream script(s) that generated
  those CSVs (eval/aggregation), plus the CONFIG values / flags used for this figure (`ORGANISM`,
  `SERIES` toggles, `EXTRA_SERIES`, smoothing, `OUT_PNG`) — enough to redraw it.
- **Model(s)** whose predictions are in that data — checkpoint paths, not just names.
- Plus the usual **purpose / why**, **date**, **session id**.
- One context file per figure: `<graph_basename>_CONTEXT.txt` next to the PNG.

## Provenance is part of the pipeline, never a to-do item
Learned 2026-09-19: the 09-18 UTR25 / swapUTR25 / SC10+expr run shipped with NO dataset/model/
results context files and uncommitted scripts, because provenance was deferred into a handoff and
then only ever *reported* by later sessions.

- **Every job chain ends with a provenance job** (`afterok` on the merge/last step) that writes the
  dataset, model and results `_CONTEXT.txt` + `README` + `run_info.json` from the actual configs,
  `sacct` and `trainer_state.json`. See `Scripts/misc/write_provenance_utr19_w20.sbatch` for the
  pattern.
  - *Open question, flagged 2026-10-05 and not yet decided:* an `afterok` provenance job never runs
    when an upstream step fails, which is exactly when a record is most useful. Changing it to
    `afterany` (so something always records what finished and what didn't) is a deliberate
    decision to make together with the `--kill-on-invalid-dep` / `--no-requeue` changes — do not
    change it on your own initiative.
- **Never hand off, or close a task, with provenance still owed.** Write it first; the session that
  ran the work knows the facts best. (The scripts that produced it get COMMITTED at the daily
  review — see `/daily-review` — but the files themselves must be written in that session, never
  deferred.)
- **When you find a provenance gap, fix it; don't just list it.** Reviews and status checks that
  find missing context files should fill them (from the cluster, not from memory) or ask to, not
  carry them forward as an "open item".

## Never overwrite a previous context or output
If two outputs come from the SAME data+model but DIFFERENT settings, they must not collide:

- **Prefer a separate folder per run** — put the distinguishing setting in the
  `<YYYY-MM-DD_runlabel>` (e.g. `Results/CaLM/2026-07-20_mask30/` vs `…/2026-07-20_mask15/`), so
  each keeps its own `_CONTEXT.txt`.
- **If several outputs must share one folder** (e.g. many PNGs in `Graphs/`), name each context
  file after the output it describes — `<output_basename>_CONTEXT.txt` (e.g. `cho_acc_mask30.png` →
  `cho_acc_mask30_CONTEXT.txt`) — instead of one generic `_CONTEXT.txt` a later run would clobber.
- Re-running the same logic with new data/settings creates a NEW folder/file; **never** overwrite
  the prior run's outputs or its context. If in doubt, add a short suffix rather than reuse a name.

**The goal:** months later, I (or you) can open ANY output and know exactly **which data + which
model + which script** produced it, **with which settings**, and **in which session** — so I never
lose track of what trained/tested what, or what made a graph. If unsure whether a group warrants
one, write it.

(This is the ongoing convention; the reorg `_ORIGIN.txt` notes only record where files came from in
the 2026-07-16 move.)

**Remember the mirror:** every `_CONTEXT.txt` you write also gets copied into `MD_files/` with its
`INDEX.md` row updated in the same turn — see `.claude/rules/layout.md`.
