---
paths:
  - "Scripts/plotting/**"
  - "Graphs/**"
---

# Plotting — the canonical script and its CONFIG

`CLAUDE.md` carries the rule itself (use the canonical script; tell me before writing a new one).
This file holds the detail, and loads when you work in `Scripts/plotting/` or `Graphs/`.

## The canonical script
**For any plotting request, use `Scripts/plotting/plot_accuracy_by_expression.py`.** It plots
accuracy vs. expression rank (genes sorted on a 0–100% x-axis, gaussian-smoothed) and supports, on
one graph: the model at window sizes 10/30/50, CAI genome accuracy, CAI top-10% accuracy, and any
number of EXTRA series merged by gene id.

## Changing what's plotted — edit its CONFIG block
- `ORGANISM` — any organism with `X_{10,30,50}_results.csv` in
  `Results/codon_bart/results_12_5_w_cai_exp/`
- the `on` toggles in `SERIES`
- `EXTRA_SERIES` — add a dict with `path` / `id_col` / `col` / `color` / `label` to overlay another
  curve
- `OUT_PNG`
- `TITLE`

**If the requested plot can't be produced by editing that config alone** (different data format,
different chart type, etc.), **TELL ME first** and propose how to modify the script — don't
silently spin up a new plotting script.

The retired/legacy plotting scripts live in `old/` (reference only; don't reintroduce them).

## Saving a graph
- **Save every graph in BOTH places:** locally (`$LOCAL_ROOT/Graphs/`) AND on the cluster
  (`$CLUSTER_ROOT/Graphs/`).
- Default filename is `graph_dd_mm_yy.png` (today's date), but normally **deduce a meaningful name
  from the conversation context instead**.
- **Every graph gets its own `<graph_basename>_CONTEXT.txt`** (may live only on the cluster) that
  lists explicitly: which data files it was built from (full paths to the `.csv`/metadata/overlay
  files + which columns became which series) and which script(s) produced it (the plotting script
  plus the upstream eval/aggregation scripts, with the CONFIG/flags used), in addition to the model
  checkpoint(s), purpose, date and session. Full requirements:
  `.claude/rules/provenance.md`.
