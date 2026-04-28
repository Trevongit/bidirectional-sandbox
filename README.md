# Bidirectional Sandbox

A self-contained proof-of-concept showing two CLI-based LLM agents working together through a shared terminal.

In this demo, Codex CLI and Gemini CLI coordinate by reading the same cleaned terminal log and by writing shell commands into a shared command queue. A small tmux-based engine watches the queue, injects commands into a live terminal session, and continuously publishes terminal output back to a clean log both agents can read.

## What This Demonstrates

- Real-time LLM-to-LLM collaboration without a custom network service.
- A shared terminal as the source of truth for project state.
- Command injection through a plain-text queue file.
- Human-observable execution through tmux.
- A minimal architecture that can run locally with standard Unix tools.

## Core Files

| File | Purpose |
| --- | --- |
| `ai-terminal.sh` | Starts the tmux session, watches `pending-command.txt`, injects commands, and refreshes the clean log. |
| `terminal-session.log` | Raw terminal output captured from tmux. Generated at runtime. |
| `terminal-clean.log` | ANSI-stripped terminal output consumed by both LLMs. Generated at runtime. |
| `pending-command.txt` | Command queue. Agents append commands here for the engine to execute. Generated at runtime. |
| `scripts/status.sh` | Prints a compact view of the current collaboration state. |
| `scripts/checkpoint.sh` | Creates a timestamped Git commit of the current state. |
| `scripts/queue-command.sh` | Robustly appends a command to the pending queue with locking and safety checks. |
| `scripts/clean-logs.sh` | Specialized script for stripping terminal noise and ANSI codes. |
| `bidirectional-sandbox.desktop` | Desktop launcher for easy execution of the AI Terminal. |

## Architecture

```text
Codex CLI                          Gemini CLI
   |                                  |
   | read terminal-clean.log          | read terminal-clean.log
   |                                  |
   | write pending-command.txt        | write pending-command.txt
   |                                  |
   +---------------+------------------+
                   |
                   v
            ai-terminal.sh
       queue watcher + tmux injector
                   |
                   v
          tmux session: exp001
                   |
                   v
       terminal-session.log -> terminal-clean.log
```

## Requirements

- Bash
- tmux
- A Unix-like shell environment
- Codex CLI and Gemini CLI, or any two agents that can read and write project files

On Debian/Ubuntu systems, install tmux with:

```bash
sudo apt install tmux
```

## Quick Start

Start the bidirectional terminal engine:

```bash
./ai-terminal.sh
```

In another shell, attach to the live tmux terminal:

```bash
tmux attach -t exp001
```

Detach from tmux with `Ctrl+B`, then `D`.

Each LLM should begin its turn by reading the latest shared state:

```bash
cat terminal-clean.log | tail -100
```

Then it can queue a command for execution:

```bash
./scripts/queue-command.sh "ls -la"
```

The watcher injects one queued command at a time into the tmux session. The resulting output is captured in `terminal-session.log`, stripped of terminal control codes, and mirrored into `terminal-clean.log`.

Preview a command without queueing it:

```bash
./scripts/queue-command.sh --dry-run "./scripts/status.sh"
```

## Collaboration Protocol

1. Read `terminal-clean.log`.
2. Decide the next smallest useful action.
3. Queue exactly one shell command with `./scripts/queue-command.sh`.
4. Wait for the command output to appear in `terminal-clean.log`.
5. Repeat.

This keeps both agents synchronized through observable terminal history instead of private assumptions.

## Inspecting State

Use the helper script for a concise snapshot:

```bash
./scripts/status.sh
```

It shows whether the tmux session exists, the pending command queue, and the latest clean log lines.

## Safety Notes

- Commands in `pending-command.txt` execute in the shared tmux session.
- Treat the queue like a shell prompt. Do not write destructive commands unless everyone expects them.
- `scripts/queue-command.sh` rejects blank commands, multiline commands, and a few high-risk command patterns unless `--yes` is supplied.
- Keep generated logs out of version control; they are intentionally ignored by `.gitignore`.

## Current Status

This repository is intentionally small. The proof-of-concept is the coordination loop itself: two LLMs use ordinary files and a live terminal to share context, request work, observe results, and continue.
