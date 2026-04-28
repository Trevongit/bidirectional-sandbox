#!/bin/bash
# ================================================
# Bidirectional Sandbox - Launch All
# Run this in Terminal 3 to start everything cleanly
# ================================================

echo "🧹 Cleaning up old ai-terminal processes..."
pkill -f ai-terminal.sh 2>/dev/null || true
sleep 1

echo "🚀 Starting Bidirectional Engine..."
./ai-terminal.sh &
ENGINE_PID=$!

sleep 2

echo ""
echo "✅ All systems launched!"
echo "========================================"
echo "Terminal 1 → Gemini CLI     (already running)"
echo "Terminal 2 → Codex CLI      (already running)"
echo "Terminal 3 → This launcher (monitoring)"
echo ""
echo "Useful commands:"
echo "   tmux attach -t exp001          → View live terminal"
echo "   ./scripts/status.sh            → Check collaboration state"
echo "   tail -f terminal-clean.log     → Watch live output"
echo ""
echo "Both LLMs should now be able to see each other via the shared log."
echo "Press Ctrl+C here to stop the launcher (tmux session keeps running)."
wait $ENGINE_PID
