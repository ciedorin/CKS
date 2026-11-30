#!/bin/bash
set -e

echo "Preparing Question 11: security contexts"

kubectl delete deployment secure-app -n default --ignore-not-found --wait=true

echo "Creating Deployment secure-app (no securityContext)..."
kubectl apply -n default -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: secure-app
  namespace: default
  labels:
    app: secure-app
spec:
  replicas: 1
  selector:
    matchLabels:
      app: secure-app
  template:
    metadata:
      labels:
        app: secure-app
    spec:
      containers:
      - name: app
        image: busybox:1.36
        command: ["/bin/sh", "-c", "while true; do sleep 3600; done"]
YAML

kubectl rollout status deployment/secure-app -n default --timeout=120s || true

echo ""
echo "[OK] Question 11 lab setup complete."
echo "   - Deployment: secure-app (container 'app', no securityContext)"
