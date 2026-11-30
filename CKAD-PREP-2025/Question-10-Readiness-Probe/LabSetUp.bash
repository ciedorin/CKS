#!/bin/bash
set -e

echo "Preparing Question 10: readiness probe"

kubectl delete deployment api-deploy -n default --ignore-not-found --wait=true

echo "Creating Deployment api-deploy (HTTP server on port 8080, serves /ready)..."
kubectl apply -n default -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-deploy
  namespace: default
  labels:
    app: api-deploy
spec:
  replicas: 2
  selector:
    matchLabels:
      app: api-deploy
  template:
    metadata:
      labels:
        app: api-deploy
    spec:
      containers:
      - name: api
        image: busybox:1.36
        command:
        - /bin/sh
        - -c
        - |
          mkdir -p /www
          echo ok > /www/ready
          echo api > /www/index.html
          exec httpd -f -p 8080 -h /www
        ports:
        - containerPort: 8080
YAML

kubectl rollout status deployment/api-deploy -n default --timeout=120s || true

echo ""
echo "[OK] Question 10 lab setup complete."
echo "   - Deployment: api-deploy (listens on 8080, no readiness probe yet)"
