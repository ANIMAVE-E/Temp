# Rolling Update

*Kubernetes › Rolling Updates*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-rolling-update

Aadhya was a DevOps engineer at a health tech company in Chennai whose app let patients book appointments at about 1,800 clinics. The appointment API ran as 20 Pods on EKS. One Monday at 10:05 AM, the busiest hour of the week, the CI pipeline shipped release 4.12.1. The pipeline ran `kubectl apply`, printed a green tick and finished in 40 seconds.

The image tag in the manifest had a typo, `4.12.l` with a letter l, so the new Pods could never pull their image. Kubernetes did exactly what the default settings allow: it removed 5 healthy Pods and created 10 new ones that sat in `ImagePullBackOff`. For 41 minutes only 15 Pods served Monday traffic. p95 latency went from 280 ms to 2.6 seconds and about 600 bookings failed. Nobody noticed until clinics started calling, because the pipeline had never checked whether the rollout actually finished.

![Map of this topic. A black header node, Rolling Update, points to a dashed box of six parts. How it works: two ReplicaSets. Stuck rollouts: rollout status and undo. Capacity math: maxSurge and maxUnavailable. Beyond Deployments: DaemonSet and StatefulSet. Safety settings: readiness and the progress deadline. Interview questions: what they really ask.](../images/kubernetes-rolling-update/1796029628080-483982441.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Rolling Update Is

> 💡 **In one line**
> 
> A rolling update replaces the Pods of a workload with a new version a few at a time, waiting for each new batch to become ready before removing old Pods, so the application keeps serving traffic throughout the change.

`RollingUpdate` is the default strategy for a Deployment, and also the default update strategy for DaemonSets and StatefulSets. You do not switch it on. Every time you change an image, an environment variable or any other part of the Pod template, a rolling update starts.

The default is safe only if the settings match your app and your cluster. Aadhya's outage was not a Kubernetes bug. It was default settings, a bad image and a pipeline that did not watch the result.

> A rolling update is only as safe as its readiness check, its batch size and whoever is watching it finish.

---

## 2. How the Deployment Controller Moves Pods

A Deployment does not manage Pods directly. It manages ReplicaSets, and each ReplicaSet owns Pods with one version of the template.

![Rolling update mechanics in two rows. Top row from left to right: the Pod template changes, for example a new image or env var. A new ReplicaSet, highlighted in yellow, is scaled up by up to maxSurge Pods. The new Pods become Ready and then wait minReadySeconds. Second row: the old ReplicaSet, also yellow, is scaled down by a batch. This repeats until done, shown in black, when the old ReplicaSet is at 0.](../images/kubernetes-rolling-update/1796029629791-146641412.png)

*Two ReplicaSets trade Pods in small batches until the old one reaches zero.*

- **What triggers it:** only changes under `spec.template`. Changing `replicas` just scales; it does not start a rollout.
- **Pod template hash:** the controller hashes the template and adds a `pod-template-hash` label, which is why ReplicaSet names end in a random looking suffix.
- **Old ReplicaSets:** are kept at 0 replicas, up to `revisionHistoryLimit` (default 10), so `kubectl rollout undo` can scale one back up.
- **Scaling mid rollout:** if the HPA changes replicas during a rollout, the controller spreads the change across both ReplicaSets in proportion. This is called proportional scaling.

---

## 3. maxSurge and maxUnavailable: The Capacity Math

Two numbers control every rolling update. `maxSurge` is how many Pods may exist *above* the desired count. `maxUnavailable` is how many may be missing *below* it. Both default to 25%. Percentages for maxSurge round up and for maxUnavailable round down, and the two cannot both be zero.

| Settings (20 replicas) | Minimum available | Maximum Pods | Spare capacity needed | When to use |
|---|---|---|---|---|
| Default: 25% / 25% | 15 | 25 | 5 Pods | Fine for small, quiet services |
| maxSurge 2, maxUnavailable 0 | 20 | 22 | 2 Pods | Busy APIs where every Pod counts |
| maxSurge 0, maxUnavailable 2 | 18 | 20 | None | Full clusters or fixed licence counts |
| maxSurge 100%, maxUnavailable 0 | 20 | 40 | 20 Pods, briefly | Fastest swap when nodes are plentiful |

With the defaults and a bad image, the controller first adds 5 new Pods (the surge), then removes 5 old ones (the unavailable budget), then fills the freed room with 5 more new Pods. That is how Aadhya ended up with 15 old Pods and 10 broken new ones. With `maxUnavailable: 0`, no old Pod is removed until a new one is truly available, so a bad image costs nothing but time.

> **Note**
> 
> maxSurge needs real room on your nodes. If surge Pods stay Pending because the cluster is full, the rollout stalls. Either leave headroom, let a node autoscaler add nodes, or use maxSurge 0 with a small maxUnavailable.

---

## 4. minReadySeconds and progressDeadlineSeconds

Here is the Deployment Aadhya ended up with. It is valid for Kubernetes 1.30 and later.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: appointment-api
  namespace: clinic
spec:
  replicas: 20
  revisionHistoryLimit: 5
  progressDeadlineSeconds: 300
  minReadySeconds: 10
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 2
      maxUnavailable: 0
  selector:
    matchLabels:
      app: appointment-api
  template:
    metadata:
      labels:
        app: appointment-api
    spec:
      containers:
        - name: appointment-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/appointment-api:4.12.1
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
            periodSeconds: 5
            failureThreshold: 3
          resources:
            requests:
              cpu: 500m
              memory: 512Mi

```

*Never lose capacity, add two Pods at a time, and give up after 5 minutes without progress.*

- **readinessProbe:** a new Pod counts as Ready only when `/ready` answers. Without it, a Pod is Ready the moment its container starts.
- **minReadySeconds: 10:** a Ready Pod must stay Ready for 10 seconds before it counts as available. Pods that crash right after start never get counted.
- **progressDeadlineSeconds: 300:** if no new Pod becomes available for 5 minutes, the Deployment marks the rollout as failed. The default is 600. It measures time *without progress*, not total rollout time.
- **revisionHistoryLimit: 5:** keep five old ReplicaSets for rollbacks instead of ten.

Kubernetes does not roll back automatically when the deadline passes. It only sets a condition. Something has to read that condition and act, and that is the job of your pipeline.

---

## 5. Driving a Rollout From the Command Line

These commands work on any cluster. The outputs are from Aadhya's EKS cluster on Kubernetes 1.34; your names and timings will differ.

```bash
kubectl -n clinic set image deployment/appointment-api appointment-api=123456789012.dkr.ecr.ap-south-1.amazonaws.com/appointment-api:4.12.2
kubectl -n clinic annotate deployment/appointment-api kubernetes.io/change-cause="release 4.12.2" --overwrite
kubectl -n clinic rollout status deployment/appointment-api --timeout=6m
```

*Change the image, record why, then wait and watch.*

```plaintext
deployment.apps/appointment-api image updated
deployment.apps/appointment-api annotated
Waiting for deployment "appointment-api" rollout to finish: 2 out of 20 new replicas have been updated...
Waiting for deployment "appointment-api" rollout to finish: 8 out of 20 new replicas have been updated...
Waiting for deployment "appointment-api" rollout to finish: 16 out of 20 new replicas have been updated...
Waiting for deployment "appointment-api" rollout to finish: 2 old replicas are pending termination...
deployment "appointment-api" successfully rolled out
```

Mid rollout, the two ReplicaSets show the batches clearly:

```bash
kubectl -n clinic get rs -l app=appointment-api
```

```plaintext
NAME                         DESIRED   CURRENT   READY   AGE
appointment-api-5c8d7f9b6d   8         8         6       2m10s
appointment-api-7f6b9c8d4f   14        14        14      9d
```

8 new plus 14 old is 22, the maximum with maxSurge 2. The 6 ready new Pods plus 14 old ones make exactly 20 available, because maxUnavailable is 0.

#### Other rollout commands you will use

| Command | What it does |
|---|---|
| `kubectl rollout history deployment/appointment-api` | Lists revisions with their change-cause |
| `kubectl rollout pause deployment/appointment-api` | Freezes the rollout; template edits pile up without new rollouts |
| `kubectl rollout resume deployment/appointment-api` | Continues, applying all paused edits as one rollout |
| `kubectl rollout restart deployment/appointment-api` | Rolls every Pod with the same image, for example to reload a Secret |
| `kubectl rollout undo deployment/appointment-api --to-revision=7` | Scales an older ReplicaSet back up as a new rollout |

---

## 6. When a Rollout Gets Stuck: Aadhya's Release, Replayed Properly

A stuck rollout looks calm. Nothing crashes loudly; the Deployment simply stops moving. This is how Aadhya's broken 4.12.1 release looked, still on the default settings, once someone checked.

```bash
kubectl -n clinic get deploy appointment-api
kubectl -n clinic describe deploy appointment-api | sed -n '/Conditions/,/OldReplicaSets/p'
```

```plaintext
NAME              READY   UP-TO-DATE   AVAILABLE   AGE
appointment-api   15/20   10           15          9d

Conditions:
  Type           Status  Reason
  ----           ------  ------
  Available      True    MinimumReplicasAvailable
  Progressing    False   ProgressDeadlineExceeded
OldReplicaSets:  appointment-api-7f6b9c8d4f (15/15 replicas created)
```

Look at `Available True`. With the default 25% budget, 15 of 20 is still the allowed minimum, so the Deployment called itself healthy and nothing alerted. Only `Progressing False` showed the truth, 10 minutes in. The fix was not more Pod alerts. It was safer settings plus a pipeline that waits for the rollout and undoes it on failure.

![Failure handling in two rows. Top row from left to right: the pipeline applies a new image tag. The new Pods fail with ImagePullBackOff. There is no progress for 300 seconds, highlighted in yellow. Second row: kubectl rollout status exits with an error, also yellow, and kubectl rollout undo restores the old version, shown in black.](../images/kubernetes-rolling-update/1796029631082-780946564.png)

*The progress deadline turns a silent stall into an exit code the pipeline can act on.*

```bash
#!/usr/bin/env bash
set -euo pipefail

NS=clinic
APP=appointment-api
REPO=123456789012.dkr.ecr.ap-south-1.amazonaws.com/appointment-api
TAG="${1:?usage: deploy.sh <image-tag>}"

kubectl -n "$NS" set image "deployment/$APP" "$APP=$REPO:$TAG"
kubectl -n "$NS" annotate "deployment/$APP" kubernetes.io/change-cause="release $TAG" --overwrite

if ! kubectl -n "$NS" rollout status "deployment/$APP" --timeout=6m; then
  echo "Rollout of $TAG failed, rolling back"
  kubectl -n "$NS" rollout undo "deployment/$APP"
  kubectl -n "$NS" rollout status "deployment/$APP" --timeout=6m
  exit 1
fi

echo "Rollout of $TAG finished"

```

*deploy.sh, called by the CI job. The job fails red whenever the rollout fails, after putting the old version back.*

```plaintext
deployment.apps/appointment-api image updated
deployment.apps/appointment-api annotated
Waiting for deployment "appointment-api" rollout to finish: 2 out of 20 new replicas have been updated...
error: deployment "appointment-api" exceeded its progress deadline
Rollout of 4.13.0 failed, rolling back
deployment.apps/appointment-api rolled back
deployment "appointment-api" successfully rolled out
```

Three weeks later release 4.13.0 shipped with a missing environment variable, and the new Pods failed their readiness check. With `maxUnavailable: 0`, all 20 old Pods kept serving. After 5 minutes without progress the script rolled back and the CI job turned red with a clear message. Patients saw nothing, and the team fixed the config before lunch.

---

## 7. Rolling Updates Beyond Deployments

DaemonSets and StatefulSets roll too, but with different rules because their Pods are tied to nodes or identities.

| Workload | Update strategy field | Batch controls | Order |
|---|---|---|---|
| Deployment | spec.strategy | maxSurge and maxUnavailable (25% each by default) | Any order |
| DaemonSet | spec.updateStrategy | maxUnavailable (default 1) and maxSurge (default 0) | Node by node |
| StatefulSet | spec.updateStrategy | partition: only ordinals at or above it update | Highest ordinal first, one at a time |

The StatefulSet partition is a built in canary. On a 3 broker Kafka cluster, setting the partition to 2 updates only `kafka-2`. When it looks healthy, you lower the partition to 0 and the rest follow.

```bash
kubectl -n data patch statefulset kafka -p '{"spec":{"updateStrategy":{"rollingUpdate":{"partition":2}}}}'
kubectl -n data set image statefulset/kafka kafka=apache/kafka:4.1.0
kubectl -n data rollout status statefulset/kafka
```

*Only kafka-2 gets the new image until you lower the partition.*

> 💡 **Same idea, different guard rails**
> 
> Every rolling update is a trade between speed and spare capacity. Deployments trade with surge and unavailable Pods, DaemonSets trade one node at a time, and StatefulSets trade one identity at a time with a partition to stop part way.

---

## 8. Common Myths

**✅ Pros**

- Reality: a rolling update gives zero downtime only with readiness probes and sane maxUnavailable.
- Reality: a failed rollout just stops; nothing rolls back unless your pipeline runs rollout undo.
- Reality: kubectl apply returns as soon as the API accepts the change, long before Pods are ready.
- Reality: changing replicas only scales; a rollout starts only when the Pod template changes.

**❌ Cons**

- Myth: rolling updates are always zero downtime by default.
- Myth: Kubernetes rolls back on its own when the progress deadline passes.
- Myth: a green kubectl apply means the new version is live.
- Myth: scaling a Deployment from 10 to 12 triggers a new rollout.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping default 25% maxUnavailable on busy APIs | A bad release removes a quarter of capacity | Use maxUnavailable 0 with a small maxSurge |
| No readiness probe | Pods get traffic before the app can serve | Add a readiness probe on a real health path |
| Pipeline stops at kubectl apply | Stuck rollouts go unnoticed for an hour | Run rollout status with a timeout, undo on failure |
| Large maxSurge on a full cluster | Surge Pods stay Pending and the rollout stalls | Leave headroom or lower maxSurge |
| Mutable image tags like latest | Rollouts do not trigger, or nodes run mixed versions | Use unique tags or image digests |
| Editing a paused Deployment and forgetting it | Nothing rolls out and the next release surprises you | Always resume, and alert on paused Deployments |

---

## 10. Interview Questions on This Topic

Expect at least one rolling update question in any Kubernetes interview, often framed as a failed release.

| Question | What a strong answer includes |
|---|---|
| How does a rolling update work? | New and old ReplicaSets, batches limited by maxSurge and maxUnavailable, readiness gating |
| What do maxSurge and maxUnavailable do? | Pods above and below desired count, rounding rules, defaults of 25% |
| A rollout is stuck. How do you find out why? | rollout status, describe conditions, get rs, events on new Pods |
| Does Kubernetes roll back automatically? | No; ProgressDeadlineExceeded is only a condition, the pipeline runs rollout undo |
| How do you update only one StatefulSet Pod first? | updateStrategy partition, highest ordinal first |

#### A weak answer and a strong one

> Rolling update means Kubernetes updates the Pods one by one so there is no downtime.

> The Deployment creates a new ReplicaSet and shifts Pods across in batches limited by maxSurge and maxUnavailable, gated by readiness and minReadySeconds. For busy services I set maxUnavailable to 0 so a bad image never removes capacity. Kubernetes does not roll back by itself, so our pipeline runs rollout status with a timeout and rollout undo on failure. That turned a 41 minute partial outage into a red CI job and zero user impact.

The strong answer explains the mechanism, names the settings it tunes and why, and ends with a measured result.

---

## 11. Try This Today

About 20 minutes on kind or minikube, free.

- **Create:** `kubectl create deployment web --image=nginx:1.27 --replicas=6`.
- **Tune:** `kubectl patch deployment web -p '{"spec":{"progressDeadlineSeconds":60,"strategy":{"rollingUpdate":{"maxSurge":1,"maxUnavailable":0}}}}'`.
- **Roll:** `kubectl set image deployment/web nginx=nginx:1.28` and in a second terminal run `kubectl get rs -w` to watch the batches.
- **Break it:** set the image to `nginx:1.99-typo`, run `kubectl rollout status deployment/web` and wait for the progress deadline error. Confirm all 6 old Pods kept running.
- **Recover:** `kubectl rollout undo deployment/web`, then `kubectl rollout history deployment/web`.

---

## 12. Key Takeaways

- A rolling update moves Pods from an old ReplicaSet to a new one in batches, and starts only when the Pod template changes.
- maxSurge adds Pods above the desired count and maxUnavailable removes them below it; both default to 25%.
- For busy services use maxUnavailable 0, a readiness probe and minReadySeconds so bad releases never cost capacity.
- progressDeadlineSeconds marks a stalled rollout as failed, but only your pipeline can roll it back.
- DaemonSets roll node by node, and StatefulSets roll by ordinal with a partition to pause part way.
- Next up is **Recreate**, the strategy that stops every old Pod before starting new ones, and the cases where that downtime is the right choice.
