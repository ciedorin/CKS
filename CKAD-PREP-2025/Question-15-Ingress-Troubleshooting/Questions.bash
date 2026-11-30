# Question 15 - Ingress troubleshooting

# Context:
# In the namespace ckad-content, the Deployment content-app is exposed with the
# Ingress content-app-ingress. Requests to
#
#   http://content.ckad.local/content
#
# return an error: the Ingress is misconfigured and the traffic never reaches
# the Service. The manifests are in /root/content-app/.

# Task:
# 1. Investigate the Ingress and the Service it points to.
#
# 2. Find and fix the misconfiguration so that the route works.
#
# 3. Do not rename any resource and do not change the Service or the
#    Deployment - the problem is in the Ingress.

# Verify (the controller is exposed with a NodePort):
#   NP=$(kubectl get svc -n ingress-nginx ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.port==80)].nodePort}')
#   curl -H 'Host: content.ckad.local' http://<node-ip>:$NP/content

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# Concepts -> Services, Load Balancing, and Networking -> Ingress
# https://kubernetes.io/docs/concepts/services-networking/ingress/
# Tasks -> Access Applications in a Cluster -> Debug Services
# https://kubernetes.io/docs/tasks/debug/debug-application/debug-service/
