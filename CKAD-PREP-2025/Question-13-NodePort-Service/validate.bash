#!/bin/bash
# Validation script for Question 13 - NodePort Service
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
echo " Validating Question 13: NodePort Service"
echo "============================================"

jp() {
  kubectl get service api-nodeport -n default -o jsonpath="$1" 2>/dev/null
}
export -f jp

check "Service 'api-nodeport' exists in namespace 'default'" \
  kubectl get service api-nodeport -n default

check "the Service type is NodePort" \
  bash -c '[[ "$(jp "{.spec.type}")" == "NodePort" ]]'

check "the selector is exactly app=api" \
  bash -c '[[ "$(jp "{.spec.selector}" | tr -d " ")" == "{\"app\":\"api\"}" ]]'

check "Service port is 80" \
  bash -c '[[ "$(jp "{.spec.ports[0].port}")" == "80" ]]'

check "target port is 9090" \
  bash -c '[[ "$(jp "{.spec.ports[0].targetPort}")" == "9090" ]]'

check "a nodePort was allocated" \
  bash -c '[[ -n "$(jp "{.spec.ports[0].nodePort}")" ]]'

check "the Service has endpoints (it selects the api-app Pods)" \
  bash -c '[[ -n "$(kubectl get endpoints api-nodeport -n default -o jsonpath="{.subsets[*].addresses[*].ip}")" ]]'

check "the app answers on <node-ip>:<nodePort>" \
  bash -c 'NP=$(jp "{.spec.ports[0].nodePort}"); \
           IP=$(kubectl get nodes -o jsonpath="{.items[0].status.addresses[?(@.type==\"InternalIP\")].address}"); \
           curl -s -m 5 "http://$IP:$NP/" | grep -q "api-app says hello"'

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
exit $FAIL
