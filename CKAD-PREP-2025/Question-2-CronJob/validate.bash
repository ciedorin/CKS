#!/bin/bash
# Validation script for Question 2 - CronJob
set -uo pipefail

PASS=0
FAIL=0
TOTAL=0

check() {
  local description="$1"
  shift
  TOTAL=$((TOTAL + 1))
  if "$@" >/dev/null 2>&1; then
    echo "  PASS: $description"
    PASS=$((PASS + 1))
  else
    echo "  FAIL: $description"
    FAIL=$((FAIL + 1))
  fi
}

echo "============================================"
echo " Validating Question 2: CronJob"
echo "============================================"

jp() {
  kubectl get cronjob backup-job -n default -o jsonpath="$1" 2>/dev/null
}
export -f jp

check "CronJob 'backup-job' exists in namespace 'default'" \
  kubectl get cronjob backup-job -n default

check "schedule is */30 * * * *" \
  bash -c '[[ "$(jp "{.spec.schedule}" | xargs)" == "*/30 * * * *" ]]'

check "image is busybox:latest" \
  bash -c '[[ "$(jp "{.spec.jobTemplate.spec.template.spec.containers[0].image}")" == "busybox:latest" ]]'

check "the container runs echo \"Backup completed\"" \
  bash -c 'CMD="$(jp "{.spec.jobTemplate.spec.template.spec.containers[0].command} {.spec.jobTemplate.spec.template.spec.containers[0].args}")"; [[ "$CMD" == *echo* && "$CMD" == *"Backup completed"* ]]'

check "successfulJobsHistoryLimit is 3" \
  bash -c '[[ "$(jp "{.spec.successfulJobsHistoryLimit}")" == "3" ]]'

check "failedJobsHistoryLimit is 2" \
  bash -c '[[ "$(jp "{.spec.failedJobsHistoryLimit}")" == "2" ]]'

check "activeDeadlineSeconds is 300 (on the Job spec)" \
  bash -c '[[ "$(jp "{.spec.jobTemplate.spec.activeDeadlineSeconds}")" == "300" ]]'

check "restartPolicy is Never" \
  bash -c '[[ "$(jp "{.spec.jobTemplate.spec.template.spec.restartPolicy}")" == "Never" ]]'

# Runtime check: a Job created from the CronJob prints the message
TEST_JOB="backup-validate-$RANDOM"
check "a Job created from the CronJob prints 'Backup completed'" \
  bash -c "kubectl create job $TEST_JOB --from=cronjob/backup-job -n default && \
           kubectl wait --for=condition=Complete job/$TEST_JOB -n default --timeout=90s && \
           kubectl logs job/$TEST_JOB -n default | grep -q 'Backup completed'"
kubectl delete job "$TEST_JOB" -n default --ignore-not-found >/dev/null 2>&1

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
exit $FAIL
