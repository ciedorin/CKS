# Question 6 - Manual canary deployment - Solution

# Step 1 - scale the stable version
kubectl scale deployment web-app -n default --replicas=8

# Step 2 - create the canary from the existing Deployment
kubectl get deployment web-app -n default -o yaml > canary.yaml
# edit canary.yaml:
#   - metadata.name: web-app-canary
#   - spec.replicas: 2
#   - version: v2 in metadata.labels, spec.selector.matchLabels and
#     spec.template.metadata.labels
#   - image: nginx:1.26
#   - remove status, uid, resourceVersion, creationTimestamp, annotations
#
# The selector MUST include version: v2. With only app=webapp the two
# Deployments would fight over each other's pods.
#
# apiVersion: apps/v1
# kind: Deployment
# metadata:
#   name: web-app-canary
#   namespace: default
#   labels:
#     app: webapp
#     version: v2
# spec:
#   replicas: 2
#   selector:
#     matchLabels:
#       app: webapp
#       version: v2
#   template:
#     metadata:
#       labels:
#         app: webapp
#         version: v2
#     spec:
#       containers:
#       - name: web
#         image: nginx:1.26
#         ports:
#         - containerPort: 80

kubectl apply -f canary.yaml

# Step 3 - the Service selects app=webapp only, so it already matches both.
kubectl get svc web-service -o jsonpath='{.spec.selector}'; echo

# Step 4 - verify the split
kubectl get pods -l app=webapp -L version
kubectl get endpoints web-service
kubectl get endpointslices -l kubernetes.io/service-name=web-service
