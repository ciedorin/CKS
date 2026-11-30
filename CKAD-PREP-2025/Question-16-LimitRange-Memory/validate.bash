#!/bin/bash
# Validation script for Question 16 - Memory limits vs. a namespace LimitRange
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
echo " Validating Question 16: LimitRange memory"
echo "============================================"

NS=ckad-db

HELPER="$(mktemp)"
cat > "$HELPER" <<'PY'
import json, re, subprocess, sys

NS = "ckad-db"
what = sys.argv[1]

UNITS = {"": 1, "k": 10**3, "M": 10**6, "G": 10**9, "T": 10**12,
         "Ki": 2**10, "Mi": 2**20, "Gi": 2**30, "Ti": 2**40}

def to_bytes(q):
    m = re.fullmatch(r"([0-9.]+)([A-Za-z]*)", str(q).strip())
    if not m or m.group(2) not in UNITS:
        return None
    return float(m.group(1)) * UNITS[m.group(2)]

def get(*args):
    r = subprocess.run(["kubectl", "get", *args, "-n", NS, "-o", "json"],
                       capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(1)
    return json.loads(r.stdout)

def max_memory():
    values = []
    for lr in get("limitrange")["items"]:
        for item in lr["spec"].get("limits") or []:
            if item.get("type") == "Container" and "memory" in (item.get("max") or {}):
                values.append(to_bytes(item["max"]["memory"]))
    return min(v for v in values if v) if values else None

res = get("deployment", "nosql")["spec"]["template"]["spec"]["containers"][0].get("resources") or {}

if what == "request":
    sys.exit(0 if to_bytes((res.get("requests") or {}).get("memory", "x")) == 128 * 2**20 else 1)

if what == "limit":
    mx = max_memory()
    lim = to_bytes((res.get("limits") or {}).get("memory", "x"))
    sys.exit(0 if mx and lim and abs(lim - mx / 2) < 1 else 1)

sys.exit(1)
PY

check "Deployment 'nosql' still exists in namespace '$NS'" \
  kubectl get deployment nosql -n "$NS"

check "the LimitRange in '$NS' was not removed" \
  bash -c "[[ \$(kubectl get limitrange -n $NS --no-headers | wc -l) -ge 1 ]]"

check "the LimitRange maximum is still 512Mi (not loosened)" \
  bash -c "[[ \"\$(kubectl get limitrange mem-limit-range -n $NS -o jsonpath='{.spec.limits[0].max.memory}')\" == '512Mi' ]]"

check "the container requests 128Mi of memory" \
  python3 "$HELPER" request

check "the container memory limit is half of the LimitRange maximum (256Mi)" \
  python3 "$HELPER" limit

check "Deployment 'nosql' rolled out successfully" \
  kubectl rollout status deployment/nosql -n "$NS" --timeout=120s

check "a nosql Pod is Running and Ready" \
  kubectl wait --for=condition=Ready pod -l app=nosql -n "$NS" --timeout=60s

rm -f "$HELPER"

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
exit $FAIL
