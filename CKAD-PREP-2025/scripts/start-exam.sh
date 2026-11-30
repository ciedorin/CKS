#!/bin/bash
# ============================================================
# start-exam.sh - Start a full CKAD mock exam
#
# Cleans up every question, runs every LabSetUp.bash, then starts
# the exam timer (120 minutes by default).
#
# Usage:
#   scripts/start-exam.sh           # asks for confirmation
#   scripts/start-exam.sh -y        # no confirmation
#   CKAD_EXAM_MINUTES=90 scripts/start-exam.sh
#
# During the exam:
#   scripts/show-question.sh <n>    # print the task text (no setup)
#   scripts/time-left.sh            # remaining time
#   scripts/grade-exam.sh           # grade everything, partial credit
# ============================================================
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
STATE_FILE="$HOME/.ckad-exam"
LOG_FILE="${TMPDIR:-/tmp}/ckad-exam-setup.log"
DURATION_MIN="${CKAD_EXAM_MINUTES:-120}"
LAST_QUESTION=17

echo "======================================================"
echo " CKAD Mock Exam - $LAST_QUESTION tasks, $DURATION_MIN minutes"
echo "======================================================"
echo ""
echo "This resets ALL questions: their namespaces and resources are"
echo "deleted and created again. The setup takes a few minutes."
echo ""

if [[ "${1:-}" != "-y" ]]; then
  read -r -p "Continue? [y/N] " answer
  [[ "$answer" =~ ^[Yy] ]] || { echo "Aborted."; exit 1; }
fi

: > "$LOG_FILE"
rm -f "$STATE_FILE"

question_dir() {
  find "$BASE_DIR" -maxdepth 1 -type d -name "Question-$1-*" | head -1
}

echo "==> Cleaning up previous attempts (log: $LOG_FILE)"
for i in $(seq 1 $LAST_QUESTION); do
  dir="$(question_dir "$i")"
  [[ -n "$dir" && -f "$dir/cleanup.bash" ]] && bash "$dir/cleanup.bash" >>"$LOG_FILE" 2>&1
done

echo "==> Setting up the questions"
FAILED=()
for i in $(seq 1 $LAST_QUESTION); do
  dir="$(question_dir "$i")"
  if [[ -z "$dir" ]]; then
    printf "  Question %-2s  MISSING\n" "$i"
    FAILED+=("$i")
    continue
  fi
  printf "  Question %-2s  %-36s " "$i" "$(basename "$dir" | sed -E 's/^Question-[0-9]+-//')"
  echo "===== $(basename "$dir") =====" >>"$LOG_FILE"
  if bash "$dir/LabSetUp.bash" >>"$LOG_FILE" 2>&1; then
    echo "ready"
  else
    echo "SETUP FAILED"
    FAILED+=("$i")
  fi
done

START=$(date +%s)
echo "$START $DURATION_MIN" > "$STATE_FILE"

echo ""
if [[ ${#FAILED[@]} -gt 0 ]]; then
  echo "WARNING: setup failed for question(s): ${FAILED[*]} - see $LOG_FILE"
  echo "         re-run one with: bash Question-<n>-*/LabSetUp.bash"
  echo ""
fi

echo "======================================================"
echo " The exam has started: $(date -d "@$START" '+%H:%M') -> ends $(date -d "@$((START + DURATION_MIN * 60))" '+%H:%M')"
echo "======================================================"
echo "  Read a task:     scripts/show-question.sh 1"
echo "  Time left:       scripts/time-left.sh"
echo "  Finish & grade:  scripts/grade-exam.sh"
echo ""
echo "  Do not open SolutionNotes.bash until you have graded."
echo "  Pass mark: 66%"
