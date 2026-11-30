# Question 11 - Security contexts - Solution

kubectl edit deployment secure-app

# spec.template.spec:
#
#    spec:
#      securityContext:          # <- Pod level
#        runAsUser: 1000
#      containers:
#      - name: app
#        image: busybox:1.36
#        command: [...]
#        securityContext:        # <- container level
#          capabilities:
#            add: ["NET_ADMIN"]

# Pitfall: capabilities only exist on the CONTAINER securityContext, and
# runAsUser must go on the POD securityContext here (both places are valid
# for runAsUser, but the task asks for the Pod level).

kubectl rollout status deployment secure-app

# Verify
kubectl get deploy secure-app -o jsonpath='{.spec.template.spec.securityContext}'; echo
kubectl get deploy secure-app -o jsonpath='{.spec.template.spec.containers[?(@.name=="app")].securityContext}'; echo
kubectl exec deploy/secure-app -- id -u
