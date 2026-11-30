# Diagnosing an unreachable cluster

`CLAUDE.md` carries the hard rule: **if answering requires the cluster and you can't reach it, STOP
and say so — never answer as if you had checked.** This file holds the diagnosis, and loads in every
session (no `paths:` frontmatter) because `ssh power` can fail at any moment.

## Diagnose *why* before reporting
When `ssh power` fails or hangs, run these from the local (Windows) side:

```bash
netsh wlan show interfaces | grep -i "SSID"    # am I on Staff-TAU (uni wifi)?
ipconfig | grep -A6 "PANGP"                    # GlobalProtect adapter + tunnel IP
tasklist | grep -i "PanGPS\|PanGPA"            # GlobalProtect agent running?
ping -n 1 powerslurm-login.tau.ac.il           # is the login node reachable at all?
```

## How to read them
- **Can't reach power AND not on `Staff-TAU`** → tell me to **check whether GlobalProtect is
  connected**. The TAU cluster is only reachable from the campus network or through the
  GlobalProtect VPN.
  - Connected looks like: `PANGP Virtual Ethernet Adapter Secure` holding a `10.x.x.x` IP, plus
    `PanGPS.exe` + `PanGPA.exe` running.
  - No IP / no processes = not connected.
- **VPN or Staff-TAU is fine but ssh still hangs** → that's the login node being slow, **not the
  network**. Say so and offer the backups — `powerslurm-login2` / `powerslurm-login3` (same SLURM
  cluster, **no `/tamir3`**) or `power8` (PBS). **Don't blame the VPN.**

## What to say
Say plainly: *"I can't reach power right now, so I haven't verified X."* If you can still say
something useful offline, give it, **clearly labelled as unverified**. Never present memory, old
results, or what the code "should" do as if it were checked.

## Knock-on effects to mention
- **Session log:** write the local copy, tell me the cluster copy is pending, and sync it when the
  cluster comes back — don't silently skip it (see `/session-log`).
- **Run ledger:** the ledger lives only on the cluster, so while it's unreachable you cannot
  confirm job state at all. Say that explicitly rather than reporting the last state you remember —
  that is exactly the failure the ledger exists to prevent (see `/away`).
