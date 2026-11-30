#!/bin/bash
# Cleanup script for Question 12 - Fix a Service selector
set -uo pipefail
echo "Cleaning up Question 12: Service selector..."

kubectl delete deployment web-app -n ckad-svc --ignore-not-found
kubectl delete service web-svc -n ckad-svc --ignore-not-found
kubectl delete namespace ckad-svc --ignore-not-found

echo "[OK] Question 12 cleanup complete"
