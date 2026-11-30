#!/bin/bash
set -e

echo "Preparing Question 17: Deployment with env var and exposed port"

kubectl delete namespace ckad --ignore-not-found --wait=true
kubectl create namespace ckad

echo ""
echo "[OK] Question 17 lab setup complete."
echo "   - Namespace: ckad (empty)"
