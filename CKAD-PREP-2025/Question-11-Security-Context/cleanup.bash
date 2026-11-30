#!/bin/bash
# Cleanup script for Question 11 - Security contexts
set -uo pipefail
echo "Cleaning up Question 11: Security contexts..."

kubectl delete deployment secure-app -n default --ignore-not-found

echo "[OK] Question 11 cleanup complete"
