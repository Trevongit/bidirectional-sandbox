#!/bin/bash
# ================================================
# Bidirectional Sandbox - Improved Non-Blocking Launcher
# ================================================

cd "$(dirname "$0")" || exit 1

echo "🧹 Cleaning old processes..."
pkill -f "ai-terminal.sh" 2>/dev/null || true
sleep 1

echo "🚀 Starting Bidirectional Engine in background..."
./ai-terminal.sh > engine.log 2>&1 &
ENGINE_PID=$!

echo ""
echo "✅ Launch Complete!"
echo "========================================"
echo "Terminal 1 → Gemini CLI     (active)"
echo "Terminal 2 → Codex CLI      (active)"
echo "Terminal 3 → Free for commands"
echo ""
echo "Quick commands:"
echo "   tmux attach -t exp001          → View live terminal"
echo "   ./scripts/status.sh            → Show status"
echo "   tail -f terminal-clean.log     → Watch live collaboration"
echo "   ./scripts/queue-command.sh \"ls -la\"   → Safe queue"
echo ""
echo "Engine running in background (PID $ENGINE_PID)"
