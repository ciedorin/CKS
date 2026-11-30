# Question 10 - Readiness probe - Solution

kubectl edit deployment api-deploy

# Under spec.template.spec.containers[0] (same level as image / ports) add:
#
#        readinessProbe:
#          httpGet:
#            path: /ready
#            port: 8080
#          initialDelaySeconds: 5
#          periodSeconds: 10

# Or as a patch:
kubectl patch deployment api-deploy --type=json -p='[
  {"op": "add",
   "path": "/spec/template/spec/containers/0/readinessProbe",
   "value": {"httpGet": {"path": "/ready", "port": 8080},
             "initialDelaySeconds": 5, "periodSeconds": 10}}
]'

kubectl rollout status deployment api-deploy

# Verify
kubectl get deploy api-deploy -o jsonpath='{.spec.template.spec.containers[0].readinessProbe}'; echo
kubectl get pods -l app=api-deploy          # READY 1/1
kubectl describe pod -l app=api-deploy | grep -i readiness
