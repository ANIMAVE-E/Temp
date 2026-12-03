# Parallel Jobs

*Kubernetes › DaemonSet & Jobs*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-parallel-jobs

Charvi worked on the platform team of a GST invoicing SaaS company in Pune. On the first of every month, a Kubernetes Job generated invoice PDFs for about 1,20,000 merchants and emailed them out. The Job ran a single Pod. It started at midnight and took close to 7 hours, so merchants who opened their laptops at 9 AM often found nothing in their inbox yet, and the support team spent the morning answering the same angry ticket again and again.

The cluster had plenty of spare capacity at midnight. So Charvi added `parallelism: 10` to the Job and went to sleep. The next morning was worse. Ten Pods had each started at merchant number one, and around 18,000 merchants got the same invoice email up to ten times before someone deleted the Job. The Job had run in parallel, but nobody had told the Pods how to split the work. This lesson is about doing that properly.

![Map of this topic. A black header node reads Parallel Jobs and points to six parts in a dashed box. Two key fields, completions and parallelism. Three Job patterns, single, fixed count and queue. Indexed Jobs, one shard per index. Work queue Jobs, workers drain a queue. Failures per index, retry one shard only. Interview questions, what they really ask.](../images/kubernetes-parallel-jobs/1796028778777-445906389.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Parallel Jobs Are

> 💡 **In one line**
> 
> A parallel Job is a Kubernetes Job that runs more than one Pod at the same time, using `parallelism` to cap how many Pods run at once and `completions` (often with Indexed mode) or a shared queue to decide how the work is split between them.

A normal Job runs one Pod until it succeeds. That is perfect for a database migration or a one off cleanup. But many batch tasks are naturally made of pieces: render invoices for many merchants, resize lakhs of images, run a test suite split into shards, process one file per hour of logs. Running those pieces one after another wastes time when the cluster has free nodes.

The Job controller can run several Pods together. The catch, as Charvi found, is that **Kubernetes only starts the Pods**. It does not divide your data. Your container must know which part of the work it owns, either through an index that Kubernetes hands it or through a queue that hands out items one at a time.

---

## 2. The Two Fields: completions and parallelism

Two fields in the Job spec control everything about parallel runs.

- **completions:** how many Pods must finish successfully before the Job counts as Complete. Leave it unset and it behaves like 1, unless you are using the work queue pattern.
- **parallelism:** the maximum number of Pods running at the same moment. The default is 1. Setting it to 0 pauses the Job without deleting it.

| completions | parallelism | What happens |
|---|---|---|
| unset | unset | One Pod runs; the Job completes when it succeeds |
| 12 | 1 | 12 successful Pods, strictly one after another |
| 12 | 6 | Up to 6 Pods at a time until 12 have succeeded |
| 12 | 20 | Only 12 run at most; Kubernetes never starts more than the remaining work needs |
| unset | 5 | Work queue: 5 workers run, the Job completes after one succeeds and all have stopped |

`parallelism` is a ceiling, not a promise. If the namespace has a ResourceQuota, or the nodes are full, some Pods sit in *Pending* and fewer run in practice. The controller also slows down Pod creation after repeated failures, using an exponential back off.

---

## 3. The Three Job Patterns

The Kubernetes documentation describes three kinds of Job. Picking the right one is the first real decision.

![Decision diagram from top to bottom. A black header node asks how is the work shared, pick the Job pattern. It branches into three choices. One task, both fields left unset, leads to one Pod runs, such as a migration or nightly report. Known number of pieces, completions set and often Indexed, highlighted in yellow, leads to N successes needed, each index done once. Shared queue of items, only parallelism set, leads to workers drain the queue, and the first success stops new Pods.](../images/kubernetes-parallel-jobs/1796028779570-575375032.png)

*Most batch work that can be split fits the middle pattern.*

| Pattern | Fields you set | Good for | Who splits the work |
|---|---|---|---|
| Non parallel | nothing | Migrations, single reports | Nobody needs to |
| Fixed completion count | completions, parallelism, usually completionMode: Indexed | Sharded data, test shards, per file processing | Kubernetes gives each Pod an index |
| Work queue | parallelism only | Unknown or changing number of items | An external queue such as Redis or SQS |

---

## 4. Indexed Jobs: One Shard per Index

With `completionMode: Indexed`, every Pod gets a number from 0 to completions minus 1. The Job is complete only when every index has one successful Pod, and a failed index gets a fresh Pod with the same index. The index reaches the container in three ways: the environment variable `JOB_COMPLETION_INDEX`, the annotation and label `batch.kubernetes.io/job-completion-index`, and the Pod hostname, which becomes `jobname-index`.

Here is the Job Charvi should have written. 12 shards of 10,000 merchants each, with at most 6 running at a time.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: invoice-render
  namespace: billing
spec:
  completions: 12
  parallelism: 6
  completionMode: Indexed
  backoffLimitPerIndex: 2
  maxFailedIndexes: 1
  ttlSecondsAfterFinished: 86400
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: render
          image: registry.example.com/billing/invoice-render:2.4.1
          command: ["/app/render-shard.sh"]
          env:
            - name: SHARD_SIZE
              value: "10000"
          resources:
            requests:
              cpu: "1"
              memory: 1Gi
            limits:
              memory: 1Gi
```

*An Indexed Job. Each Pod reads its index and renders only its own slice of merchants.*

The container script turns the index into a range. This is the only change the application needed.

```bash
#!/usr/bin/env bash
set -euo pipefail

index="${JOB_COMPLETION_INDEX:?JOB_COMPLETION_INDEX is not set}"
size="${SHARD_SIZE:-10000}"
start=$(( index * size + 1 ))
end=$(( (index + 1) * size ))

echo "shard ${index}: merchants ${start} to ${end}"
exec /app/render-invoices --from "${start}" --to "${end}"
```

*render-shard.sh: index 0 gets merchants 1 to 10000, index 11 gets 110001 to 120000.*

![How the Indexed Job runs, in two rows. First row, left to right: the black Job invoice-render node with completions 12 and parallelism 6. Indexes 0 to 5 start right away, in yellow. Index 2 succeeds and a slot frees up. Second row: index 6 starts in yellow, and never more than 6 run at once. Finally all 12 indexes succeed and the Job is marked Complete, in black.](../images/kubernetes-parallel-jobs/1796028780518-820962333.png)

*The controller keeps 6 Pods busy until every index has succeeded once.*

Apply it and watch the Pods. On a kind cluster or a managed cluster the output looks like this a few minutes in; names and ages will differ.

```bash
kubectl apply -f invoice-render.yaml
kubectl get pods -n billing -l job-name=invoice-render \
  -L batch.kubernetes.io/job-completion-index
```

```plaintext
job.batch/invoice-render created
NAME                     READY   STATUS      RESTARTS   AGE   JOB-COMPLETION-INDEX
invoice-render-0-7kq2m   0/1     Completed   0          36m   0
invoice-render-1-p9xwd   1/1     Running     0          36m   1
invoice-render-2-h4nbz   0/1     Completed   0          36m   2
invoice-render-3-zt8rc   1/1     Running     0          36m   3
invoice-render-4-c2lvf   1/1     Running     0          36m   4
invoice-render-5-mm6sj   1/1     Running     0          36m   5
invoice-render-6-bq5xt   1/1     Running     0          2m    6
invoice-render-7-wr3kd   1/1     Running     0          1m    7
```

Notice that Pod names carry the index, so `invoice-render-6-bq5xt` is shard 6. Two shards finished, two new ones took their slots, and six are running.

---

## 5. Work Queue Jobs

Sometimes you do not know the number of pieces in advance. Orders arrive all day, or a crawler discovers new URLs as it goes. For that, leave `completions` unset, set `parallelism`, and let the Pods pull items from a queue.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: invoice-retry-queue
  namespace: billing
spec:
  parallelism: 5
  backoffLimit: 4
  template:
    spec:
      restartPolicy: OnFailure
      containers:
        - name: worker
          image: registry.example.com/billing/queue-worker:1.3.0
          env:
            - name: REDIS_HOST
              value: redis.billing.svc.cluster.local
```

*A work queue Job: five workers, no completions count.*

```python
import os
import redis

r = redis.Redis(host=os.environ.get("REDIS_HOST", "redis"), port=6379)

while True:
    item = r.lpop("invoice-retry")
    if item is None:
        break
    merchant_id = item.decode()
    print(f"re-sending invoice for merchant {merchant_id}", flush=True)
```

*worker.py: each worker keeps popping until the queue is empty, then exits with code 0.*

The rules for this pattern are strict, and they explain why the worker must loop until the queue is empty:

- Once **any** Pod exits successfully, the controller creates no new Pods.
- The Job is Complete when at least one Pod has succeeded and all Pods have terminated.
- So a worker should exit 0 only when there is no work left. A worker that exits after one item ends the whole Job early.

> **Note**
> 
> A plain LPOP loses the item if the Pod crashes halfway. Production queues use acknowledgements: Redis LMOVE into a processing list, SQS visibility timeouts or RabbitMQ acks, so an unfinished item goes back to the queue.

---

## 6. When Some Pods Fail

With many Pods, a few failures are normal. The question is whether one bad shard should kill the whole run.

| Field | Applies to | What it does |
|---|---|---|
| backoffLimit | Any Job (default 6) | Counts failures across the whole Job; past the limit the entire Job fails |
| backoffLimitPerIndex | Indexed Jobs | Retries each index separately; an index that runs out is marked failed, others keep going |
| maxFailedIndexes | Indexed Jobs with backoffLimitPerIndex | Fails the whole Job once more than this many indexes have failed |
| podFailurePolicy | Jobs with restartPolicy: Never | Reacts to exit codes or conditions; actions are FailJob, FailIndex, Ignore and Count |
| successPolicy | Indexed Jobs | Declares the Job successful early, for example when index 0 succeeds |

In Charvi's Job, `backoffLimitPerIndex: 2` means a shard can fail twice and be retried, and `maxFailedIndexes: 1` means one broken shard is tolerated but two stop the run. The failed indexes appear in `.status.failedIndexes`, so a follow up run can target just those merchants.

```bash
kubectl get job invoice-render -n billing -o jsonpath='{.status.failedIndexes}{"\n"}{.status.completedIndexes}{"\n"}'
```

```plaintext
7
0-6,8-11
```

---

## 7. Charvi's Invoice Run, Done Properly

Here is how the next month's run went, once the Job was rebuilt.

1. **Measure one shard:** a test run of 10,000 merchants took 35 minutes in one Pod.
2. **Choose the split:** 12 shards of 10,000, so each Pod has a clear range and no overlap.
3. **Choose parallelism from capacity:** the billing namespace quota allowed 6 CPUs at night, and each Pod requests 1 CPU, so `parallelism: 6`.
4. **Make every shard safe to rerun:** the renderer skips merchants whose invoice for the month is already marked sent, so a retried index never double emails.
5. **Limit failure damage:** `backoffLimitPerIndex: 2` and `maxFailedIndexes: 1`.
6. **Watch and tune:** check progress with `kubectl get job` and raise parallelism if spare capacity appears.

```bash
kubectl get job invoice-render -n billing
kubectl describe job invoice-render -n billing | grep -E 'Parallelism|Completions|Completion Mode|Pods Statuses|Completed Indexes'
```

```plaintext
NAME             STATUS    COMPLETIONS   DURATION   AGE
invoice-render   Running   4/12          41m        41m
Parallelism:        6
Completions:        12
Completion Mode:    Indexed
Pods Statuses:      6 Active (6 Ready) / 4 Succeeded / 0 Failed
Completed Indexes:  0-3
```

Unlike most Job fields, `parallelism` can be changed on a running Job. When another team's night job finished early, Charvi raised it to 8.

```bash
kubectl patch job invoice-render -n billing --type=merge -p '{"spec":{"parallelism":8}}'
```

```plaintext
job.batch/invoice-render patched
```

The run finished in 68 minutes instead of 7 hours. Every merchant got exactly one email, and the 9 AM ticket queue went quiet.

> 💡 **What changed**
> 
> The cluster and the image were the same. What changed was that each Pod knew which slice it owned, every slice was safe to retry, and parallelism matched the capacity the team actually had.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kubernetes only runs copies; your code must read an index or a queue to split the work.
- Reality: parallelism is a ceiling. Quotas, node capacity and failure back off can keep fewer Pods running.
- Reality: parallelism can be patched on a running Job; completions is fixed for most Jobs.
- Reality: a work queue Job ends new Pod creation as soon as one worker succeeds.

**❌ Cons**

- Myth: setting parallelism automatically divides the data between Pods.
- Myth: parallelism: 10 always means 10 Pods running.
- Myth: once a Job starts, nothing about it can be changed.
- Myth: in a work queue Job, each worker can exit after one item.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| parallelism without Indexed mode or a queue | Every Pod processes all the data, causing duplicates | Use completionMode: Indexed or a real queue |
| Shards that are not safe to rerun | A retried index repeats side effects like emails or payments | Make each item idempotent, track what is done |
| parallelism far above the quota | Pods pile up in Pending and the run looks stuck | Match parallelism to the CPU and memory quota |
| Using only backoffLimit on a big Indexed Job | One bad shard fails the whole run after hours of work | Use backoffLimitPerIndex and maxFailedIndexes |
| Worker exits after one queue item | The Job completes early with items still queued | Loop until the queue is empty, then exit 0 |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What do completions and parallelism do? | Success target versus maximum concurrent Pods, and their defaults |
| What are the three Job patterns? | Non parallel, fixed completion count, work queue, and when to use each |
| How does a Pod in an Indexed Job know its shard? | JOB_COMPLETION_INDEX, the completion index annotation and label, hostname |
| Why can a work queue Job finish early? | After any Pod succeeds no new Pods start, so workers must drain the queue |
| How do you stop one bad shard killing a big run? | backoffLimitPerIndex, maxFailedIndexes, podFailurePolicy FailIndex, idempotent shards |

#### A weak answer and a strong one

> To make a Job faster I set parallelism to a higher number and Kubernetes runs it on more Pods.

> parallelism only caps how many Pods run at once, so I first decide how the work splits. If the pieces are known, I use an Indexed Job and the code reads JOB_COMPLETION_INDEX to pick its shard. If the count is unknown, I use a work queue and have workers loop until it is empty. I make every piece idempotent and use backoffLimitPerIndex so one bad shard does not fail the rest. That took an invoice run of ours from 7 hours to about 70 minutes.

The strong answer shows the candidate knows parallelism does not split data, picks a pattern on purpose, and thinks about retries and duplicates, which is exactly what goes wrong in production.

---

## 11. Try This Today

You can run this on your laptop for free with kind or minikube in about 15 minutes.

- **Create a cluster:** `kind create cluster --name jobs-lab`.
- **Write an Indexed Job:** use `busybox:1.36` with `completions: 6`, `parallelism: 2`, `completionMode: Indexed` and the command `sh -c 'echo shard $JOB_COMPLETION_INDEX; sleep 20'`.
- **Watch it:** run `kubectl get pods -w` and confirm that never more than two Pods are Running.
- **Patch it:** while it runs, patch parallelism to 4 and watch the extra Pods start.
- **Check logs:** `kubectl logs` on each Pod should print a different shard number from 0 to 5.

---

## 12. Key Takeaways

- completions is how many successes you need; parallelism is the most Pods running at once.
- Kubernetes runs the Pods but never splits your data; use an index or a queue for that.
- Indexed Jobs hand each Pod JOB_COMPLETION_INDEX, and the Job needs one success for every index.
- Work queue workers must loop until the queue is empty, because one success stops new Pods.
- backoffLimitPerIndex and maxFailedIndexes keep one bad shard from failing a long run, and idempotent shards make retries safe.
- Next up is **Pod-to-Pod Communication**, which explains how every Pod gets its own IP and talks to Pods on other nodes without NAT.
