# Question 7 - NetworkPolicies and Pod labels

# Context:
# In the namespace network-demo there are three Pods: front, db and newpod.
# Four NetworkPolicies already exist and are correct:
#
#   deny-all, allow-all, front-policy, db-policy
#
# Right now newpod cannot talk to anything.

# Task:
# 1. Inspect the NetworkPolicies and find out which labels they select.
#
# 2. Change the labels of the Pod newpod so that:
#      - newpod can reach front, and front can reach newpod
#      - newpod can reach db, and db can reach newpod
#
# 3. Do not create, modify or delete any NetworkPolicy, do not change the
#    labels of front and db, and do not recreate the Pods with other names.

# Verify:
#   kubectl get pods -n network-demo --show-labels
#   FRONT=$(kubectl get pod front -n network-demo -o jsonpath='{.status.podIP}')
#   kubectl exec -n network-demo newpod -- wget -qO- -T 3 http://$FRONT

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# Concepts -> Services, Load Balancing, and Networking -> Network Policies
# https://kubernetes.io/docs/concepts/services-networking/network-policies/
# Concepts -> Overview -> Objects -> Labels and Selectors
# https://kubernetes.io/docs/concepts/overview/working-with-objects/labels/
