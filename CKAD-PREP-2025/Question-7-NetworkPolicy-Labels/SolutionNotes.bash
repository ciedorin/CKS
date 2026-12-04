# Question 7 - NetworkPolicies and Pod labels - Solution

# Step 1 - which labels do the policies expect?
kubectl get networkpolicy -n network-demo
kubectl describe networkpolicy -n network-demo
#   deny-all:     every Pod, no ingress and no egress
#   allow-all:    Pods allow-access=true may send and receive anything
#   front-policy: Pod app=front talks only to/from Pods front-access=true
#   db-policy:    Pod app=db    talks only to/from Pods db-access=true
#
# A connection needs BOTH sides to allow it: egress on the sender AND
# ingress on the receiver. So newpod needs:
#   allow-access=true  -> newpod's own ingress and egress are open
#   front-access=true  -> front accepts newpod and may send to it
#   db-access=true     -> db accepts newpod and may send to it

kubectl get pods -n network-demo --show-labels

# Step 2 - label newpod (labels can be changed on a running Pod)
kubectl label pod newpod -n network-demo allow-access=true front-access=true db-access=true

kubectl get pods -n network-demo --show-labels

# Step 3 - test in both directions
NS=network-demo
ip() { kubectl get pod "$1" -n $NS -o jsonpath='{.status.podIP}'; }
reach() { kubectl exec -n $NS "$1" -- wget -qO- -T 3 "http://$(ip "$2")" >/dev/null 2>&1; }

reach newpod front && echo "newpod -> front  OK"
reach front newpod && echo "front  -> newpod OK"
reach newpod db    && echo "newpod -> db     OK"
reach db newpod    && echo "db     -> newpod OK"
reach front db     || echo "front  -> db     blocked (expected)"
