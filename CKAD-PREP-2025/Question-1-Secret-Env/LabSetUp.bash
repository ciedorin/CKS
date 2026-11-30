#!/bin/bash
set -e

echo "Preparing Question 1: Secret from hard-coded env vars"

kubectl delete secret db-credentials -n default --ignore-not-found
kubectl delete deployment api-server -n default --ignore-not-found --wait=true

echo "Creating Deployment api-server with hard-coded credentials..."
kubectl apply -n default -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-server
  namespace: default
  labels:
    app: api-server
spec:
  replicas: 1
  selector:
    matchLabels:
      app: api-server
  template:
    metadata:
      labels:
        app: api-server
    spec:
      containers:
      - name: api-server
        image: busybox:1.36
        command: ["/bin/sh", "-c", "while true; do sleep 3600; done"]
        env:
        - name: DB_USER
          value: "admin"
        - name: DB_PASS
          value: "Secret123!"
EOF

kubectl rollout status deployment/api-server -n default --timeout=120s || true

echo ""
echo "[OK] Question 1 lab setup complete."
echo "   - Namespace: default"
echo "   - Deployment: api-server (DB_USER / DB_PASS hard-coded)"
