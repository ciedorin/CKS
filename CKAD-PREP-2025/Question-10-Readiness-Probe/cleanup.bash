#!/bin/bash
# Cleanup script for Question 10 - Readiness probe
set -uo pipefail
echo "Cleaning up Question 10: Readiness probe..."

kubectl delete deployment api-deploy -n default --ignore-not-found

echo "[OK] Question 10 cleanup complete"
