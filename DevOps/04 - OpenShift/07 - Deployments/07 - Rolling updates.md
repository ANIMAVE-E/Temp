# Rolling updates

*OpenShift › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-rolling-updates

Reyansh was a platform engineer at an edtech company in Pune that published board exam results for coaching institutes. The `results-api` service ran as 6 pods on an OpenShift 4.17 cluster. It was a Java app that needed about 40 seconds after start to load cached marksheets before it could answer anything.

On result day, at 10:02 AM, a developer pushed a small fix and ran `oc set image` to ship version 2.4.1. The Deployment used the default rolling update settings and had no readiness probe. OpenShift marked each new pod ready the moment its container started, sent traffic to it straight away, and removed old pods underneath live requests. For about 4 minutes, roughly 18,000 students refreshing their result page got 502 and 503 errors, and the support inbox filled up with 600 angry messages before lunch.

The update itself was fine. The way it rolled out was not. That afternoon Reyansh sat down to understand exactly what a **rolling update** does, step by step, and what it needs from the app to be truly zero downtime.

![Map of this topic. A black header node reads Rolling updates and points to six parts. What a rollout is, new pods replace old. Surge and unavailable, the pod count math. Running one, oc set image and status. Traffic without drops, readiness and preStop. Stuck rollouts, Reyansh's result day fixed. And interview questions, what they really ask.](../images/openshift-rolling-updates/1796026349375-38819362.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Rolling Update Actually Does

> 💡 **In one line**
> 
> A rolling update replaces the pods of a Deployment a few at a time, starting new pods from the changed template and removing old ones only as the new ones become ready, so the app keeps serving traffic throughout.

In OpenShift 4 the recommended object is the Kubernetes **Deployment**. The older OpenShift `DeploymentConfig` has been deprecated since OpenShift 4.14, so everything here uses Deployments, and `RollingUpdate` is their default strategy.

A rollout starts whenever the **pod template** (`spec.template`) changes. A new image, a new environment variable, a changed resource request or a new label inside the template all count. Scaling the replica count does not start a rollout, and neither does editing a ConfigMap that pods read, unless something in the template itself changes.

When the template changes, the Deployment controller creates a new **ReplicaSet** for the new template, then scales it up while scaling the old ReplicaSet down. The old ReplicaSet is kept at zero replicas afterwards, which is what makes rollbacks possible later.

![Rolling update flow in two rows. First row: the template changes through oc set image, then the controller makes a new ReplicaSet, highlighted in yellow, then a new pod starts within the maxSurge limit. Second row: the pod becomes ready when its probe passes, highlighted in yellow, then an old pod is removed and the loop moves on to the next pod, then finally the old ReplicaSet reaches 0 with all pods replaced, shown in black.](../images/openshift-rolling-updates/1796026350774-756961588.png)

*The controller repeats this loop until every pod runs the new template.*

---

## 2. maxSurge and maxUnavailable: The Pod Count Math

Two numbers control the speed and safety of every rolling update.

- **maxSurge:** how many pods above the desired replica count may exist during the rollout. Percentages round *up*.
- **maxUnavailable:** how many pods below the desired count may be unavailable during the rollout. Percentages round *down*.

Both default to 25%. They cannot both be zero, because then the controller could neither add nor remove a pod. Here is what the common settings mean for Reyansh's 6 replicas.

| Setting | Most pods at once | Fewest available pods | When to use it |
|---|---|---|---|
| Default: 25% surge, 25% unavailable | 8 (6 + 2) | 5 (6 minus 1) | General apps with some spare capacity |
| maxSurge 1, maxUnavailable 0 | 7 | 6 | Customer facing APIs that must keep full capacity |
| maxSurge 0, maxUnavailable 1 | 6 | 5 | Tight project quota, no room for an extra pod |
| maxSurge 100%, maxUnavailable 0 | 12 | 6 | Fast rollout when the quota allows double pods |

Surge pods count against the project's `ResourceQuota`. If the quota has no room for the extra pod, the new ReplicaSet cannot create it and the rollout simply waits. With `maxSurge: 0` you trade a little capacity for staying inside the quota.

---

## 3. The Deployment YAML Reyansh Ended Up With

Every field below changes how the rollout behaves. This is the version the team runs now.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: results-api
  namespace: exams
spec:
  replicas: 6
  revisionHistoryLimit: 5
  minReadySeconds: 10
  progressDeadlineSeconds: 300
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  selector:
    matchLabels:
      app: results-api
  template:
    metadata:
      labels:
        app: results-api
    spec:
      terminationGracePeriodSeconds: 45
      containers:
        - name: results-api
          image: image-registry.openshift-image-registry.svc:5000/exams/results-api:2.4.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /health/ready
              port: 8080
            periodSeconds: 5
            failureThreshold: 3
          lifecycle:
            preStop:
              exec:
                command: ["sh", "-c", "sleep 10"]
          resources:
            requests:
              cpu: 500m
              memory: 768Mi
            limits:
              memory: 1Gi
```

*A Deployment tuned for zero downtime rolling updates.*

| Field | Default | What it does during a rollout |
|---|---|---|
| strategy.rollingUpdate.maxSurge | 25% | Extra pods allowed above replicas |
| strategy.rollingUpdate.maxUnavailable | 25% | Pods allowed to be missing below replicas |
| readinessProbe | None | Decides when a new pod counts as ready and gets traffic |
| minReadySeconds | 0 | Ready pod must stay ready this long before it counts as available |
| progressDeadlineSeconds | 600 | Seconds without progress before the rollout is marked failed |
| terminationGracePeriodSeconds | 30 | Time an old pod gets to finish work before SIGKILL |
| revisionHistoryLimit | 10 | How many old ReplicaSets are kept for rollback |

---

## 4. Running a Rolling Update and Watching It

Any command that changes the template starts a rollout. These are the ones you use most.

```bash
oc set image deployment/results-api results-api=image-registry.openshift-image-registry.svc:5000/exams/results-api:2.4.1 -n exams
oc set env deployment/results-api CACHE_TTL=300 -n exams
oc set resources deployment/results-api --requests=cpu=600m -n exams
oc rollout restart deployment/results-api -n exams
```

*`oc rollout restart` changes nothing in the app. It adds a timestamp annotation to the template so every pod is replaced, which is handy after a ConfigMap change.*

Then watch the rollout. `oc rollout status` blocks until it finishes or fails, which is exactly what a pipeline needs.

```bash
oc rollout status deployment/results-api -n exams --timeout=8m
```

On an OpenShift 4.17 cluster the output looks like this; your counts and timing will differ.

```plaintext
Waiting for deployment "results-api" rollout to finish: 1 out of 6 new replicas have been updated...
Waiting for deployment "results-api" rollout to finish: 3 out of 6 new replicas have been updated...
Waiting for deployment "results-api" rollout to finish: 5 out of 6 new replicas have been updated...
Waiting for deployment "results-api" rollout to finish: 1 old replicas are pending termination...
deployment "results-api" successfully rolled out
```

In another terminal you can see both ReplicaSets trade places.

```bash
oc get rs -n exams -l app=results-api
```

```plaintext
NAME                     DESIRED   CURRENT   READY   AGE
results-api-6c9d7f8b54   4         4         3       2m10s
results-api-7f5b9c6d48   3         3         3       19d
```

The new ReplicaSet wants 4 and has 3 ready, the old one is down to 3, and the total of 7 matches `maxSurge: 1`. The same picture is in the web console under **Workloads, Deployments**, where the pod ring shows old and new pods in different shades.

---

## 5. How Traffic Moves Without Dropping Requests

Pods do not receive traffic directly. The OpenShift router, which is HAProxy, sends requests to the pods listed as ready endpoints of the Service. Two moments decide whether users see errors.

![Traffic path during a rolling update, top to bottom. Students open results.example.in. The OpenShift router, HAProxy, reads the endpoints. The Service results-api, highlighted in yellow, lists only ready pods. A solid arrow labelled gets traffic goes to the new pod on v2.4.1 whose readiness probe passed, shown in black. A dashed arrow labelled no new requests goes to the old pod that is terminating, shown in grey, which runs a preStop sleep and then receives SIGTERM.](../images/openshift-rolling-updates/1796026351641-782460928.png)

*New pods join only when ready; old pods leave the endpoints before they stop.*

- **When a new pod joins:** it is added to the endpoints only after its readiness probe passes. Without a probe, a container counts as ready the moment it starts, which is what hurt Reyansh's team: 40 seconds of a pod that could not answer.
- **When an old pod leaves:** it is removed from the endpoints and sent SIGTERM at about the same time. The router may take a few seconds to notice, so a short `preStop` sleep keeps the pod serving until the router has moved on.
- **After SIGTERM:** the app should stop accepting new work, finish in flight requests and exit. If it is still running when `terminationGracePeriodSeconds` ends, it gets SIGKILL.

> 💡 **The real rule**
> 
> A rolling update is only as safe as the app's readiness probe and shutdown handling. The strategy settings decide how many pods change at once; the probe and preStop decide whether any user notices.

---

## 6. Pausing, Batching and Stuck Rollouts

If you plan three changes, each one would normally trigger its own rollout. Pause first, make all the changes, then resume so the pods are replaced once.

```bash
oc rollout pause deployment/results-api -n exams
oc set image deployment/results-api results-api=image-registry.openshift-image-registry.svc:5000/exams/results-api:2.5.0 -n exams
oc set env deployment/results-api FEATURE_PDF=true -n exams
oc rollout resume deployment/results-api -n exams
```

A rollout gets stuck when new pods never become ready: a bad image tag, a crashing app, a failing probe or a full quota. After `progressDeadlineSeconds` without progress, the Deployment is marked as failed. Because `maxUnavailable` limits how many old pods can go, the old pods keep serving users while you investigate.

```plaintext
Waiting for deployment "results-api" rollout to finish: 1 out of 6 new replicas have been updated...
error: deployment "results-api" exceeded its progress deadline
```

```bash
oc describe deployment/results-api -n exams | grep -A4 Conditions
oc get events -n exams --sort-by=.lastTimestamp | tail -5
```

```plaintext
Conditions:
  Type           Status  Reason
  ----           ------  ------
  Available      True    MinimumReplicasAvailable
  Progressing    False   ProgressDeadlineExceeded
```

> **Note**
> 
> A Deployment does not roll itself back when the deadline passes. It only reports failure. Your pipeline or a human must run `oc rollout undo`, which the next topic covers.

Reyansh put the whole thing into a small script that the release pipeline calls, so a failed rollout fails the job loudly.

```bash
#!/usr/bin/env bash
set -euo pipefail
IMAGE="image-registry.openshift-image-registry.svc:5000/exams/results-api:${1:?usage: ru-check.sh TAG}"
oc set image deployment/results-api results-api="${IMAGE}" -n exams
if ! oc rollout status deployment/results-api -n exams --timeout=8m; then
  echo "Rollout failed, current pods:"
  oc get pods -n exams -l app=results-api -o wide
  exit 1
fi
echo "results-api is now on ${IMAGE}"
```

*ru-check.sh: update the image and fail the pipeline if the rollout does not finish.*

---

## 7. Reyansh's Result Day, Replayed Properly

Two weeks later the team shipped version 2.5.0 during the next results window, with about 11,000 students online. This time it went like this.

1. **Probe first:** the app got a `/health/ready` endpoint that returns 200 only after the marksheet cache is loaded.
2. **Safe numbers:** `maxSurge: 1` and `maxUnavailable: 0`, so capacity never drops below 6 pods.
3. **Graceful exit:** a 10 second preStop sleep and a 45 second grace period so in flight requests finish.
4. **Batch the change:** pause, set the image and one env variable, resume.
5. **Watch it:** the pipeline ran `ru-check.sh 2.5.0` and waited on `oc rollout status`.
6. **Confirm:** the router's 5xx graph stayed flat at zero for the whole 6 minute rollout.

Six minutes is slower than the old 90 seconds, because each pod now waits for its 40 second warm up plus 10 seconds of `minReadySeconds`. Nobody on the team minded. Zero support messages arrived.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No readiness probe | Pods get traffic before the app can answer | Add a probe that checks real readiness |
| Using the latest tag | Same tag means no template change, so no rollout | Use a unique tag or image digest per release |
| maxSurge with a full quota | Surge pod cannot be created and the rollout hangs | Leave quota headroom or set maxSurge to 0 |
| Ignoring SIGTERM in the app | In flight requests are cut off | Handle SIGTERM and add a short preStop sleep |
| Not waiting on rollout status | Pipeline goes green while pods crash | Run oc rollout status with a timeout |
| Expecting automatic rollback | Failed rollout just sits there | Script oc rollout undo on failure |

---

## 9. Common Myths

**✅ Pros**

- Reality: RollingUpdate gives zero downtime only with a readiness probe and graceful shutdown.
- Reality: during a rollout old and new versions serve traffic together, so APIs and database changes must work with both.
- Reality: changing replicas only scales; it never replaces pods.
- Reality: a failed Deployment rollout stops and reports, it does not undo itself.

**❌ Cons**

- Myth: the default strategy is zero downtime out of the box.
- Myth: users only ever see one version at a time during a rollout.
- Myth: scaling a Deployment from 6 to 8 triggers a rolling update.
- Myth: OpenShift automatically rolls back a failed Deployment.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What triggers a rolling update? | Any change to spec.template; scaling does not; oc rollout restart forces one |
| Explain maxSurge and maxUnavailable | Extra pods versus missing pods, 25% defaults, rounding up and down, not both zero |
| How do you make it zero downtime? | Readiness probe, preStop sleep, SIGTERM handling, maxUnavailable 0 |
| What happens when a rollout gets stuck? | progressDeadlineSeconds, ProgressDeadlineExceeded, old pods keep serving, manual undo |
| Deployment or DeploymentConfig in OpenShift 4? | Deployment; DeploymentConfig is deprecated since 4.14 |

#### A weak answer and a strong one

> A rolling update updates pods one by one so there is no downtime.

> A rolling update starts when the pod template changes. The controller creates a new ReplicaSet and swaps pods within maxSurge and maxUnavailable, which default to 25% each. It is only zero downtime if the readiness probe is honest and the app shuts down gracefully, so I add a preStop sleep and set maxUnavailable to 0 for customer facing APIs. In our pipeline oc rollout status with a timeout fails the job, and we undo if the progress deadline is exceeded.

The second answer explains the mechanism, names the defaults, admits what can still go wrong and shows how the candidate guards against it in a real pipeline.

---

## 11. Try This Today

Do a full rolling update for free in the Developer Sandbox for Red Hat OpenShift, or in OpenShift Local on your laptop. It takes about 30 minutes.

- **Create:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=4`.
- **Tune:** `oc patch deployment web -p '{"spec":{"strategy":{"rollingUpdate":{"maxSurge":1,"maxUnavailable":0}}}}'`.
- **Watch:** run `oc get pods -w` in one terminal.
- **Update:** in another, run `oc rollout restart deployment/web` then `oc rollout status deployment/web`.
- **Break it:** set the image to a tag that does not exist and watch the old pods keep running while the new one sits in ImagePullBackOff. Then fix the tag.

---

## 12. Key Takeaways

- A rolling update starts on any change to the pod template and swaps an old ReplicaSet for a new one.
- maxSurge rounds up and maxUnavailable rounds down; both default to 25% and cannot both be zero.
- Readiness probes, preStop and graceful shutdown decide whether users notice the rollout.
- oc rollout status with a timeout turns a stuck rollout into a failed pipeline.
- A Deployment that passes its progress deadline reports failure but does not roll back on its own.
- Next up is **Rollbacks**, which shows how to undo a bad rollout in seconds with oc rollout undo and what a rollback does not undo.
