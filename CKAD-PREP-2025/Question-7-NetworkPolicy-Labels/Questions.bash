# Question 7 - NetworkPolicies and Pod labels

# Context:
# In the namespace network-demo, the Pods frontend, backend and database must
# communicate in the chain:
#
#   frontend  ->  backend  ->  database
#
# Three NetworkPolicies already exist and are correct. Right now they do not
# protect anything.

# Task:
# 1. Inspect the NetworkPolicies and compare their selectors with the labels
#    of the Pods.
#
# 2. Fix the Pod labels so the policies select the intended Pods: frontend may
#    reach backend, backend may reach database, and frontend may NOT reach
#    database directly.
#
# 3. Do not create, modify or delete any NetworkPolicy, and do not recreate
#    the Pods with other names.

# Verify:
#   kubectl get pods -n network-demo --show-labels
#   BACKEND=$(kubectl get pod backend -n network-demo -o jsonpath='{.status.podIP}')
#   kubectl exec -n network-demo frontend -- wget -qO- -T 3 http://$BACKEND

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# Concepts -> Services, Load Balancing, and Networking -> Network Policies
# https://kubernetes.io/docs/concepts/services-networking/network-policies/
# Concepts -> Overview -> Objects -> Labels and Selectors
# https://kubernetes.io/docs/concepts/overview/working-with-objects/labels/
