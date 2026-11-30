---
name: session-log
description: How to create and append to the per-session conversation log in CLAUDE_logs/ — naming, the header, what goes in and what stays out, the one-block-per-prompt format, and the timestamp rule. Use at the start of every session and after finishing each prompt.
---

# Session logging — log every conversation (IMPORTANT)

## At the START of every session, create the log — locally AND on the cluster
- Local: `$LOCAL_ROOT/CLAUDE_logs/YYYY-MM-DD_<session-name>_<short-session-id>.md`
- Cluster: `$CLUSTER_ROOT/CLAUDE_logs/YYYY-MM-DD_<session-name>_<short-session-id>.md`

`<session-name>` = a short kebab-case name for **what the session is about** (2–5 words), deduced
from my first prompt — e.g. `2026-08-31_claude-md-session-logging_cc40fd45.md`. Pick it at the
start and keep it for the whole session; if the session turns out to be about something else
entirely, rename BOTH copies once and tell me. **Never invent a generic name** like `session` or
`misc` — name it after the actual topic.

`<short-session-id>` = first 8 chars of the session id in your scratchpad path. It's what
guarantees two sessions on the same day never collide — **never overwrite an existing log**.

Create the `CLAUDE_logs/` folder if it doesn't exist (both sides). Start the file with a header:
date, session name, full session id, local and cluster paths. **If the session starts from a
handoff,** add a `**Continues:**` line giving the whole session chain, oldest first: the handoff's
own chain plus the session that wrote it. Format: `.claude/rules/handoff.md`.

**Also name the session itself** with `/rename <session-name>`, using the same name as the log, so
the session picker and the log line up when I come back to it days later.

## What goes in it — the conversation, not the mechanics
- **Every prompt I write, verbatim.**
- **Your final answer to each prompt, VERBATIM** — copy the message you gave me once you've
  finished addressing it, word for word. **Do not summarize, shorten or re-word it**, and never
  truncate a log entry to save space. These files are the durable record, they are append-only, and
  length is not a concern. (Your in-progress narration is not part of it — only the final message.)
- **NOT** the background technical work: tool calls, `ssh power` commands, greps, file edits,
  intermediate debugging. Skip all of it — *unless* a specific command, path, job id or output
  location is genuinely central to the answer (e.g. "results in `Results/<...>/x.csv`",
  "job 17546713", "re-run with `python ... --flag`"), in which case keep that one line.

## Format — one block per prompt
```markdown
## [YYYY-MM-DD HH:MM] Prompt
<my prompt, verbatim>

### Response
<your final answer>
```

**EVERY block carries the full date AND time — no exceptions.** Not only the first block of the
day, not only the ones where the date changes: `## [2026-09-09 15:22] Prompt`, every single time. A
log where just one entry is dated is useless for reconstructing when things happened. Same rule as
the response stamp in `CLAUDE.md` — read the real clock (`date`) for each block, don't carry an old
timestamp forward and don't guess. Sessions can run past midnight, so the date is part of it, not
just the time.

## When to write
Append the block **right after you finish addressing each prompt**, to both copies — don't batch it
to the end of the session, because a session can be cut off. The cluster copy can be written with a
single `ssh power "cat >> ... <<'EOF' ..."` (writing a small text file is allowed on the login
node).

If the cluster is unreachable, write the local copy, tell me the cluster copy is pending, and sync
it when the cluster comes back — **don't silently skip it**.

## Exempt from the `MD_files/` mirror
Session logs have their own home in `CLAUDE_logs/` and are not mirrored. Same for the run ledger.
See `.claude/rules/layout.md`.
