#!/bin/bash
set -e

echo "Preparing Question 6: manual canary deployment"

kubectl delete deployment web-app web-app-canary -n default --ignore-not-found --wait=true

echo "Creating Deployment web-app (5 replicas, app=webapp version=v1)..."
kubectl apply -n default -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-app
  namespace: default
  labels:
    app: webapp
    version: v1
spec:
  replicas: 5
  selector:
    matchLabels:
      app: webapp
      version: v1
  template:
    metadata:
      labels:
        app: webapp
        version: v1
    spec:
      containers:
      - name: web
        image: nginx:1.25-alpine
        ports:
        - containerPort: 80
        resources:
          requests:
            cpu: 10m
            memory: 16Mi
YAML

echo "Creating Service web-service (selector app=webapp)..."
kubectl apply -n default -f - <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: web-service
  namespace: default
spec:
  selector:
    app: webapp
  ports:
  - port: 80
    targetPort: 80
YAML

kubectl rollout status deployment/web-app -n default --timeout=180s || true

echo ""
echo "[OK] Question 6 lab setup complete."
echo "   - Deployment: web-app (5 replicas, app=webapp, version=v1)"
echo "   - Service:    web-service (selector app=webapp)"
