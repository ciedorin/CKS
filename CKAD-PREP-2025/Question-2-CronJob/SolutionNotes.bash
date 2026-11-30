# Question 2 - CronJob - Solution

# Step 1 - generate a skeleton
kubectl create cronjob backup-job -n default \
  --image=busybox:latest \
  --schedule="*/30 * * * *" \
  --dry-run=client -o yaml -- /bin/sh -c 'echo "Backup completed"' > backup-job.yaml

# Step 2 - add the remaining fields. Where they go:
#   spec.successfulJobsHistoryLimit                  -> CronJob spec
#   spec.failedJobsHistoryLimit                      -> CronJob spec
#   spec.jobTemplate.spec.activeDeadlineSeconds      -> Job spec
#   spec.jobTemplate.spec.template.spec.restartPolicy -> Pod spec
#
# apiVersion: batch/v1
# kind: CronJob
# metadata:
#   name: backup-job
#   namespace: default
# spec:
#   schedule: "*/30 * * * *"
#   successfulJobsHistoryLimit: 3
#   failedJobsHistoryLimit: 2
#   jobTemplate:
#     spec:
#       activeDeadlineSeconds: 300
#       template:
#         spec:
#           restartPolicy: Never
#           containers:
#           - name: backup-job
#             image: busybox:latest
#             command: ["/bin/sh", "-c", "echo \"Backup completed\""]

kubectl apply -f backup-job.yaml

# Verify
kubectl get cronjob backup-job -o yaml
kubectl create job backup-test --from=cronjob/backup-job
kubectl logs job/backup-test        # Backup completed
kubectl delete job backup-test
