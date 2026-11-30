#!/bin/bash
# Cleanup script for Question 9 - Rolling update and rollback
set -uo pipefail
echo "Cleaning up Question 9: Update and rollback..."

kubectl delete deployment app-v1 -n default --ignore-not-found

echo "[OK] Question 9 cleanup complete"
