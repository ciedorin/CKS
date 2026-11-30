# Question 3 - RBAC for a log collector

# Context:
# In the namespace audit, the Pod log-collector fails with authorization
# (Forbidden) errors when it lists Pods:
#
#   kubectl logs log-collector -n audit

# Task:
# 1. Create a ServiceAccount named log-sa in the namespace audit.
#
# 2. Create a Role named log-role in the namespace audit that grants
#    get, list and watch on pods.
#
# 3. Create a RoleBinding named log-rb in the namespace audit that binds the
#    Role log-role to the ServiceAccount log-sa.
#
# 4. Update the Pod log-collector to use the ServiceAccount log-sa.
#    (serviceAccountName cannot be changed on a running Pod: recreate it and
#    keep everything else of the Pod as it is.)

# Verify:
#   kubectl auth can-i list pods -n audit --as=system:serviceaccount:audit:log-sa
#   kubectl logs log-collector -n audit --tail=3

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# Reference -> API Access Control -> Using RBAC Authorization
# https://kubernetes.io/docs/reference/access-authn-authz/rbac/
# Tasks -> Configure Pods and Containers -> Configure Service Accounts for Pods
# https://kubernetes.io/docs/tasks/configure-pod-container/configure-service-account/
