#!/bin/bash
# Cleanup script for Question 6 - Manual canary deployment
set -uo pipefail
echo "Cleaning up Question 6: Canary deployment..."

kubectl delete deployment web-app web-app-canary -n default --ignore-not-found
kubectl delete service web-service -n default --ignore-not-found

echo "[OK] Question 6 cleanup complete"
