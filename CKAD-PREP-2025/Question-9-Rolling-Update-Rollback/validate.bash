#!/bin/bash
# Validation script for Question 9 - Rolling update and rollback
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
echo " Validating Question 9: Update and rollback"
echo "============================================"

# image of every ReplicaSet owned by app-v1, one per line
rs_images() {
  kubectl get rs -n default -o jsonpath='{range .items[?(@.metadata.ownerReferences[0].name=="app-v1")]}{.spec.template.spec.containers[0].image}{"\n"}{end}'
}
export -f rs_images

check "Deployment 'app-v1' exists in namespace 'default'" \
  kubectl get deployment app-v1 -n default

check "the update to nginx:1.25 was rolled out (a ReplicaSet with nginx:1.25 exists)" \
  bash -c 'rs_images | grep -qx "nginx:1.25"'

check "a rollback happened (Deployment revision is 3 or higher)" \
  bash -c 'REV=$(kubectl get deploy app-v1 -n default -o jsonpath="{.metadata.annotations.deployment\.kubernetes\.io/revision}"); [[ -n "$REV" && "$REV" -ge 3 ]]'

check "the Deployment image is back to nginx:1.20" \
  bash -c '[[ "$(kubectl get deploy app-v1 -n default -o jsonpath="{.spec.template.spec.containers[0].image}")" == "nginx:1.20" ]]'

check "the rollback rollout is complete" \
  kubectl rollout status deployment/app-v1 -n default --timeout=120s

check "all running pods use nginx:1.20" \
  bash -c 'IMGS=$(kubectl get pods -n default -l app=app-v1 --field-selector=status.phase=Running -o jsonpath="{range .items[*]}{.spec.containers[0].image}{\"\n\"}{end}" | sort -u); [[ "$IMGS" == "nginx:1.20" ]]'

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
exit $FAIL
