# Question 16 - Memory limits vs. a namespace LimitRange

# Context:
# The Pod of the Deployment nosql in the namespace ckad-db fails to start,
# because the memory configuration of its Container violates the namespace's
# memory constraint.
#
# The namespace ckad-db has a LimitRange that sets a MAXIMUM memory constraint
# per Container.

# Task:
# Update the Deployment nosql so that its Container:
#
#   - requests 128Mi of memory
#   - limits the memory to HALF of the maximum memory constraint set for the
#     namespace ckad-db
#
# After your change the Pod must start successfully.

# Verify:
#   kubectl get pods -n ckad-db

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# Concepts -> Policies -> Limit Ranges
# https://kubernetes.io/docs/concepts/policy/limit-range/
# Tasks -> Administer a Cluster -> Manage Memory, CPU, and API Resources
#   -> Configure Minimum and Maximum Memory Constraints for a Namespace
# https://kubernetes.io/docs/tasks/administer-cluster/manage-resources/memory-constraint-namespace/
