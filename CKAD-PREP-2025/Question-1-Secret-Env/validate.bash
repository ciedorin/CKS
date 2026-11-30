#!/bin/bash
# Validation script for Question 1 - Secret from hard-coded env vars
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
echo " Validating Question 1: Secret from env vars"
echo "============================================"

HELPER="$(mktemp)"
cat > "$HELPER" <<'PY'
import base64, json, subprocess, sys

EXPECTED = {"DB_USER": "admin", "DB_PASS": "Secret123!"}
var = sys.argv[1]
what = sys.argv[2]

def get(*args):
    r = subprocess.run(["kubectl", "get", *args, "-n", "default", "-o", "json"],
                       capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(1)
    return json.loads(r.stdout)

deploy = get("deployment", "api-server")
env = []
for c in deploy["spec"]["template"]["spec"].get("containers") or []:
    env += c.get("env") or []
entries = [e for e in env if e.get("name") == var]
if not entries:
    sys.exit(1)
entry = entries[-1]

if what == "no-plain-value":
    sys.exit(1 if "value" in entry else 0)

ref = (entry.get("valueFrom") or {}).get("secretKeyRef") or {}
if what == "secret-ref":
    sys.exit(0 if ref.get("name") == "db-credentials" and ref.get("key") else 1)

if what == "secret-value":
    secret = get("secret", "db-credentials")
    raw = (secret.get("data") or {}).get(ref.get("key", ""))
    if raw is None:
        sys.exit(1)
    sys.exit(0 if base64.b64decode(raw).decode() == EXPECTED[var] else 1)

sys.exit(1)
PY

check "Secret 'db-credentials' exists in namespace 'default'" \
  kubectl get secret db-credentials -n default

check "Deployment 'api-server' still exists in namespace 'default'" \
  kubectl get deployment api-server -n default

for VAR in DB_USER DB_PASS; do
  check "$VAR uses valueFrom.secretKeyRef with Secret db-credentials" \
    python3 "$HELPER" "$VAR" secret-ref
  check "$VAR is no longer hard-coded with value:" \
    python3 "$HELPER" "$VAR" no-plain-value
  check "the Secret key referenced by $VAR holds the correct value" \
    python3 "$HELPER" "$VAR" secret-value
done

check "Deployment 'api-server' rolled out successfully" \
  kubectl rollout status deployment/api-server -n default --timeout=60s

check "the running pod sees DB_USER=admin" \
  bash -c '[[ "$(kubectl exec -n default deploy/api-server -- printenv DB_USER)" == "admin" ]]'

check "the running pod sees DB_PASS=Secret123!" \
  bash -c '[[ "$(kubectl exec -n default deploy/api-server -- printenv DB_PASS)" == "Secret123!" ]]'

rm -f "$HELPER"

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
exit $FAIL
