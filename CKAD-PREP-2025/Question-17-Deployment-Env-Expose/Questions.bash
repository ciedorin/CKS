# Question 17 - Deployment with an env var and an exposed port

# Task:
# 1. Create a Deployment named expose in the existing namespace ckad that runs
#    6 replicas of a Pod. Use a single container with the image
#
#       ifccncf/nginx:1.13.7
#
# 2. Add an environment variable NGINX_PORT with the value 8001 to the container.
#
# 3. Expose port 8001:
#      - declare containerPort 8001 on the container
#      - create a Service (ClusterIP) named expose in the namespace ckad that
#        sends port 8001 to the Pods of the Deployment

# Note: the image ifccncf/nginx:1.13.7 may not pull in this environment (just
# like in the real exam), so the Pods can show ImagePullBackOff. That is
# expected: the grading checks the Deployment and Service definitions, not
# whether the Pods are Running.

# Verify:
#   kubectl get deploy,svc -n ckad
#   kubectl describe svc expose -n ckad

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# Concepts -> Workloads -> Workload Management -> Deployments
# https://kubernetes.io/docs/concepts/workloads/controllers/deployment/
# Tasks -> Inject Data Into Applications -> Define Environment Variables for a Container
# https://kubernetes.io/docs/tasks/inject-data-application/define-environment-variable-container/
# Concepts -> Services, Load Balancing, and Networking -> Service
# https://kubernetes.io/docs/concepts/services-networking/service/
