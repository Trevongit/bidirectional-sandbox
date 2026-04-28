#!/usr/bin/env bash
# scripts/clean-logs.sh - Strips ANSI codes and terminal noise from a file

INPUT="${1:-terminal-session.log}"
OUTPUT="${2:-terminal-clean.log}"

if [ ! -f "$INPUT" ]; then
  exit 0
fi

# 1. Strip ANSI escape codes
# 2. Strip OSC sequences (like window title changes)
# 3. Handle carriage returns (either remove or replace with newline)
# 4. Remove backspaces and the character they'd delete
# 5. Remove trailing whitespace

sed '
  s/\x1B\[[0-9;?]*[ -/]*[@-~]//g;
  s/\x1B]0;.*[\x07\x1B\\]//g;
  s/\r//g;
  :backspace
  s/.\x08//g;
  t backspace
' "$INPUT" | sed 's/[[:space:]]*$//' > "$OUTPUT.tmp"

mv "$OUTPUT.tmp" "$OUTPUT"
