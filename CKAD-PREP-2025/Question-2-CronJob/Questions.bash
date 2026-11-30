# Question 2 - CronJob

# Task:
# Create a CronJob named backup-job in the namespace default with:
#
#   - Schedule:                    every 30 minutes  (*/30 * * * *)
#   - Image:                       busybox:latest
#   - Container command:           echo "Backup completed"
#   - successfulJobsHistoryLimit:  3
#   - failedJobsHistoryLimit:      2
#   - activeDeadlineSeconds:       300
#   - restartPolicy:               Never

# Tip: kubectl explain cronjob.spec  (and cronjob.spec.jobTemplate.spec)
# shows where each field belongs.

# Verify:
#   kubectl get cronjob backup-job
#   kubectl create job backup-test --from=cronjob/backup-job && kubectl logs job/backup-test

# Documentation Reference
# Tip: Navigate the documentation manually to build familiarity with its structure
# Concepts -> Workloads -> Workload Management -> CronJob
# https://kubernetes.io/docs/concepts/workloads/controllers/cron-jobs/
# Concepts -> Workloads -> Workload Management -> Jobs (activeDeadlineSeconds)
# https://kubernetes.io/docs/concepts/workloads/controllers/job/#job-termination-and-cleanup
