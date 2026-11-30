#!/bin/bash
# Cleanup script for Question 1 - Secret from hard-coded env vars
set -uo pipefail
echo "Cleaning up Question 1: Secret from env vars..."

kubectl delete deployment api-server -n default --ignore-not-found
kubectl delete secret db-credentials -n default --ignore-not-found

echo "[OK] Question 1 cleanup complete"
