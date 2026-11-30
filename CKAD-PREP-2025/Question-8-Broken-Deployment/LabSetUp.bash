#!/bin/bash
set -e

echo "Preparing Question 8: fix a broken Deployment manifest"

kubectl create namespace ckad-tutorial --dry-run=client -o yaml | kubectl apply -f -
kubectl delete deployment workshop-web -n ckad-tutorial --ignore-not-found --wait=true

echo "Writing /root/broken-deploy.yaml..."
cat > /root/broken-deploy.yaml <<'YAML'
apiVersion: extensions/v1beta1
kind: Deployment
metadata:
  name: workshop-web
  namespace: ckad-tutorial
  labels:
    app: workshop-web
spec:
  replicas: 2
  template:
    metadata:
      labels:
        app: workshop-site
    spec:
      containers:
      - name: web
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
YAML

echo ""
echo "Trying to apply it (this is expected to fail):"
kubectl apply -f /root/broken-deploy.yaml 2>&1 | sed 's/^/   /' || true

echo ""
echo "[OK] Question 8 lab setup complete."
echo "   - Namespace: ckad-tutorial"
echo "   - Broken manifest: /root/broken-deploy.yaml"
