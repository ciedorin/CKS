#!/bin/bash
# Cleanup script for Question 5 - Build and save an image with Podman
set -uo pipefail
echo "Cleaning up Question 5: Podman build & save..."

if command -v podman >/dev/null 2>&1; then
  podman rmi -f localhost/my-app:1.0 >/dev/null 2>&1 || true
fi
rm -f /root/my-app.tar
rm -rf /root/app-source

echo "[OK] Question 5 cleanup complete"
