# Question 4 - Pick the right ServiceAccount

# Context:
# In the namespace monitoring, the Pod metrics-pod runs with the ServiceAccount
# wrong-sa and gets authorization errors when it lists Pods.
#
# The namespace contains:
#   ServiceAccounts: monitor-sa, wrong-sa, admin-sa
#   Roles:           metrics-reader, full-access, view-only
#   RoleBindings:    monitor-binding, admin-binding

# Task:
# 1. Find the ServiceAccount whose Role / RoleBinding grants the permissions
#    the Pod needs - and no more than that (least privilege).
#
# 2. Update the Pod metrics-pod to use that ServiceAccount (recreate the Pod,
#    keep everything else as it is).
#
# 3. Confirm the Pod no longer logs authorization errors.
#
# Do not create, modify or delete any Role or RoleBinding.

# Verify:
#   kubectl logs metrics-pod -n monitoring --tail=3

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# Reference -> API Access Control -> Using RBAC Authorization
# https://kubernetes.io/docs/reference/access-authn-authz/rbac/
# Tasks -> Configure Pods and Containers -> Configure Service Accounts for Pods
# https://kubernetes.io/docs/tasks/configure-pod-container/configure-service-account/
