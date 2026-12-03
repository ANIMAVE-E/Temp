# Deployment failures

*OpenShift › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-deployment-failures

Yuvan is a DevOps engineer at an online grocery company in Bengaluru. On a Saturday during the monthly sale, the checkout team asked for a quick release, version 3.8, with a new payment retry feature. At 11:05 AM Yuvan merged it, the pipeline ran `oc apply` on the OpenShift 4.18 cluster, and the job turned green in 40 seconds. Everyone went back to the sale dashboard.

By 11:40 the p95 checkout latency had climbed from 300 ms to 2.4 seconds. Eight checkout pods were supposed to be handling the peak. Only six were taking traffic. The new pods were *Running* but never *Ready*, and the rolling update had already removed two old pods. The pipeline did not know, because it never waited for the rollout. When Yuvan tried to add capacity by scaling to 12 replicas, nothing happened at all. By 12:20 the team counted about 1,100 abandoned carts.

A green `oc apply` only means the API accepted your YAML. Whether the new version is actually serving is a different question. This lesson shows how to answer it quickly and how to roll back safely.

![Map of this topic. A black header node reads Deployment failures and points to six parts. How a rollout works, ReplicaSets and surge. Pods never created, quota, SCC and webhooks. First checks, status, conditions and events. Safe rollouts, undo, strategy and gates. Stuck on readiness, probes and config. Interview questions, what they really ask.](../images/openshift-deployment-failures/1796029094740-674418047.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Deployment Failure Really Is

> 💡 **In one line**
> 
> A deployment failure is a rollout that does not reach the desired state, because new pods cannot be created, never become ready, or keep crashing, so the Deployment stops progressing while some mix of old and new pods keeps running.

On OpenShift 4.x the standard object is the Kubernetes **Deployment**. The older OpenShift **DeploymentConfig** has been deprecated since 4.14; it still works on existing clusters, but new apps should use Deployments, and that is what this lesson covers. The same `oc rollout` commands work for both.

Two facts matter most during an incident. First, a stalled rollout is *not* rolled back automatically. Kubernetes marks it as failed and leaves it there. Second, the old pods keep running only as far as your strategy allows, so a bad strategy can turn a failed release into lost capacity.

---

## 2. How a Rolling Update Works

![Rolling update in two rows. First row: a new ReplicaSet is created because the pod template changed. Then surge pods start, up to maxSurge. Then a yellow node, readiness passes and the pod becomes available. Second row: old pods are removed within maxUnavailable. Then repeat in steps until all replicas are new. Then a black node, rollout complete, or the progress deadline is exceeded.](../images/openshift-deployment-failures/1796029095578-646014139.png)

*Every step waits on readiness. If new pods never become ready, the loop stops halfway.*

- **ReplicaSets:** each change to the pod template creates a new ReplicaSet. The Deployment scales the new one up and the old one down.
- **maxSurge:** how many extra pods may exist above the desired count. Default 25%.
- **maxUnavailable:** how many desired pods may be missing during the rollout. Default 25%. With 8 replicas that is 2 pods, which is exactly what Yuvan lost.
- **progressDeadlineSeconds:** how long the Deployment may go without progress before it is marked failed. Default 600 seconds.

---

## 3. First Checks: Status, Conditions and ReplicaSets

![Triage decision. A black node, rollout not finishing, oc rollout status hangs, leads to a yellow node: state of new pods, checked with oc get rs and pods. If there are no new pods, creation is blocked by quota, SCC or a webhook. If pods are running but not ready, readiness is failing because of a probe, config or dependency. On a crash or pull error, it is a container problem such as CrashLoopBackOff or ImagePullBackOff.](../images/openshift-deployment-failures/1796029096469-148473881.png)

*The new ReplicaSet tells you which of three problems you have.*

```bash
oc rollout status deployment/checkout -n shop
oc get deployment checkout -n shop
oc get rs -n shop -l app=checkout
```

*Is the rollout moving, how many replicas are ready, and what are the old and new ReplicaSets doing?*

On Yuvan's cluster, about 15 minutes after the release, the output looked like this; your names and counts will differ.

```plaintext
Waiting for deployment "checkout" rollout to finish: 4 out of 8 new replicas have been updated...
error: deployment "checkout" exceeded its progress deadline

NAME       READY   UP-TO-DATE   AVAILABLE   AGE
checkout   6/8     4            6           187d

NAME                  DESIRED   CURRENT   READY   AGE
checkout-6b8f7c9d54   6         6         6       9d
checkout-7d4c9b8f6f   4         4         0       15m
```

Read the ReplicaSets together. The old one is down to 6, the new one has 4 pods and none are ready. That is the *running, not ready* branch. The Deployment conditions confirm it:

```bash
oc get deployment checkout -n shop -o jsonpath='{range .status.conditions[*]}{.type}{"\t"}{.status}{"\t"}{.reason}{"\n"}{end}'
```

```plaintext
Available	True	MinimumReplicasAvailable
Progressing	False	ProgressDeadlineExceeded
```

`Available True` only means the minimum allowed by maxUnavailable is up. `Progressing False` with `ProgressDeadlineExceeded` is the real failure signal, and it is what your alerts and pipelines should check.

---

## 4. Stuck on Readiness

```bash
oc describe pod -n shop -l app=checkout,pod-template-hash=7d4c9b8f6f | grep -m1 'Readiness probe failed'
```

*The new pods carry the new ReplicaSet's hash as a label, which makes them easy to select.*

```plaintext
  Warning  Unhealthy  9s (x88 over 15m)  kubelet  Readiness probe failed: HTTP probe failed with statuscode: 404
```

A 404 is a gift: the probe path does not exist. Version 3.8 had moved its health endpoint from `/healthz` to `/health/ready`, and nobody updated the probe in the manifest. Other common readiness causes:

- **Connection refused:** the app listens on a different port, or still on localhost only.
- **Timeouts:** the app is slow to start, so a startupProbe or longer thresholds are needed.
- **503 from the app:** a dependency check failing, often a missing Secret, ConfigMap key or database grant added in the new version.

A readiness failure is not a crash. The container keeps running, the kubelet keeps probing, and the pod simply never joins the Service endpoints. That is why `oc get pods` shows *Running* with `0/1` in the READY column, which is easy to miss in a long list.

Always check `oc logs` on one of the new pods too. The probe tells you *that* it is not ready; the log usually tells you *why*.

---

## 5. Pods That Are Never Created

When the new ReplicaSet shows `DESIRED 4` but `CURRENT 0`, the pods were rejected before they existed. The Deployment shows a `ReplicaFailure` condition and the ReplicaSet events say why. This is what Yuvan hit when scaling to 12.

```bash
oc describe rs checkout-6b8f7c9d54 -n shop | tail -n 2
oc describe quota -n shop
```

```plaintext
  Warning  FailedCreate  31s (x6 over 2m)  replicaset-controller  Error creating: pods "checkout-6b8f7c9d54-9wz4t" is forbidden: exceeded quota: shop-quota, requested: requests.cpu=500m, used: requests.cpu=9500m, limited: requests.cpu=10
Name:            shop-quota
Namespace:       shop
Resource         Used   Hard
--------         ----   ----
requests.cpu     9500m  10
requests.memory  15Gi   24Gi
```

| FailedCreate message contains | Cause | Fix |
|---|---|---|
| exceeded quota | ResourceQuota has no room, often during surge | Raise the quota or lower requests; leave room for maxSurge |
| unable to validate against any security context constraint | Pod asks for root, a fixed UID or host access | Remove the setting or grant a suitable SCC to the service account |
| admission webhook ... denied the request | A policy engine or operator webhook rejected it | Read the webhook message and fix the manifest |
| serviceaccount ... not found | The pod references a missing service account | Create it before the Deployment |

---

## 6. Rolling Back and Rolling Out Safely

During an incident, restore service first and debug second.

```bash
oc rollout history deployment/checkout -n shop
oc rollout undo deployment/checkout -n shop
oc rollout status deployment/checkout -n shop
```

*Undo returns to the previous revision. Add `--to-revision=N` to pick an older one.*

```plaintext
deployment.apps/checkout
REVISION  CHANGE-CAUSE
40        <none>
41        <none>
42        <none>

deployment.apps/checkout rolled back
Waiting for deployment "checkout" rollout to finish: 6 of 8 updated replicas are available...
Waiting for deployment "checkout" rollout to finish: 7 of 8 updated replicas are available...
deployment "checkout" successfully rolled out
```

Then fix the manifest so the next release cannot eat capacity. Setting `maxUnavailable: 0` keeps every old pod until a new one is ready, and a startupProbe gives slow starters time without weakening the readiness check.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: shop
spec:
  replicas: 8
  revisionHistoryLimit: 10
  progressDeadlineSeconds: 300
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 25%
      maxUnavailable: 0
  selector:
    matchLabels:
      app: checkout
  template:
    metadata:
      labels:
        app: checkout
    spec:
      containers:
        - name: checkout
          image: image-registry.openshift-image-registry.svc:5000/shop/checkout:3.8.1
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 768Mi
            limits:
              memory: 1Gi
          startupProbe:
            httpGet:
              path: /health/ready
              port: 8080
            periodSeconds: 5
            failureThreshold: 24
          readinessProbe:
            httpGet:
              path: /health/ready
              port: 8080
            periodSeconds: 10
            failureThreshold: 3
          livenessProbe:
            httpGet:
              path: /health/live
              port: 8080
            periodSeconds: 10
            failureThreshold: 3

```

*Checkout Deployment with a zero downtime strategy, a 5 minute progress deadline and probes on the new health paths.*

If you deploy with Argo CD through OpenShift GitOps, the same rules apply; its health check reads these Deployment conditions, so a stalled rollout shows as *Degraded* there too.

---

## 7. Yuvan's Release, Replayed Properly

The next Saturday release went through a pipeline step that waits for the rollout and rolls back by itself.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns=shop
app=checkout

oc apply -f "deploy/${app}.yaml" -n "$ns"

if ! oc rollout status "deployment/${app}" -n "$ns" --timeout=300s; then
  echo "Rollout of $app failed, collecting evidence"
  oc get rs -n "$ns" -l "app=${app}"
  oc get events -n "$ns" --sort-by=.lastTimestamp | tail -n 15
  oc rollout undo "deployment/${app}" -n "$ns"
  oc rollout status "deployment/${app}" -n "$ns" --timeout=300s
  exit 1
fi

echo "Rollout of $app finished"

```

*Pipeline gate: apply, wait up to five minutes, and on failure collect evidence, undo and fail the job.*

1. **Apply** the manifest with the fixed probe paths and `maxUnavailable: 0`.
2. **Wait** with `oc rollout status --timeout=300s` instead of trusting `oc apply`.
3. **On failure**, print the ReplicaSets and recent events so the logs explain the failure.
4. **Undo** automatically, wait for the old version to be healthy, then fail the job loudly.
5. **Keep quota headroom** of at least the surge size, here 2 pods of 500m CPU each.
6. **Alert** on `Progressing=False` so a stalled rollout pages someone even outside the pipeline.

> 💡 **What changed**
> 
> The code was no better. The release process was. A failed rollout now costs zero capacity, because old pods stay until new ones are ready, and five minutes at most, because the pipeline rolls back on its own. The next sale weekend had three releases and no abandoned cart spike.

---

## 8. Common Myths

**✅ Pros**

- Reality: oc apply succeeding only means the API accepted the object.
- Reality: a stalled rollout stays stalled; Kubernetes does not undo it for you.
- Reality: Available True can hide a failed rollout running at reduced capacity.
- Reality: maxUnavailable 0 lets a broken release fail without losing old pods.

**❌ Cons**

- Myth: a green apply step means the new version is live.
- Myth: after the progress deadline, OpenShift rolls back automatically.
- Myth: if the Deployment says Available, the rollout worked.
- Myth: rolling updates can never reduce capacity.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pipeline ends at oc apply | Broken releases are reported as success | Gate on oc rollout status with a timeout |
| Default 25% maxUnavailable on small apps | A bad release removes healthy pods | Use maxUnavailable 0 for user facing services |
| Probe paths not updated with the app | Pods run but never become ready | Keep probes in the same change as the endpoint |
| No quota headroom for surge | New pods fail with exceeded quota | Size quota for replicas plus maxSurge |
| Deleting pods to force progress | Same template, same failure | Read the new ReplicaSet and pod events |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| A rollout is stuck. Where do you look first? | oc rollout status, old and new ReplicaSets, conditions, events |
| What does ProgressDeadlineExceeded mean? | No progress within progressDeadlineSeconds; not rolled back automatically |
| New ReplicaSet has 0 current pods. Why? | FailedCreate from quota, SCC or an admission webhook |
| How do you make rollouts zero downtime? | maxUnavailable 0, real readiness probes, startupProbe, PDBs |
| How do you roll back? | oc rollout undo, optionally --to-revision, then fix forward in Git |

#### A weak answer and a strong one

> I would check if the pods are running and restart the deployment if something looks wrong.

> I run oc rollout status and compare the old and new ReplicaSets. If the new one has no pods, I read FailedCreate events for quota or SCC errors. If pods run but are not ready, I read the probe events and logs. If users are affected, I run oc rollout undo first and debug after. In my last team we added a rollout status gate with automatic undo after a probe path change cost us capacity during a sale.

The strong answer separates the three failure types, puts users first with a rollback and ends with a process fix, which is what interviewers want from someone who has been on call.

---

## 11. Try This Today

Use OpenShift Local on your laptop or the free Developer Sandbox if it is available to you.

- **Deploy:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=4` and add a readiness probe on port 8080.
- **Break it:** change the probe path to one that returns 404 and watch `oc rollout status` and `oc get rs`.
- **Read the signals:** check the conditions with the jsonpath command above and the probe events.
- **Recover:** run `oc rollout undo`, then try again with `maxUnavailable: 0` and compare how many old pods survive.

---

## 12. Key Takeaways

- A successful oc apply is not a successful rollout; always wait on oc rollout status.
- Compare old and new ReplicaSets to see if pods are missing, unready or crashing.
- ProgressDeadlineExceeded marks failure but never rolls back for you.
- maxUnavailable 0, real probes and quota headroom make failed releases harmless.
- Roll back first with oc rollout undo, then debug and fix forward in Git.
- Next up is **Build failures**, which shows how to debug OpenShift builds that fail on source, dependencies, images or pushes before a Deployment ever sees them.
