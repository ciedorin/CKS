# Question 1 - Secret from hard-coded env vars

# Context:
# In the namespace default, the Deployment api-server has its database
# credentials hard-coded as plain environment variables:
#
#   DB_USER=admin
#   DB_PASS=Secret123!

# Task:
# 1. Create a Secret named db-credentials in the namespace default that holds
#    these credentials.
#
# 2. Update the Deployment api-server so that both DB_USER and DB_PASS are read
#    from the Secret with valueFrom.secretKeyRef (no plain value: any more).
#
# 3. Do not rename the Deployment and do not move it to another namespace.

# Verify:
#   kubectl exec deploy/api-server -- printenv DB_USER DB_PASS

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# Concepts -> Configuration -> Secrets
# https://kubernetes.io/docs/concepts/configuration/secret/
# Tasks -> Inject Data Into Applications -> Distribute Credentials Securely Using Secrets
# https://kubernetes.io/docs/tasks/inject-data-application/distribute-credentials-secure/
