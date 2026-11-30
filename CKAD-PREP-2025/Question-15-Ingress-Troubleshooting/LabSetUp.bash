#!/bin/bash
set -e

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "Preparing Question 15: Ingress troubleshooting"

bash "$BASE_DIR/scripts/ensure-ingress-nginx.sh"

kubectl delete namespace ckad-content --ignore-not-found --wait=true
kubectl create namespace ckad-content

echo "Writing the manifests to /root/content-app/..."
rm -rf /root/content-app
mkdir -p /root/content-app

cat > /root/content-app/deployment.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: content-app
  namespace: ckad-content
  labels:
    app: content-app
spec:
  replicas: 2
  selector:
    matchLabels:
      app: content-app
  template:
    metadata:
      labels:
        app: content-app
    spec:
      containers:
      - name: content
        image: busybox:1.36
        command:
        - /bin/sh
        - -c
        - |
          mkdir -p /www
          echo "content-app: here is your content" > /www/content
          exec httpd -f -p 8080 -h /www
        ports:
        - name: http
          containerPort: 8080
YAML

cat > /root/content-app/service.yaml <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: content-app
  namespace: ckad-content
spec:
  selector:
    app: content-app
  ports:
  - name: http
    port: 8080
    targetPort: 8080
YAML

cat > /root/content-app/ingress.yaml <<'YAML'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: content-app-ingress
  namespace: ckad-content
spec:
  ingressClassName: nginx
  rules:
  - host: content.ckad.local
    http:
      paths:
      - path: /content
        pathType: Prefix
        backend:
          service:
            name: content-app
            port:
              number: 80
YAML

kubectl apply -f /root/content-app/deployment.yaml -f /root/content-app/service.yaml

# The ingress-nginx admission webhook can need a few seconds after install
for i in $(seq 1 12); do
  kubectl apply -f /root/content-app/ingress.yaml && break
  echo "   admission webhook not ready yet, retrying..."
  sleep 5
done

kubectl rollout status deployment/content-app -n ckad-content --timeout=120s || true

echo ""
echo "[OK] Question 15 lab setup complete."
echo "   - Namespace: ckad-content"
echo "   - Manifests: /root/content-app/{deployment,service,ingress}.yaml (applied)"
echo "   - http://content.ckad.local/content does not work yet"
