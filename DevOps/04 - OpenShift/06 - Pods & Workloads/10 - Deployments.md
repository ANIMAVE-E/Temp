# Deployments

*OpenShift › Pods & Workloads*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-deployments

Siddhant was a DevOps engineer at a movie ticketing company in Hyderabad. The booking API ran on OpenShift 4.16 as a ReplicaSet with four pods. Because a ReplicaSet does not roll out new images, every release followed the same ritual: scale to zero, change the image, scale back to four. It worked, but for about three minutes each time the API returned 503 errors while the new pods started.

Three minutes twice a week did not seem like much until the Friday before a big Telugu film release. Siddhant pushed a pricing fix at 6 PM, just as advance bookings opened. Around 2,400 booking attempts failed in those three minutes. Worse, the new build had a bug in seat locking, and the old image tag was only in someone's terminal history. Getting back to the previous version took 25 more minutes of searching through the registry.

The team lead asked one question in the review: "Why are we doing by hand what OpenShift can do for us?" The answer was a **Deployment**. It replaces pods gradually, waits for each new one to be ready, remembers previous versions and can go back to one with a single command.

![Map of this topic. A black header node reads Deployments and points to six parts. What a Deployment is, versions over ReplicaSets. The YAML, strategy, probes and limits. Rolling updates, maxSurge and maxUnavailable. History and rollback, undo in one command. Siddhant's releases, downtime, fixed. And interview questions, what they really ask.](../images/openshift-deployments/1796026734600-106144232.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Deployment Is

> 💡 **In one line**
> 
> A Deployment is a Kubernetes workload object in the apps/v1 API that manages ReplicaSets for you, so that changing the pod template rolls the application to the new version gradually, keeps a history of old versions and lets you roll back.

In the last topic you saw that a ReplicaSet only keeps a count. A Deployment adds the idea of *versions*. Every time the pod template changes, the Deployment creates a new ReplicaSet for that template and slowly moves pods from the old ReplicaSet to the new one. Old ReplicaSets are kept at zero pods, which is what makes rollback possible.

On OpenShift 4, the Deployment is the recommended way to run stateless applications. The web console and `oc new-app` create Deployments by default. The older OpenShift specific `DeploymentConfig` still exists but has been deprecated since OpenShift 4.14, and you will meet it in the next topic.

> You never edit the ReplicaSets of a Deployment. You change the Deployment, and it decides what the ReplicaSets should do.

---

## 2. The Deployment YAML, Field by Field

This is the manifest Siddhant wrote for the booking API. It adds a readiness probe and a strategy that never drops below four ready pods.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: booking-api
  namespace: tickets
  labels:
    app: booking-api
  annotations:
    kubernetes.io/change-cause: "release 2.8.0"
spec:
  replicas: 4
  revisionHistoryLimit: 5
  progressDeadlineSeconds: 300
  minReadySeconds: 10
  selector:
    matchLabels:
      app: booking-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app: booking-api
    spec:
      containers:
        - name: api
          image: image-registry.openshift-image-registry.svc:5000/tickets/booking-api:2.8.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            initialDelaySeconds: 5
            periodSeconds: 5
          resources:
            requests:
              cpu: 200m
              memory: 384Mi
            limits:
              memory: 768Mi
          securityContext:
            allowPrivilegeEscalation: false
            runAsNonRoot: true
            capabilities:
              drop: ["ALL"]
            seccompProfile:
              type: RuntimeDefault
```

*booking-api-deploy.yaml: four replicas with a zero downtime rolling strategy.*

- **strategy:** `RollingUpdate` (the default) replaces pods gradually. `Recreate` deletes all old pods before starting new ones.
- **maxSurge and maxUnavailable:** how many extra pods may exist during a rollout, and how many may be missing. Both default to 25%.
- **readinessProbe:** the signal a rollout waits for. Without it, a pod counts as ready the moment its container starts.
- **minReadySeconds:** how long a new pod must stay ready before it counts as available. Default 0.
- **progressDeadlineSeconds:** how long the rollout may go without progress before it is marked failed. Default 600.
- **revisionHistoryLimit:** how many old ReplicaSets to keep for rollback. Default 10.

---

## 3. How a Rolling Update Works

When you change anything inside `spec.template`, such as the image, an environment variable or a memory limit, the Deployment controller starts a rollout. Changing only `replicas` is a scale, not a rollout.

![Rolling update in two rows. Top row from left to right: the template changed to image 2.8.1. A new ReplicaSet is created with 0 pods. Scale the new one up by 1, allowed by maxSurge 1, highlighted in yellow. Bottom row: readiness passes and the new pod is Ready. Scale the old ReplicaSet down by 1, allowed by maxUnavailable 0, highlighted in yellow. Then the outcome in black: repeat until done, with the old ReplicaSet at 0.](../images/openshift-deployments/1796026735498-953025267.png)

*Each step waits for real readiness before removing an old pod.*

With four replicas and the default 25% values, maxSurge rounds *up* to 1 and maxUnavailable rounds *down* to 1. That means at most 5 pods exist and at least 3 are available. Siddhant set `maxUnavailable: 0` instead, so capacity never drops below 4 during a release.

| Setting for 4 replicas | Most pods at once | Fewest available | Good for |
|---|---|---|---|
| Defaults, 25% and 25% | 5 | 3 | Most stateless apps |
| maxSurge 1, maxUnavailable 0 | 5 | 4 | Traffic sensitive APIs |
| maxSurge 0, maxUnavailable 1 | 4 | 3 | Tight CPU or memory quota |
| maxSurge 100%, maxUnavailable 0 | 8 | 4 | Fast rollouts with spare capacity |
| Recreate strategy | 4 | 0 during the switch | Apps that cannot run two versions together |

> **Note**
> 
> Recreate is the right choice when two versions must never run together, for example an app that holds a ReadWriteOnce volume or runs a schema change on startup. Expect a short outage with it.

---

## 4. Rolling Out a New Version with oc

The outputs below are from an OpenShift 4.16 cluster; your hashes, names and timings will differ.

```bash
oc apply -f booking-api-deploy.yaml
oc set image deployment/booking-api api=image-registry.openshift-image-registry.svc:5000/tickets/booking-api:2.8.1
oc annotate deployment/booking-api kubernetes.io/change-cause="release 2.8.1" --overwrite
oc rollout status deployment/booking-api
```

*Apply the Deployment, point the api container at the new image, record why, then watch the rollout.*

```plaintext
deployment.apps/booking-api configured
deployment.apps/booking-api image updated
deployment.apps/booking-api annotated
Waiting for deployment "booking-api" rollout to finish: 1 out of 4 new replicas have been updated...
Waiting for deployment "booking-api" rollout to finish: 2 out of 4 new replicas have been updated...
Waiting for deployment "booking-api" rollout to finish: 3 out of 4 new replicas have been updated...
Waiting for deployment "booking-api" rollout to finish: 1 old replicas are pending termination...
deployment "booking-api" successfully rolled out
```

Now look at the ReplicaSets underneath. Each name ends with a hash of its pod template, which is also added to the pods as the `pod-template-hash` label.

```bash
oc get rs -l app=booking-api
```

```plaintext
NAME                     DESIRED   CURRENT   READY   AGE
booking-api-5f7c9d8b46   0         0         0       6d
booking-api-7b4d6c9f8d   4         4         4       2m
```

For pipelines, `oc rollout status` is the step that matters. It exits with a non zero code if the rollout fails its progress deadline, so the pipeline turns red instead of reporting a release that never finished.

---

## 5. History, Rollback, Pause and Restart

#### See the history

```bash
oc rollout history deployment/booking-api
```

```plaintext
deployment.apps/booking-api
REVISION  CHANGE-CAUSE
3         release 2.7.4
4         release 2.8.0
5         release 2.8.1
```

The `CHANGE-CAUSE` column comes from the `kubernetes.io/change-cause` annotation. The old `--record` flag that used to fill it is deprecated, so annotate explicitly after each change.

#### Roll back

```bash
oc rollout undo deployment/booking-api
oc rollout undo deployment/booking-api --to-revision=3
```

*The first goes back one version. The second goes to a specific revision from the history.*

```plaintext
deployment.apps/booking-api rolled back
```

A rollback is just another rollout. The Deployment scales the old ReplicaSet back up with the same rolling rules, and that revision gets a new, higher number in the history.

#### Batch several changes, or restart

```bash
oc rollout pause deployment/booking-api
oc set env deployment/booking-api SEAT_LOCK_TTL=120
oc set resources deployment/booking-api -c api --limits=memory=1Gi
oc rollout resume deployment/booking-api
oc rollout restart deployment/booking-api
```

*Pause so two changes become one rollout, then resume. restart rolls every pod without changing the spec, useful after a Secret changes.*

> 💡 **Why restart works**
> 
> `oc rollout restart` adds a `kubectl.kubernetes.io/restartedAt` timestamp annotation to the pod template. The template changed, so the Deployment does a normal rolling update with all its safety rules.

---

## 6. When a Rollout Gets Stuck

A Deployment never rolls back on its own. If new pods cannot become ready, old pods keep serving and the rollout simply stops making progress. After `progressDeadlineSeconds`, the Deployment gets the condition `Progressing=False` with reason `ProgressDeadlineExceeded`.

![Decision diagram for a stuck rollout. A black node asks: rollout not finishing? It branches three ways. New pods not Ready because the probe fails or the container crash loops, which leads to read the evidence with oc logs and oc describe pod. New pods Pending because of quota or no capacity, which leads to check limits with oc describe quota and nodes. Image cannot be pulled because of a wrong tag or no access, which leads to roll back first with oc rollout undo. The three outcomes are yellow.](../images/openshift-deployments/1796026736229-361409152.png)

*Find which of the three it is, then fix forward or roll back.*

```bash
oc get deployment booking-api
oc get pods -l app=booking-api
```

```plaintext
NAME          READY   UP-TO-DATE   AVAILABLE   AGE
booking-api   4/4     1            4           6d
NAME                           READY   STATUS             RESTARTS      AGE
booking-api-6c8f5b7d94-r2kxs   0/1     CrashLoopBackOff   5 (40s ago)   4m
booking-api-7b4d6c9f8d-9hzvp   1/1     Running            0             2h
booking-api-7b4d6c9f8d-dq4lm   1/1     Running            0             2h
booking-api-7b4d6c9f8d-mx7tn   1/1     Running            0             2h
booking-api-7b4d6c9f8d-w5jfb   1/1     Running            0             2h
```

Read it carefully. Four old pods are still ready, so users are fine. One new pod is crash looping, and `UP-TO-DATE` is stuck at 1. With `maxUnavailable: 0` the Deployment will not remove an old pod until a new one is ready, which is exactly the safety Siddhant wanted.

---

## 7. Siddhant's Releases, Replayed Properly

Two weeks after the move to a Deployment, Siddhant shipped release 2.8.2 on a Friday evening again.

1. **Build and push:** the pipeline pushes `booking-api:2.8.2` to the internal registry.
2. **Roll out:** `oc set image` plus the change-cause annotation, then `oc rollout status` with a 5 minute deadline.
3. **Watch:** the first new pod fails its readiness probe because a config key is missing. Old pods keep serving all traffic.
4. **Fail the pipeline:** the deadline passes and `oc rollout status` exits non zero.
5. **Roll back:** `oc rollout undo deployment/booking-api` finishes in about 15 seconds.
6. **Fix forward:** add the key to the ConfigMap and release 2.8.3 an hour later.

Not one booking failed. The bad version never received traffic because it never became ready, and the rollback did not need anyone to remember an image tag. Release time went from a nervous 30 minutes to about two minutes of watching a progress line.

---

## 8. Common Myths

**✅ Pros**

- Reality: a Deployment waits on readiness, so without a probe it can send traffic to pods that are not ready.
- Reality: Deployments do not roll back by themselves; they stop and mark the rollout as failed.
- Reality: changing only replicas scales the app and does not create a new revision.
- Reality: rollback reuses an old ReplicaSet, so it works only while revisionHistoryLimit keeps it.

**❌ Cons**

- Myth: a rolling update is zero downtime with no extra setup.
- Myth: a failed rollout reverts to the old version automatically.
- Myth: every oc scale creates a new revision you can roll back to.
- Myth: you can roll back to any version ever deployed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No readiness probe | Traffic hits pods that are still starting, causing errors | Add a readiness probe on a real health endpoint |
| Using the latest tag | Template does not change, so no rollout happens | Use a unique tag or digest per release |
| Scaling the ReplicaSet directly | The Deployment sets the count straight back | Scale or change the Deployment |
| Not waiting on rollout status in CI | Pipeline is green while pods crash | Run oc rollout status as a pipeline step |
| revisionHistoryLimit: 0 | Nothing left to roll back to | Keep at least 3 to 5 revisions |

---

## 10. Interview Questions on This Topic

Deployments are among the most asked OpenShift and Kubernetes topics, often with a scenario attached.

| Question | What a strong answer includes |
|---|---|
| How does a rolling update work? | New ReplicaSet, scale up and down within maxSurge and maxUnavailable, gated by readiness |
| RollingUpdate vs Recreate? | Gradual replacement vs stop all then start; Recreate when versions cannot coexist |
| How do you roll back? | oc rollout undo, optionally --to-revision, relies on kept ReplicaSets |
| A rollout is stuck. What do you check? | Pod status, logs, events, quota, image pull, ProgressDeadlineExceeded |
| Deployment vs DeploymentConfig? | Kubernetes native vs OpenShift specific and deprecated since 4.14 |

#### A weak answer and a strong one

> A Deployment deploys the application and you can update it with a new image.

> A Deployment manages ReplicaSets, one per pod template version. When the template changes it scales a new ReplicaSet up and the old one down within maxSurge and maxUnavailable, and it only counts a pod once its readiness probe passes. If pods never become ready it stops at the progress deadline instead of rolling back, so our pipeline runs oc rollout status and we use oc rollout undo when needed.

The strong answer explains the mechanism, the safety gates and what happens on failure, which is exactly where interviewers push next.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. It takes about 20 minutes.

- **Create:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=3`, then `oc rollout status deployment/web`.
- **Update:** `oc set image deployment/web '*=registry.access.redhat.com/ubi9/nginx-124'` and watch `oc get rs` show two ReplicaSets.
- **Break it:** set the image to a tag that does not exist, such as `httpd-24:no-such-tag`, and see old pods keep running while the new one shows ImagePullBackOff.
- **Recover:** run `oc rollout history deployment/web` and `oc rollout undo deployment/web`.
- **Clean up:** `oc delete deployment web`.

---

## 12. Key Takeaways

- A Deployment manages ReplicaSets, one per pod template version, and is the recommended workload for stateless apps on OpenShift 4.
- Rolling updates replace pods within maxSurge and maxUnavailable, gated by readiness probes.
- oc rollout status, history, undo, pause, resume and restart cover day to day release work.
- A failed rollout stops at progressDeadlineSeconds; it does not roll back by itself.
- Use unique image tags and record a change-cause so history is useful during incidents.
- Next up is **DeploymentConfigs**, which covers the older OpenShift specific object you will still find in many clusters and how it differs from a Deployment.
