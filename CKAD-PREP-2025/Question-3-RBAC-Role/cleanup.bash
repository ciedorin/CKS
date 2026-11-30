#!/bin/bash
# Cleanup script for Question 3 - RBAC for a log collector
set -uo pipefail
echo "Cleaning up Question 3: RBAC..."

kubectl delete namespace audit --ignore-not-found

echo "[OK] Question 3 cleanup complete"
