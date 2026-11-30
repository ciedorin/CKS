# Question 12 - Fix a Service selector - Solution

# Step 1 - look at the pod labels and the current selector
kubectl get pods --show-labels -l app=webapp -n ckad-svc
kubectl get svc web-svc -n ckad-svc -o jsonpath='{.spec.selector}'; echo
kubectl get endpoints web-svc -n ckad-svc          # <none>

# Step 2 - fix the selector
kubectl edit svc web-svc -n ckad-svc
# spec:
#   selector:
#     app: webapp
#     tier: frontend

# Or as a patch. A JSON merge patch on "selector" merges keys, so the old key
# must be removed explicitly - "replace" with a json patch is simpler:
kubectl patch svc web-svc -n ckad-svc --type=json \
  -p='[{"op": "replace", "path": "/spec/selector", "value": {"app": "webapp", "tier": "frontend"}}]'

# Step 3 - verify
kubectl get endpoints web-svc -n ckad-svc          # 3 pod IPs on port 80
kubectl run tmp -n ckad-svc --rm -it --restart=Never --image=busybox:1.36 -- wget -qO- web-svc
