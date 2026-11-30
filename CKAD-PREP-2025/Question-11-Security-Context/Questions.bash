# Question 11 - Security contexts

# Context:
# In the namespace default, the Deployment secure-app runs without any
# security context.

# Task:
# 1. Set runAsUser: 1000 at the POD level
#    (spec.template.spec.securityContext).
#
# 2. Add the capability NET_ADMIN to the container named app
#    (container securityContext.capabilities.add).
#
# The Deployment must roll out successfully afterwards.

# Verify:
#   kubectl exec deploy/secure-app -- id -u      # 1000

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# Tasks -> Configure Pods and Containers -> Configure a Security Context for a Pod or Container
# https://kubernetes.io/docs/tasks/configure-pod-container/security-context/
# https://kubernetes.io/docs/tasks/configure-pod-container/security-context/#set-capabilities-for-a-container
