#!/bin/bash
# Validation script for Question 8 - Fix a broken Deployment manifest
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
echo " Validating Question 8: Broken Deployment"
echo "============================================"

FILE=/root/broken-deploy.yaml
NS=ckad-tutorial

check "$FILE still exists" \
  test -f "$FILE"

check "$FILE uses apiVersion: apps/v1" \
  grep -Eq '^apiVersion:[[:space:]]*"?apps/v1"?[[:space:]]*$' "$FILE"

check "$FILE passes kubectl apply --dry-run=server" \
  kubectl apply --dry-run=server -f "$FILE"

check "Deployment 'workshop-web' exists in namespace '$NS'" \
  kubectl get deployment workshop-web -n "$NS"

check "the Deployment selector is app=workshop-web" \
  bash -c "[[ \"\$(kubectl get deploy workshop-web -n $NS -o jsonpath='{.spec.selector.matchLabels.app}')\" == 'workshop-web' ]]"

check "the Deployment wants 2 replicas" \
  bash -c "[[ \"\$(kubectl get deploy workshop-web -n $NS -o jsonpath='{.spec.replicas}')\" == '2' ]]"

check "the Deployment rolled out with 2 available replicas" \
  bash -c "kubectl rollout status deployment/workshop-web -n $NS --timeout=120s && \
           [[ \"\$(kubectl get deploy workshop-web -n $NS -o jsonpath='{.status.availableReplicas}')\" == '2' ]]"

check "2 running Pods are selected by app=workshop-web" \
  bash -c "[[ \$(kubectl get pods -n $NS -l app=workshop-web --field-selector=status.phase=Running --no-headers | wc -l) -eq 2 ]]"

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
exit $FAIL
