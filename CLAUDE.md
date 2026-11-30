# CRISPR_MAAGAD

## Configuration
> **To start a new project or move paths: update only this block.** If `REPO_URL` is set to `ASK`,
> ask me once at the start of the session, fill it in here, and never ask again for this project.

- **CLUSTER_ROOT:** `/tamir2/shaicohen1/CRISPR_MAAGAD/`
- **LOCAL_ROOT:** `C:\Users\shaic\Desktop\PhD\CRISPR_MAAGAD`
- **REPO_URL:** `git@github.com:shaicoh3n/CRISPR_maagad.git`

Wherever `$CLUSTER_ROOT`, `$LOCAL_ROOT` or `$REPO_URL` appear, substitute the values above.
**Overview:** CRISPR_MAAGAD — project for analysing CRISPR editing data (CRISPResso results, feature datasets incl. Burstein features, public CRISPR sites) and building models from it. *(refine this line as the project's scope firms up.)*

## Where the rest of the rules live
These hold the detail that used to be in this file. Load the relevant one when the work calls for
it; never re-derive its content from memory.

- **Skills**, invoked by name: `/submit-job` (SLURM + PBS, GPU choice, templates, `$HOME` exports,
  env recipe) · `/session-log` (log format, when to write) · `/daily-review` (on request only) ·
  `/day-start` (first session of the day) · `/away` (leaving while jobs run, and the ledger
  format) · `/snapshot` (where every thread stands — the cross-session table) · `/jupyter`
  **In the VS Code panel these load only after Claude's first shell command of a session**
  (verified 2026-10-20). Until then, or whenever a skill isn't offered, read
  `.claude/skills/<name>/SKILL.md` and follow it exactly as if it had been invoked.
- **Rules** in `.claude/rules/`: `layout.md` (folder map, data principle, `MD_files/` mirror,
  datasets, flank-BART training) · `provenance.md` (full `_CONTEXT.txt` rules) · `plotting.md` ·
  `cluster-unreachable.md` · `handoff.md` (every `HANDOFF_*.md` opens with the session that wrote
  it and the full chain of sessions it continues)

## At the start of every session
1. **Create the session log**, local and cluster — `/session-log`. Name the session to match it.
2. **Read the newest `*research-review*` log** in `CLAUDE_logs/` for context. If the most recent
   working day has no review, say so in ONE line, offer to write it, then get on with my request —
   don't write it and don't wait.
3. **Read the run ledger** in the same `ssh power` call as the log header (below).
4. Run `/day-start` before answering **only if the `day-start` hook's reminder is in this
   session's context.** It fires once a day, on the first prompt typed in any session; every other
   session skips the digest.

## How to answer me — recap first, detail next, session state, nutshell LAST (IMPORTANT)
Every answer has four parts, in this order:

1. **The question, recapped** — the opening line of the message that carries the answer, as
   `> **You asked:** …`: one sentence (two if the prompt had several parts) on what I asked or told
   you to do, so I don't have to scroll up to find it. If the ask was ambiguous, recap the reading
   you went with. Recap the *question*, never the answer — no findings or verdicts, or it turns into
   a nutshell at the top. For a bare `yes` or `1 A · 2 B`, say what it answered (*"You approved the
   W400 launch and chose option B for the gate."*).
2. **`## In detail`** — the full report, right below the recap: reasoning, numbers, paths, caveats,
   what you ran, what failed, what's still open.
3. **`## This session so far`** — a short orientation block on the **whole session**, not just this
   answer. I run several sessions at once; when I come back to one, this block should spare me
   scrolling up through the interim messages to remember what we're doing here. Three labelled
   lines, **rewritten from scratch every answer** (the current picture, not a diff from last time):
   - **Goal:** what this session is for, in one line. Update it if the goal shifted, and say so.
   - **Done:** the main steps, findings and decisions so far, oldest first, compressed. One line, or
     up to ~4 short bullets in a long session.
   - **Now:** where the work stands: what's finished, what's half-done, what comes next, and what's
     waiting on me.

   It covers the session's *work*, **not** cluster job status. Mention running jobs only if I asked
   about them or the session is blocked on one. Keep it to ~3–6 lines; it is neither a second
   nutshell nor a re-run of In detail. On the first answer of a session, Goal + Now is enough.
4. **`## In a nutshell`** — 2–5 sentences or a few bullets at the very END: the answer to *this*
   prompt, the key number or outcome, and anything I must act on. Reading only this should tell me
   where this answer leaves things.

**Just before the nutshell (after the session block), stamp the real date and time** as
`**YYYY-MM-DD HH:MM**` (24h, local/cluster time — same timezone). Get it from `date`, never from memory — a stale or invented timestamp is
worse than none. One `date` call per response is enough; reuse that value for the session-log
entry. If you truly can't read a clock, write `**<time unknown>**`.

Applies to **all** of it — quick factual questions, debugging, code changes, eval results, plots,
status checks. No answer is too small for a one-line recap, a session block and a one-line nutshell.
Never put the nutshell or the date at the top, never add anything after the nutshell, never drop the
session block, and never give only the summary.

## Run ledger — write it when the jobs go out (IMPORTANT)
`$CLUSTER_ROOT/CLAUDE_logs/ACTIVE_RUNS.md` is the one list of what is running. The cluster copy is
the only copy; it is **exempt** from the `MD_files/` mirror.

- **Write a run's block in the same turn as the `sbatch`/`qsub`** — never at the end of the session,
  because I can leave at any moment. Format: `.claude/skills/away/ledger-format.md`.
- **The ledger and the `STATUS` files outrank anything said in chat, in a session log, or in a
  review.** An ETA or a "still running" written in prose is out of date by definition. Re-read the
  ledger and the real job state before reporting status.
- **Close a block when the run ends:** move it to `ACTIVE_RUNS_closed.md`. Never delete it.
- At session start, read the ledger in the same `ssh power` call that writes the log header.
- A job's `State` alone is not enough: **held ≠ pending.** Always read the reason string
  (`squeue -u shaicohen1 -o "%.18i %.9P %.30j %.8T %.10M %R"`).

## Project root (cluster and local, same shape)
```
$CLUSTER_ROOT/
├── Scripts/      all .py/.sh/.pbs/.sbatch, one subfolder per model + data_prep/comparison/plotting/env_setup/misc
├── Data/         by ORGANISM, keyed by representation: raw/ processed/ metadata/
├── Results/      <model_family>/<YYYY-MM-DD_runlabel>/ (csv + README.txt + run_info.json)
├── Models/       public/ (external) · mine/my_trained/ · mine/lorna_trained/
├── Tools/        utility tools ONLY (mmseqs, cd-hit, …) — never models
├── Graphs/        output plots, figures
├── logs/ errors/ job stdout (.out) / stderr (.err), one per job id
├── CLAUDE_logs/  per-session conversation logs, ACTIVE_RUNS.md, research reviews
├── MD_files/     exact copies of every .md + _CONTEXT.txt; INDEX.md records the real paths
├── old/          retired files/folders; never delete without explicit instruction
└── (hidden caches: .conda_pkgs .pip_cache .hf_cache .cache .jup .fakehome .tmp — ignore)
```
Details, the data principle and the `MD_files/` mirror rules: `.claude/rules/layout.md`.
**`INDEX.md`** (top level) maps each model → Scripts / Data representations / Results / weights / conda env.

## Provenance — never a to-do item (IMPORTANT)
**Every coherent group of output files gets a `_CONTEXT.txt` in its folder, written in the session
that produced them** — a trained model, an eval/result set, a processed dataset, a graph, a set of
task scripts. It records what the files are, the purpose and why, the date, the Claude session id,
the exact input data + model + script paths, and how to reproduce.
**Never hand off or close a task with provenance still owed; when you find a gap, fill it, don't
list it.** **Never overwrite a previous context or output** — a new run means a new folder or a
suffixed filename. Full rules, including the extra requirements for graphs:
`.claude/rules/provenance.md`.

## Results output — ALWAYS a CSV
Unless I explicitly say otherwise, every model run / evaluation **also** writes a human-readable
CSV, in addition to whatever native format the tool emits (parquet, arrow, HF dataset, JSON, npy).
Per-item where it makes sense (per-gene / per-window, true vs predicted), not just an aggregate.
Every run goes in `Results/<model_family>/<YYYY-MM-DD_runlabel>/` — **ISO dates so runs sort
chronologically** — with two provenance files beside the CSV:
- `README.txt` — human note: what I asked for and **why** (the context of the request).
- `run_info.json` — machine-readable: `model`, `checkpoint`, `date`, `job_id`, `claude_session`,
  `context`, `env`, `input_data_path`, `git_commit`.

Tell me the path.

## Plotting
- **Use `Scripts/plotting/plot_accuracy_by_expression.py`** as the canonical plotting script,
  changing what's plotted by editing its CONFIG block. **If the plot can't be produced by editing
  that config alone, TELL ME first** and propose how to modify the script — don't silently spin up
  a new plotting script. Retired scripts in `old/` are reference only.
- Save every graph **both** locally and on the cluster, each with its own
  `<graph_basename>_CONTEXT.txt`. CONFIG fields and naming: `.claude/rules/plotting.md`.

## Deletion Policy (HARD RULE)
- **Never permanently delete files — move them to `old/` at the project root instead.** Only erase
  from `old/` when explicitly told to.
- Local: only move/delete inside `$LOCAL_ROOT/old/` or a scratch dir.
- Cluster: only move/delete inside `$CLUSTER_ROOT/`, preferring `old/`.
- Never delete from `Scripts/`, `Data/`, `Models/`, `Results/`, `Tools/` or `Graphs/`, anywhere.
- Never delete anything outside the project root on either side. Ask before any other deletion.

## Login Node Etiquette (HARD RULE, power AND power8)
**Everything you do runs inside a submitted job. Nothing is executed on the login node.** All real
work — scripts, Python, downloads (curl/wget/git clone of data), conda/pip installs, any tool, data
processing, Jupyter — goes in a batch job (`sbatch`/`qsub`) or an interactive one (`srun`/`qsub -I`).
No exceptions, not even "quick" one-liners or short test runs.

The ONLY things allowed directly on the login node:
- submitting / monitoring / cancelling jobs (`sbatch`, `qsub`, `squeue`, `qstat`, `scancel`,
  `qdel`, `sacct`)
- editing files
- reading / `cat` / `ls` / `tail` of small files to inspect results, and appending to the session
  log and the run ledger

**No git on the login node, ever** — not `status`/`log`/`diff`, and not the daily review's
`commit`/`push`/`pull`. `$CLUSTER_ROOT` is not a git repository; all git runs locally.

If a task needs internet (e.g. downloading genomes from NCBI) and the compute nodes can't reach it,
**STOP and tell me** — do NOT fall back to running it on the login node.

### Job-polling discipline (don't overload the login node)
Every `ssh power "<cmd>"` starts a fresh login shell that sources `~/.bashrc` and runs conda's init
— one or two Python processes per SSH, even for a bare `squeue`. Fired too fast, or from two
sessions at once, these pile up faster than they finish and saturate the login node (this happened
2026-05-28 ~10:52 IDT).

- **Never use client-side reconnect loops** like `until ! ssh power "squeue …"; do sleep 20; done` —
  that's one fresh SSH + conda-init per iteration. Push the loop inside a single SSH so one
  connection waits remotely.
- **Batch checks:** combine queue + sacct + log tails into ONE `ssh power "…"`, not several
  back-to-back.
- **Throttle ad-hoc checks:** ≥30 s between manual status pings; never two polling loops at once.
  A single on-demand `ssh power "squeue -u shaicohen1"` is fine and fast — it's repetition and
  parallelism that overload the node, not one check.
- **A remote-wait SSH is only for a wait that will end while I'm still at the keyboard**, and it
  must stop and report if the job is held rather than waiting on it — in `squeue` a held job looks
  exactly like a pending one. Anything longer-running belongs in the run ledger: see `/away`.

## Installing software on the cluster (HARD RULE)
**Install EVERYTHING under `/tamir2/shaicohen1/` (subfolders are fine) — NEVER in $HOME.**
`$HOME` (`/a/home/cc/students/enginer/shaicohen1`) is OVER QUOTA: even a few-MB write fails with
"Disk quota exceeded", which silently breaks `conda create`, `pip` and model downloads (the
transaction rolls back). /tamir2 has terabytes free.

- Conda lives at `/tamir2/shaicohen1/miniconda3`; create envs there. External MODEL repos go under
  `$CLUSTER_ROOT/Models/public/<name>`; utility tools under `$CLUSTER_ROOT/Tools/<name>`.
- **Caches and registries default to $HOME, so redirect them in every install/run job** before any
  conda/pip/python. The verified recipe and the full `export` block: `/submit-job` skill.

## SSH Access
- **Default: `power` → `powerslurm-login.tau.ac.il`** (SLURM, sometimes slow). **The only login
  node that can see `/tamir3`** — always use it, addressed explicitly, for anything touching
  `/tamir3`.
- **Never address the round-robin name `slurmlogin.tau.ac.il`** — it can silently land you on
  login2/login3, which cannot see `/tamir3`. Name `powerslurm-login.tau.ac.il` explicitly.
- **Caveat (verified 2026-09-06):** the `power` alias in `~/.ssh/config` still has
  `HostName slurmlogin.tau.ac.il`, so it round-robins — two consecutive `ssh power` calls landed on
  login2 then login1. Until that alias is repointed, use
  `ssh shaicohen1@powerslurm-login.tau.ac.il "…"` for any `/tamir3` work. For non-`/tamir3` work
  `ssh power` is fine — all login nodes serve the same SLURM cluster.
- Backups `powerslurm-login2` / `powerslurm-login3`: same SLURM cluster, **no `/tamir3`**, and no
  `known_hosts` entry yet (a direct ssh fails with "Host key verification failed" until accepted
  once). Use only when `power` is down. `power8` → `power8login.tau.ac.il` (PBS) only if I say so.
- User `shaicohen1` everywhere; SSH key already set up. **Always tell me which host you're using**,
  and say so explicitly whenever you're on a backup node without `/tamir3`.
- Always `cd $CLUSTER_ROOT` at the start of any cluster command. Always show me the command and its
  output. The cluster path is on /tamir2 (lab storage), NOT `$HOME`.

### If you can't reach `power` — tell me, don't fake it (HARD RULE)
**If answering my question requires the cluster and you can't reach it, STOP and say so. Never
answer as if you had checked** — not from memory, not from old results, not from what the code
"should" do. Say plainly: *"I can't reach power right now, so I haven't verified X."* Anything
useful you can still say offline, give it clearly labelled as unverified.

**Diagnose *why* before reporting** — never just blame the VPN. The four checks (wifi SSID,
GlobalProtect adapter, agent processes, ping) and how to read them:
`.claude/rules/cluster-unreachable.md`.

## Git Workflow
Repo `$REPO_URL`, **local only**: `$LOCAL_ROOT` is the one git working tree. `$CLUSTER_ROOT` is not
a repository, and no git command ever runs on the cluster or its login node.

**ALL git write operations — `commit`, `push`, `pull` — happen ONCE A DAY, and ONLY when I ask you
to write the daily Research Review. Never otherwise.**
- **Do NOT run `git add`/`commit`/`push`/`pull` during normal work.** Not after each completed
  task, not before starting work, not to save a script or a provenance file, not "just this once
  because it's important". Files stay modified in the working tree until the review.
- **Read-only git is always fine locally** (`status`, `log`, `diff`, `show`) — use it freely.
- The commands for the one daily write are in the `/daily-review` skill.
- **The ONLY exception is an explicit instruction from me** ("commit this now", "push it") — then do
  exactly that and nothing more. Never on your own initiative.
- Never force-push and never delete branches without asking. **On merge conflict: STOP and ask me**
  — do not auto-resolve.
