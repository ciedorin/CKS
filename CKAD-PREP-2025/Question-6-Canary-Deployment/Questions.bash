# Question 6 - Manual canary deployment

# Context:
# In the namespace default the following resources exist:
#   - Deployment web-app with 5 replicas, labels app=webapp, version=v1
#   - Service web-service with selector app=webapp

# Task:
# 1. Scale the Deployment web-app to 8 replicas (80% of 10 in total).
#
# 2. Create a new Deployment web-app-canary with 2 replicas and the labels
#    app=webapp, version=v2, using the image nginx:1.26
#
# 3. Both Deployments must be selected by the Service web-service.
#
# 4. Verify the traffic split using the Service endpoints (10 in total).

# Note: this is a manual canary pattern - the traffic is split by the number of
# replicas behind one Service (8 stable : 2 canary).

# Verify:
#   kubectl get pods -l app=webapp -L version
#   kubectl get endpoints web-service

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# Concepts -> Cluster Administration -> Managing Workloads -> Canary deployments
# https://kubernetes.io/docs/concepts/workloads/management/#canary-deployments
# Concepts -> Workloads -> Workload Management -> Deployments
# https://kubernetes.io/docs/concepts/workloads/controllers/deployment/
