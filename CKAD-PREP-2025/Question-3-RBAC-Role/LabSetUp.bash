#!/bin/bash
set -e

echo "Preparing Question 3: RBAC for a log collector"

kubectl delete namespace audit --ignore-not-found --wait=true
kubectl create namespace audit

echo "Creating Pod log-collector (uses the default ServiceAccount)..."
kubectl apply -n audit -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: log-collector
  namespace: audit
  labels:
    app: log-collector
spec:
  containers:
  - name: collector
    image: curlimages/curl:8.10.1
    command:
    - /bin/sh
    - -c
    - |
      SA=/var/run/secrets/kubernetes.io/serviceaccount
      while true; do
        OUT=$(curl -s --cacert $SA/ca.crt -H "Authorization: Bearer $(cat $SA/token)" \
          https://kubernetes.default.svc/api/v1/namespaces/audit/pods)
        if echo "$OUT" | grep -q '"PodList"'; then
          echo "$(date) OK: listed pods in namespace audit"
        else
          echo "$(date) ERROR: $(echo "$OUT" | grep '"message"')"
        fi
        sleep 5
      done
YAML

kubectl wait --for=condition=Ready pod/log-collector -n audit --timeout=120s || true
sleep 6
echo ""
echo "Current log output:"
kubectl logs log-collector -n audit --tail=1 2>/dev/null | sed 's/^/   /' || true

echo ""
echo "[OK] Question 3 lab setup complete."
echo "   - Namespace: audit"
echo "   - Pod: log-collector (Forbidden when listing pods)"
