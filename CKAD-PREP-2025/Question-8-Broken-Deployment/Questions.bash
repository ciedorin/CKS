# Question 8 - Fix a broken Deployment manifest

# Context:
# The file /root/broken-deploy.yaml contains a Deployment manifest that the API
# server rejects. Read the errors, fix the manifest and apply it so that the
# Deployment rolls out successfully in the namespace ckad-tutorial.

# Task:
# 1. kubectl apply --dry-run=server -f /root/broken-deploy.yaml must succeed.
#
# 2. The Deployment workshop-web must have 2 available replicas.
#
# 3. Both Pods must be selected by the label selector app=workshop-web.

# Hint: there is more than one problem. Fix them one at a time and re-read the
# error message after each fix.

# Verify:
#   kubectl apply -f /root/broken-deploy.yaml
#   kubectl get deploy workshop-web -n ckad-tutorial
#   kubectl get pods -n ckad-tutorial -l app=workshop-web

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# Concepts -> Workloads -> Workload Management -> Deployments (Selector)
# https://kubernetes.io/docs/concepts/workloads/controllers/deployment/#selector
# Reference -> Deprecated API Migration Guide
# https://kubernetes.io/docs/reference/using-api/deprecation-guide/
