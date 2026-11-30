# Question 13 - NodePort Service - Solution

# Option A - kubectl expose (the selector is copied from the Deployment: app=api)
kubectl expose deployment api-app -n default \
  --name=api-nodeport --type=NodePort --port=80 --target-port=9090

# Option B - kubectl create service (its selector is app=<name>, so fix it)
#   kubectl create service nodeport api-nodeport --tcp=80:9090 --dry-run=client -o yaml > svc.yaml
#   vi svc.yaml      # selector: { app: api }
#   kubectl apply -f svc.yaml
#
# apiVersion: v1
# kind: Service
# metadata:
#   name: api-nodeport
#   namespace: default
# spec:
#   type: NodePort
#   selector:
#     app: api
#   ports:
#   - port: 80
#     targetPort: 9090
#     protocol: TCP

# Verify
kubectl get svc api-nodeport
kubectl get endpoints api-nodeport          # 2 pod IPs on 9090
NODE_PORT=$(kubectl get svc api-nodeport -o jsonpath='{.spec.ports[0].nodePort}')
NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
curl http://$NODE_IP:$NODE_PORT/
