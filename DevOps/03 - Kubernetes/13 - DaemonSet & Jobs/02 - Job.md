# Job

*Kubernetes › DaemonSet & Jobs*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-job

Harsh was the only DevOps engineer at a direct to consumer skincare brand in Jaipur. On the first night of every month, a Python script generated GST invoices for about 1.2 lakh customers and emailed them. When the team moved to Kubernetes, someone wrapped the script in a Deployment, because that was the only workload they knew. The script took 70 minutes, finished cleanly and exited with code 0.

Then the Deployment did exactly what Deployments do. It saw its container stop and started it again. The script began a second run from the first customer. By 7 AM, about 31,000 customers had received a duplicate invoice email, and the support team spent two days answering calls about double charges that never happened. Harsh scaled the Deployment to zero by hand and promised the founders that the next month's run would happen once, finish faster and clean up after itself.

![Map of this topic. A black header node reads Job and points to six parts. Run to completion, work that finishes. Parallel work, completions and Indexed mode. Your first Job, create, logs and status. Clean up and control, TTL, suspend and wait. Retries and limits, backoffLimit and deadline. Interview questions, what they really ask.](../images/kubernetes-job/1796029086249-462019128.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Job Is

> 💡 **In one line**
> 
> A Job is a Kubernetes workload that runs one or more Pods until a set number of them finish successfully, retries failed Pods up to a limit, and then stops, instead of keeping Pods running forever.

Most workloads you have seen so far are meant to run all the time. A web server that exits is a problem, so Deployments, StatefulSets and DaemonSets restart it. A Job is for the opposite kind of work: a database migration, a nightly report, a batch of image resizes, a data export. Success means the container *exits* with code 0.

Jobs live in the `batch/v1` API group. The Job controller inside kube-controller-manager creates the Pods, watches how they end, counts successes and decides whether to retry or give up.

> A Deployment keeps a process alive. A Job makes sure a task gets done.

---

## 2. Why Not a Deployment or a Bare Pod

Harsh's incident came from using a long running workload for a finite task. A bare Pod is not much better.

|  | Deployment | Bare Pod | Job |
|---|---|---|---|
| Pod restartPolicy | Always, the only allowed value | Your choice | Never or OnFailure only |
| After a clean exit | Starts the task again | Stays Completed | Counts a success and stops |
| If the node dies | Replaced on another node | Lost, nothing recreates it | New Pod created elsewhere |
| Retry limit | None, retries forever | None | backoffLimit, default 6 |
| Time limit | None | activeDeadlineSeconds on the Pod | activeDeadlineSeconds on the whole Job |
| Parallel work | No concept of done | Manual | completions and parallelism |

A Job is the only one of the three that knows what *finished* means, and that is the whole point.

---

## 3. Your First Job

The fastest way to see a Job is straight from the command line. The outputs below are from a kind cluster running Kubernetes 1.34; names, ages and durations on your cluster will differ.

```bash
kubectl create job hello --image=busybox:1.36 -- echo "Hello from a Job"
kubectl get jobs
kubectl logs job/hello
```

*Create a Job, check its status and read its output.*

```plaintext
job.batch/hello created
NAME    STATUS     COMPLETIONS   DURATION   AGE
hello   Complete   1/1           5s         12s
Hello from a Job
```

**COMPLETIONS 1/1** means one successful Pod out of one required. The Pod is not deleted when it finishes, so you can still read its logs. In real work you write a manifest. Here is a typical database migration Job.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: db-migrate
  namespace: billing
spec:
  backoffLimit: 3
  activeDeadlineSeconds: 900
  ttlSecondsAfterFinished: 3600
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: migrate
          image: registry.example.in/billing/api:2.14.0
          command: ["python", "manage.py", "migrate", "--noinput"]
```

*A migration Job that retries at most 3 times, gives up after 15 minutes and deletes itself an hour after it finishes.*

- **restartPolicy: Never:** a failed container is not restarted in place; the Job creates a fresh Pod. With `OnFailure`, the kubelet restarts the container inside the same Pod instead.
- **backoffLimit: 3:** after 3 retries the Job is marked Failed. The default is 6.
- **activeDeadlineSeconds: 900:** a hard time limit for the whole Job, including retries.
- **ttlSecondsAfterFinished: 3600:** the TTL controller deletes the Job and its Pods one hour after it completes or fails.

---

## 4. How Retries and Failure Work

![Decision flow of a Job. Job created, the controller makes a Pod, shown in black. The Pod runs the task and then the container exits. A yellow check asks exit code 0, success or failure. On yes, the success is counted until completions are reached, and then the Job is Complete with Pods kept for logs, shown in black. On no, the Job retries with backoff of 10 seconds, 20 seconds, 40 seconds and so on. Below the backoffLimit it goes back to running a Pod. When the limit or the deadline is hit, the Job is Failed and running Pods are stopped, shown in grey.](../images/kubernetes-job/1796029087583-617465445.png)

*Every Pod exit is either counted as a success or fed into the retry logic.*

When a Pod fails, the Job controller does not retry instantly. It waits with an exponential backoff that starts at 10 seconds and doubles each time, capped at 6 minutes. That gives a flaky database or network a moment to recover instead of hammering it.

Two limits decide when the Job gives up.

- **backoffLimit:** the number of retries allowed before the Job is marked Failed with reason `BackoffLimitExceeded`.
- **activeDeadlineSeconds:** a wall clock limit. Once it passes, all running Pods are terminated and the Job fails with reason `DeadlineExceeded`, even if retries remain. The deadline wins over backoffLimit.

Not every failure deserves a retry. If the script exits because its configuration is wrong, retrying six times only wastes time. A `podFailurePolicy` lets you match exit codes and fail the Job at once. It needs `restartPolicy: Never`.

```yaml
podFailurePolicy:
  rules:
    - action: FailJob
      onExitCodes:
        containerName: invoicer
        operator: In
        values: [42]
```

*Exit code 42 means bad configuration, so stop immediately instead of retrying.*

> **Note**
> 
> Because a Job may run a Pod more than once, the task must be safe to repeat. This is called being idempotent. A retry after a crash at customer 80,000 should skip the first 80,000, not send them a second invoice.

---

## 5. Running Work in Parallel

One Pod processing 1.2 lakh invoices for 70 minutes is slow. Two fields let a Job split work.

- **completions:** how many Pods must succeed for the Job to be done. Default 1.
- **parallelism:** how many Pods may run at the same time. Default 1.
- **completionMode: Indexed:** each Pod gets a fixed index from 0 to completions minus 1, in the `JOB_COMPLETION_INDEX` environment variable. The Job is done when every index has one successful Pod.

![Indexed Job with completions 6 and parallelism 3, in two rows. First row: the Indexed Job, 6 to finish and 3 at once, shown in black, then indexes 0, 1 and 2 start together, shown in yellow, then index 1 finishes and a slot frees up. Second row: index 3 starts in the free slot, shown in yellow, then indexes 4 and 5 follow the same way, then 6 of 6 succeeded and the Job is Complete, shown in black.](../images/kubernetes-job/1796029088362-851034187.png)

*Parallelism caps how many run at once; completions decides when the Job is done.*

This is the Job Harsh wrote for the next month's run. Each Pod handles one sixth of the customers, and at most three run at a time so the database is not overloaded.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: invoice-run-2026-11
  namespace: billing
spec:
  completions: 6
  parallelism: 3
  completionMode: Indexed
  backoffLimit: 4
  activeDeadlineSeconds: 3600
  ttlSecondsAfterFinished: 86400
  podFailurePolicy:
    rules:
      - action: FailJob
        onExitCodes:
          containerName: invoicer
          operator: In
          values: [42]
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: invoicer
          image: registry.example.in/billing/invoicer:1.8.2
          command: ["python", "generate.py"]
          env:
            - name: SHARDS
              value: "6"
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
            limits:
              memory: 1Gi
```

The script reads its index, picks its share of customers and skips anyone already invoiced, so a retry never sends a duplicate.

```python
import os
import sys

from billing import already_invoiced, create_invoice, customers

MONTH = "2026-11"

index = int(os.environ["JOB_COMPLETION_INDEX"])
shards = int(os.environ.get("SHARDS", "0"))
if shards <= 0:
    print("SHARDS must be a positive number")
    sys.exit(42)

created = 0
skipped = 0
for customer in customers():
    if customer.id % shards != index:
        continue
    if already_invoiced(customer.id, MONTH):
        skipped += 1
        continue
    create_invoice(customer.id, MONTH)
    created += 1

print(f"shard {index}: created {created}, skipped {skipped}")
```

*generate.py: the billing module is the team's own code for the database and email.*

---

## 6. Cleaning Up and Controlling Jobs

Finished Jobs and their Pods stay in the cluster until something removes them. Hundreds of old Jobs clutter `kubectl get pods` and put load on the API server. Set `ttlSecondsAfterFinished` on every Job you create directly. Harsh keeps invoice Jobs for 86,400 seconds, one day, so the logs can be checked the next morning.

Three more controls come up often.

- **suspend: true:** creates the Job without starting Pods. Setting it back to false starts the work. Suspending a running Job terminates its active Pods.
- **kubectl wait:** blocks a CI pipeline until the Job finishes, which is how migrations run before a deploy.
- **The Pod template is mostly immutable:** to change the image or command, delete the Job and create a new one, usually with a new name.

```bash
kubectl -n billing apply -f invoice-job.yaml
kubectl -n billing wait --for=condition=complete job/invoice-run-2026-11 --timeout=3600s
kubectl -n billing get job invoice-run-2026-11
```

*Start the Job, wait up to an hour for it to complete, then show the result.*

```plaintext
job.batch/invoice-run-2026-11 created
job.batch/invoice-run-2026-11 condition met
NAME                  STATUS     COMPLETIONS   DURATION   AGE
invoice-run-2026-11   Complete   6/6           26m        26m
```

---

## 7. Harsh's Invoice Run, Done Properly

1. **Delete the Deployment:** the invoice script is a task, not a service, so it no longer runs as one.
2. **Make the script idempotent:** every invoice is checked against the database before it is created or emailed.
3. **Split the work:** an Indexed Job with 6 completions and parallelism 3 gives each Pod about 20,000 customers.
4. **Set limits:** backoffLimit 4 for flaky network errors, a one hour deadline and exit code 42 for bad config that should fail fast.
5. **Clean up:** ttlSecondsAfterFinished of one day removes the Job and Pods automatically.
6. **Verify:** `kubectl logs` on each Pod showed the created and skipped counts, and they added up to 1.2 lakh.

On 1 December the run finished in 26 minutes instead of 70. One Pod hit a database timeout at 1:14 AM, the Job retried it after 10 seconds, the new Pod skipped the 6,400 customers already done and finished the rest. Not one customer received two emails.

> 💡 **What changed**
> 
> The Python script barely changed. The difference was choosing a workload that understands the word finished, then making the task safe to repeat. Kubernetes handled the retries, the parallel split and the cleanup that Harsh had been doing by hand.

---

## 8. Common Myths

**✅ Pros**

- Reality: a Job only allows restartPolicy Never or OnFailure; Always is rejected.
- Reality: activeDeadlineSeconds stops the Job even if retries are left, because the deadline wins.
- Reality: finished Jobs stay until you delete them or set ttlSecondsAfterFinished.
- Reality: a Job can run a Pod more than once, so the task must be idempotent.

**❌ Cons**

- Myth: any Pod template works in a Job, including restartPolicy Always.
- Myth: backoffLimit is the only thing that can fail a Job.
- Myth: Kubernetes deletes completed Jobs automatically by default.
- Myth: a Job guarantees each Pod runs exactly once.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a batch script as a Deployment | It restarts after finishing and repeats the work | Use a Job for anything that should end |
| No idempotency in the task | Retries create duplicate records or emails | Check what is already done before doing it |
| No activeDeadlineSeconds | A stuck Job holds resources for days | Set a deadline a little above the normal run time |
| No ttlSecondsAfterFinished | Thousands of old Jobs and Pods pile up | Set a TTL on every Job you create directly |
| Retrying config errors | Six slow retries that can never succeed | Use podFailurePolicy to fail fast on known exit codes |

---

## 10. Interview Questions on This Topic

Jobs show up in Kubernetes interviews and also in CI/CD rounds, because migrations often run as Jobs.

| Question | What a strong answer includes |
|---|---|
| When would you use a Job instead of a Deployment? | Finite work; success means exit 0; Deployments restart on exit |
| What restartPolicy values does a Job allow? | Never or OnFailure, and how each one retries |
| backoffLimit vs activeDeadlineSeconds? | Retry count versus wall clock limit; the deadline wins |
| How do you split work across Pods? | completions, parallelism, Indexed mode and JOB_COMPLETION_INDEX |
| How do you clean up finished Jobs? | ttlSecondsAfterFinished and the TTL controller |

#### A weak answer and a strong one

> A Job runs a Pod once. If it fails, Kubernetes runs it again.

> A Job runs Pods until a set number succeed, with restartPolicy Never or OnFailure. Failures retry with exponential backoff up to backoffLimit, default 6, and activeDeadlineSeconds caps the total time. For big batches I use an Indexed Job with completions and parallelism, make the task idempotent because a Pod can run more than once, fail fast on config errors with podFailurePolicy, and set ttlSecondsAfterFinished. We moved a monthly invoice script from a Deployment to an Indexed Job and cut it from 70 minutes to 26 with zero duplicates.

The strong answer covers retries, limits, parallelism and cleanup, and it names the idempotency risk that catches many teams.

---

## 11. Try This Today

Practise on a free kind cluster in about 20 minutes.

- **Create a cluster:** run `kind create cluster --name lab`.
- **A simple Job:** run `kubectl create job hello --image=busybox:1.36 -- echo hi` and check `kubectl get jobs` and `kubectl logs job/hello`.
- **A failing Job:** create a Job whose command is `sh -c "exit 1"` with backoffLimit 2, and watch the retries with `kubectl get pods -w`.
- **An Indexed Job:** use completions 5, parallelism 2, completionMode Indexed and a command that runs `echo index $JOB_COMPLETION_INDEX`, then read each Pod's log.
- **Clean up:** run `kind delete cluster --name lab`.

---

## 12. Key Takeaways

- A Job runs Pods until enough of them succeed, then stops; success means the container exits with code 0.
- restartPolicy must be Never or OnFailure, and failed Pods retry with exponential backoff up to backoffLimit.
- activeDeadlineSeconds caps total run time and wins over backoffLimit; podFailurePolicy fails fast on known errors.
- completions, parallelism and Indexed mode split big batches across Pods safely.
- Make every Job idempotent and set ttlSecondsAfterFinished so finished Jobs clean themselves up.
- Next up is **CronJob**, which creates Jobs on a schedule so tasks like Harsh's monthly invoice run start on their own.
