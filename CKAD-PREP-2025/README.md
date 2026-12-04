# CKAD Practice (Simple Edition)

Straightforward CKAD (Certified Kubernetes Application Developer) practice labs. Every question lives in its own folder with bash files:

**Note:** This is a living repo and may still contain bugs or rough edges. If you spot an issue—especially in lab setup or validation scripts—please open an issue or PR so it can be fixed.

**Exam prep note:** These questions are designed to be similar to the CKAD exam, but they are not meant to be exact matches. Learn the underlying concepts in depth and try different scenarios so you can solve variations under exam conditions.

- `LabSetUp.bash` — set up the environment for the question.
- `Questions.bash` — the scenario text plus documentation references.
- `SolutionNotes.bash` — a step-by-step solution when you need a hint.
- `validate.bash` — automatic validation checks to confirm your solution is correct.
- `cleanup.bash` — clean up and remove resources created during the question.

---

## How to Use

1. Launch the [Killercoda CKAD playground](https://killercoda.com/killer-shell-ckad) or your own cluster.
2. Clone this repo inside the environment:
   ```bash
   git clone <your-repo-url> ~/CKAD-PREP-2025
   cd ~/CKAD-PREP-2025
   ```
3. Run a question setup by number:
   ```bash
   scripts/run-question.sh 5
   ```
4. Work through the task, then consult `SolutionNotes.bash` if you need help.
5. Validate your solution:
   ```bash
   scripts/validate-question.sh 5
   ```
6. Clean up resources when done:
   ```bash
   scripts/cleanup-question.sh 5
   ```

---

## Validating Your Solutions

Each question has a `validate.bash` script that runs automated checks against your cluster to confirm the solution is correct.

### Validate a single question
```bash
# By question number
scripts/validate-question.sh 5

# By directory name
scripts/validate-question.sh Question-8-Broken-Deployment
```

### Validate all questions
```bash
scripts/validate-question.sh all
```

The script outputs `PASS` or `FAIL` for each check, with a final score summary. Exit code is `0` if all checks pass, non-zero otherwise.

---

## Simulated Exam Desktop (VSCodium)

You can use **VSCodium** (an open-source VS Code build) inside the Killercoda simulated desktop to edit files in a familiar IDE environment, similar to what is available in the real exam.

> **NOTE: A paid Killercoda subscription is required** for the simulated desktop environment.
> Without it, the desktop GUI is not available and VSCodium cannot be launched graphically.

### Install VSCodium
```bash
scripts/install-codium.sh
```

### Launch VSCodium
Once installed, open it from inside your repo:
```bash
cd ~/CKAD-PREP-2025
codium --no-sandbox --user-data-dir .
```

---

## Mock Exam Mode (all 17 tasks, 120 minutes)

Every question uses its own resources, so all 17 can be set up in the same
cluster at once, like a real exam.

```bash
scripts/start-exam.sh          # cleanup + setup of all 17 tasks, starts the timer
scripts/show-question.sh 1     # read a task (does NOT run its setup again)
scripts/time-left.sh           # remaining time
scripts/grade-exam.sh          # grade everything (add -v to see every check)
```

Grading gives partial credit: each task scores the share of its checks that
pass, every task has the same weight, and the total is the average.
**66% or more is a pass**, like the real CKAD. The full check list is written
to `/tmp/ckad-exam-report.txt`. The duration can be changed with
`CKAD_EXAM_MINUTES=90 scripts/start-exam.sh`.

On the real exam each task usually runs on its own instance (`ssh <host>`).
Here everything is one cluster: just use the namespace named in the task.

---

## Available Questions

| # | Topic | Focus area |
|---|-------|------------|
| 1 | Secret from env vars | Move hard-coded credentials into a Secret, `valueFrom.secretKeyRef` |
| 2 | CronJob | Schedule, history limits, `activeDeadlineSeconds`, `restartPolicy` |
| 3 | RBAC | ServiceAccount + Role + RoleBinding, recreate a Pod with a new SA |
| 4 | ServiceAccount fix | Pick the least privilege SA from existing Roles / RoleBindings |
| 5 | Podman build & save | Build an image from a Dockerfile, save it as a tarball |
| 6 | Canary deployment | Split traffic 8:2 between two Deployments behind one Service |
| 7 | NetworkPolicy labels | Label a Pod so existing deny-all / allow policies let it talk to two other Pods |
| 8 | Broken Deployment manifest | `apps/v1`, missing selector, selector vs. template labels |
| 9 | Rolling update & rollback | `kubectl set image`, `rollout status`, `rollout undo` |
| 10 | Readiness probe | `httpGet` probe with delay and period |
| 11 | Security context | Pod-level `runAsUser`, container capability `NET_ADMIN` |
| 12 | Service selector | Fix a Service that selects no Pods |
| 13 | NodePort Service | `type: NodePort`, port 80 → targetPort 9090 |
| 14 | Ingress | Host + `Prefix` path to a Service |
| 15 | Ingress troubleshooting | Find the wrong backend port of an Ingress |
| 16 | LimitRange memory | Fit requests/limits under a namespace maximum |
| 17 | Deployment + env + Service | Replicas, env var, containerPort, `kubectl expose` |

---

## Notes and requirements

All questions run as `root` on a node that has `kubectl` access to the cluster
(the default on Killercoda). The validation scripts use `python3` and `curl`.

| Question | Needs |
|---|---|
| 3, 4 | pulls `curlimages/curl:8.10.1` (the Pods call the API with their ServiceAccount token) |
| 5 | Podman (installed with `apt-get` by `LabSetUp.bash` if missing) and internet access to pull `busybox` from docker.io. Files live in `/root`. |
| 7 | a CNI that enforces NetworkPolicies (Calico, Cilium, Canal...). With flannel or kindnet alone the "blocked" checks fail. |
| 8 | writes `/root/broken-deploy.yaml` |
| 13 | the node running the scripts can reach `<node-ip>:<nodePort>` |
| 14, 15 | ingress-nginx, installed by `LabSetUp.bash` if missing (`scripts/ensure-ingress-nginx.sh`, bare-metal manifest with a NodePort). `nginx` becomes the default IngressClass if the cluster has none. Cleanup leaves the controller installed. |
| 15 | writes `/root/content-app/` |
| 17 | the image `ifccncf/nginx:1.13.7` may not pull: `ImagePullBackOff` is expected and not graded |

Namespaces used: `default` (1, 2, 6, 9, 10, 11, 13), `audit` (3), `monitoring` (4),
`network-demo` (7), `ckad-tutorial` (8), `ckad-svc` (12), `ckad-web` (14),
`ckad-content` (15), `ckad-db` (16), `ckad` (17). Cleanup of a question that owns
a namespace deletes that whole namespace.
