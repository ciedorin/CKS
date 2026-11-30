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

def ingress_from(role):
    return [{"from": [{"podSelector": {"matchLabels": {"role": role}}}],
             "ports": [{"protocol": "TCP", "port": 80}]}]

EXPECTED = {
    "database-policy": {"podSelector": {"matchLabels": {"role": "database"}},
                        "policyTypes": ["Ingress"], "ingress": ingress_from("backend")},
    "backend-policy":  {"podSelector": {"matchLabels": {"role": "backend"}},
                        "policyTypes": ["Ingress"], "ingress": ingress_from("frontend")},
    "frontend-policy": {"podSelector": {"matchLabels": {"role": "frontend"}},
                        "policyTypes": ["Egress"],
                        "egress": [{"to": [{"podSelector": {"matchLabels": {"role": "backend"}}}],
                                    "ports": [{"protocol": "TCP", "port": 80}]},
                                   {"ports": [{"protocol": "UDP", "port": 53},
                                              {"protocol": "TCP", "port": 53}]}]},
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
export -f pod_ip can_reach

check "the three NetworkPolicies exist and are unchanged (none added or removed)" \
  python3 "$HELPER"

for pair in frontend:frontend backend:backend database:database; do
  pod="${pair%%:*}"; role="${pair##*:}"
  check "Pod '$pod' exists and is labelled role=$role" \
    bash -c "[[ \"\$(kubectl get pod $pod -n $NS -o jsonpath='{.metadata.labels.role}')\" == '$role' ]]"
  check "role=$role selects exactly the Pod '$pod'" \
    bash -c "[[ \"\$(kubectl get pods -n $NS -l role=$role -o jsonpath='{.items[*].metadata.name}')\" == '$pod' ]]"
done

check "all three Pods are Running" \
  kubectl wait --for=condition=Ready pod/frontend pod/backend pod/database -n "$NS" --timeout=60s

check "frontend can reach backend" \
  bash -c 'can_reach frontend backend'

check "backend can reach database" \
  bash -c 'can_reach backend database'

check "frontend can NOT reach database directly" \
  bash -c '[[ -n "$(pod_ip database)" ]] && ! can_reach frontend database'

check "database can NOT reach backend (backend only accepts frontend)" \
  bash -c '[[ -n "$(pod_ip backend)" ]] && ! can_reach database backend'

rm -f "$HELPER"

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
echo "(The 'can NOT reach' checks need a CNI that enforces NetworkPolicies.)"
exit $FAIL
