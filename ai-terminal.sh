#!/usr/bin/env bash
# AI Terminal v3.2 - Bidirectional with tmux

SESSION="exp001"
LOGFILE="terminal-session.log"
CLEANLOG="terminal-clean.log"
PENDING="pending-command.txt"

# Check tmux is installed
if ! command -v tmux >/dev/null 2>&1; then
  echo "❌ tmux is not installed. Please run: sudo apt install tmux"
  exit 1
fi

touch "$LOGFILE" "$CLEANLOG" "$PENDING"

echo "🚀 Starting AI Terminal (tmux session: $SESSION)"

# Start or attach to tmux session
tmux has-session -t $SESSION 2>/dev/null || tmux new-session -d -s $SESSION

tmux send-keys -t $SESSION "cd $(pwd)" C-m
tmux pipe-pane -o -t "$SESSION" "cat >> '$LOGFILE'"

echo "✅ AI Terminal is running!"
echo "   → View it anytime:   tmux attach -t $SESSION"
echo "   → Detach:           Ctrl+A then D"
echo "   → LLMs write commands to: $PENDING"

# Command injection watcher
while true; do
  if [ -s "$PENDING" ]; then
    CMD=$(head -n 1 "$PENDING")
    if [ -n "$CMD" ]; then
      echo "🔥 [$(date '+%H:%M:%S')] Injecting: $CMD"
      tmux send-keys -t $SESSION "$CMD" C-m
      sed -i '1d' "$PENDING" 2>/dev/null || > "$PENDING"
    fi
  fi
  sleep 0.8
done &
WATCHER_PID=$!

# Live clean log updater
(while true; do
  if [ -f "$LOGFILE" ]; then
    sed 's/\x1B\[[0-9;?]*[ -/]*[@-~]//g; s/\x1B]0;.*␇//g; s/\r$//g' "$LOGFILE" > "$CLEANLOG.tmp" 2>/dev/null
    mv "$CLEANLOG.tmp" "$CLEANLOG" 2>/dev/null
  fi
  sleep 2
done) &
CLEANER_PID=$!

cleanup() {
  kill "$WATCHER_PID" "$CLEANER_PID" 2>/dev/null || true
  tmux pipe-pane -t "$SESSION" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

echo "Press Ctrl+C to stop the watcher (tmux session will keep running)"

wait $WATCHER_PID
