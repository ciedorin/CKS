#!/bin/bash
# Cleanup script for Question 4 - Pick the right ServiceAccount
set -uo pipefail
echo "Cleaning up Question 4: ServiceAccount fix..."

kubectl delete namespace monitoring --ignore-not-found

echo "[OK] Question 4 cleanup complete"
