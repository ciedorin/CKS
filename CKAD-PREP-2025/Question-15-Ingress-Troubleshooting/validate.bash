#!/bin/bash
# Validation script for Question 15 - Ingress troubleshooting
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
echo " Validating Question 15: Ingress troubleshooting"
echo "============================================"

NS=ckad-content

HELPER="$(mktemp)"
cat > "$HELPER" <<'PY'
import json, subprocess, sys

what = sys.argv[1]

def get(*args):
    r = subprocess.run(["kubectl", "get", *args, "-n", "ckad-content", "-o", "json"],
                       capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(1)
    return json.loads(r.stdout)

if what == "service-unchanged":
    spec = get("service", "content-app")["spec"]
    ports = [(p.get("name"), p.get("port"), str(p.get("targetPort"))) for p in spec.get("ports") or []]
    ok = spec.get("selector") == {"app": "content-app"} and ports == [("http", 8080, "8080")]
    sys.exit(0 if ok else 1)

ing = get("ingress", "content-app-ingress")["spec"]
paths = [p for r in ing.get("rules") or [] if r.get("host") == "content.ckad.local"
         for p in (r.get("http") or {}).get("paths") or []]

if what == "route":
    sys.exit(0 if any(p.get("path") == "/content" and p.get("pathType") == "Prefix" for p in paths) else 1)

backends = [((p.get("backend") or {}).get("service") or {}) for p in paths if p.get("path") == "/content"]

if what == "service-name":
    sys.exit(0 if backends and all(b.get("name") == "content-app" for b in backends) else 1)

if what == "service-port":
    def ok(b):
        port = b.get("port") or {}
        return port.get("number") == 8080 or port.get("name") == "http"
    sys.exit(0 if backends and all(ok(b) for b in backends) else 1)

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

check "Ingress 'content-app-ingress' still exists in namespace '$NS'" \
  kubectl get ingress content-app-ingress -n "$NS"

check "the route content.ckad.local /content (Prefix) is kept" \
  python3 "$HELPER" route

check "the backend is the Service content-app" \
  python3 "$HELPER" service-name

check "the backend uses a port the Service really has (8080 or name http)" \
  python3 "$HELPER" service-port

check "the Service content-app was not changed (port http 8080 -> 8080)" \
  python3 "$HELPER" service-unchanged

check "Deployment content-app is ready" \
  kubectl rollout status deployment/content-app -n "$NS" --timeout=60s

check "http://content.ckad.local/content returns 200 through the ingress controller" \
  bash -c 'for i in 1 2 3 4 5 6; do [[ "$(ingress_code content.ckad.local /content)" == "200" ]] && exit 0; sleep 5; done; exit 1'

rm -f "$HELPER"

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
exit $FAIL
