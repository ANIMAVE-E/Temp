# Kubernetes Automation

*Scripting › DevOps Scripting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-kubernetes-automation

Diya was the only SRE at an edtech company in Pune that ran mock tests for engineering entrance exams. The platform had 22 services spread over three Kubernetes clusters: dev, staging and prod. Every Tuesday release followed a wiki page with 41 steps. Diya switched contexts by hand, ran `kubectl apply` for each folder, refreshed `kubectl get pods` until things looked fine, and moved on. A normal release took close to two hours.

In October the wiki page bit back. Diya finished staging, forgot that the terminal was still pointed at prod, and applied the staging overlay there. For 11 minutes the exam API in prod talked to the staging database, right in the middle of a Sunday mock test with 38,000 students online. The same month finance flagged that the dev cluster cost about ₹1.6 lakh, most of it for pods that sat idle every night and weekend. Two different problems, one root cause: people were doing by hand what a script should do.

![Map of this topic. A black header node, Kubernetes Automation, points to six parts. kubectl for scripts, using jsonpath, jq and labels. A safe deploy script with diff, apply and undo. In cluster jobs using a CronJob and RBAC. The Python client for reports and logic. Diya's release day, 2 hours to 12 minutes. And interview questions, what they really ask.](../images/scripting-kubernetes-automation/1796025952177-130439373.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Kubernetes Automation Means

> 💡 **In one line**
> 
> Kubernetes automation is writing scripts, jobs and programs that talk to the Kubernetes API for you, so deploys, checks, cleanups and reports run the same way every time without a person typing kubectl commands.

Every kubectl command is just an HTTPS call to the **API server**. Anything you can do by hand, a script can do too, and it can do it with checks you would skip at 11 PM. Automation in Kubernetes usually takes one of four shapes:

- **Shell scripts around kubectl:** the fastest start. Good for deploys, health checks and small reports in CI.
- **Jobs and CronJobs inside the cluster:** for work that should run on a schedule without anyone's laptop being on.
- **Programs using a client library:** Python or Go code for logic that gets messy in bash, like reports across hundreds of pods.
- **Controllers and GitOps tools:** Argo CD, Flux and operators that keep watching and fixing state on their own.

This lesson focuses on the first three, because they are what a DevOps engineer writes in the first year on the job.

---

## 2. Making kubectl Script Friendly

The default table output of `kubectl get` is made for humans. Column widths change and headers get in the way. Scripts should ask for exactly the fields they need.

| Flag or option | What it gives you | Good for |
|---|---|---|
| -o name | Lines like pod/exam-api-7d9f8 | Looping over resources |
| -o jsonpath='...' | Only the fields you pick | Grabbing one value, like an image tag |
| -o custom-columns=... | A table with your own columns | Readable reports |
| -o json \| jq | Full object, filtered with jq | Conditions and maths across items |
| -l app=exam-api | Only resources with that label | Targeting one service safely |
| --field-selector status.phase=Failed | Server side filtering on a few fields | Finding failed or pending pods |
| --no-headers | Removes the header row | Piping into wc, awk or while loops |

#### One value with jsonpath

```bash
kubectl get deployment exam-api -n exams \
  -o jsonpath='{.spec.template.spec.containers[0].image}{"\n"}'
```

*Which image is prod actually running? This answers it in one line.*

```plaintext
123456789012.dkr.ecr.ap-south-1.amazonaws.com/exam-api:2.14.3
```

#### A real report with jq

This script lists every deployment in the cluster that has fewer ready pods than it asked for. The `// 0` part handles deployments where `readyReplicas` is missing because nothing is ready yet.

```bash
#!/usr/bin/env bash
set -euo pipefail

kubectl get deployments -A -o json \
  | jq -r '.items[]
      | select((.status.readyReplicas // 0) < .spec.replicas)
      | "\(.metadata.namespace)/\(.metadata.name) ready \(.status.readyReplicas // 0) of \(.spec.replicas)"'
```

*not-ready.sh: checked with shellcheck.*

```plaintext
exams/result-worker ready 1 of 3
notify/sms-sender ready 0 of 2
```

The output above is what Diya saw on the staging cluster one morning; your cluster will show its own names. An empty output means every deployment is fully ready, which makes this script a neat health check for CI.

---

## 3. A Safe Deploy Script

The October incident happened because the deploy depended on whatever context the terminal had. A good deploy script never trusts the current context. It names the context on every command, previews the change, applies it, waits for the result and rolls back on its own if the new pods never become ready.

![Flow of the safe deploy script in two rows. First row: check context, named and never assumed. Then kubectl diff, which exits 0 when nothing differs and 1 when something changed. Then kubectl apply, only if something changed. Second row: rollout status, waiting 180 seconds, leads to Deployed, new pods ready. If rollout status times out, a dashed arrow leads to rollout undo, back to the last good version.](../images/scripting-kubernetes-automation/1796025952959-395433927.png)

*The script decides at each step, so a person does not have to watch the terminal.*

```bash
#!/usr/bin/env bash
set -euo pipefail

CONTEXT="prod-mumbai"
NAMESPACE="exams"
DEPLOYMENT="exam-api"
OVERLAY="k8s/overlays/prod"
kc=(kubectl --context "$CONTEXT" --namespace "$NAMESPACE")

if ! kubectl config get-contexts -o name | grep -qx "$CONTEXT"; then
  echo "Context $CONTEXT not found in kubeconfig" >&2
  exit 1
fi

set +e
"${kc[@]}" diff -k "$OVERLAY"
diff_status=$?
set -e

if [[ $diff_status -eq 0 ]]; then
  echo "Nothing to change in $NAMESPACE"
  exit 0
elif [[ $diff_status -gt 1 ]]; then
  echo "kubectl diff failed with code $diff_status" >&2
  exit "$diff_status"
fi

"${kc[@]}" apply -k "$OVERLAY"

if ! "${kc[@]}" rollout status "deployment/$DEPLOYMENT" --timeout=180s; then
  echo "Rollout of $DEPLOYMENT failed, rolling back" >&2
  "${kc[@]}" rollout undo "deployment/$DEPLOYMENT"
  "${kc[@]}" rollout status "deployment/$DEPLOYMENT" --timeout=180s
  exit 1
fi

echo "Deployed $DEPLOYMENT to $NAMESPACE on $CONTEXT"
```

*deploy.sh: checked with shellcheck.*

- **kc array:** every kubectl call carries `--context` and `--namespace`. Switching contexts in another terminal can no longer change where this script deploys.
- **kubectl diff:** shows what would change against the live objects. It exits with `0` when nothing differs, `1` when something differs and a higher code on a real error, which is why `set -e` is paused around it.
- **apply -k:** applies a Kustomize overlay, so prod values live in `k8s/overlays/prod` and never get mixed with staging ones.
- **rollout status --timeout:** blocks until the new ReplicaSet is fully available, or fails after 180 seconds. No more refreshing `get pods`.
- **rollout undo:** goes back to the previous ReplicaSet. The script still exits with `1`, so CI shows the release as failed.

When the new image crashes on start, the end of the run looks like this. The text is what kubectl prints; the names are Diya's.

```plaintext
deployment.apps/exam-api configured
Waiting for deployment "exam-api" rollout to finish: 1 out of 4 new replicas have been updated...
error: timed out waiting for the condition
Rollout of exam-api failed, rolling back
deployment.apps/exam-api rolled back
deployment "exam-api" successfully rolled out
```

> **Note**
> 
> Never use `sleep 60` to wait for Kubernetes. Use `kubectl rollout status` for deployments and `kubectl wait` for everything else, for example `kubectl wait --for=condition=complete job/db-migrate --timeout=300s`. They return as soon as the condition is true and fail clearly when it is not.

---

## 4. Automation That Lives Inside the Cluster

The dev cluster bill needed a different fix. Nobody should have to remember to scale dev down at night, and a laptop cron job dies the day the laptop is closed. A **CronJob** runs the work inside the cluster on a schedule. It needs an identity, so it gets a **ServiceAccount**, and that identity gets only the permissions it needs through a **Role** and **RoleBinding**.

![Top to bottom flow of in cluster automation. A CronJob, highlighted in yellow, fires at 9 PM IST Monday to Friday. It creates a Job and Pod that runs kubectl scale. The Pod uses the ServiceAccount token of night-scaler in the dev namespace. The API server, also yellow, checks the request against the Role using RBAC. At the end the dev deployments are scaled to zero replicas.](../images/scripting-kubernetes-automation/1796025953773-938094103.png)

*The Pod proves who it is with a ServiceAccount token, and RBAC decides what it may change.*

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: night-scaler
  namespace: dev
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: deployment-scaler
  namespace: dev
rules:
  - apiGroups: ["apps"]
    resources: ["deployments"]
    verbs: ["get", "list"]
  - apiGroups: ["apps"]
    resources: ["deployments/scale"]
    verbs: ["get", "update", "patch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: night-scaler-binding
  namespace: dev
subjects:
  - kind: ServiceAccount
    name: night-scaler
    namespace: dev
roleRef:
  kind: Role
  name: deployment-scaler
  apiGroup: rbac.authorization.k8s.io
```

*rbac.yaml: the job can list deployments and change their scale in dev, and nothing else. Checked with kubeconform and yamllint.*

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: dev-night-scale-down
  namespace: dev
spec:
  schedule: "0 21 * * 1-5"
  timeZone: "Asia/Kolkata"
  concurrencyPolicy: Forbid
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 3
  jobTemplate:
    spec:
      backoffLimit: 2
      template:
        spec:
          serviceAccountName: night-scaler
          restartPolicy: Never
          containers:
            - name: kubectl
              image: registry.k8s.io/kubectl:v1.34.1
              command: ["kubectl"]
              args:
                - scale
                - deployment
                - --all
                - --replicas=0
                - --namespace=dev
              resources:
                requests:
                  cpu: 50m
                  memory: 64Mi
                limits:
                  memory: 128Mi
```

*cronjob.yaml: checked with kubeconform and yamllint. Pick a kubectl image version close to your cluster version.*

- **timeZone:** without it the schedule runs in the controller's time zone, usually UTC, and 9 PM would mean 2:30 AM in India.
- **concurrencyPolicy: Forbid:** a slow run is never doubled up by the next one.
- **History limits:** keep the last three successful and failed Jobs so you can read their logs, without piling up old pods.

Before trusting it, test the permissions and run it once by hand:

```bash
kubectl auth can-i patch deployments --subresource=scale -n dev --as=system:serviceaccount:dev:night-scaler
kubectl auth can-i delete deployments -n dev --as=system:serviceaccount:dev:night-scaler
kubectl create job manual-scale-test --from=cronjob/dev-night-scale-down -n dev
```

```plaintext
yes
no
job.batch/manual-scale-test created
```

A matching CronJob at `0 9 * * 1-5` scales things back up in the morning. Diya stored the normal replica counts in the Kustomize overlay, so the morning job simply runs `kubectl apply -k` again from a pipeline.

---

## 5. When Bash Is Not Enough: The Python Client

Bash with jq is fine for a filter or two. Once you need loops inside loops, retries or a report sent to Slack, a real language is easier to read and test. The official `kubernetes` Python package talks to the same API that kubectl uses.

```python
from kubernetes import client, config


def main():
    try:
        config.load_incluster_config()
    except config.ConfigException:
        config.load_kube_config()
    v1 = client.CoreV1Api()
    pods = v1.list_pod_for_all_namespaces(watch=False)
    for pod in pods.items:
        for status in pod.status.container_statuses or []:
            if status.restart_count >= 5:
                print(f"{pod.metadata.namespace}/{pod.metadata.name} "
                      f"{status.name} restarts={status.restart_count}")


if __name__ == "__main__":
    main()
```

*restarts.py: install with pip install kubernetes. Checked with py_compile.*

The `try` block is the useful trick. Inside a pod the script uses its ServiceAccount token through `load_incluster_config()`. On a laptop that fails, so it falls back to your kubeconfig. The same file works in both places. A run against staging printed this:

```plaintext
exams/result-worker-6c8d5b7f9-2kq4x result-worker restarts=17
notify/sms-sender-58f9d4c6b-x7wpl sms-sender restarts=9
```

Go has `client-go`, which is what kubectl and most operators are built on. Learn it later if you start writing controllers; Python covers most reporting and glue work.

---

## 6. Picking the Right Tool

| Tool | Best for | Watch out for |
|---|---|---|
| Bash plus kubectl | Deploy steps in CI, quick checks, one off fixes | Quoting, exit codes and context mistakes |
| kubectl wait and rollout status | Waiting for a real condition | Always set a timeout |
| CronJob with a ServiceAccount | Scheduled work inside the cluster | Give the smallest RBAC that works |
| Python or Go client | Reports, complex logic, retries | Pin the client to a version near your cluster |
| Helm or Kustomize | Templating many environments | Keep secrets out of plain values files |
| Argo CD or Flux | Keeping clusters equal to Git all the time | Manual kubectl changes get reverted |

These tools stack. Many teams use Kustomize for the manifests, a short bash script in CI for checks, and later move the apply step to Argo CD once the team is ready for GitOps.

---

## 7. Diya's Release Day, Replayed Properly

Three weeks after the incident, the 41 step wiki page was gone. A Tuesday release now looked like this:

1. **Merge:** a pull request bumps the image tag in `k8s/overlays/prod/kustomization.yaml`.
2. **Preview:** the pipeline runs `kubectl diff -k` and posts the diff on the pull request for review.
3. **Deploy:** after approval, `deploy.sh` runs with the prod context named inside it, not taken from anyone's terminal.
4. **Wait:** `rollout status` blocks for up to 180 seconds per service.
5. **Recover:** if pods never become ready, the script rolls back and marks the run red.
6. **Check:** `not-ready.sh` runs last and must print nothing.

All 22 services went out in about 12 minutes, mostly waiting time. The night scale down CronJob, plus a weekend schedule, cut the dev cluster bill from about ₹1.6 lakh to about ₹90,000 a month.

> 💡 **What changed**
> 
> Diya did not learn a new platform. The same kubectl commands moved from fingers into files, and each file added one check a tired person would skip: the exact context, a preview, a timeout and a rollback.

---

## 8. Common Myths

**✅ Pros**

- Reality: a 30 line bash script with diff, apply and rollout status removes most manual release risk.
- Reality: CronJobs with their own ServiceAccount run without anyone's laptop or personal credentials.
- Reality: kubectl wait and rollout status return the moment pods are ready, so automation is often faster.
- Reality: GitOps tools still need scripts around them for checks, migrations and reports.

**❌ Cons**

- Myth: you need an operator or a big platform before you can automate anything.
- Myth: scheduled cluster tasks must run from a cron job on some server.
- Myth: waiting with sleep is safer because it gives pods extra time.
- Myth: once you adopt Argo CD you never write a Kubernetes script again.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Relying on the current context | A script deploys to whichever cluster the terminal points at | Pass --context and --namespace on every call |
| Parsing the default table output | Scripts break when a column changes width or order | Use -o jsonpath, -o name or -o json with jq |
| Using sleep to wait for pods | Too short fails, too long wastes minutes | Use rollout status or kubectl wait with a timeout |
| Giving the CronJob cluster-admin | A bug or leaked token can delete anything | A Role with only the verbs and resources needed |
| Treating kubectl diff exit code 1 as failure | set -e stops the script whenever there are changes | Capture the code: 0 same, 1 changes, above 1 error |
| Forgetting timeZone on CronJobs | The job runs at the UTC hour, not the Indian one | Set timeZone: Asia/Kolkata |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you make a deploy script safe? | Explicit context, diff first, rollout status with timeout, automatic rollback, non zero exit on failure |
| How do you wait for a deployment in CI? | kubectl rollout status with --timeout, or kubectl wait on a condition, never sleep |
| How does a pod talk to the API server? | ServiceAccount token mounted in the pod, RBAC Role and RoleBinding decide permissions |
| How do you get one field from kubectl? | -o jsonpath, or -o json piped to jq for complex filters |
| When would you use a client library over kubectl? | Complex logic, loops, retries, reports, in cluster tools; Python client or client-go |

#### A weak answer and a strong one

> I write bash scripts that run kubectl apply and then I check the pods to see if the deployment worked.

> My deploy script never trusts the current context. Every kubectl call carries --context and --namespace. It runs kubectl diff and treats exit code 1 as changes, not failure. Then it applies, waits with rollout status and a 180 second timeout, and runs rollout undo and exits non zero if pods never get ready. Scheduled work like scaling dev to zero at night runs as a CronJob with its own ServiceAccount and a Role that can only patch deployment scale.

The strong answer names the exact failure each step prevents. Interviewers often follow up on the diff exit codes or on why the CronJob should not use cluster-admin, and this candidate is ready for both.

---

## 11. Try This Today

You can do all of this for free on your laptop in about 40 minutes.

- **Make a cluster:** install kind and run `kind create cluster --name lab`. Its context is called `kind-lab`.
- **Deploy something:** `kubectl create deployment web --image=nginx:1.27 --replicas=2`, then `kubectl rollout status deployment/web --timeout=60s`.
- **Break it on purpose:** `kubectl set image deployment/web nginx=nginx:does-not-exist` and watch rollout status time out. Then run `kubectl rollout undo deployment/web`.
- **Script it:** adapt `deploy.sh` with `CONTEXT=kind-lab`, and run shellcheck on it.
- **Go in cluster:** apply the ServiceAccount, Role and CronJob in a `dev` namespace, then trigger it with `kubectl create job --from=cronjob/...` and read the logs.

---

## 12. Key Takeaways

- Kubernetes automation means scripts, jobs and programs calling the API so routine work runs the same way every time.
- Scripts should read kubectl output with jsonpath, -o name or jq, never the human table.
- A safe deploy names its context, previews with diff, waits with rollout status and rolls back on failure.
- Scheduled cluster work belongs in a CronJob with its own ServiceAccount and the smallest Role that works.
- Move to the Python client or client-go when the logic gets too tangled for bash.
- Next up is **Terraform Automation**, which shows how to wrap terraform plan and apply in scripts and pipelines just as safely.
