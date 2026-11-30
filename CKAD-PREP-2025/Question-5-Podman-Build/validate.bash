#!/bin/bash
# Validation script for Question 5 - Build and save an image with Podman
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
echo " Validating Question 5: Podman build & save"
echo "============================================"

TAR=/root/my-app.tar

check "podman is installed" \
  command -v podman

check "image my-app:1.0 exists in podman's local storage" \
  podman image exists my-app:1.0

check "the image was built from /root/app-source (contains /www/index.html)" \
  bash -c 'podman run --rm my-app:1.0 cat /www/index.html | grep -q "my-app 1.0"'

check "$TAR exists and is not empty" \
  test -s "$TAR"

check "$TAR is a valid tar archive" \
  tar -tf "$TAR"

# docker-archive (default) stores the tag in manifest.json,
# oci-archive stores it in index.json
check "$TAR contains the image tagged my-app:1.0" \
  bash -c "{ tar -xOf $TAR manifest.json 2>/dev/null; tar -xOf $TAR index.json 2>/dev/null; } | grep -q 'my-app:1.0\|\"1.0\"'"

echo ""
echo "Results: $PASS/$TOTAL passed, $FAIL failed"
[[ $FAIL -eq 0 ]] && echo "All checks passed!" || echo "Some checks failed."
exit $FAIL
