#!/bin/bash
# Validation script for Question 7 - NetworkPolicies and Pod labels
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
echo " Validating Question 7: NetworkPolicy labels"
echo "============================================"

NS=network-demo

HELPER="$(mktemp)"
cat > "$HELPER" <<'PY'
import json, subprocess, sys

def both_ways(key):
    sel = [{"podSelector": {"matchLabels": {key: "true"}}}]
    return {"policyTypes": ["Ingress", "Egress"],
            "ingress": [{"from": sel}], "egress": [{"to": sel}]}

EXPECTED = {
    "deny-all":     {"podSelector": {}, "policyTypes": ["Ingress", "Egress"]},
    "allow-all":    {"podSelector": {"matchLabels": {"allow-access": "true"}},
                     "policyTypes": ["Ingress", "Egress"],
                     "ingress": [{}], "egress": [{}]},
    "front-policy": dict(podSelector={"matchLabels": {"app": "front"}}, **both_ways("front-access")),
    "db-policy":    dict(podSelector={"matchLabels": {"app": "db"}}, **both_ways("db-access")),
}

r = subprocess.run(["kubectl", "get", "networkpolicy", "-n", "network-demo", "-o", "json"],
                   capture_output=True, text=True)
if r.returncode != 0:
    sys.exit(1)
live = {i["metadata"]["name"]: i["spec"] for i in json.loads(r.stdout)["items"]}
sys.exit(0 if live == EXPECTED else 1)
PY

pod_ip() {
  kubectl get pod "$1" -n network-demo -o jsonpath='{.status.podIP}' 2>/dev/null
}
can_reach() {
  local ip
  ip="$(pod_ip "$2")"
  [[ -n "$ip" ]] && kubectl exec -n network-demo "$1" -- wget -qO- -T 3 "http://$ip" >/dev/null 2>&1
}
# The CNI needs a few seconds to apply a policy after a label change:
# retry before deciding.
reaches_eventually() {
  local i
  for i in 1 2 3 4 5; do can_reach "$1" "$2" && return 0; sleep 2; done
  return 1
}
blocked_eventually() {
  local i
  [[ -n "$(pod_ip "$2")" ]] || return 1
  for i in 1 2 3 4 5; do can_reach "$1" "$2" || return 0; sleep 2; done
  return 1
}
labels_are() {
  [[ "$(kubectl get pod "$1" -n network-demo -o jsonpath='{.metadata.labels}')" == "$2" ]]
}
export -f pod_ip can_reach reaches_eventually blocked_eventually labels_are

check "the four NetworkPolicies exist and are unchanged (none added or removed)" \
  python3 "$HELPER"

check "Pod 'front' still has only its original label app=front" \
  labels_are front '{"app":"front"}'

check "Pod 'db' still has only its original label app=db" \
  labels_are db '{"app":"db"}'

check "Pod 'newpod' exists" \
  kubectl get pod newpod -n "$NS"

check "all three Pods are Running" \
  kubectl wait --for=condition=Ready pod/front pod/db pod/newpod -n "$NS" --timeout=60s

check "newpod can reach front" \
  bash -c 'reaches_eventually newpod front'

check "front can reach newpod" \
  bash -c 'reaches_eventually front newpod'

check "newpod can reach db" \
  bash -c 'reaches_eventually newpod db'

check "db can reach newpod" \
  bash -c 'reaches_eventually db newpod'

check "front can still NOT reach db (the policies were not bypassed)" \
  bash -c 'blocked_eventually front db'

rm -f "$HELPER"

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
echo "(The 'can NOT reach' check needs a CNI that enforces NetworkPolicies.)"
exit $FAIL
