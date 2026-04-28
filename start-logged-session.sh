#!/bin/bash
# ================================================
# Portable Logged Terminal Session - v2
# Creates both raw + clean logs
# ================================================

LOGFILE="terminal-session.log"
CLEANLOG="terminal-clean.log"

echo "" >> "$LOGFILE"
echo "=== NEW SESSION STARTED ===" >> "$LOGFILE"
echo "Date:   $(date)" >> "$LOGFILE"
echo "Folder: $(pwd)" >> "$LOGFILE"
echo "=== SESSION LOG START ===" >> "$LOGFILE"

echo "🚀 Logged session started!"
echo "   → Raw log  → $LOGFILE"
echo "   → Clean log → $CLEANLOG (auto-updated)"
echo "   → Ctrl+D or 'exit' to stop"
echo ""

# Start logging + auto-clean in background
script -a -f -q "$LOGFILE" &
SCRIPT_PID=$!

# Optional: live cleaner (updates clean log every 2 seconds)
(while kill -0 $SCRIPT_PID 2>/dev/null; do
  cat "$LOGFILE" | sed 's/\x1B\[[0-9;]*[a-zA-Z]//g' | sed 's/\x1B]0;.*␇//g' > "$CLEANLOG.tmp" 2>/dev/null
  mv "$CLEANLOG.tmp" "$CLEANLOG" 2>/dev/null
  sleep 2
done) &

script -a -f -q "$LOGFILE"
