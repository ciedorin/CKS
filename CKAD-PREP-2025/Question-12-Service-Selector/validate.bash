#!/bin/bash
# Validation script for Question 12 - Fix a Service selector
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
echo " Validating Question 12: Service selector"
echo "============================================"

HELPER="$(mktemp)"
cat > "$HELPER" <<'PY'
import json, subprocess, sys

def get(*args):
    r = subprocess.run(["kubectl", "get", *args, "-n", "ckad-svc", "-o", "json"],
                       capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(1)
    return json.loads(r.stdout)

svc = get("service", "web-svc")
deploy = get("deployment", "web-app")
selector = svc["spec"].get("selector") or {}
labels = deploy["spec"]["template"]["metadata"].get("labels") or {}

# every key of the Service selector must be on the web-app pods
ok = bool(selector) and all(labels.get(k) == v for k, v in selector.items())
sys.exit(0 if ok else 1)
PY

check "Service 'web-svc' still exists in namespace 'ckad-svc'" \
  kubectl get service web-svc -n ckad-svc

check "the selector no longer contains app=wrongapp" \
  bash -c '[[ "$(kubectl get svc web-svc -n ckad-svc -o jsonpath="{.spec.selector.app}")" != "wrongapp" ]]'

check "the selector matches the labels of the web-app pods" \
  python3 "$HELPER"

check "Deployment 'web-app' is ready" \
  kubectl rollout status deployment/web-app -n ckad-svc --timeout=60s

check "web-svc has one endpoint per ready web-app pod" \
  bash -c 'EP=$(kubectl get endpoints web-svc -n ckad-svc -o jsonpath="{range .subsets[*].addresses[*]}{.ip}{\"\n\"}{end}" | grep -c .); \
           R=$(kubectl get deploy web-app -n ckad-svc -o jsonpath="{.status.readyReplicas}"); \
           [[ "$EP" -ge 1 && "$EP" == "$R" ]]'

check "the endpoints are exactly the web-app pod IPs" \
  bash -c 'EP=$(kubectl get endpoints web-svc -n ckad-svc -o jsonpath="{range .subsets[*].addresses[*]}{.ip}{\"\n\"}{end}" | sort); \
           PODS=$(kubectl get pods -n ckad-svc -l app=webapp,tier=frontend --field-selector=status.phase=Running -o jsonpath="{range .items[*]}{.status.podIP}{\"\n\"}{end}" | sort); \
           [[ -n "$EP" && "$EP" == "$PODS" ]]'

rm -f "$HELPER"

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
exit $FAIL
