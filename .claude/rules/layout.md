# Folder layout, data principle, and the `MD_files/` mirror

Loaded in every session (no `paths:` frontmatter). The compact tree is in `CLAUDE.md`; this file
holds the detail behind it.

## Directory layout (reorganized 2026-07-16)
The project is organized **by function** at the top level; each function folder is subdivided **by
model family**. `$CLUSTER_ROOT` is now MAIN_FOLDER itself (the old `no_orth_claude/` was merged up
into it).

```
$CLUSTER_ROOT/
├── Scripts/          all .py/.sh/.pbs/.sbatch, one subfolder per model + cross-cutting buckets
│   ├── codon_bart/       your own per-organism windowed BART (ReverTra recipe): run/eval/lorna_eval
│   ├── lorna_models/     Lorna's model source library (myBart/COBaBExRi/CAI/Harmonization) — first-class source you develop
│   ├── flank_mbart/      flank-window codon BART (training/)
│   ├── heavy_chain/      antibody heavy-chain BART
│   ├── mBART/            multi-species codon BART
│   ├── CaLM/ CodonBERT/ EnCodon_CodonFM/ SynCodonLM/ codonGPT/   scripts that USE each external tool
│   ├── data_prep/        genome download, UTR/flank extraction, window building, splits, CAI (datasets/, oas/)
│   ├── comparison/       cross-model aggregation & comparison
│   ├── plotting/         canonical plotting scripts
│   ├── env_setup/        conda/env build + cluster fix scripts
│   └── misc/             one-offs
├── Data/             by ORGANISM, keyed by representation (shared by reference — NO per-model copies)
│   └── <organism>/
│         raw/         downloaded genome FASTA + GTF/GFF annotations (ncbi_genome/, ensembl_genome/) — untouched source
│         processed/   full_cds/ (whole-CDS seqs + codon_masks/) · windows/ (w-datasets + codon_masks/) · flank_windows_101/
│         metadata/    cai/ · expression_ranks/ · leakage_check/ · gene lists
│      (oas/ for antibodies; _cross/ spans organisms)
├── Results/          <model_family>/<YYYY-MM-DD_runlabel>/  (csv + README.txt + run_info.json)
├── Models/           ALL models:
│   ├── public/           external models (CodonTransformer, CodonBERT, GEMORNA, CaLM, TransCodon, SynCodonLM, codonGPT, CodonFM_nv, CodonTranslator)
│   └── mine/
│       ├── my_trained/       weights I trained: flank_mbart/ · heavy_chain/ · codon_bart/ (only cho_expr_tokenizer, S_cerevisiae10_from_scratch, CHO50_replica)
│       └── lorna_trained/    weights Lorna trained: finetune/ (per-organism *_best_model) · mbart/ · pretrain/
├── Tools/            utility tools ONLY (mmseqs, cd-hit, …) — never models
├── Graphs/           output plots, figures
├── logs/  errors/    job stdout (.out) / stderr (.err), one per job id
├── CLAUDE_logs/      per-session conversation logs, ACTIVE_RUNS.md, research reviews
├── MD_files/         exact copies of EVERY .md + _CONTEXT.txt, one place to read them all
│                     (doc+context pairs share a subfolder; INDEX.md records the real paths)
├── old/              retired files/folders; never delete without explicit instruction
└── (hidden caches: .conda_pkgs .pip_cache .hf_cache .cache .jup .fakehome .tmp — machine-generated, ignore)
```

- **Data principle:** data is keyed by *(organism, representation)* and shared by reference.
  Multiple models reading the same representation point at the same folder — **never copy**. Only
  genuinely unique preprocessing becomes a new representation folder under that organism.
- **Masking level is explicit:** whole-CDS masked test sets live in
  `processed/full_cds/codon_masks/`; window-level masked test sets live in
  `processed/windows/codon_masks/`.
- **`raw/` = pristine downloads:** add new genome/annotation downloads here freely (that's what
  it's for). `Scripts/data_prep/` reads from `raw/` and writes DERIVED outputs into
  `processed/`/`metadata/` — just don't write computed data back into `raw/` or hand-edit the
  downloaded files in place.
- **Metadata sources** (`Data/<org>/metadata/`) are separate objects: `cai/` (genome CAI json),
  `expression_ranks/` (sorted gene-id lists), `leakage_check/`. They come together only in
  *results* files (e.g. `*_w_cai_exp`), which live under `Results/`, not `Data/`.
- **`INDEX.md`** (top level) maps each model → its Scripts / Data representations / Results /
  weights (`Models/`) / conda env.

## Project structure quick reference
- `Scripts/` — code to run on the cluster · `Data/` — datasets, organism-first ·
  `Results/` — per-model, per-date results (always includes a CSV) · `Models/` — trained weights by
  family · `Tools/` — utility tools only, never models · `Graphs/` — output plots ·
  `logs/` — job stdout · `errors/` — job stderr · `CLAUDE_logs/` — session logs and the run ledger ·
  `MD_files/` — mirror of every `.md` + `_CONTEXT.txt` · `old/` — retired files, never delete
  without explicit instruction.

## Mirror every doc into `MD_files/` (IMPORTANT)
**Every `.md` file and every `_CONTEXT.txt` you write gets TWO homes:** the place it belongs (next
to the code / output / model it documents) **and** an exact copy under `MD_files/` at the project
root — in **BOTH** `$LOCAL_ROOT/MD_files/` and `$CLUSTER_ROOT/MD_files/`, same as graphs and
session logs. The point is that every doc and context file can be read from one folder, without
hunting through `Scripts/`/`Results/`/`Graphs/` and without sshing to the cluster (many
`_CONTEXT.txt` files otherwise live only there).

**Layout:**
- **A doc with related context file(s)** → one subfolder holding both, named after the doc:
  `MD_files/<doc-basename>/` — e.g. `MD_files/SPARSE_CODON_PROBS_FORMAT/` containing
  `SPARSE_CODON_PROBS_FORMAT.md` + `sparse_codon_probs_CONTEXT.txt`.
- **A standalone file** (no partner) → flat: `MD_files/<filename>`.

**The copies are byte-exact — never add a header or edit them.** The pointer back to the real file
lives in **`MD_files/INDEX.md`**: one row per mirrored file giving its canonical **local** path, its
canonical **cluster** path (write *(cluster only)* / *(local only)* when it exists on just one
side), and the date last synced. Add or update that row every time you mirror something, with a
one-line note on what the doc is.

**Keep them in sync — this is the part that rots.** Any time you edit a `.md` or `_CONTEXT.txt` in
its canonical place, re-copy it to `MD_files/` **in the same turn** and touch its `INDEX.md` row.
Verify with `md5sum` that mirror and canonical match. A stale mirror is worse than no mirror. If
you notice a mirror that has drifted, re-sync it from the canonical file and say so.

**Exempt from the mirror:**
- `CLAUDE.md` itself, and everything under `.claude/` (rules, skills, hooks) — version-controlled
  configuration with a dedicated home.
- the per-session logs in `CLAUDE_logs/`.
- the run ledger `CLAUDE_logs/ACTIVE_RUNS.md`, `ACTIVE_RUNS_closed.md`, and any `STATUS*.txt` or
  heartbeat file — these change at every submission and live only on the cluster. (Added
  2026-10-14 with the ledger; mirroring them would mean an md5sum round-trip per `sbatch`.)

Everything else is in scope, including READMEs, handoff notes, runbooks and model/dataset docs.

## Datasets
- **Flank-window dataset (S. cerevisiae):** `Data/S_cerevisiae/processed/flank_windows_101/` —
  stride-1 101-content-token sliding windows over `[5'UTR nt][CDS codons][3'UTR nt]` (UTR flanks
  are unmasked context; `# windows/gene = C+100`). Builder + verifier + README:
  `Scripts/data_prep/datasets/flank_windows/` (run on cluster, env `bart_env`). Rebuild:
  `python make_flank_windows.py --out-dir <OUT>` (add `--sample 2` for an inspectable sample with
  decoded.csv/windows_readable.txt). Built 2026-06-20: 6007 genes, 3.53M windows.

## Training — flank-window codon BART (S. cerevisiae)
- **Code:** `Scripts/flank_mbart/training/` (README there). Two-stage Lorna curriculum → two
  checkpoints: **pretrain** (mask 0.30 + 90%-keep) = Task-B codon-from-context; warm-start
  **finetune** (mask 1.0 + 0.15 synonymous decoder noise) = Task-A AA→CDS. Model =
  `FlankConditionedBart` (subclasses BART, vocab 93, **d128**/6+6L/8H/ffn256/maxpos256, ~2.1M),
  sums **segment + expression** embeddings (zero-init) into the encoder; nt-coord emb OFF by
  default. ONE parameterized masking collator; compact codon-only decoder labels; synonymous
  LogitsProcessor + manual constrained greedy decode. Recipe Lorna-matched (ls 0.0, wd 0.0, clip
  1.0, linear warmup) except **bf16** (A100) and compact labels.
- **Env `bart_env`, GPU is SLURM-only (power).** Run order: `qsub smoke.pbs` (CPU, power8) →
  `sbatch short_pretrain.sbatch` (A100, steps/sec) → **STOP for sign-off** →
  `sbatch pretrain.sbatch` → `sbatch finetune.sbatch`. Configs in `configs/`. Outputs:
  `Models/mine/my_trained/flank_mbart/sc_flank_mbart_{pretrain,finetune}/best_model`.
