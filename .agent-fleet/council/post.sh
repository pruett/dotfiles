#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
POSTS_DIR="$DIR/posts"
LOCK_DIR="$DIR/.board.lock"
BOARD="$DIR/BOARD.md"

AGENT="${1:?Usage: ./post.sh <AgentName> <RoundTitle> [file]}"
TITLE="${2:?Usage: ./post.sh <AgentName> <RoundTitle> [file]}"
INPUT_FILE="${3:-}"

mkdir -p "$POSTS_DIR"

# Acquire atomic mkdir lock (macOS-safe, no flock required)
ATTEMPTS=0
while ! mkdir "$LOCK_DIR" 2>/dev/null; do
  ATTEMPTS=$((ATTEMPTS + 1))
  if [ "$ATTEMPTS" -gt 200 ]; then
    echo "ERROR: Timed out waiting for board lock" >&2
    exit 1
  fi
  sleep 0.1
done
trap 'rmdir "$LOCK_DIR" 2>/dev/null || true' EXIT

# Compute next sequence number
LAST_NUM=$(find "$POSTS_DIR" -maxdepth 1 -name '[0-9][0-9][0-9]-*.md' -exec basename {} \; | sort | tail -n 1 | cut -d'-' -f1 || true)
if [ -z "$LAST_NUM" ]; then
  NEXT_NUM="001"
else
  NEXT_NUM=$(printf "%03d" $((10#$LAST_NUM + 1)))
fi

SAFE_AGENT=$(printf '%s' "$AGENT" | tr '[:upper:] ' '[:lower:]-' | tr -cd 'a-z0-9._-')
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S %Z")
POST_FILE="$POSTS_DIR/${NEXT_NUM}-${SAFE_AGENT}.md"

{
  echo "## [${NEXT_NUM}] ${AGENT} — ${TITLE}"
  echo "_Posted: ${TIMESTAMP}_"
  echo ""
  if [ -n "$INPUT_FILE" ]; then
    cat "$INPUT_FILE"
  else
    cat
  fi
  echo ""
  echo "---"
  echo ""
} > "$POST_FILE"

# Rebuild centralized BOARD.md atomically
TMP_BOARD="$DIR/.BOARD.md.tmp.$$"
{
  echo "# Olympus Agent Fleet — Collaborative Council Board"
  echo ""
  echo "> Read [BRIEF.md](./BRIEF.md) for full context. Post ONLY via \`./post.sh \"<AgentName>\" \"<RoundTitle>\"\` so nobody clobbers the board."
  echo ""
  echo "---"
  echo ""
  for f in $(find "$POSTS_DIR" -maxdepth 1 -name '[0-9][0-9][0-9]-*.md' | sort); do
    cat "$f"
  done
} > "$TMP_BOARD"
mv "$TMP_BOARD" "$BOARD"

echo "Posted [${NEXT_NUM}] by ${AGENT} -> ${POST_FILE} (BOARD.md updated)"
