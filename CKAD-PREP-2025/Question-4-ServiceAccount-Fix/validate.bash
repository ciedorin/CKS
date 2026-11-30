#!/bin/bash
# Validation script for Question 4 - Pick the right ServiceAccount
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
echo " Validating Question 4: ServiceAccount fix"
echo "============================================"

NS=monitoring

HELPER="$(mktemp)"
cat > "$HELPER" <<'PY'
import json, subprocess, sys

what = sys.argv[1]

def get(*args):
    r = subprocess.run(["kubectl", "get", *args, "-n", "monitoring", "-o", "json"],
                       capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(1)
    return json.loads(r.stdout)

def norm_rules(rules):
    return sorted(json.dumps({k: sorted(v) for k, v in r.items() if isinstance(v, list)}, sort_keys=True)
                  for r in rules or [])

ROLES = {
    "metrics-reader": [{"apiGroups": [""], "resources": ["pods", "pods/metrics"], "verbs": ["get", "list"]}],
    "full-access":    [{"apiGroups": ["*"], "resources": ["*"], "verbs": ["*"]}],
    "view-only":      [{"apiGroups": [""], "resources": ["pods", "services"], "verbs": ["get", "list"]}],
}
BINDINGS = {"monitor-binding": ("metrics-reader", "monitor-sa"),
            "admin-binding":   ("full-access", "admin-sa")}

if what == "roles":
    for name, rules in ROLES.items():
        if norm_rules(get("role", name).get("rules")) != norm_rules(rules):
            sys.exit(1)
    sys.exit(0)

if what == "bindings":
    items = get("rolebindings")["items"]
    if sorted(i["metadata"]["name"] for i in items) != sorted(BINDINGS):
        sys.exit(1)                       # one was added or removed
    for rb in items:
        role, sa = BINDINGS[rb["metadata"]["name"]]
        subjects = [(s.get("kind"), s.get("name")) for s in rb.get("subjects") or []]
        if rb["roleRef"]["name"] != role or subjects != [("ServiceAccount", sa)]:
            sys.exit(1)
    sys.exit(0)

sys.exit(1)
PY

sa_of_pod() {
  kubectl get pod metrics-pod -n monitoring -o jsonpath='{.spec.serviceAccountName}' 2>/dev/null
}
export -f sa_of_pod

check "Pod 'metrics-pod' exists in namespace '$NS'" \
  kubectl get pod metrics-pod -n "$NS"

check "metrics-pod no longer uses wrong-sa" \
  bash -c '[[ "$(sa_of_pod)" != "wrong-sa" ]]'

check "metrics-pod uses the least privilege ServiceAccount monitor-sa (not admin-sa)" \
  bash -c '[[ "$(sa_of_pod)" == "monitor-sa" ]]'

check "metrics-pod still runs the original image curlimages/curl:8.10.1" \
  bash -c '[[ "$(kubectl get pod metrics-pod -n monitoring -o jsonpath="{.spec.containers[0].image}")" == "curlimages/curl:8.10.1" ]]'

check "the Roles metrics-reader, full-access and view-only are unchanged" \
  python3 "$HELPER" roles

check "the RoleBindings are unchanged (none added, removed or edited)" \
  python3 "$HELPER" bindings

check "metrics-pod is Running" \
  kubectl wait --for=condition=Ready pod/metrics-pod -n "$NS" --timeout=60s

check "metrics-pod no longer logs authorization errors" \
  bash -c 'for i in 1 2 3 4 5 6; do kubectl logs metrics-pod -n monitoring --tail=1 | grep -q "OK: listed pods" && exit 0; sleep 5; done; exit 1'

rm -f "$HELPER"

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
exit $FAIL
