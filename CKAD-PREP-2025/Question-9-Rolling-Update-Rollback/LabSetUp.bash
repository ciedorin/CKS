#!/bin/bash
set -e

echo "Preparing Question 9: rolling update and rollback"

# Recreate so the revision history starts at 1
kubectl delete deployment app-v1 -n default --ignore-not-found --wait=true

echo "Creating Deployment app-v1 with image nginx:1.20..."
kubectl apply -n default -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app-v1
  namespace: default
  labels:
    app: app-v1
spec:
  replicas: 3
  selector:
    matchLabels:
      app: app-v1
  template:
    metadata:
      labels:
        app: app-v1
    spec:
      containers:
      - name: nginx
        image: nginx:1.20
        ports:
        - containerPort: 80
YAML

kubectl rollout status deployment/app-v1 -n default --timeout=180s || true

echo ""
echo "[OK] Question 9 lab setup complete."
echo "   - Deployment: app-v1 (image nginx:1.20, revision 1)"
