---
name: jupyter
description: Start, check or stop a Jupyter Lab session on the cluster via the jup.sh helper script — routing, env and resource choices, what to report back, and the known noise to ignore. Use whenever Shai asks for a Jupyter Lab session or a notebook on the cluster.
---

# Jupyter Lab sessions

When I ask for a Jupyter Lab session, **drive it yourself** via the helper script
`C:\Users\shaic\Desktop\PhD\misc\jup.sh` (run with the Bash/Git-Bash tool). I never run it myself —
just hand me back the `http://localhost:PORT/lab` URL once it's up.

## Commands
```bash
# start
bash /c/Users/shaic/Desktop/PhD/misc/jup.sh start \
  [--env NAME] [--login power|power8] [--name LABEL] [--cpus N] [--mem 10G] [--time HH:MM:SS]

# status / stop — pass the matching --login and --name
bash /c/Users/shaic/Desktop/PhD/misc/jup.sh status --login power8 --name LABEL
bash /c/Users/shaic/Desktop/PhD/misc/jup.sh stop   --login power8 --name LABEL
```

## Routing & behaviour before launching
- **Env:** if I don't name one and it isn't obvious from context, **ASK**. Otherwise default
  `lorna_shai` (CPU) / `bart_env` (GPU).
- **Resources:** estimate CPU / mem / walltime from what I actually plan to do. If you can't infer
  it, **ASK me what I plan to do first**, then size accordingly — small interactive ≈ 2 CPU / 4–8G;
  bump for model or memory work. **Never request GPUs unless I say so.**
- **Scheduler:** small / interactive analysis jobs → try **power8 first** (PBS, queue `hugemem`) —
  faster and more reliable here. Use `power` (SLURM) for heavy jobs or when I say so.
- Multiple sessions can run in parallel — give each a distinct `--name`.

## When you hand me the URL, also tell me
- which cluster it's on
- the resources used
- **how long the session will run (the walltime) before it expires**

## The script already handles these — don't regress them
- Node is read from the scheduler (`squeue`/`qstat`), never hardcoded.
- Port + token are chosen client-side; **never parse the SLURM log** (its stdout is buffered).
- No token/password (tunnel-only); Jupyter root dir is `/tamir2`.
- All Jupyter writes go to `$CLUSTER_ROOT/.jup/` (runtime/data/config/cache, pip cache, TMPDIR) —
  HOME has a tight quota and writing there crashes Jupyter with "Disk quota exceeded".

## Kernels
The env's interpreter shows as "Python 3 (ipykernel)". Named kernels live under
`$CLUSTER_ROOT/.jup/data/kernels` — register with `ipykernel install --user` while
`JUPYTER_DATA_DIR` points at /tamir2, **never HOME**.

## Harmless noise to ignore
- the post-quantum SSH warning
- one `mux_client_request_session: ... Connection reset by peer` on submit
- on power8: `/usr/bin/id: cannot find name for group ID 600`

## Known failure
If a SLURM session stalls with empty stderr and never starts listening, **switch to power8**
(observed on node compute-0-340 with `maagad_env`).
