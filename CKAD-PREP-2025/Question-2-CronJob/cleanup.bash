#!/bin/bash
# Cleanup script for Question 2 - CronJob
set -uo pipefail
echo "Cleaning up Question 2: CronJob..."

kubectl delete cronjob backup-job -n default --ignore-not-found
kubectl delete job backup-test -n default --ignore-not-found

echo "[OK] Question 2 cleanup complete"
