#!/bin/bash
set -e

echo "Preparing Question 4: pick the right ServiceAccount"

kubectl delete namespace monitoring --ignore-not-found --wait=true
kubectl create namespace monitoring

echo "Creating ServiceAccounts, Roles and RoleBindings..."
kubectl apply -n monitoring -f - <<'YAML'
apiVersion: v1
kind: ServiceAccount
metadata:
  name: monitor-sa
  namespace: monitoring
---
apiVersion: v1
kind: ServiceAccount
metadata:
  name: wrong-sa
  namespace: monitoring
---
apiVersion: v1
kind: ServiceAccount
metadata:
  name: admin-sa
  namespace: monitoring
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: metrics-reader
  namespace: monitoring
rules:
- apiGroups: [""]
  resources: ["pods", "pods/metrics"]
  verbs: ["get", "list"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: full-access
  namespace: monitoring
rules:
- apiGroups: ["*"]
  resources: ["*"]
  verbs: ["*"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: view-only
  namespace: monitoring
rules:
- apiGroups: [""]
  resources: ["pods", "services"]
  verbs: ["get", "list"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: monitor-binding
  namespace: monitoring
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: metrics-reader
subjects:
- kind: ServiceAccount
  name: monitor-sa
  namespace: monitoring
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: admin-binding
  namespace: monitoring
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: full-access
subjects:
- kind: ServiceAccount
  name: admin-sa
  namespace: monitoring
YAML

echo "Creating Pod metrics-pod (runs as wrong-sa)..."
kubectl apply -n monitoring -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: metrics-pod
  namespace: monitoring
  labels:
    app: metrics-pod
spec:
  serviceAccountName: wrong-sa
  containers:
  - name: metrics
    image: curlimages/curl:8.10.1
    command:
    - /bin/sh
    - -c
    - |
      SA=/var/run/secrets/kubernetes.io/serviceaccount
      while true; do
        OUT=$(curl -s --cacert $SA/ca.crt -H "Authorization: Bearer $(cat $SA/token)" \
          https://kubernetes.default.svc/api/v1/namespaces/monitoring/pods)
        if echo "$OUT" | grep -q '"PodList"'; then
          echo "$(date) OK: listed pods in namespace monitoring"
        else
          echo "$(date) ERROR: $(echo "$OUT" | grep '"message"')"
        fi
        sleep 5
      done
YAML

kubectl wait --for=condition=Ready pod/metrics-pod -n monitoring --timeout=120s || true

echo ""
echo "[OK] Question 4 lab setup complete."
echo "   - Namespace: monitoring"
echo "   - ServiceAccounts: monitor-sa, wrong-sa, admin-sa"
echo "   - Roles: metrics-reader, full-access, view-only"
echo "   - RoleBindings: monitor-binding, admin-binding"
echo "   - Pod: metrics-pod (serviceAccountName: wrong-sa)"
