---
name: snapshot
description: The cross-session status table — every open thread named by its VS Code title, what it is about, where it stands, and the reply Shai owes. Use whenever he asks for a snapshot, where things stand, what's open, what he asked for, what needs following up, or "again" after a previous snapshot; and for the open-threads part of /day-start and the daily review.
---

# Snapshot — where everything stands, across all sessions

Shai runs 10–15 sessions at once and cannot hold them in his head. A snapshot is **one table that
lets him pick up any thread without opening it**. It is a *report*: it never fixes, submits, cancels
or closes anything.

## When
- He asks for it in any words: "snapshot", "where does everything stand", "what's open", "what did I
  ask for", "what needs following up", "am I on top of everything", or just **"again"** after a
  previous snapshot.
- Also use the table for `/day-start`'s open-runs + waiting-on-me groups and for the daily review's
  "Open items", so all three look the same.

## 1. Gather — the record, never memory
Build every row from evidence. Follow the polling discipline in `CLAUDE.md`: **one** batched
`ssh power` call, and nothing scripted on the login node.

- **Cluster, in that one call:** `CLAUDE_logs/ACTIVE_RUNS.md`, `ACTIVE_RUNS_closed.md` (tail),
  `squeue -u shaicohen1 -o "%.18i %.9P %.32j %.8T %.10M %R"`,
  `sacct -u shaicohen1 -S <last snapshot> -X -P --format=JobID,JobName%50,State,ExitCode,Start,End,Elapsed`,
  and an `ls` or `cat` of any result file a session claims to have produced.
- **Locally:** the session logs (`CLAUDE_logs/*.md`, blocks newer than the last snapshot), the newest
  `*research-review*`, and the transcripts in
  `~/.claude/projects/c--Users-shaic-Desktop-PhD-Antibody-LLM-source/*.jsonl` — parse them locally.
- **The transcripts are not optional.** They are the only place that shows a turn that was **cut off
  before answering him**, a prompt that died on an error, and what a live session is doing right now.
  Both have happened and both left results he was never told about.
- **The cluster wins.** A ledger block whose job is gone has finished or died; read the real state and
  say so. A `done-check` that passes while its block is still open means **the result exists and he
  has never seen it** — call that out, it is the single most useful line in a snapshot.

## 2. Name every thread by its VS Code title
The 8-char session id is useless to him: he cannot find the session to reply in. Use the title his
picker shows, which is the **last** `{"type":"ai-title","aiTitle":…}` line of that session's
transcript:

```bash
cd ~/.claude/projects/c--Users-shaic-Desktop-PhD-Antibody-LLM-source
py -3 -I -c "
import json,glob,os
for f in glob.glob('*.jsonl'):
    t=None; last=None
    for ln in open(f,encoding='utf-8'):
        if '\"ai-title\"' in ln or '\"timestamp\"' in ln:
            try: e=json.loads(ln)
            except: continue
            if e.get('type')=='ai-title': t=e.get('aiTitle')
            if e.get('timestamp'): last=e['timestamp']
    if last and last>='<cutoff>': print(os.path.basename(f)[:8], last[:16], t)
"
```

**Titles are generated from a session's first topic and never follow it.** Say so in a short "where
the titles mislead" note whenever a row's title no longer matches its work, and whenever two titles
are easy to confuse. Known cases: "Create shaicohen1 folder in /tamir3" is the disk-space audit ·
"Checkpoint 9,500 test re-evaluation" is the window-identity work · "SynCodonLM synonymous codon
training with DeBERTaV2" (the loss matrix) vs "Codon optimization with SynCodonLM" (the recoder's
thresholds) · the organism "… reference data download" threads are now their dataset and training
threads.

## 3. The table — four columns, in this order

| thread (editor title) | what it's about | where it stands | your reply |
|---|---|---|---|

- **thread** — the editor title, bold. Add the short id only to separate two confusable titles.
- **what it's about** — one or two sentences, in plain words: the question the thread is answering,
  not its mechanics. He asked for this column explicitly (2026-10-26); the titles alone don't tell him.
- **where it stands** — the verified state, with the number that matters. Mark in bold anything
  **finished but never reported to him**, and anything mid-turn right now.
- **your reply** — the exact words he can type (`update`, `continue`, `1 A · 2 later`, `yes` / `not
  now`), or "nothing". Keep the picks short and numbered, per `decision_asks_short`.

Then, below the main table:
- a second table, **Older, unchanged**, same columns, for asks carried from earlier days;
- the **titles-mislead** note from step 2;
- **Owed** — provenance gaps, missing research reviews, the git-push block, anything the rules say is
  owed. Say what it would take to clear each, in one line.

Order rows so the ones needing a word from him come first; put done-and-closed threads last.

## 4. Running work
When anything is running, give it its own small table before the thread table: what it is, the
ledger block name, job ids, state, ETA **with the basis for the ETA**, and the output path. If the
queue is empty, say that in one line — it is good news and he should not have to infer it.

## 5. Keep it honest
- **Unreachable cluster:** report the local half, say plainly that job state is unverified, and follow
  `.claude/rules/cluster-unreachable.md`. Never fill a "where it stands" cell from memory.
- **Report your own slips too.** Rule breaks the sessions disclosed (login-node commands, deletions,
  pre-written timestamps) belong in Owed, not hidden.
- Follow the `CLAUDE.md` answer format: the question recap, then detail, the session block (about
  *this* session, not the other threads in the table), the real `date` stamp, nutshell last. The nutshell names the two or three replies that unblock the most work.
- Append the whole answer to the session log verbatim, per `/session-log`.

## Scope — what this skill must NOT do
- **Don't fix, submit, cancel, close a ledger block or touch another session's files.** Those belong
  to the session that owns them; a snapshot only tells him which one to speak to.
- **Don't write a Research Review.** Offer in one line if a working day is missing one.
- **Don't touch git.**
