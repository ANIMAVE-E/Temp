# Jobs

*OpenShift › Pods & Workloads*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-jobs

Nakul was a backend engineer at an edtech company in Noida with about 48,000 paying students. On the first of every month a Python script sent fee reminder emails. When the company moved to OpenShift, a teammate in a hurry packaged that script as a Deployment with one replica, because that was the only YAML anyone had a template for.

The script finished at 2:14 AM and exited cleanly. A Deployment's pods always have `restartPolicy: Always`, so the kubelet started the container again, and it sent every email again. By 8:30 AM, when parents began calling, each student had received five reminders, over 2,40,000 emails in total, and the email provider had flagged the domain for bulk sending. Nakul scaled the Deployment to zero, apologised in the parents' WhatsApp groups and then learned what should have been used from the start: a **Job**.

![Map of this topic. A black header node named Jobs points to a dashed box with six parts in two columns. What a Job is, run to completion, in yellow. Parallel and indexed, completions and parallelism, in yellow. Retries and limits, backoffLimit and deadlines. Nakul's reminders, sent once, properly. A real Job manifest and the oc commands. And interview questions, what they really ask, in grey.](../images/openshift-jobs/1796026897184-224135261.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Job Actually Is

> 💡 **In one line**
> 
> A Job is a Kubernetes workload, used unchanged in OpenShift, that runs one or more pods until a set number of them finish successfully, retries failed pods up to a limit, and then stops instead of restarting forever.

Deployments, StatefulSets and DaemonSets are for things that should *always* be running. A Job is for work that has an end: a database migration, a monthly report, a data import, a cache warm up, a one time cleanup. Success is measured by exit codes. A container that exits with 0 counts as a completion, anything else counts as a failure.

Jobs belong to the `batch/v1` API group. The Job controller creates the pods, watches them and records the result in the Job's status. When the work is done, the pods stay in `Completed` state so you can still read their logs.

---

## 2. Jobs Compared With Other Workloads

|  | Deployment | Job | CronJob |
|---|---|---|---|
| Purpose | Keep pods running | Run to completion once | Create Jobs on a schedule |
| restartPolicy | Always (only option) | Never or OnFailure | Never or OnFailure, in its Job template |
| What success means | Pods stay Ready | Required number of exits with code 0 | Each Job it creates completes |
| After success | Keeps running | Stops; pods stay Completed | Waits for the next schedule |
| Typical use | APIs, frontends | Migrations, imports, reports | Nightly backups, monthly emails |

The `restartPolicy` row is the whole of Nakul's incident. A Job does not allow `Always`, so a finished script can never be started again by accident.

---

## 3. A Real Job Manifest

This is the Job Nakul wrote for the fee reminders. The image lives in the OpenShift internal registry, and like any pod under the default `restricted-v2` SCC it runs as a random UID, so the script must not need root.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: fee-reminders-2026-11
  namespace: billing
spec:
  backoffLimit: 2
  activeDeadlineSeconds: 3600
  ttlSecondsAfterFinished: 86400
  template:
    metadata:
      labels:
        app: fee-reminders
    spec:
      restartPolicy: Never
      containers:
        - name: sender
          image: image-registry.openshift-image-registry.svc:5000/billing/fee-reminders:2.4.1
          args: ["--month", "2026-11", "--batch-size", "500"]
          envFrom:
            - secretRef:
                name: smtp-and-db
          resources:
            requests:
              cpu: 200m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*fee-reminders.yaml: one pod, at most 2 retries, a one hour deadline and automatic cleanup after a day.*

- **restartPolicy: Never:** a failed container is not restarted in place. The Job creates a fresh pod instead, so each attempt has its own logs.
- **backoffLimit: 2:** allows two retries before the Job is marked Failed. The default is 6, which for an email job means up to seven rounds of sending.
- **activeDeadlineSeconds: 3600:** kills the Job if it runs longer than an hour, however many retries are left. It wins over backoffLimit.
- **ttlSecondsAfterFinished: 86400:** deletes the Job and its pods one day after it finishes, so old Jobs do not pile up in the project.
- **No selector:** the Job controller generates a unique label for its pods. Leave it out unless you really know why you need one.

With `restartPolicy: OnFailure`, the kubelet restarts the same container in the same pod instead. That is lighter on the scheduler, but logs of earlier attempts are harder to find, and both kinds of failure still count towards `backoffLimit`.

---

## 4. Running and Watching a Job

The outputs below are from an OpenShift 4.19 cluster; your pod names and timings will differ.

```bash
oc apply -f fee-reminders.yaml
oc wait --for=condition=complete job/fee-reminders-2026-11 --timeout=3600s
oc get job fee-reminders-2026-11
oc logs job/fee-reminders-2026-11 --tail=3
```

*oc wait blocks until the Job reports Complete, which makes it handy in pipelines. oc logs job/NAME picks a pod of that Job for you.*

```plaintext
job.batch/fee-reminders-2026-11 created
job.batch/fee-reminders-2026-11 condition met
NAME                    STATUS     COMPLETIONS   DURATION   AGE
fee-reminders-2026-11   Complete   1/1           11m        11m
sent 47500/48012
sent 48012/48012
done: 48012 reminders, 0 errors
```

For a quick one off task you do not even need a file. `oc create job` builds the Job for you:

```bash
oc create job cache-warmup --image=registry.access.redhat.com/ubi9/ubi-minimal -- curl -sf http://catalog:8080/warm
```

When a Job fails, `oc describe job` tells you why in its events:

```plaintext
Events:
  Type     Reason                Age   From            Message
  ----     ------                ----  ----            -------
  Normal   SuccessfulCreate      6m    job-controller  Created pod: fee-reminders-2026-11-x7k2p
  Normal   SuccessfulCreate      5m    job-controller  Created pod: fee-reminders-2026-11-9qmzd
  Normal   SuccessfulCreate      4m    job-controller  Created pod: fee-reminders-2026-11-lc4tw
  Warning  BackoffLimitExceeded  3m    job-controller  Job has reached the specified backoff limit
```

---

## 5. Retries, Backoff and Deadlines

![Job lifecycle. A black node, Job created through oc apply or oc create job, leads to a white node, the controller creates a pod with restartPolicy Never. That leads to a yellow node that checks the exit code of the container. Exit code 0 leads to a black node, Job Complete, with the pod kept for logs. Any other exit code leads to a white node, a new pod after a backoff of 10 seconds, 20 seconds, 40 seconds and up. From there a retry goes back to the exit code check, and going over the backoffLimit leads to a grey node, Job Failed with BackoffLimitExceeded.](../images/openshift-jobs/1796026898057-337610676.png)

*Every failed attempt waits longer before the next one, until backoffLimit or the deadline stops the Job.*

Between failed attempts the controller waits with an exponential backoff that starts at 10 seconds and doubles each time, capped at six minutes. Three settings decide when a Job gives up:

| Field | Default | What it limits |
|---|---|---|
| backoffLimit | 6 | Number of retries before the Job is Failed |
| activeDeadlineSeconds | None | Total run time of the Job, across all attempts |
| podFailurePolicy | None | Rules by exit code, for example fail at once on exit code 42 or ignore pod evictions |

> **Note**
> 
> Retries mean your code can run more than once. A Job guarantees that work is attempted until it succeeds, not that it runs exactly once. Write the script so a second run is safe, for example by recording each sent email in the database and skipping those already marked as sent.

---

## 6. Parallel and Indexed Jobs

Nakul's next task was a monthly report over 120 CSV exports. One pod would take five hours. An **Indexed Job** splits it into 120 pieces and runs 10 at a time.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: report-shards
  namespace: billing
spec:
  completions: 120
  parallelism: 10
  completionMode: Indexed
  backoffLimit: 12
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: worker
          image: image-registry.openshift-image-registry.svc:5000/billing/report-worker:1.7.0
          command: ["python3", "/app/worker.py"]
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
            limits:
              memory: 1Gi
```

*report-shards.yaml: 120 completions, 10 pods at once, each with its own index.*

![Indexed Job in two rows. Top row: a black node, Indexed Job with 120 completions, leads to a yellow node, parallelism 10, so indexes 0 to 9 run first, then to a white node, a pod finishes and the next free index starts. Second row: a yellow node, each pod reads JOB_COMPLETION_INDEX, leads to a black node, all 120 indexes succeed and the Job is Complete.](../images/openshift-jobs/1796026898793-279587526.png)

*Each index runs until it succeeds, and at most 10 pods run at any time.*

With `completionMode: Indexed`, each pod gets an environment variable `JOB_COMPLETION_INDEX` from 0 to 119, and the same number in its hostname. The worker uses it to pick its file:

```python
import os

index = int(os.environ["JOB_COMPLETION_INDEX"])
shard = f"exports/2026-11/part-{index:03d}.csv"
print(f"processing {shard}")
```

*worker.py: pod 7 processes part-007.csv and nothing else.*

The report finished in 34 minutes. `completions` says how many successes are needed, and `parallelism` says how many pods may run at once. Remember that a project's ResourceQuota counts every running pod, so 10 pods asking for 500m CPU each need 5 cores of quota.

---

## 7. Nakul's Reminders, Sent Once

1. **Delete the Deployment** that kept restarting the script.
2. **Make the script idempotent:** mark each student as reminded in the database and skip anyone already marked for the month.
3. **Write the Job** with `restartPolicy: Never`, `backoffLimit: 2` and a one hour deadline.
4. **Name it by month**, such as `fee-reminders-2026-11`, because a Job with the same name cannot be created twice.
5. **Run it and wait:** `oc wait --for=condition=complete` in the release pipeline.
6. **Alert on failure** using the `kube_job_status_failed` metric in OpenShift monitoring.

On 1 December the Job ran for 11 minutes, sent exactly 48,012 emails and stopped. A pod was killed halfway through by a node drain, the Job started a new one, and the idempotent script skipped everyone already done. Nobody received a second email.

> 💡 **What changed**
> 
> The Python script hardly changed. What changed was the contract with OpenShift. A Deployment promises to keep something running, so a finished script looks like a crash to it. A Job promises to keep trying until the work is done and then stop, and the script's idempotency covers the retries.

---

## 8. Common Myths

**✅ Pros**

- Reality: retries and pod evictions can run your code more than once, so make it idempotent.
- Reality: finished Jobs and pods stay until you delete them or set ttlSecondsAfterFinished.
- Reality: activeDeadlineSeconds stops the Job even if retries are left.
- Reality: Indexed Jobs split work cleanly without a message queue.

**❌ Cons**

- Myth: a Job runs your code exactly once.
- Myth: a Job deletes itself when it finishes.
- Myth: backoffLimit is the only thing that ends a failing Job.
- Myth: you need a queue like RabbitMQ to run work in parallel.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a script as a Deployment | It restarts after finishing and repeats the work | Use a Job with restartPolicy Never |
| Keeping the default backoffLimit of 6 | A broken email job sends up to seven times | Set a small backoffLimit and make the code idempotent |
| No deadline | A hung pod holds quota for days | Set activeDeadlineSeconds |
| Never cleaning up | Hundreds of Completed pods clutter the project | Set ttlSecondsAfterFinished |
| Editing the pod template of an existing Job | The API rejects it because the template is immutable | Delete the Job and create it again, or use a new name |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Deployment vs Job? | Always running vs run to completion; restartPolicy Always is not allowed in a Job |
| Never vs OnFailure? | New pod per attempt vs restart in the same pod |
| How do you stop a Job retrying forever? | backoffLimit, activeDeadlineSeconds, podFailurePolicy |
| How do you parallelise a Job? | completions, parallelism and completionMode Indexed with JOB_COMPLETION_INDEX |
| Can a Job run your code twice? | Yes, on retries or evictions, so the code must be idempotent |

#### A weak answer and a strong one

> A Job runs a pod one time and then it stops.

> A Job runs pods until the required number exit with code 0. Failed pods are retried with exponential backoff up to backoffLimit, and activeDeadlineSeconds caps the total time. Because retries and evictions can repeat work, I make Job code idempotent. I once replaced a Deployment that kept resending emails with a Job using restartPolicy Never and a small backoffLimit.

The strong answer covers success, failure and limits, and it shows the candidate knows that run to completion does not mean run exactly once.

---

## 11. Try This Today

The free Developer Sandbox for Red Hat OpenShift is enough for this exercise.

- **Succeed:** `oc create job hello --image=registry.access.redhat.com/ubi9/ubi-minimal -- echo done`, then `oc get job hello` and `oc logs job/hello`.
- **Fail:** create a Job from a YAML file with `backoffLimit: 2` whose command is `sh -c 'exit 1'`, and watch three pods appear with `oc get pods -w`.
- **Read the reason:** run `oc describe job` and find BackoffLimitExceeded in the events.
- **Go parallel:** make an Indexed Job with `completions: 6` and `parallelism: 2` that runs `sh -c 'echo $JOB_COMPLETION_INDEX'`.
- **Clean up:** `oc delete job --all`.

---

## 12. Key Takeaways

- A Job runs pods until enough of them exit with code 0, then stops.
- Use restartPolicy Never or OnFailure; Always is not allowed.
- backoffLimit, activeDeadlineSeconds and podFailurePolicy decide when a Job gives up.
- Retries can repeat work, so Job code must be idempotent.
- Indexed Jobs split work into numbered pieces read from JOB_COMPLETION_INDEX.
- ttlSecondsAfterFinished cleans up finished Jobs and their pods.
- Next up is **CronJobs**, which creates Jobs like this one on a schedule, such as 2 AM on the first of every month.
