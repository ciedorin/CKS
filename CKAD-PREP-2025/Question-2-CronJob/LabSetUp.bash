#!/bin/bash
set -e

echo "Preparing Question 2: CronJob"

# Start from a clean state: the CronJob is created by the candidate
kubectl delete cronjob backup-job -n default --ignore-not-found

echo ""
echo "[OK] Question 2 lab setup complete."
echo "   - Namespace: default"
echo "   - Nothing else to prepare: create the CronJob backup-job yourself"
