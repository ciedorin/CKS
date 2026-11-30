# Question 15 - Ingress troubleshooting - Solution

# Step 1 - look at the Ingress backend
kubectl describe ingress content-app-ingress -n ckad-content
#   content.ckad.local  /content   content-app:80 (<error: service port 80 not found>)

# Step 2 - compare with the Service
kubectl get svc content-app -n ckad-content
#   PORT(S): 8080/TCP           <- the Service has no port 80
kubectl get endpoints content-app -n ckad-content    # the Pods are fine

# Step 3 - point the Ingress at the real Service port (8080, or its name "http")
vi /root/content-app/ingress.yaml
#           service:
#             name: content-app
#             port:
#               number: 8080          # was 80   (or: name: http)
kubectl apply -f /root/content-app/ingress.yaml

# (or directly: kubectl edit ingress content-app-ingress -n ckad-content)

# Verify
kubectl describe ingress content-app-ingress -n ckad-content | grep content-app
NP=$(kubectl get svc -n ingress-nginx ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.port==80)].nodePort}')
NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
curl -H 'Host: content.ckad.local' http://$NODE_IP:$NP/content
