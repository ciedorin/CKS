#!/bin/bash
# Validation script for Question 17 - Deployment with an env var and an exposed port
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
echo " Validating Question 17: Deployment + Service"
echo "============================================"

NS=ckad

HELPER="$(mktemp)"
cat > "$HELPER" <<'PY'
import json, subprocess, sys

NS = "ckad"
what = sys.argv[1]

def get(*args):
    r = subprocess.run(["kubectl", "get", *args, "-n", NS, "-o", "json"],
                       capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(1)
    return json.loads(r.stdout)

deploy = get("deployment", "expose")
pod = deploy["spec"]["template"]
containers = pod["spec"].get("containers") or []

if what == "single-container":
    sys.exit(0 if len(containers) == 1 else 1)

c = containers[0] if containers else {}

if what == "image":
    sys.exit(0 if c.get("image") == "ifccncf/nginx:1.13.7" else 1)

if what == "env":
    env = {e.get("name"): e.get("value") for e in c.get("env") or []}
    sys.exit(0 if env.get("NGINX_PORT") == "8001" else 1)

if what == "container-port":
    ports = [p.get("containerPort") for p in c.get("ports") or []]
    sys.exit(0 if 8001 in ports else 1)

if what == "service":
    svc = get("service", "expose")
    selector = svc["spec"].get("selector") or {}
    labels = pod["metadata"].get("labels") or {}
    if not selector or any(labels.get(k) != v for k, v in selector.items()):
        sys.exit(1)
    # targetPort may be the number 8001 or the name of the container port 8001
    accepted = {"8001"} | {str(cp["name"]) for cp in c.get("ports") or []
                           if cp.get("containerPort") == 8001 and cp.get("name")}
    for p in svc["spec"].get("ports") or []:
        target = str(p.get("targetPort", p.get("port")))
        if p.get("port") == 8001 and target in accepted:
            sys.exit(0)
    sys.exit(1)

sys.exit(1)
PY

check "Deployment 'expose' exists in namespace '$NS'" \
  kubectl get deployment expose -n "$NS"

check "the Deployment has 6 replicas" \
  bash -c "[[ \"\$(kubectl get deploy expose -n $NS -o jsonpath='{.spec.replicas}')\" == '6' ]]"

check "the Pod template has a single container" \
  python3 "$HELPER" single-container

check "the container uses the image ifccncf/nginx:1.13.7" \
  python3 "$HELPER" image

check "the container has env NGINX_PORT=8001" \
  python3 "$HELPER" env

check "the container declares containerPort 8001" \
  python3 "$HELPER" container-port

check "Service 'expose' exists in namespace '$NS'" \
  kubectl get service expose -n "$NS"

check "Service 'expose' selects the Deployment's Pods on port 8001 -> 8001" \
  python3 "$HELPER" service

rm -f "$HELPER"

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
exit $FAIL
