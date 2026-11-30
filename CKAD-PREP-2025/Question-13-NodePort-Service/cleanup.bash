#!/bin/bash
# Cleanup script for Question 13 - NodePort Service
set -uo pipefail
echo "Cleaning up Question 13: NodePort Service..."

kubectl delete service api-nodeport -n default --ignore-not-found
kubectl delete deployment api-app -n default --ignore-not-found

echo "[OK] Question 13 cleanup complete"
