---
name: submit-job
description: How to submit and size work on the TAU power cluster — SLURM partitions, sbatch/PBS templates, resource limits, GPU selection and the bart_env CUDA rule, the $HOME-quota export block, and the Windows BOM strip. Use before writing or submitting any sbatch/qsub script, before choosing a GPU, and before any conda/pip install job.
---

# Submitting jobs on the TAU power cluster

Read this before writing or submitting any job. The hard rules that always apply are in
`CLAUDE.md`: **everything runs inside a submitted job**, install everything under `/tamir2`, and
write the run's ledger block in the same turn as the `sbatch` (see `/away`).

## SLURM on powerslurm (primary)
Login node **`powerslurm-login.tau.ac.il`** (alias `power`). Backups `powerslurm-login2` /
`powerslurm-login3` run the same SLURM cluster but have **no `/tamir3`**.

### Available partitions
- `engineering-pool` — main partition (always available)
- `tamirtul-pool` — additional partition; includes compute-0-340
- `gpu-general-pool` — GPU partition (A100 GPUs); **GPUs only on SLURM (power), not PBS (power8)**
- Use both CPU pools together for best resource availability.

### Recommended submission pattern
```bash
srun -p tamirtul-pool,engineering-pool -N 1 --ntasks-per-node=1 \
     --mem=10G --time=24:00:00 <command>
```

### Resource limits — be conservative
- CPUs: ≤4 unless I ask for more
- Memory: ≤10G default, never more without asking
- Walltime: default 1h, **warn me before requesting more than 24h**
- GPUs: **never request unless I explicitly say so**
- Always set `--mem`, `--cpus-per-task`, `--time`. Never leave them unset.

### sbatch template
```bash
#!/bin/bash
#SBATCH --job-name=my_job
#SBATCH --partition=tamirtul-pool,engineering-pool
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --time=01:00:00
#SBATCH --output=$CLUSTER_ROOT/logs/%j.out
#SBATCH --error=$CLUSTER_ROOT/errors/%j.err

source /tamir2/shaicohen1/miniconda3/etc/profile.d/conda.sh
conda activate lorna_shai
python Scripts/<model>/my_script.py
```

### Job output & logging
- **stdout → `$CLUSTER_ROOT/logs/%j.out`** — everything printed to stdout; this is the main log. No
  separate `.txt` file needed.
- **stderr → `$CLUSTER_ROOT/errors/%j.err`** — errors and warnings, kept separate so they're easy
  to spot.
- Always create both dirs before submitting:
  `mkdir -p $CLUSTER_ROOT/logs $CLUSTER_ROOT/errors`

### Useful SLURM commands
`squeue -u shaicohen1`, `scancel <id>`, `sinfo`, `sacct -j <id>`,
`squeue --start -j <id>` (estimate start time).

**To tell a held job from a pending one**, which `State` alone cannot:
```bash
squeue -u shaicohen1 -o "%.18i %.9P %.30j %.8T %.10M %R"
```
The trailing reason column is the point — `Priority`, `Dependency`,
`DependencyNeverSatisfied`, `JobHeldUser`, `JobHeldAdmin`, `Resources`. A held job can sit forever
and looks exactly like a queued one in a bare `squeue`.

## Passing values into a job
**Prefer positional arguments over `--export`.** `--export=ALL,VAR=…` is the pattern that got 19
CARTPT tasks held at `Priority=0` on 2026-09-30. Write new scripts to take `$1 $2 …` and pass
values on the `sbatch` line.

24 existing files under `Scripts/` still use `--export=ALL,VAR=…`. They work today.
**Do not rewrite them on your own initiative** — they are in use by running pipelines, and
converting them is a deliberate task to do with me, one script at a time.

## GPU jobs & GPU selection
**ONLY submit GPU jobs if explicitly requested.** Default to CPU.

### Available GPUs on TAU power cluster
| GPU | Count | Memory | Compute | Nodes | Best for | Queue wait |
|-----|-------|--------|---------|-------|----------|------------|
| **A100** | 41 | 80 GB | 1,040 TFLOPS | compute-0-{10,282-285,196} | **DEFAULT** — proven baseline, good all-around | Moderate |
| **H100** | 8 | 141 GB | 1,500 TFLOPS | compute-0-62 | Speed-critical, large models | **Minimal** (underutilized) |
| **H200** | 3 | 141 GB | 1,458 TFLOPS | compute-0-103 | Memory-critical (>80GB), rare | Low (only 3 units) |
| **V100** | 8 | 32 GB | 125 TFLOPS | compute-0-300 | Stable baseline, proven working | Moderate |
| **L40S** | 16 | 48 GB | 568 TFLOPS | compute-0-{291-293,377} | Inference-heavy workloads | Low |
| **A6000** | 16 | 48 GB | 91 TFLOPS | compute-0-{58,419-420} | **AVOID** — fully allocated | — |

### When to use which
- **Speed:** H100 (`--gres=gpu:H100:1`) — 1.5× A100, underutilized, fast queue.
- **Baseline/proven:** A100 (`--gres=gpu:A100:1`) — verified on the BART/mBART jobs, 41 available,
  stable queue. **~20% slower than H100**; moderate queue wait, minutes to hours by cluster load.
- **Reliability:** V100 (`--gres=gpu:Tesla_V100:1` — the node advertises `Tesla_V100`; plain
  `gpu:V100` is rejected with "Requested node configuration is not available", checked with
  `sbatch --test-only` 2026-11-10) — proven working; 32GB is enough for these models,
  though tight for large ones, and it is **~8× slower than A100**.
- **Large models (>80GB):** H100 or H200 — the only options with enough memory.
- **Cheap inference:** L40S is underutilized and lower power, but slowest.

### CUDA compatibility HARD RULE for `bart_env`
`bart_env` = torch 1.13.1+**cu117**, which has NO kernels for newer GPUs (sm_89/sm_90):
- **CANNOT use:** L40S, H100, H200, RTX_6000_Ada — crashes mid-job with
  `cudaErrorNoKernelImageForDevice`
- **CAN use:** A100 (sm_80), A6000 (sm_86), A5000 (sm_86), V100 (sm_70), RTX_6000-Turing (sm_75)

**Always pin the GPU type in sbatch.** Do NOT use bare `--gres=gpu:1` — it can land on an
incompatible GPU. (A node-exclusion list instead of a pinned type queues faster but goes stale and
then fails mid-job under `bart_env`; that trade-off is mine to make, so ask rather than switch.)

### Choosing, when I haven't said
- **If context makes it clear** ("quick test", "urgent", "full overnight run"), state your choice
  and proceed: *"Using H100 for speed since this is urgent."*
- **If it's ambiguous**, ask: *"Do you want this to run as fast as possible, or can you wait for
  queue time to be minimal?"* Then offer the top 2–3 options, each with a speed comparison relative
  to A100, a queue-wait estimate, the memory available, and one specific pro and one specific con.
  **Then wait for my answer. Don't guess.**

### Queue wait fallback
- If a **different GPU can do the job well** and is free now, switch **without asking** (e.g. H100
  queued >1h, A100 free → use A100). Tell me: *"Queue was too long for H100, switched to A100."*
- If it's **unclear whether an alternative is suitable** (memory, performance, CUDA compat),
  **ask first**.

### GPU sbatch template
```bash
#!/bin/bash
#SBATCH --job-name=gpu_eval
#SBATCH --partition=gpu-general-pool
#SBATCH --account=tamirtul-users_v2
#SBATCH --qos=public
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --gres=gpu:A100:1
#SBATCH --time=00:20:00
#SBATCH --output=$CLUSTER_ROOT/logs/%j.out
#SBATCH --error=$CLUSTER_ROOT/errors/%j.err

source /tamir2/shaicohen1/miniconda3/etc/profile.d/conda.sh
conda activate bart_env
python Scripts/codon_bart/linux_eval_C_1.py --device cuda
```

### Key GPU settings
- **Env `bart_env`**, NOT `lorna_shai` (CPU-only torch — fails with "Torch not compiled with CUDA
  enabled"). `bart_env` = torch 1.13.1+cu117, A100-verified (job 16795480).
- **Partition** `gpu-general-pool` (only source of GPUs); **Account** `tamirtul-users_v2`
  (required); **QoS** `public` (required).
- CPUs 4 (data loading); memory 16G (more for large datasets, 8G minimum for a single CDS).
- Walltime: estimate conservatively — debug mode + CSV writing adds overhead.
- Device flag: `--device cuda` (forces GPU, fails loudly if the env is broken). Avoid
  `--device auto`, which falls back to CPU silently and hides the problem.
- **Recurring path bugs:** the eval script is `Scripts/codon_bart/linux_eval_C_1.py` (NOT
  `Scripts/py_scripts/...`); the per-organism finetuned BARTs are Lorna's, under
  `Models/mine/lorna_trained/finetune/`, e.g.
  `Models/mine/lorna_trained/finetune/aspOry10_best_model` (NOT the project root).

## Windows → cluster: strip the BOM
`sbatch`/`pbs` files written from Windows **must** have the UTF-8 BOM stripped before submit:
```bash
sed -i '1s/^\xef\xbb\xbf//' file
```
Otherwise SLURM fails instantly — exit `0:53`, empty stdout.

## Install / run jobs: redirect everything away from `$HOME`
`$HOME` is OVER QUOTA; a few-MB write fails with "Disk quota exceeded" and silently rolls back
`conda create` and `pip`. **Set these before ANY conda/pip/python in an install or run job:**
```bash
export HOME=/tamir2/shaicohen1/CRISPR_MAAGAD/.fakehome   # cp ~/.condarc "$HOME/" first to keep channels
export CONDA_PKGS_DIRS=/tamir2/shaicohen1/CRISPR_MAAGAD/.conda_pkgs
export PIP_CACHE_DIR=/tamir2/shaicohen1/CRISPR_MAAGAD/.pip_cache
export XDG_CACHE_HOME=/tamir2/shaicohen1/CRISPR_MAAGAD/.cache
export HF_HOME=/tamir2/shaicohen1/CRISPR_MAAGAD/.hf_cache   # HuggingFace weights
export TMPDIR=/tamir2/shaicohen1/CRISPR_MAAGAD/.tmp
```
Redirecting `HOME` is the catch-all — it also covers `~/.conda/environments.txt`, which otherwise
fails env creation on a full HOME.

### Verified env-build recipe (learned the hard way, 2026-06)
Even though envs live on /tamir2, `conda create` still writes notices to `~/.cache/conda` and
registers in `~/.conda`. On a full HOME it dies mid-transaction with "Disk quota exceeded" and
**rolls the whole env back**, leaving a broken half-env prefix that then blocks the retry with
`CondaValueError: prefix already exists`.

- Fix a broken prefix first: `rm -rf /tamir2/shaicohen1/miniconda3/envs/<name>`
  (this is inside the conda install, not the project tree — the `old/` deletion policy doesn't
  cover it, but still tell me before running it).
- Then, in the sbatch, before any conda/pip:
  `export HOME=$CR/.fakehome XDG_CACHE_HOME=$CR/.cache CONDA_PKGS_DIRS=$CR/.conda_pkgs`
- Then `conda create -y -c conda-forge -n <name> python=3.10` — pass `-c conda-forge` explicitly so
  channel resolution doesn't depend on the now-unreadable `~/.condarc`.
- Conda lives at `/tamir2/shaicohen1/miniconda3`; `envs_dirs` already points there. External MODEL
  repos go under `$CLUSTER_ROOT/Models/public/<name>`; utility tools under
  `$CLUSTER_ROOT/Tools/<name>`.

## PBS on power8 (fallback only)
power8 uses PBS, not SLURM:
- `qsub script.pbs` — submit · `qstat` — list · `qdel <id>` — cancel
- `qsub -I -q hugemem -l select=1:ncpus=2:mem=4gb -l walltime=01:00:00` — interactive
- Queue: **hugemem** (the main queue on power8)
- Same resource conservatism: always set `ncpus`, `mem`, `walltime`.
- **No GPUs on power8.**

## After submitting — don't stop here
1. **Write the run's ledger block in this same turn** — `/away` has the format.
2. Tell me the job ids and where the logs will be.
3. Respect the polling discipline in `CLAUDE.md`: batch checks into one SSH, ≥30 s between pings,
   no client-side reconnect loops.
