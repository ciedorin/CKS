#!/bin/bash
# Validation script for Question 3 - RBAC for a log collector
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
echo " Validating Question 3: RBAC"
echo "============================================"

NS=audit
SA_USER=system:serviceaccount:audit:log-sa

HELPER="$(mktemp)"
cat > "$HELPER" <<'PY'
import json, subprocess, sys

what = sys.argv[1]

def get(*args):
    r = subprocess.run(["kubectl", "get", *args, "-n", "audit", "-o", "json"],
                       capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(1)
    return json.loads(r.stdout)

if what in ("role-rules", "role-no-wildcard"):
    rules = get("role", "log-role").get("rules") or []
    if what == "role-rules":
        for r in rules:
            if "" in (r.get("apiGroups") or []) and "pods" in (r.get("resources") or []):
                if {"get", "list", "watch"} <= set(r.get("verbs") or []):
                    sys.exit(0)
        sys.exit(1)
    for r in rules:
        if "*" in (r.get("verbs") or []) or "*" in (r.get("resources") or []) or "*" in (r.get("apiGroups") or []):
            sys.exit(1)
    sys.exit(0)

if what == "binding":
    rb = get("rolebinding", "log-rb")
    ref = rb.get("roleRef") or {}
    if ref.get("kind") != "Role" or ref.get("name") != "log-role":
        sys.exit(1)
    for s in rb.get("subjects") or []:
        if s.get("kind") == "ServiceAccount" and s.get("name") == "log-sa" \
                and s.get("namespace", "audit") == "audit":
            sys.exit(0)
    sys.exit(1)

sys.exit(1)
PY

check "ServiceAccount 'log-sa' exists in namespace '$NS'" \
  kubectl get serviceaccount log-sa -n "$NS"

check "Role 'log-role' exists in namespace '$NS'" \
  kubectl get role log-role -n "$NS"

check "log-role grants get, list and watch on pods" \
  python3 "$HELPER" role-rules

check "log-role does not use wildcards (least privilege)" \
  python3 "$HELPER" role-no-wildcard

check "RoleBinding 'log-rb' binds Role log-role to ServiceAccount log-sa" \
  python3 "$HELPER" binding

check "log-sa can list pods in '$NS'" \
  bash -c "[[ \"\$(kubectl auth can-i list pods -n $NS --as=$SA_USER)\" == yes ]]"

check "log-sa can get and watch pods in '$NS'" \
  bash -c "[[ \"\$(kubectl auth can-i get pods -n $NS --as=$SA_USER)\" == yes && \"\$(kubectl auth can-i watch pods -n $NS --as=$SA_USER)\" == yes ]]"

check "Pod 'log-collector' uses serviceAccountName log-sa" \
  bash -c "[[ \"\$(kubectl get pod log-collector -n $NS -o jsonpath='{.spec.serviceAccountName}')\" == log-sa ]]"

check "Pod 'log-collector' is Running" \
  kubectl wait --for=condition=Ready pod/log-collector -n "$NS" --timeout=60s

check "log-collector now lists pods without Forbidden errors" \
  bash -c "for i in 1 2 3 4 5 6; do kubectl logs log-collector -n $NS --tail=1 | grep -q 'OK: listed pods' && exit 0; sleep 5; done; exit 1"

rm -f "$HELPER"

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
exit $FAIL
