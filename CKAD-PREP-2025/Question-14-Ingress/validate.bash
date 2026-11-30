#!/bin/bash
# Validation script for Question 14 - Ingress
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
echo " Validating Question 14: Ingress"
echo "============================================"

NS=ckad-web

HELPER="$(mktemp)"
cat > "$HELPER" <<'PY'
import json, subprocess, sys

what = sys.argv[1]
r = subprocess.run(["kubectl", "get", "ingress.v1.networking.k8s.io", "web-app-ingress",
                    "-n", "ckad-web", "-o", "json"], capture_output=True, text=True)
if r.returncode != 0:
    sys.exit(1)
rules = json.loads(r.stdout)["spec"].get("rules") or []

def paths(host_filter=True):
    for rule in rules:
        if host_filter and rule.get("host") != "external.ckad.local":
            continue
        for p in (rule.get("http") or {}).get("paths") or []:
            yield p

if what == "host":
    sys.exit(0 if any(r.get("host") == "external.ckad.local" for r in rules) else 1)

if what == "path":
    sys.exit(0 if any(p.get("path") == "/" and p.get("pathType") == "Prefix" for p in paths()) else 1)

if what == "backend":
    for p in paths():
        svc = (p.get("backend") or {}).get("service") or {}
        if p.get("path") == "/" and svc.get("name") == "web-app" and (svc.get("port") or {}).get("number") == 80:
            sys.exit(0)
    sys.exit(1)

sys.exit(1)
PY

ingress_code() {
  local np ip
  np=$(kubectl get svc -n ingress-nginx ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.port==80)].nodePort}' 2>/dev/null)
  ip=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
  [[ -n "$np" ]] || return 1
  curl -s -m 5 -o /dev/null -w '%{http_code}' -H "Host: $1" "http://$ip:$np$2"
}
export -f ingress_code

check "Ingress 'web-app-ingress' exists in namespace '$NS' (networking.k8s.io/v1)" \
  kubectl get ingress.v1.networking.k8s.io web-app-ingress -n "$NS"

check "the Ingress uses the host external.ckad.local" \
  python3 "$HELPER" host

check "the Ingress has path / with pathType Prefix" \
  python3 "$HELPER" path

check "path / goes to Service web-app on port 80" \
  python3 "$HELPER" backend

check "Deployment and Service web-app still exist" \
  bash -c "kubectl get deployment web-app -n $NS && kubectl get service web-app -n $NS"

check "http://external.ckad.local/ returns 200 through the ingress controller" \
  bash -c 'for i in 1 2 3 4 5 6; do [[ "$(ingress_code external.ckad.local /)" == "200" ]] && exit 0; sleep 5; done; exit 1'

check "a deeper path (/index.html) also reaches web-app (Prefix match)" \
  bash -c '[[ "$(ingress_code external.ckad.local /index.html)" == "200" ]]'

rm -f "$HELPER"

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
exit $FAIL
