#!/bin/bash
# Validation script for Question 6 - Manual canary deployment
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
echo " Validating Question 6: Canary deployment"
echo "============================================"

check "Deployment 'web-app' has 8 replicas" \
  bash -c '[[ "$(kubectl get deploy web-app -n default -o jsonpath="{.spec.replicas}")" == "8" ]]'

check "Deployment 'web-app-canary' exists" \
  kubectl get deployment web-app-canary -n default

check "Deployment 'web-app-canary' has 2 replicas" \
  bash -c '[[ "$(kubectl get deploy web-app-canary -n default -o jsonpath="{.spec.replicas}")" == "2" ]]'

check "web-app-canary pods are labelled app=webapp" \
  bash -c '[[ "$(kubectl get deploy web-app-canary -n default -o jsonpath="{.spec.template.metadata.labels.app}")" == "webapp" ]]'

check "web-app-canary pods are labelled version=v2" \
  bash -c '[[ "$(kubectl get deploy web-app-canary -n default -o jsonpath="{.spec.template.metadata.labels.version}")" == "v2" ]]'

check "web-app-canary uses the image nginx:1.26" \
  bash -c '[[ "$(kubectl get deploy web-app-canary -n default -o jsonpath="{.spec.template.spec.containers[0].image}")" == "nginx:1.26" ]]'

check "web-app pods are still labelled version=v1" \
  bash -c '[[ "$(kubectl get deploy web-app -n default -o jsonpath="{.spec.template.metadata.labels.version}")" == "v1" ]]'

check "Service 'web-service' still selects app=webapp (no version in the selector)" \
  bash -c '[[ "$(kubectl get svc web-service -n default -o jsonpath="{.spec.selector.app}")" == "webapp" && -z "$(kubectl get svc web-service -n default -o jsonpath="{.spec.selector.version}")" ]]'

check "both Deployments are fully rolled out" \
  bash -c 'kubectl rollout status deploy/web-app -n default --timeout=120s && kubectl rollout status deploy/web-app-canary -n default --timeout=120s'

check "8 ready pods with version=v1 and 2 with version=v2" \
  bash -c '[[ "$(kubectl get pods -n default -l app=webapp,version=v1 --field-selector=status.phase=Running --no-headers | wc -l)" -eq 8 && \
             "$(kubectl get pods -n default -l app=webapp,version=v2 --field-selector=status.phase=Running --no-headers | wc -l)" -eq 2 ]]'

check "Service 'web-service' has 10 ready endpoints (8 stable + 2 canary)" \
  bash -c '[[ "$(kubectl get endpoints web-service -n default -o jsonpath="{range .subsets[*].addresses[*]}{.ip}{\"\n\"}{end}" | grep -c .)" -eq 10 ]]'

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
exit $FAIL
