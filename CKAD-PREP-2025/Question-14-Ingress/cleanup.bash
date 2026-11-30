#!/bin/bash
# Cleanup script for Question 14 - Ingress
# (the ingress-nginx controller is left installed: question 15 uses it too)
set -uo pipefail
echo "Cleaning up Question 14: Ingress..."

kubectl delete namespace ckad-web --ignore-not-found

echo "[OK] Question 14 cleanup complete"
