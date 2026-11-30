#!/bin/bash
set -e

echo "Preparing Question 7: NetworkPolicies and Pod labels"
echo "NOTE: needs a CNI that enforces NetworkPolicies (Calico, Cilium, Canal...)"

kubectl delete namespace network-demo --ignore-not-found --wait=true
kubectl create namespace network-demo

echo "Creating Pods frontend, backend, database (with the wrong labels)..."
for pair in frontend:front backend:back database:db; do
  name="${pair%%:*}"; label="${pair##*:}"
  kubectl apply -n network-demo -f - <<YAML
apiVersion: v1
kind: Pod
metadata:
  name: ${name}
  namespace: network-demo
  labels:
    app: ${label}
spec:
  containers:
  - name: ${name}
    image: nginx:1.25-alpine
    ports:
    - containerPort: 80
YAML
done

echo "Creating the NetworkPolicies (these are correct - do not modify them)..."
kubectl apply -n network-demo -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: database-policy
  namespace: network-demo
spec:
  podSelector:
    matchLabels:
      role: database
  policyTypes:
  - Ingress
  ingress:
  - from:
    - podSelector:
        matchLabels:
          role: backend
    ports:
    - protocol: TCP
      port: 80
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: backend-policy
  namespace: network-demo
spec:
  podSelector:
    matchLabels:
      role: backend
  policyTypes:
  - Ingress
  ingress:
  - from:
    - podSelector:
        matchLabels:
          role: frontend
    ports:
    - protocol: TCP
      port: 80
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: frontend-policy
  namespace: network-demo
spec:
  podSelector:
    matchLabels:
      role: frontend
  policyTypes:
  - Egress
  egress:
  - to:
    - podSelector:
        matchLabels:
          role: backend
    ports:
    - protocol: TCP
      port: 80
  - ports:
    - protocol: UDP
      port: 53
    - protocol: TCP
      port: 53
YAML

kubectl wait --for=condition=Ready pod --all -n network-demo --timeout=120s || true

echo ""
echo "[OK] Question 7 lab setup complete."
echo "   - Namespace: network-demo"
echo "   - Pods: frontend (app=front), backend (app=back), database (app=db)"
echo "   - NetworkPolicies: frontend-policy, backend-policy, database-policy"
