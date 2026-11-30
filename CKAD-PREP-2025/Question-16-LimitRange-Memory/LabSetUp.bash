#!/bin/bash
set -e

echo "Preparing Question 16: memory limits vs. a namespace LimitRange"

kubectl delete namespace ckad-db --ignore-not-found --wait=true
kubectl create namespace ckad-db

echo "Creating LimitRange (maximum 512Mi of memory per Container)..."
kubectl apply -n ckad-db -f - <<'YAML'
apiVersion: v1
kind: LimitRange
metadata:
  name: mem-limit-range
  namespace: ckad-db
spec:
  limits:
  - type: Container
    max:
      memory: 512Mi
YAML

echo "Creating Deployment nosql that asks for more than the maximum..."
kubectl apply -n ckad-db -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nosql
  namespace: ckad-db
  labels:
    app: nosql
spec:
  replicas: 1
  selector:
    matchLabels:
      app: nosql
  template:
    metadata:
      labels:
        app: nosql
    spec:
      containers:
      - name: nosql
        image: redis:7-alpine
        ports:
        - containerPort: 6379
        resources:
          requests:
            memory: 768Mi
          limits:
            memory: 1Gi
YAML

echo ""
echo "[OK] Question 16 lab setup complete."
echo "   - Namespace:  ckad-db (LimitRange mem-limit-range)"
echo "   - Deployment: nosql (its Pod is rejected by the LimitRange)"
