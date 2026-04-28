#!/usr/bin/env bash
set -euo pipefail

PENDING="${PENDING:-pending-command.txt}"
LOCKDIR="${PENDING}.lock"
DRY_RUN=0
ALLOW_RISKY=0

usage() {
  echo "usage: $0 [--dry-run] [--yes] COMMAND [ARG ...]" >&2
  echo "queues one single-line command into ${PENDING}" >&2
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --yes)
      ALLOW_RISKY=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --)
      shift
      break
      ;;
    -*)
      echo "unknown option: $1" >&2
      usage
      exit 2
      ;;
    *)
      break
      ;;
  esac
done

if [ "$#" -eq 0 ]; then
  usage
  exit 2
fi

COMMAND="$*"

STRIPPED_COMMAND=$(printf "%s" "$COMMAND" | tr -d '[:space:]')
if [ -z "$STRIPPED_COMMAND" ]; then
  echo "refusing to queue an empty command" >&2
  exit 2
fi

case "$COMMAND" in
  *$'\n'*|*$'\r'*)
    echo "refusing to queue a multiline command" >&2
    exit 2
    ;;
esac

case "$COMMAND" in
  *"rm -rf "*|*"git reset --hard"*|*"mkfs."*|*"shutdown "*|*"reboot"*)
    if [ "$ALLOW_RISKY" -ne 1 ]; then
      echo "refusing risky command without --yes: $COMMAND" >&2
      exit 2
    fi
    ;;
esac

if [ "$DRY_RUN" -eq 1 ]; then
  echo "would queue: $COMMAND"
  exit 0
fi

START_TIME=$(date +%s)
while ! mkdir "$LOCKDIR" 2>/dev/null; do
  NOW=$(date +%s)
  if [ $((NOW - START_TIME)) -ge 10 ]; then
    echo "timed out waiting for queue lock: $LOCKDIR" >&2
    exit 1
  fi
  sleep 0.1
done
trap 'rmdir "$LOCKDIR" 2>/dev/null || true' EXIT

touch "$PENDING"
printf "%s\n" "$COMMAND" >> "$PENDING"
echo "queued: $COMMAND"
