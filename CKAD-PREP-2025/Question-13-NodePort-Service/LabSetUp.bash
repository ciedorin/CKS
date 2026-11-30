#!/bin/bash
set -e

echo "Preparing Question 13: NodePort Service"

kubectl delete service api-nodeport -n default --ignore-not-found
kubectl delete deployment api-app -n default --ignore-not-found --wait=true

echo "Creating Deployment api-app (pods app=api, container port 9090)..."
kubectl apply -n default -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-app
  namespace: default
  labels:
    app: api
spec:
  replicas: 2
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
      - name: api
        image: busybox:1.36
        command:
        - /bin/sh
        - -c
        - |
          mkdir -p /www
          echo "api-app says hello" > /www/index.html
          exec httpd -f -p 9090 -h /www
        ports:
        - containerPort: 9090
YAML

kubectl rollout status deployment/api-app -n default --timeout=120s || true

echo ""
echo "[OK] Question 13 lab setup complete."
echo "   - Deployment: api-app (pods app=api, port 9090)"
