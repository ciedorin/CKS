#!/bin/bash
# ============================================================
# show-question.sh - Print the task text of a question (no setup)
#
# Usage:
#   scripts/show-question.sh 3
#   scripts/show-question.sh all
# ============================================================
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

if [[ $# -lt 1 ]]; then
  echo "Usage: scripts/show-question.sh <question-number|all>" >&2
  exit 1
fi

show() {
  local dir
  dir=$(find "$BASE_DIR" -maxdepth 1 -type d -name "Question-$1-*" | head -1)
  if [[ -z "$dir" ]]; then
    echo "Question $1 not found" >&2
    return 1
  fi
  echo "------------------------------------------------------"
  cat "$dir/Questions.bash"
  echo ""
}

if [[ "$1" == "all" ]]; then
  for i in $(seq 1 17); do show "$i"; done
else
  show "$1"
fi

bash "$SCRIPT_DIR/time-left.sh" --quiet
exit 0
