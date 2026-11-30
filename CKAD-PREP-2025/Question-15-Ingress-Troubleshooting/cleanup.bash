#!/bin/bash
# Cleanup script for Question 15 - Ingress troubleshooting
# (the ingress-nginx controller is left installed)
set -uo pipefail
echo "Cleaning up Question 15: Ingress troubleshooting..."

kubectl delete namespace ckad-content --ignore-not-found
rm -rf /root/content-app

echo "[OK] Question 15 cleanup complete"
