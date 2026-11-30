# Question 9 - Rolling update and rollback

# Context:
# In the namespace default, the Deployment app-v1 runs the image nginx:1.20

# Task:
# 1. Update the Deployment to use the image nginx:1.25
#
# 2. Verify that the rolling update completes successfully.
#
# 3. Roll back to the previous revision.
#
# 4. Verify that the rollback completed and the image is nginx:1.20 again.

# Verify:
#   kubectl rollout history deployment app-v1
#   kubectl get deploy app-v1 -o jsonpath='{.spec.template.spec.containers[0].image}'

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# Concepts -> Workloads -> Workload Management -> Deployments
# https://kubernetes.io/docs/concepts/workloads/controllers/deployment/#updating-a-deployment
# https://kubernetes.io/docs/concepts/workloads/controllers/deployment/#rolling-back-a-deployment
