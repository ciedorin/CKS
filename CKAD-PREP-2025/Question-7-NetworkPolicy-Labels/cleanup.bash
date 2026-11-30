#!/bin/bash
# Cleanup script for Question 7 - NetworkPolicies and Pod labels
set -uo pipefail
echo "Cleaning up Question 7: NetworkPolicy labels..."

kubectl delete namespace network-demo --ignore-not-found

echo "[OK] Question 7 cleanup complete"
