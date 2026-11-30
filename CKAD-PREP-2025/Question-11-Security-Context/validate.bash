#!/bin/bash
# Validation script for Question 11 - Security contexts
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
echo " Validating Question 11: Security contexts"
echo "============================================"

jp() {
  kubectl get deployment secure-app -n default -o jsonpath="$1" 2>/dev/null
}
export -f jp

check "Deployment 'secure-app' exists in namespace 'default'" \
  kubectl get deployment secure-app -n default

check "Pod-level securityContext.runAsUser is 1000" \
  bash -c '[[ "$(jp "{.spec.template.spec.securityContext.runAsUser}")" == "1000" ]]'

check "container 'app' still exists" \
  bash -c '[[ "$(jp "{.spec.template.spec.containers[*].name}")" == *app* ]]'

check "container 'app' adds the capability NET_ADMIN" \
  bash -c 'jp "{.spec.template.spec.containers[?(@.name==\"app\")].securityContext.capabilities.add}" | grep -Eq "\"?(CAP_)?NET_ADMIN\"?"'

check "the Deployment rolled out successfully" \
  kubectl rollout status deployment/secure-app -n default --timeout=120s

check "the running container runs as UID 1000" \
  bash -c '[[ "$(kubectl exec -n default deploy/secure-app -c app -- id -u)" == "1000" ]]'

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
exit $FAIL
