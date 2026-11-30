# Question 7 - NetworkPolicies and Pod labels - Solution

# Step 1 - which labels do the policies expect?
kubectl get networkpolicy -n network-demo
kubectl describe networkpolicy -n network-demo
#   database-policy: pods role=database, ingress only from role=backend
#   backend-policy:  pods role=backend,  ingress only from role=frontend
#   frontend-policy: pods role=frontend, egress only to role=backend (+ DNS)

kubectl get pods -n network-demo --show-labels
#   frontend app=front, backend app=back, database app=db  -> no role labels

# Step 2 - label the Pods (labels can be changed on a running Pod)
kubectl label pod frontend -n network-demo role=frontend
kubectl label pod backend  -n network-demo role=backend
kubectl label pod database -n network-demo role=database

kubectl get pods -n network-demo -L role

# Step 3 - test the chain
NS=network-demo
BACKEND=$(kubectl get pod backend -n $NS -o jsonpath='{.status.podIP}')
DATABASE=$(kubectl get pod database -n $NS -o jsonpath='{.status.podIP}')

kubectl exec -n $NS frontend -- wget -qO- -T 3 http://$BACKEND  >/dev/null && echo "frontend -> backend  OK"
kubectl exec -n $NS backend  -- wget -qO- -T 3 http://$DATABASE >/dev/null && echo "backend  -> database OK"
kubectl exec -n $NS frontend -- wget -qO- -T 3 http://$DATABASE >/dev/null || echo "frontend -> database blocked (expected)"
