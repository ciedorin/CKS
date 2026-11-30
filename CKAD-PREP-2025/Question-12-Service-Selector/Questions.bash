# Question 12 - Fix a Service selector

# Context:
# In the namespace ckad-svc, the Deployment web-app runs pods labelled
#   app=webapp, tier=frontend
#
# The Service web-svc exists but has the wrong selector app=wrongapp, so it
# sends traffic nowhere.

# Task:
# Update the Service web-svc so that it selects the pods of the Deployment
# web-app.

# Verify:
#   kubectl get endpoints web-svc -n ckad-svc
#   kubectl run tmp -n ckad-svc --rm -it --restart=Never --image=busybox:1.36 -- wget -qO- web-svc

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# Concepts -> Services, Load Balancing, and Networking -> Service
# https://kubernetes.io/docs/concepts/services-networking/service/#defining-a-service
# Concepts -> Overview -> Objects -> Labels and Selectors
# https://kubernetes.io/docs/concepts/overview/working-with-objects/labels/
