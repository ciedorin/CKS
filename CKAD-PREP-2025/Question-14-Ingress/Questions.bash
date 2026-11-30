# Question 14 - Ingress

# Context:
# In the namespace ckad-web, the Deployment web-app and the Service web-app
# (port 80) exist. Do not recreate them.
#
# The application must be reachable from outside the cluster with the URL
#
#   http://external.ckad.local/
#
# and every request whose path starts with / must reach the Service web-app.

# Task:
# Create an Ingress with:
#   1. name web-app-ingress, namespace ckad-web
#   2. host external.ckad.local
#   3. path /, pathType: Prefix
#   4. backend: Service web-app, port 80
#   5. apiVersion networking.k8s.io/v1

# Verify (the controller is exposed with a NodePort):
#   NP=$(kubectl get svc -n ingress-nginx ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.port==80)].nodePort}')
#   curl -H 'Host: external.ckad.local' http://<node-ip>:$NP/

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# Concepts -> Services, Load Balancing, and Networking -> Ingress
# https://kubernetes.io/docs/concepts/services-networking/ingress/
