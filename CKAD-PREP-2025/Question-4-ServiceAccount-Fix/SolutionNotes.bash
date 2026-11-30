# Question 4 - Pick the right ServiceAccount - Solution

# Step 1 - what is failing?
kubectl logs metrics-pod -n monitoring --tail=2
# pods is forbidden: User "system:serviceaccount:monitoring:wrong-sa" cannot list resource "pods"

# Step 2 - which Role is bound to which ServiceAccount?
kubectl get rolebindings -n monitoring -o wide
#   monitor-binding   Role/metrics-reader   ...  monitoring/monitor-sa
#   admin-binding     Role/full-access      ...  monitoring/admin-sa
kubectl describe role metrics-reader full-access view-only -n monitoring
# view-only is bound to nobody, full-access is "*" on "*" (far too much),
# metrics-reader can get/list pods  -> monitor-sa is the least privilege choice

kubectl auth can-i list pods -n monitoring --as=system:serviceaccount:monitoring:monitor-sa   # yes

# Step 3 - recreate the Pod with monitor-sa
kubectl get pod metrics-pod -n monitoring -o yaml > metrics-pod.yaml
vi metrics-pod.yaml
#   spec:
#     serviceAccountName: monitor-sa
#   (change or delete spec.serviceAccount: wrong-sa as well)
kubectl replace --force -f metrics-pod.yaml

# Verify
kubectl get pod metrics-pod -n monitoring -o jsonpath='{.spec.serviceAccountName}'; echo
sleep 10; kubectl logs metrics-pod -n monitoring --tail=2     # OK: listed pods ...
