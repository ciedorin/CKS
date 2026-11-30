# Question 1 - Secret from hard-coded env vars - Solution

# Step 1 - create the Secret (single quotes keep the "!" literal in bash)
kubectl create secret generic db-credentials -n default \
  --from-literal=DB_USER='admin' \
  --from-literal=DB_PASS='Secret123!'

kubectl get secret db-credentials -o jsonpath='{.data.DB_PASS}' | base64 -d; echo

# Step 2 - point the env vars at the Secret
kubectl edit deployment api-server -n default

# Replace the env block of the container with:
#
#        env:
#        - name: DB_USER
#          valueFrom:
#            secretKeyRef:
#              name: db-credentials
#              key: DB_USER
#        - name: DB_PASS
#          valueFrom:
#            secretKeyRef:
#              name: db-credentials
#              key: DB_PASS

# Alternative in one command (it removes the plain values and adds secretKeyRef):
#   kubectl set env deployment/api-server --from=secret/db-credentials
# Check the result with: kubectl get deploy api-server -o yaml | grep -A4 DB_

kubectl rollout status deployment api-server -n default

# Verify
kubectl exec deploy/api-server -- printenv DB_USER DB_PASS
