#!/bin/bash
# Cleanup script for Question 8 - Fix a broken Deployment manifest
set -uo pipefail
echo "Cleaning up Question 8: Broken Deployment..."

kubectl delete namespace ckad-tutorial --ignore-not-found
rm -f /root/broken-deploy.yaml

echo "[OK] Question 8 cleanup complete"
