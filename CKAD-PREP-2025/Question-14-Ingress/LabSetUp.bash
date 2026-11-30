#!/bin/bash
set -e

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "Preparing Question 14: Ingress"

bash "$BASE_DIR/scripts/ensure-ingress-nginx.sh"

kubectl delete namespace ckad-web --ignore-not-found --wait=true
kubectl create namespace ckad-web

echo "Creating Deployment and Service web-app..."
kubectl apply -n ckad-web -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-app
  namespace: ckad-web
  labels:
    app: web-app
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web-app
  template:
    metadata:
      labels:
        app: web-app
    spec:
      containers:
      - name: web
        image: nginx:1.25-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: web-app
  namespace: ckad-web
spec:
  selector:
    app: web-app
  ports:
  - port: 80
    targetPort: 80
YAML

kubectl rollout status deployment/web-app -n ckad-web --timeout=120s || true

echo ""
echo "[OK] Question 14 lab setup complete."
echo "   - Namespace: ckad-web"
echo "   - Deployment + Service: web-app (port 80)"
echo "   - No Ingress exists yet."
