# Question 8 - Fix a broken Deployment manifest - Solution

kubectl apply --dry-run=server -f /root/broken-deploy.yaml
# error 1: no matches for kind "Deployment" in version "extensions/v1beta1"

kubectl api-resources | grep -i deployment     # deployments  deploy  apps/v1
kubectl explain deployment.spec.selector

vi /root/broken-deploy.yaml
# fix 1: apiVersion: apps/v1
#   -> error 2: spec.selector: Required value
# fix 2: add spec.selector.matchLabels.app: workshop-web
#   -> error 3: `selector` does not match template `labels`
# fix 3: template label app: workshop-site -> app: workshop-web

# Fixed manifest:
#
# apiVersion: apps/v1
# kind: Deployment
# metadata:
#   name: workshop-web
#   namespace: ckad-tutorial
#   labels:
#     app: workshop-web
# spec:
#   replicas: 2
#   selector:
#     matchLabels:
#       app: workshop-web
#   template:
#     metadata:
#       labels:
#         app: workshop-web
#     spec:
#       containers:
#       - name: web
#         image: nginx:1.27-alpine
#         ports:
#         - containerPort: 80

kubectl apply --dry-run=server -f /root/broken-deploy.yaml
kubectl apply -f /root/broken-deploy.yaml
kubectl rollout status deployment workshop-web -n ckad-tutorial
kubectl get pods -n ckad-tutorial -l app=workshop-web
