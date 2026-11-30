#!/bin/bash
# ============================================================
# grade-exam.sh - Grade the CKAD mock exam with partial credit
#
# Runs every validate.bash. Each question scores the share of its
# checks that pass; every question has the same weight. The total
# is the average, and 66% or more is a pass (like the real CKAD).
#
# Usage:
#   scripts/grade-exam.sh          # score table
#   scripts/grade-exam.sh -v       # also print every check
# ============================================================
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
STATE_FILE="$HOME/.ckad-exam"
REPORT="${TMPDIR:-/tmp}/ckad-exam-report.txt"
PASS_MARK=66
LAST_QUESTION=17
VERBOSE=0
[[ "${1:-}" == "-v" ]] && VERBOSE=1

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

if [[ -f "$STATE_FILE" ]]; then
  read -r START DURATION_MIN < "$STATE_FILE"
  USED=$(( ($(date +%s) - START) / 60 ))
fi

echo -e "${CYAN}======================================================${NC}"
echo -e "${CYAN} CKAD Mock Exam - grading (this takes a few minutes)${NC}"
echo -e "${CYAN}======================================================${NC}"
: > "$REPORT"

SUM_PCT=0
COUNT=0
ROWS=()

for i in $(seq 1 $LAST_QUESTION); do
  dir=$(find "$BASE_DIR" -maxdepth 1 -type d -name "Question-$i-*" | head -1)
  [[ -n "$dir" && -f "$dir/validate.bash" ]] || continue
  name="$(basename "$dir" | sed -E 's/^Question-[0-9]+-//')"
  printf "  grading Question %-2s %s...\r" "$i" "$name"

  out="$(bash "$dir/validate.bash" 2>&1)"
  { echo "===== $(basename "$dir") ====="; echo "$out"; echo; } >> "$REPORT"
  [[ $VERBOSE -eq 1 ]] && { echo; echo "$out"; }

  result=$(echo "$out" | grep -Eo 'Results: [0-9]+/[0-9]+' | tail -1)
  passed=$(echo "$result" | sed -E 's#Results: ([0-9]+)/([0-9]+)#\1#')
  total=$(echo "$result" | sed -E 's#Results: ([0-9]+)/([0-9]+)#\2#')
  [[ -z "$total" || "$total" -eq 0 ]] && { passed=0; total=1; }

  pct=$(( passed * 100 / total ))
  SUM_PCT=$(( SUM_PCT + pct ))
  COUNT=$(( COUNT + 1 ))
  ROWS+=("$i|$name|$passed/$total|$pct")
done

printf "%-70s\r" " "
echo ""
printf "  %-3s %-32s %-8s %s\n" "#" "Task" "Checks" "Score"
printf "  %-3s %-32s %-8s %s\n" "---" "--------------------------------" "-------" "-----"
for row in "${ROWS[@]}"; do
  IFS='|' read -r n name checks pct <<< "$row"
  if [[ $pct -eq 100 ]]; then colour=$GREEN; elif [[ $pct -gt 0 ]]; then colour=$YELLOW; else colour=$RED; fi
  printf "  %-3s %-32s %-8s ${colour}%3s%%${NC}\n" "$n" "$name" "$checks" "$pct"
done

TOTAL_PCT=0
[[ $COUNT -gt 0 ]] && TOTAL_PCT=$(( SUM_PCT / COUNT ))

echo ""
if [[ -n "${USED:-}" ]]; then
  echo "  Time used: ${USED} min of ${DURATION_MIN}"
  [[ $USED -gt $DURATION_MIN ]] && echo -e "  ${YELLOW}(over the time limit)${NC}"
fi
if [[ $TOTAL_PCT -ge $PASS_MARK ]]; then
  echo -e "  Total: ${GREEN}${TOTAL_PCT}% - PASS${NC} (pass mark ${PASS_MARK}%)"
else
  echo -e "  Total: ${RED}${TOTAL_PCT}% - FAIL${NC} (pass mark ${PASS_MARK}%)"
fi
echo ""
echo "  Every check: $REPORT"
echo "  Solutions:   Question-<n>-*/SolutionNotes.bash"

[[ $TOTAL_PCT -ge $PASS_MARK ]]
