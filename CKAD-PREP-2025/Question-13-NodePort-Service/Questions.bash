# Question 13 - NodePort Service

# Context:
# In the namespace default, the Deployment api-app exists. Its Pods are
# labelled app=api and listen on container port 9090.

# Task:
# Create a Service named api-nodeport in the namespace default that:
#
#   1. has the type NodePort
#   2. selects the Pods with the label app=api
#   3. maps the Service port 80 to the target port 9090

# Verify:
#   kubectl get svc api-nodeport
#   kubectl get endpoints api-nodeport
#   curl http://<node-ip>:<nodePort>/

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# Concepts -> Services, Load Balancing, and Networking -> Service (type NodePort)
# https://kubernetes.io/docs/concepts/services-networking/service/#type-nodeport
