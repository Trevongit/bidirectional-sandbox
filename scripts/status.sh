#!/usr/bin/env bash
set -euo pipefail

SESSION="${SESSION:-exp001}"
PENDING="${PENDING:-pending-command.txt}"
CLEANLOG="${CLEANLOG:-terminal-clean.log}"

echo "Bidirectional Sandbox status"
echo

if command -v tmux >/dev/null 2>&1 && tmux has-session -t "$SESSION" 2>/dev/null; then
  echo "tmux session: $SESSION running"
else
  echo "tmux session: $SESSION not running"
fi

echo
echo "pending queue:"
if [ -s "$PENDING" ]; then
  sed -n '1,10p' "$PENDING"
else
  echo "(empty)"
fi

echo
echo "latest clean log:"
if [ -f "$CLEANLOG" ]; then
  tail -40 "$CLEANLOG"
else
  echo "(missing: $CLEANLOG)"
fi
