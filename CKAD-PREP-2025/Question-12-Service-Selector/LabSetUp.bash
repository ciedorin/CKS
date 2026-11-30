#!/bin/bash
set -e

echo "Preparing Question 12: fix a Service selector"

kubectl create namespace ckad-svc --dry-run=client -o yaml | kubectl apply -f -
kubectl delete deployment web-app -n ckad-svc --ignore-not-found --wait=true
kubectl delete service web-svc -n ckad-svc --ignore-not-found

echo "Creating Deployment web-app (pods labelled app=webapp, tier=frontend)..."
kubectl apply -n ckad-svc -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-app
  namespace: ckad-svc
  labels:
    app: webapp
    tier: frontend
spec:
  replicas: 3
  selector:
    matchLabels:
      app: webapp
      tier: frontend
  template:
    metadata:
      labels:
        app: webapp
        tier: frontend
    spec:
      containers:
      - name: web
        image: nginx:1.25-alpine
        ports:
        - containerPort: 80
YAML

echo "Creating Service web-svc with the wrong selector app=wrongapp..."
kubectl apply -n ckad-svc -f - <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: web-svc
  namespace: ckad-svc
spec:
  selector:
    app: wrongapp
  ports:
  - port: 80
    targetPort: 80
YAML

kubectl rollout status deployment/web-app -n ckad-svc --timeout=120s || true

echo ""
echo "[OK] Question 12 lab setup complete."
echo "   - Deployment: web-app (app=webapp, tier=frontend)"
echo "   - Service:    web-svc (selector app=wrongapp -> no endpoints)"
