# Question 3 - RBAC for a log collector - Solution

kubectl logs log-collector -n audit --tail=2
# ... pods is forbidden: User "system:serviceaccount:audit:default" cannot list resource "pods" ...

# Step 1 - ServiceAccount
kubectl create serviceaccount log-sa -n audit

# Step 2 - Role
kubectl create role log-role -n audit --verb=get,list,watch --resource=pods

# Step 3 - RoleBinding (ServiceAccount format is <namespace>:<name>)
kubectl create rolebinding log-rb -n audit --role=log-role --serviceaccount=audit:log-sa

kubectl auth can-i list pods -n audit --as=system:serviceaccount:audit:log-sa   # yes

# Step 4 - recreate the Pod with the new ServiceAccount
kubectl get pod log-collector -n audit -o yaml > log-collector.yaml
vi log-collector.yaml
#   spec:
#     serviceAccountName: log-sa
#   (also change spec.serviceAccount if present, or delete that line)

kubectl replace --force -f log-collector.yaml
# (same as: kubectl delete pod log-collector -n audit && kubectl apply -f log-collector.yaml)

# Verify
kubectl get pod log-collector -n audit -o jsonpath='{.spec.serviceAccountName}'; echo
sleep 10; kubectl logs log-collector -n audit --tail=2     # OK: listed pods ...
