# Question 14 - Ingress - Solution

# Option A - one command (the trailing * makes the path type Prefix)
kubectl create ingress web-app-ingress -n ckad-web \
  --rule="external.ckad.local/*=web-app:80"

# Option B - YAML
# apiVersion: networking.k8s.io/v1
# kind: Ingress
# metadata:
#   name: web-app-ingress
#   namespace: ckad-web
# spec:
#   ingressClassName: nginx        # optional here: nginx is the default class
#   rules:
#   - host: external.ckad.local
#     http:
#       paths:
#       - path: /
#         pathType: Prefix
#         backend:
#           service:
#             name: web-app
#             port:
#               number: 80

kubectl get ingress web-app-ingress -n ckad-web
kubectl describe ingress web-app-ingress -n ckad-web    # Backends: web-app:80 (<pod IPs>)

# Verify through the controller
NP=$(kubectl get svc -n ingress-nginx ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.port==80)].nodePort}')
NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
curl -s -o /dev/null -w '%{http_code}\n' -H 'Host: external.ckad.local' http://$NODE_IP:$NP/    # 200
