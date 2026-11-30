#!/bin/bash
# Cleanup script for Question 17 - Deployment with an env var and an exposed port
set -uo pipefail
echo "Cleaning up Question 17: Deployment + Service..."

kubectl delete namespace ckad --ignore-not-found

echo "[OK] Question 17 cleanup complete"
