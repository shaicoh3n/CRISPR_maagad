# Handoff notes: the session chain goes at the top (IMPORTANT)

Loaded in every session (no `paths:` frontmatter), because a handoff can be written at any moment
and every session that picks one up needs this too. Rule set by Shai on 2026-11-12.

## The rule
Every `HANDOFF_*.md` starts, right under its `# HANDOFF — …` title and before anything else, with
two lines:

1. **`Written by:`** the session writing this handoff, i.e. the last session in the thread. Give
   its session name (the `<session-name>` of its log, which `/rename` also set), its short id, the
   date and time, and its log path. If you know the VS Code title and it differs from the name,
   add it.
2. **`Continues:`** every earlier session in the same thread, oldest first. Give each one's name,
   short id and date, plus the handoff it wrote. Chain them with "continued by", ending with the
   writer. A session that picked up the thread but wrote no handoff (it stalled, recorded no
   prompts, or was cut off) still goes in the chain, and you say that it wrote no handoff.

The chain starts at the session where the thread began, not at the previous handoff. Shai should
be able to read the whole history of a thread from these two lines.

### Example
X1 wrote a handoff. X2 picked it up and wrote a handoff. X3 picked that one up and now writes a
handoff for X4:

```markdown
# HANDOFF — <topic>

**Written by:** `X3-name` (`7681380b`), 2026-11-14 18:05. Log: `CLAUDE_logs/2026-11-14_X3-name_7681380b.md`
**Continues:** `X1-name` (`e01f09d2`, 2026-11-11, wrote `HANDOFF_<topic>_2026-11-11.md`) → continued by `X2-name` (`b59d3cc4`, 2026-11-12, wrote `HANDOFF_<topic>_2026-11-12.md`) → continued by `X3-name` (this handoff).
```

If this is the first handoff in a thread: `**Continues:** nothing; this thread starts here.`

## How to build the chain
- **When a session starts from a handoff,** copy that handoff's chain into the session log header
  as a `**Continues:**` line (see `/session-log`), with the handoff's writer added at the end. The
  chain is then ready if this session writes its own handoff later.
- **When writing the handoff,** take that `Continues:` line and append `→ continued by <this
  session> (this handoff)`.
- **If the handoff you picked up has no chain** (handoffs written before 2026-11-12 don't), rebuild
  it from that handoff's "Written by" / "From session" field and the `Continues:` lines in the
  session logs. Where a link can't be traced, write `earlier sessions not traced` instead of
  guessing.

## Unchanged
Handoffs are still mirrored to `MD_files/` (`.claude/rules/layout.md`). A new handoff on the same
thread gets a new dated filename and never overwrites the old one (`.claude/rules/provenance.md`).
