# Question 17 - Deployment with an env var and an exposed port - Solution

# Step 1 - generate the Deployment with replicas, image and port
kubectl create deployment expose -n ckad \
  --image=ifccncf/nginx:1.13.7 \
  --replicas=6 \
  --port=8001 \
  --dry-run=client -o yaml > expose.yaml

# Step 2 - add the env var under the container (same level as image / ports):
#
#        env:
#        - name: NGINX_PORT
#          value: "8001"          # env values are strings: quote it
#
# The container section should look like:
#
#      containers:
#      - name: nginx
#        image: ifccncf/nginx:1.13.7
#        ports:
#        - containerPort: 8001
#        env:
#        - name: NGINX_PORT
#          value: "8001"

kubectl apply -f expose.yaml
# (or apply first and then: kubectl set env deployment/expose -n ckad NGINX_PORT=8001)

# Step 3 - expose it with a Service named expose
kubectl expose deployment expose -n ckad --port=8001 --target-port=8001

# Verify
kubectl get deploy expose -n ckad -o yaml | grep -A3 -E 'env:|ports:'
kubectl get svc expose -n ckad
kubectl get pods -n ckad     # ImagePullBackOff is acceptable here
