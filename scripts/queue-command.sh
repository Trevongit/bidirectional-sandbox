#!/usr/bin/env bash
set -euo pipefail

PENDING="${PENDING:-pending-command.txt}"

if [ "$#" -eq 0 ]; then
  echo "usage: $0 COMMAND [ARG ...]" >&2
  exit 2
fi

printf "%s\n" "$*" >> "$PENDING"
echo "queued: $*"
