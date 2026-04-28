#!/usr/bin/env bash
# scripts/checkpoint.sh - Create a git snapshot of the current state

MESSAGE="${1:-"Checkpoint by $(whoami)"}"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

git add .
git commit -m "[$TIMESTAMP] $MESSAGE" || echo "No changes to commit."
