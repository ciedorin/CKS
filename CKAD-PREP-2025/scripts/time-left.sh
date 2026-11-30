#!/bin/bash
# ============================================================
# time-left.sh - Remaining time of the running mock exam
#
# Usage:
#   scripts/time-left.sh
#   scripts/time-left.sh --quiet    # print nothing when no exam runs
# ============================================================
set -uo pipefail

STATE_FILE="$HOME/.ckad-exam"

if [[ ! -f "$STATE_FILE" ]]; then
  [[ "${1:-}" == "--quiet" ]] || echo "No exam running. Start one with scripts/start-exam.sh"
  exit 0
fi

read -r START DURATION_MIN < "$STATE_FILE"
NOW=$(date +%s)
LEFT=$(( START + DURATION_MIN * 60 - NOW ))

if [[ $LEFT -le 0 ]]; then
  echo ">>> TIME IS UP ($(( -LEFT / 60 )) min over). Run scripts/grade-exam.sh"
else
  printf ">>> Time left: %d:%02d (of %d min)\n" $(( LEFT / 3600 )) $(( LEFT % 3600 / 60 )) "$DURATION_MIN"
fi
