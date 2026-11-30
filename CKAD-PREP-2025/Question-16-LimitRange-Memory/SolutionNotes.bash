# Question 16 - Memory limits vs. a namespace LimitRange - Solution

# Step 1 - why does the Pod not start? The ReplicaSet cannot create it:
kubectl get pods -n ckad-db                 # no pods
kubectl get rs -n ckad-db
kubectl describe rs -n ckad-db -l app=nosql | grep -i forbidden
#   ... maximum memory usage per Container is 512Mi, but limit is 1Gi

# Step 2 - read the maximum from the LimitRange
kubectl get limitrange -n ckad-db
kubectl describe limitrange -n ckad-db
#   Type       Resource  Min  Max    ...
#   Container  memory    -    512Mi
# -> half of 512Mi = 256Mi

# Step 3 - fix the Deployment
kubectl set resources deployment nosql -n ckad-db \
  --requests=memory=128Mi --limits=memory=256Mi

# or kubectl edit deployment nosql -n ckad-db:
#        resources:
#          requests:
#            memory: 128Mi
#          limits:
#            memory: 256Mi

kubectl rollout status deployment nosql -n ckad-db

# Verify
kubectl get pods -n ckad-db
kubectl get pod -n ckad-db -l app=nosql -o jsonpath='{.items[0].spec.containers[0].resources}'; echo
