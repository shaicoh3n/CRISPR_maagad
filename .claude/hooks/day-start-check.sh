#!/usr/bin/env bash
# UserPromptSubmit hook — the day-start digest runs ONCE per day, in ONE session.
#
# Why UserPromptSubmit and not SessionStart (changed 2026-11-12): a SessionStart hook speaks when a
# session OPENS. When VS Code restores several Claude panels at launch, every one of them was told
# "no digest has run today" before Shai typed anything, so on 2026-11-12 five sessions each ran the
# full digest (10:46-11:00). This hook speaks when a PROMPT is submitted instead, and the first
# prompt of the day claims the digest, so every other session stays silent.
#
# The claim: an atomic create (bash noclobber = O_EXCL) of
#   $LOCAL_ROOT/CLAUDE_logs/.day_start/<YYYY-MM-DD>     one line: "<session_id> <HH:MM:SS>"
# Only the hook that creates the file prints the reminder; a second session racing it loses the
# create and says nothing. The folder doubles as a record of which session ran each day's digest.
#
# The /day-start skill still writes $LOCAL_ROOT/CLAUDE_logs/.day_start_done ("YYYY-MM-DD
# complete|partial") when it finishes. A marker dated today also silences this hook (covers Shai
# typing /day-start himself before the hook claimed). "partial" no longer re-asks in the next
# session: every session reads the run ledger at start anyway (CLAUDE.md, "At the start of every
# session"), so the cluster half gets checked there.
#
# Prompts that are not Shai typing (background-task notifications, /loop wake-ups) never claim.
#
# Deliberately LOCAL-ONLY and fast: no ssh, no network; the common case is one small file read.
# Always exits 0 — a broken hook must never block a prompt.

set -u

ROOT="${CLAUDE_PROJECT_DIR:-.}"
MARKER="$ROOT/CLAUDE_logs/.day_start_done"
CLAIMS="$ROOT/CLAUDE_logs/.day_start"
TODAY="$(date +%F 2>/dev/null)" || { cat >/dev/null 2>&1; exit 0; }
[ -n "$TODAY" ] || { cat >/dev/null 2>&1; exit 0; }

# Fast path 1: the digest finished today (complete or partial).
LAST_DATE=""
if [ -f "$MARKER" ]; then
  read -r LAST_DATE _ < "$MARKER" 2>/dev/null || true
fi
if [ "$LAST_DATE" = "$TODAY" ]; then cat >/dev/null 2>&1; exit 0; fi

# Fast path 2: some session already claimed today's digest.
if [ -e "$CLAIMS/$TODAY" ]; then cat >/dev/null 2>&1; exit 0; fi

# Slow path (first prompt of the day): read the hook input.
INPUT="$(cat 2>/dev/null | tr -d '\r\n')"

# Not a prompt Shai typed — leave the digest for a real one.
case "$INPUT" in
  *'<task-notification>'*|*'autonomous-loop'*) exit 0 ;;
esac

SID="$(printf '%s' "$INPUT" | grep -o '"session_id"[[:space:]]*:[[:space:]]*"[^"]*"' | head -n 1 \
       | sed 's/.*"\([^"]*\)"$/\1/')"
[ -n "$SID" ] || SID="unknown-session"

mkdir -p "$CLAIMS" 2>/dev/null || exit 0
if ! ( set -C; printf '%s %s\n' "$SID" "$(date +%T)" > "$CLAIMS/$TODAY" ) 2>/dev/null; then
  exit 0   # another session won the race
fi

cat <<EOF
[day-start] This is the first prompt of $TODAY in any session (last finished digest:
${LAST_DATE:-none}), so THIS session owns today's digest; no other session will be asked.

Before answering this prompt, run the /day-start skill: which sessions I worked in on the last
working day, which runs are still open and need addressing, and what is waiting on my decision.
Then get straight on with the prompt, without waiting for me to acknowledge the digest.

/day-start writes CLAUDE_logs/.day_start_done last, as usual.
EOF

exit 0
