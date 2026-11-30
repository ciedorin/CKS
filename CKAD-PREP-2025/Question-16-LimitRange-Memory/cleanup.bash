#!/bin/bash
# Cleanup script for Question 16 - Memory limits vs. a namespace LimitRange
set -uo pipefail
echo "Cleaning up Question 16: LimitRange memory..."

kubectl delete namespace ckad-db --ignore-not-found

echo "[OK] Question 16 cleanup complete"
