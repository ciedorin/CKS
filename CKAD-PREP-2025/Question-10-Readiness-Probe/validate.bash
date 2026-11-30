#!/bin/bash
# Validation script for Question 10 - Readiness probe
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
echo " Validating Question 10: Readiness probe"
echo "============================================"

probe() {
  kubectl get deployment api-deploy -n default \
    -o jsonpath="{.spec.template.spec.containers[0].readinessProbe$1}" 2>/dev/null
}
export -f probe

check "Deployment 'api-deploy' exists in namespace 'default'" \
  kubectl get deployment api-deploy -n default

check "the container has a readinessProbe" \
  bash -c '[[ -n "$(probe "")" ]]'

check "the readinessProbe uses httpGet on path /ready" \
  bash -c '[[ "$(probe ".httpGet.path")" == "/ready" ]]'

check "the readinessProbe uses port 8080" \
  bash -c '[[ "$(probe ".httpGet.port")" == "8080" ]]'

check "initialDelaySeconds is 5" \
  bash -c '[[ "$(probe ".initialDelaySeconds")" == "5" ]]'

check "periodSeconds is 10" \
  bash -c '[[ "$(probe ".periodSeconds")" == "10" ]]'

check "the Deployment rolled out successfully" \
  kubectl rollout status deployment/api-deploy -n default --timeout=120s

check "all replicas are Ready" \
  bash -c 'R=$(kubectl get deploy api-deploy -n default -o jsonpath="{.spec.replicas}"); \
           A=$(kubectl get deploy api-deploy -n default -o jsonpath="{.status.readyReplicas}"); \
           [[ -n "$A" && "$A" == "$R" ]]'

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
exit $FAIL
