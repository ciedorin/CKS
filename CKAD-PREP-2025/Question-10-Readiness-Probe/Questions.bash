# Question 10 - Readiness probe

# Context:
# In the namespace default, the Deployment api-deploy runs a container that
# listens on port 8080.

# Task:
# Add a readiness probe to the container of the Deployment with:
#
#   - HTTP GET on the path /ready
#   - port 8080
#   - initialDelaySeconds: 5
#   - periodSeconds: 10
#
# Make sure the Deployment rolls out successfully.

# Verify:
#   kubectl rollout status deployment api-deploy
#   kubectl describe pod -l app=api-deploy | grep -i readiness

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# Tasks -> Configure Pods and Containers -> Configure Liveness, Readiness and Startup Probes
# https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/#define-readiness-probes
