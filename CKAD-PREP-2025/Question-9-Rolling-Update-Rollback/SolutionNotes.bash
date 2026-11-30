# Question 9 - Rolling update and rollback - Solution

# Find the container name (needed by kubectl set image)
kubectl get deploy app-v1 -o jsonpath='{.spec.template.spec.containers[*].name}'; echo
# nginx

# Step 1 - update the image
kubectl set image deployment/app-v1 nginx=nginx:1.25

# Optional: record why the revision exists
kubectl annotate deployment/app-v1 kubernetes.io/change-cause="update to nginx:1.25" --overwrite

# Step 2 - wait for the rollout
kubectl rollout status deployment/app-v1
kubectl rollout history deployment/app-v1

# Step 3 - roll back to the previous revision
kubectl rollout undo deployment/app-v1
# (or to a specific one: kubectl rollout undo deployment/app-v1 --to-revision=1)

# Step 4 - verify
kubectl rollout status deployment/app-v1
kubectl get deploy app-v1 -o jsonpath='{.spec.template.spec.containers[0].image}'; echo
# nginx:1.20
kubectl rollout history deployment/app-v1
# revision 1 is gone: it became revision 3 after the undo
