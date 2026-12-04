#!/bin/bash
set -e

echo "Preparing Question 7: NetworkPolicies and Pod labels"
echo "NOTE: needs a CNI that enforces NetworkPolicies (Calico, Cilium, Canal...)"

kubectl delete namespace network-demo --ignore-not-found --wait=true
kubectl create namespace network-demo

echo "Creating Pods front, db and newpod..."
for pair in front:front db:db newpod:newpod; do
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
  name: deny-all
  namespace: network-demo
spec:
  podSelector: {}
  policyTypes:
  - Ingress
  - Egress
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-all
  namespace: network-demo
spec:
  podSelector:
    matchLabels:
      allow-access: "true"
  policyTypes:
  - Ingress
  - Egress
  ingress:
  - {}
  egress:
  - {}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: front-policy
  namespace: network-demo
spec:
  podSelector:
    matchLabels:
      app: front
  policyTypes:
  - Ingress
  - Egress
  ingress:
  - from:
    - podSelector:
        matchLabels:
          front-access: "true"
  egress:
  - to:
    - podSelector:
        matchLabels:
          front-access: "true"
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: db-policy
  namespace: network-demo
spec:
  podSelector:
    matchLabels:
      app: db
  policyTypes:
  - Ingress
  - Egress
  ingress:
  - from:
    - podSelector:
        matchLabels:
          db-access: "true"
  egress:
  - to:
    - podSelector:
        matchLabels:
          db-access: "true"
YAML

kubectl wait --for=condition=Ready pod --all -n network-demo --timeout=120s || true

echo ""
echo "[OK] Question 7 lab setup complete."
echo "   - Namespace: network-demo"
echo "   - Pods: front (app=front), db (app=db), newpod (app=newpod)"
echo "   - NetworkPolicies: deny-all, allow-all, front-policy, db-policy"
