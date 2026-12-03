# Completion Policy

*Kubernetes › DaemonSet & Jobs*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-completion-policy

Kartik was a DevOps engineer at a health insurance company in Bengaluru. On the first working day of every month, a batch job scored the previous month's claims for fraud risk, about 48 lakh claims split into 8 files of 6 lakh each. The results fed a report that had to reach the compliance team by 10 AM. Each file took around 25 minutes to score on its own Pod.

In November the job started at 6 AM. Seven shards went fine, but shard 5 had a few thousand corrupt rows from a vendor upload, and its Pod crashed every time it reached them. Kubernetes did what the YAML said: it retried. Each retry ate into the single shared `backoffLimit` of 6, and on the seventh failure the whole Job was marked Failed. Kubernetes stopped the three shards that were still running, 40 minutes of work was thrown away, and the report went out at 2:30 PM, four and a half hours late.

Kartik spent that afternoon learning the rules a Job uses to decide when it has won and when it has lost. Those rules are the completion policy.

![Map of this topic. A black header node says Completion Policy and points to six parts. completions, how many Pods must succeed. Indexed mode, where each Pod owns a shard. Success and failure rules, successPolicy and podFailurePolicy. Failure budgets, global or per index. Kartik's claims run, where one bad shard cost all 8. And interview questions, what they really ask.](../images/kubernetes-completion-policy/1796029162988-223362829.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Completion Policy Means

> 💡 **In one line**
> 
> A Job's completion policy is the set of fields that decide when the Job counts as Complete and when it counts as Failed: how many Pods must succeed, which indexes must succeed, how many failures are allowed, and how long the whole thing may run.

A Deployment never finishes, so it never has to answer this question. A Job always does. Kubernetes does not use a single `completionPolicy` field; instead the policy is spread over a few fields in the Job spec.

| Field | Decides | Default |
|---|---|---|
| `completions` | How many successful Pods the Job needs | 1 |
| `completionMode` | Whether Pods are interchangeable or each owns an index | NonIndexed |
| `successPolicy` | Finishing early when certain indexes succeed | Not set |
| `backoffLimit` | Failures allowed across the whole Job | 6 |
| `backoffLimitPerIndex`, `maxFailedIndexes` | Failures allowed per index, and failed indexes allowed | Not set |
| `podFailurePolicy` | Which failures retry, ignore or fail at once | Not set |
| `activeDeadlineSeconds` | Total time the Job may run | No limit |

`successPolicy`, `backoffLimitPerIndex` and `maxFailedIndexes` became stable in Kubernetes 1.33, and `podFailurePolicy` in 1.31. Check your cluster version with `kubectl version` before relying on them.

---

## 2. completions and the Default NonIndexed Mode

With `completions: 3` and the default mode, the Job is Complete once any three Pods have exited with code 0. The Pods are identical; none of them knows whether it is the first or the third.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: thumbnails
spec:
  completions: 3
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: worker
          image: busybox:1.36
          command: ["sh", "-c", "echo resizing one batch; sleep 5"]

```

*job-thumbnails.yaml*

```bash
kubectl apply -f job-thumbnails.yaml
kubectl get job thumbnails --watch
```

```plaintext
job.batch/thumbnails created
NAME         STATUS    COMPLETIONS   DURATION   AGE
thumbnails   Running   0/3           2s         2s
thumbnails   Running   1/3           9s         9s
thumbnails   Running   2/3           17s        17s
thumbnails   Complete  3/3           25s        25s
```

This output is from a kind cluster on kubectl 1.33; timings will differ. Without `parallelism` set, the Pods run one after another. Running them side by side is the subject of the next topic.

NonIndexed mode suits work where each Pod pulls its own task from somewhere, such as a queue. It does not suit fixed shards, because nothing tells Pod number two to take file number two.

---

## 3. Indexed Mode: Each Pod Owns a Shard

With `completionMode: Indexed`, Kubernetes gives each Pod an index from 0 to `completions` minus 1. The Job is Complete only when every index has one successful Pod. A failed Pod is replaced by a new Pod with the same index.

- **Environment variable:** `JOB_COMPLETION_INDEX` inside the container.
- **Annotation and label:** `batch.kubernetes.io/job-completion-index` on the Pod.
- **Pod name:** includes the index, for example `claims-score-5-x7k2p`.
- **Status:** `.status.completedIndexes` lists finished indexes in a compact form such as `0-4,6-7`.

Kartik's worker reads its index and picks its own file. A bad data error exits with code 42, which matters in a moment.

```python
import os
import sys

BAD_DATA = 42


def score_shard(path):
    print(f"scoring {path}")
    return 600000


def main():
    index = int(os.environ["JOB_COMPLETION_INDEX"])
    path = f"s3://claims-batch/2026-11/shard-{index:02d}.parquet"
    try:
        count = score_shard(path)
    except ValueError as err:
        print(f"bad data in {path}: {err}", file=sys.stderr)
        sys.exit(BAD_DATA)
    print(f"index {index}: scored {count} claims")


if __name__ == "__main__":
    main()

```

*score_worker.py*

---

## 4. How the Job Controller Decides

Every time a Pod of the Job ends, the Job controller in kube-controller-manager runs the same small decision.

![Decision flow when a Job Pod ends, shown in black at the top. With exit code 0, the success is counted and the index is added to completedIndexes. With a non zero exit, the failure is checked against podFailurePolicy rules first. After a success, the yellow question is: target reached, through completions or successPolicy? If yes, the Job is Complete, in black. After a failure, the yellow question is: budget left, through backoffLimit or the per index limit? If yes, a new Pod is created after backoff of 10, 20, 40 seconds and up. If no, the Job or that index is Failed, in grey.](../images/kubernetes-completion-policy/1796029164109-448115476.png)

*Successes move toward the target; failures spend the budget.*

The retry delay doubles from 10 seconds and is capped at six minutes. When `restartPolicy` is `OnFailure`, container restarts inside the same Pod also count against `backoffLimit`.

---

## 5. Failure Budgets: Global or Per Index

This is exactly where Kartik's November run went wrong. A plain `backoffLimit` is one shared budget for the whole Job, so one broken shard can spend it all.

| Setting | Budget counted | When it runs out | Best for |
|---|---|---|---|
| `backoffLimit: 6` | All failed Pods in the Job | Whole Job Failed, running Pods stopped, reason BackoffLimitExceeded | Single Pod Jobs and NonIndexed work |
| `backoffLimitPerIndex: 2` | Failures of each index separately | Only that index is marked failed, others keep going | Sharded Indexed Jobs |
| `maxFailedIndexes: 1` | Number of failed indexes | Whole Job stops early, reason MaxFailedIndexesExceeded | Stopping a run that is clearly broken |

With per index limits, a Job whose indexes all finished but some failed ends as Failed with reason `FailedIndexes`. The difference is that every good shard has already done its work, and `.status.failedIndexes` tells you exactly which ones to rerun. Per index limits need Indexed mode.

---

## 6. podFailurePolicy: Not Every Failure Deserves a Retry

Retrying helps with a network blip. It never helps with corrupt data or a wrong config, it just burns time. `podFailurePolicy` lets you match failures by exit code or Pod condition and choose an action. It requires `restartPolicy: Never`.

| Action | What it does | Example |
|---|---|---|
| `FailJob` | Fails the whole Job at once | Exit code for a wrong config file |
| `FailIndex` | Fails only this index, no more retries | Exit 42 for corrupt shard data |
| `Ignore` | Does not count against any budget | Pod evicted by a node drain, condition DisruptionTarget |
| `Count` | Normal behaviour, spends the budget | Any other failure |

Here is Kartik's final Job, putting completions, per index limits and failure rules together:

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: claims-score
  namespace: claims
spec:
  completions: 8
  parallelism: 4
  completionMode: Indexed
  backoffLimitPerIndex: 2
  maxFailedIndexes: 1
  activeDeadlineSeconds: 10800
  ttlSecondsAfterFinished: 172800
  podFailurePolicy:
    rules:
      - action: FailIndex
        onExitCodes:
          containerName: scorer
          operator: In
          values: [42]
      - action: Ignore
        onPodConditions:
          - type: DisruptionTarget
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: scorer
          image: registry.example.com/claims/scorer:5.0.3
          args: ["--month", "2026-11"]
          resources:
            requests:
              cpu: "2"
              memory: 4Gi

```

*job-claims-score.yaml*

- **completions: 8 with Indexed:** one index per claims file.
- **backoffLimitPerIndex: 2:** each shard may retry twice for transient errors.
- **maxFailedIndexes: 1:** if two shards fail, the data is clearly bad, so stop and save compute.
- **FailIndex on exit 42:** corrupt data fails that shard at once instead of retrying.
- **Ignore on DisruptionTarget:** a node drain or preemption does not spend any budget.

---

## 7. successPolicy, Deadlines and Cleanup

#### Finishing early with successPolicy

Sometimes not every index needs to succeed. In distributed training, the leader at index 0 writes the final model, and the workers only help. A `successPolicy` declares the Job successful when chosen indexes succeed, using `succeededIndexes`, `succeededCount` or both. It works only in Indexed mode.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: train-fraud-model
spec:
  completions: 4
  parallelism: 4
  completionMode: Indexed
  successPolicy:
    rules:
      - succeededIndexes: "0"
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: trainer
          image: registry.example.com/ml/fraud-trainer:1.8.0

```

*job-train-fraud-model.yaml*

When index 0 succeeds, the Job gets the `SuccessCriteriaMet` condition, the remaining Pods are terminated, and the Job becomes Complete.

#### Time and cleanup limits

- **activeDeadlineSeconds:** a hard limit for the whole Job. It wins over every retry budget and fails the Job with reason DeadlineExceeded. Kartik uses 3 hours so a stuck run cannot slip past the report deadline unseen.
- **ttlSecondsAfterFinished:** deletes the finished Job and its Pods after the given time. Kartik keeps 2 days so logs can be read after a failure.

---

## 8. Kartik's Claims Run, Fixed Properly

In December the vendor sent bad rows again, this time in shard 5. Here is what the new completion policy did.

![December run in two rows. Top row: index 5 exits with code 42 after finding corrupt rows, in yellow. podFailurePolicy applies FailIndex, so there is no retry. failedIndexes now holds 5, which is 1 of the 1 allowed. Second row: the other 7 indexes keep running to success. The Job ends Failed with reason FailedIndexes, in yellow. Finally, in black, Kartik reruns shard 5 only after fixing the data.](../images/kubernetes-completion-policy/1796029165429-271043903.png)

*One bad shard now costs one shard, not the whole run.*

```bash
kubectl get job claims-score -n claims
kubectl get job claims-score -n claims -o jsonpath='{.status.completedIndexes}{"\n"}{.status.failedIndexes}{"\n"}{.status.conditions[?(@.type=="Failed")].reason}{"\n"}'
```

```plaintext
NAME           STATUS   COMPLETIONS   DURATION   AGE
claims-score   Failed   7/8           52m        53m
0-4,6-7
5
FailedIndexes
```

Those are outputs from the December run on their EKS cluster on Kubernetes 1.33; yours will differ.

1. **Read the status:** seven indexes done, index 5 failed, reason FailedIndexes.
2. **Check the failed Pod's logs:** `kubectl logs -n claims -l batch.kubernetes.io/job-completion-index=5` shows the bad rows.
3. **Fix the input:** the vendor re-uploads shard 5.
4. **Rerun only that shard:** a one Pod Job with the same image and `JOB_COMPLETION_INDEX` set to 5.
5. **Merge and send:** the report goes out at 7:40 AM.

> 💡 **What changed**
> 
> The scoring code stayed the same. Kartik changed what the Job counts: success per shard instead of per Pod, a failure budget per shard instead of one shared pool, and no retries at all for errors that retrying can never fix.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: with completions 8 in NonIndexed mode, any 8 successful Pods finish the Job, even if they did the same work.
- Reality: backoffLimit is shared by every Pod of the Job unless you use per index limits.
- Reality: podFailurePolicy can fail fast on errors that retries cannot fix.
- Reality: activeDeadlineSeconds overrides any retries still left.

**❌ Cons**

- Myth: completions automatically splits the data between Pods.
- Myth: each Pod gets its own backoffLimit of 6 retries.
- Myth: every failure should be retried a few times just in case.
- Myth: a Job keeps retrying until its backoffLimit is used up, whatever the deadline.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sharded work in NonIndexed mode | Pods process the same shard twice | Use Indexed and read JOB_COMPLETION_INDEX |
| Only a global backoffLimit on shards | One bad shard fails the whole run | Use backoffLimitPerIndex |
| podFailurePolicy with restartPolicy OnFailure | The API server rejects the Job | Use restartPolicy Never |
| Retrying data errors | Hours lost on failures that repeat | Exit with a known code and use FailIndex or FailJob |
| Very short ttlSecondsAfterFinished | Failed Pods vanish before anyone reads logs | Keep finished Jobs for a day or two |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does completions control? | Number of successful Pods needed; default 1 |
| NonIndexed versus Indexed? | Interchangeable Pods versus one index per Pod, JOB_COMPLETION_INDEX, completedIndexes |
| One shard keeps failing and kills the whole Job. Fix? | backoffLimitPerIndex, maxFailedIndexes, FailIndex for known bad data |
| How do you stop retries for a config error? | podFailurePolicy with FailJob on that exit code, restartPolicy Never |
| When would you use successPolicy? | Leader based work where index 0 succeeding is enough |

#### A weak answer and a strong one

> I would increase backoffLimit so the Job gets more retries.

> I would switch the Job to Indexed mode so each shard is its own index, then set backoffLimitPerIndex so one shard cannot spend everyone's retries, and maxFailedIndexes to stop early if many shards fail. For known data errors the worker exits with a fixed code and podFailurePolicy marks that index failed with no retry. Afterwards .status.failedIndexes tells me exactly which shard to rerun. We cut a month end claims job from a full rerun to one shard this way.

---

## 11. Try This Today

On a free kind or minikube cluster running Kubernetes 1.33 or newer, spend 20 minutes on this.

- **Indexed basics:** create a Job with `completions: 5`, `completionMode: Indexed` and a busybox command `echo index $JOB_COMPLETION_INDEX`. Read each Pod's log.
- **Break one index:** change the command to `[ "$JOB_COMPLETION_INDEX" = 3 ] && exit 42; echo ok` and add `backoffLimitPerIndex: 1`.
- **Watch the result:** check `.status.completedIndexes` and `.status.failedIndexes` with jsonpath.
- **Fail fast:** add a podFailurePolicy rule with FailIndex on exit 42 and see index 3 fail without a retry.

---

## 12. Key Takeaways

- Completion policy is spread across completions, completionMode, successPolicy, the backoff limits, podFailurePolicy and activeDeadlineSeconds.
- NonIndexed Pods are interchangeable; Indexed Pods each own an index, and the Job needs every index to succeed.
- A plain backoffLimit is one shared budget; backoffLimitPerIndex keeps one bad shard from failing the rest.
- podFailurePolicy stops pointless retries and ignores disruptions such as node drains.
- successPolicy lets a leader based Job finish as soon as the indexes that matter succeed.
- Next up is **Parallel Jobs**, which shows how parallelism runs many of these Pods at the same time and how to size it.
