# Rolling Updates

*Kubernetes › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-rolling-updates

Kartik was the platform engineer at an edtech company in Noida that ran live coding classes every evening. The classroom API, a Spring Boot service, ran as 8 Pods on Kubernetes. It was deployed as a normal Deployment, so in theory every release was a rolling update with zero downtime.

In practice, every deploy caused about two minutes of 502 errors. The team had learned to release only after midnight. Then one evening a bug broke the doubt chat feature, and the product head asked for a hotfix during the 7 PM batch. Kartik pushed it. For three minutes about 5,200 students saw a broken classroom, the support inbox filled with 400 tickets, and the sales team spent the next day handing out free class credits.

The Deployment was doing exactly what it was configured to do. It was swapping Pods one batch at a time. The problem was that it thought each new Pod was ready the moment its container started, while the JVM actually needed about 45 seconds to warm up. This topic is about how rolling updates really work, and the few settings that decide whether they are invisible or painful.

![Map of this topic. A black header node reads Rolling Updates and points to six parts. Surge and unavailable, how fast Pods swap. Graceful shutdown, preStop and SIGTERM. What starts a rollout, template changes only. Rollouts at work, Kartik's live class. Readiness probes, no traffic until ready. And interview questions, what they really ask.](../images/kubernetes-rolling-updates/1796028639890-552032866.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Rolling Update Is

> 💡 **In one line**
> 
> A rolling update is the default way a Deployment moves from one version of your Pods to the next, by gradually scaling up a new ReplicaSet and scaling down the old one so that some healthy Pods are always serving traffic.

A Deployment has two strategies, set in `spec.strategy.type`:

|  | RollingUpdate (default) | Recreate |
|---|---|---|
| How it works | Old and new Pods overlap, swapped in batches | All old Pods are killed, then new ones start |
| Downtime | None if probes and shutdown are right | Yes, until new Pods are ready |
| Two versions at once | Yes, for a short time | Never |
| Extra capacity needed | Up to maxSurge extra Pods | None |
| Good for | Stateless web services and APIs | Apps that cannot run two versions together |

Because old and new versions run side by side during a rolling update, your app must tolerate that. A database migration that removes a column the old version still reads will break, however well the rollout is tuned.

---

## 2. What Starts a Rollout

A rollout starts only when the **Pod template** (`spec.template`) changes. A new image, a new environment variable, a changed probe or a new label inside the template all count. Scaling replicas does not start a rollout; it just resizes the current ReplicaSet.

When the template changes, the Deployment controller computes a hash of it, creates a new ReplicaSet named after that hash, such as `classroom-api-7f6d8b5c9a`, and labels its Pods with `pod-template-hash`. Each ReplicaSet is one revision of your app. The old ones are kept at 0 replicas, up to `revisionHistoryLimit` (10 by default), which is what makes rollback possible.

- **kubectl set image:** changes the image in the template and starts a rollout.
- **kubectl apply:** starts one if the template in your file differs from the live one.
- **kubectl rollout restart:** adds a `kubectl.kubernetes.io/restartedAt` annotation to the template, so all Pods are replaced with the same version.

---

## 3. maxSurge and maxUnavailable

Two numbers control the pace, under `spec.strategy.rollingUpdate`:

- **maxSurge:** how many Pods above the desired count may exist during the rollout. Default 25%, rounded up.
- **maxUnavailable:** how many Pods below the desired count may be unavailable. Default 25%, rounded down.

Both can be absolute numbers or percentages, but they cannot both be 0, because then the rollout could never move.

| Replicas and settings | Max Pods at once | Min available | Behaviour |
|---|---|---|---|
| 8, defaults 25% and 25% | 10 | 6 | Fast, but capacity dips by 2 |
| 10, defaults 25% and 25% | 13 (2.5 rounds up) | 8 (2.5 rounds down) | Fast, small dip |
| 8, maxSurge 2, maxUnavailable 0 | 10 | 8 | Never below full capacity |
| 8, maxSurge 0, maxUnavailable 1 | 8 | 7 | No extra nodes needed, slower |
| 8, maxSurge 100%, maxUnavailable 0 | 16 | 8 | Blue green style, needs double capacity |

For a user facing service with spare cluster capacity, `maxUnavailable: 0` with a small surge is the safe choice. If the cluster is tight on resources, surge Pods may sit in Pending, and the rollout simply waits.

---

## 4. How a Rollout Moves Step by Step

![A rolling update from top to bottom. Template changed, new image 4.12.0, highlighted in yellow. New ReplicaSet scaled up within maxSurge. Readiness passes, new Pods join the Service, highlighted in yellow. Old ReplicaSet scaled down one batch. Repeat until done, old ReplicaSet kept at 0, in black.](../images/kubernetes-rolling-updates/1796028640570-647399973.png)

*The key gate is readiness. The old ReplicaSet shrinks only when new Pods count as available.*

The Deployment controller repeats this loop until the new ReplicaSet has all the replicas and the old one has none. A new Pod counts as **available** only when its readiness probe passes and it has stayed ready for `minReadySeconds`. If no progress is made for `progressDeadlineSeconds` (600 by default), the Deployment gets the condition `ProgressDeadlineExceeded`, which your pipeline should treat as a failed release.

> **Note**
> 
> Without a readiness probe, a Pod is marked ready as soon as its containers start. That is exactly what hurt Kartik: Kubernetes sent traffic to JVMs that were still loading classes, and removed old Pods that were working fine.

---

## 5. Readiness Probes and Timing Settings

Here is the classroom API Deployment after Kartik's fix. Every setting in it matters for a smooth rollout.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: classroom-api
  namespace: live
spec:
  replicas: 8
  revisionHistoryLimit: 10
  progressDeadlineSeconds: 600
  minReadySeconds: 10
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 2
      maxUnavailable: 0
  selector:
    matchLabels:
      app: classroom-api
  template:
    metadata:
      labels:
        app: classroom-api
    spec:
      terminationGracePeriodSeconds: 45
      containers:
        - name: classroom-api
          image: registry.example.in/classroom-api:4.12.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: 8080
            initialDelaySeconds: 20
            periodSeconds: 5
            failureThreshold: 3
          lifecycle:
            preStop:
              exec:
                command: ["sh", "-c", "sleep 10"]
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
```

*A Deployment tuned for zero downtime rolling updates.*

- **readinessProbe:** Spring Boot exposes `/actuator/health/readiness`. The Pod joins the Service only after this returns 200, and leaves it if the check fails 3 times in a row.
- **initialDelaySeconds: 20:** do not even ask before 20 seconds, since the app cannot be ready earlier.
- **minReadySeconds: 10:** a new Pod must stay ready for 10 seconds before it counts as available, which catches apps that pass once and then crash.
- **maxSurge 2, maxUnavailable 0:** two new Pods start at a time, and an old Pod goes only after a new one is available.
- **terminationGracePeriodSeconds: 45:** the total time a Pod gets to shut down before it is killed.

---

## 6. Graceful Shutdown on the Way Out

Half of a rolling update is removing old Pods, and that half causes many hidden errors. When a Pod is deleted, two things start at the same time: the Pod is removed from the Service's EndpointSlices, and the kubelet begins the shutdown. Endpoint changes take a moment to reach every node and load balancer, so a Pod that exits instantly can still receive a few requests and drop them.

![Shutdown of an old Pod in two rows. Top row: Pod deleted, marked Terminating. Endpoints update, no new traffic, highlighted in yellow. preStop hook, sleep 10 seconds. Bottom row: SIGTERM, the app finishes in flight requests. Grace period, 45 seconds in total, highlighted in yellow. Pod gone, SIGKILL if still running, in black.](../images/kubernetes-rolling-updates/1796028641178-340688645.png)

*The preStop sleep buys time for every node and load balancer to stop sending traffic.*

- **preStop hook:** runs first. A short sleep gives the endpoint update time to spread.
- **SIGTERM:** is sent to the container after preStop finishes. The app should stop accepting new work and finish what it has.
- **Grace period:** counts from the start, including preStop. If the container is still running at the end, it gets SIGKILL.

---

## 7. Hands On: Run and Watch a Rollout

The outputs below come from a kind cluster on a laptop. Your hashes and ages will differ.

#### Start a rollout and follow it

```bash
kubectl create deployment web --image=nginx:1.27 --replicas=4
kubectl set image deployment/web nginx=nginx:1.28
kubectl annotate deployment/web kubernetes.io/change-cause="nginx 1.27 to 1.28"
kubectl rollout status deployment/web
```

```plaintext
deployment.apps/web created
deployment.apps/web image updated
deployment.apps/web annotated
Waiting for deployment "web" rollout to finish: 2 out of 4 new replicas have been updated...
Waiting for deployment "web" rollout to finish: 3 out of 4 new replicas have been updated...
Waiting for deployment "web" rollout to finish: 1 old replicas are pending termination...
deployment "web" successfully rolled out
```

`kubectl rollout status` waits until the rollout finishes and exits with a non zero code if it fails or hits the progress deadline. That makes it the perfect last step in a CI pipeline.

#### See both ReplicaSets and the history

```bash
kubectl get rs -l app=web
kubectl rollout history deployment/web
```

```plaintext
NAME             DESIRED   CURRENT   READY   AGE
web-6d4cf56db6   0         0         0       4m12s
web-7c9b8d5f4b   4         4         4       41s
deployment.apps/web
REVISION  CHANGE-CAUSE
1         <none>
2         nginx 1.27 to 1.28
```

#### Pause in the middle

```bash
kubectl rollout pause deployment/web
kubectl rollout resume deployment/web
```

*Pausing freezes the rollout where it is, so you can check metrics on the new Pods before continuing.*

The old `--record` flag is deprecated. Setting the `kubernetes.io/change-cause` annotation yourself, as above, is how teams label revisions today.

---

## 8. Kartik's Fix, Done Properly

Kartik spent one afternoon on staging and changed five things:

1. **Add a readiness probe** on `/actuator/health/readiness`, so no Pod gets traffic before the JVM is warm.
2. **Set maxUnavailable to 0 and maxSurge to 2**, so the service never drops below 8 working Pods.
3. **Add minReadySeconds: 10** to catch Pods that pass one check and then crash.
4. **Add a preStop sleep and a 45 second grace period**, and confirm the app finishes in flight requests on SIGTERM.
5. **End the pipeline with kubectl rollout status** and a 10 minute timeout, so a stuck rollout fails the build loudly.

Kartik tested it by running a load generator at 300 requests a second while deploying ten times in a row. Not a single 502. Two weeks later another hotfix went out during the 7 PM batch with about 5,000 students online. The rollout took a little over four minutes, the load balancer dashboard stayed flat, and support received zero tickets.

> 💡 **What changed**
> 
> The Deployment was always rolling. What changed is that it now knew when a new Pod was truly ready and gave old Pods time to leave cleanly. Rolling updates are only as good as the readiness and shutdown signals you give them.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: zero downtime needs readiness probes and graceful shutdown, not just the default strategy.
- Reality: only changes to the Pod template start a rollout.
- Reality: old and new versions serve traffic together for a while, so changes must be compatible.
- Reality: a stuck rollout keeps the old Pods running; it does not roll back by itself.

**❌ Cons**

- Myth: a Deployment gives zero downtime out of the box.
- Myth: changing replicas or a ConfigMap triggers a rollout.
- Myth: the switch from old to new version is instant.
- Myth: Kubernetes automatically rolls back a failed rollout.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No readiness probe | Traffic hits Pods that are still starting | Add a probe on a real readiness endpoint |
| Using the latest tag | The template does not change, so nothing rolls | Use a unique tag or digest per release |
| App exits instantly on SIGTERM | In flight requests fail during every deploy | Add a preStop sleep and handle SIGTERM |
| Large surge on a full cluster | Surge Pods stay Pending and the rollout stalls | Check capacity or lower maxSurge |
| Pipeline ends at kubectl apply | Failed rollouts look like successful builds | Finish with kubectl rollout status |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does a rolling update work? | New ReplicaSet scales up, old scales down, gated by readiness |
| Explain maxSurge and maxUnavailable | Defaults 25%, rounding, both cannot be 0, example numbers |
| Why do deploys cause errors with a rolling update? | Missing readiness probe, no graceful shutdown, endpoint lag |
| RollingUpdate vs Recreate? | Overlap and no downtime versus kill all first |
| How do you know a rollout failed? | rollout status, ProgressDeadlineExceeded condition, pipeline exit code |

#### A weak answer and a strong one

> Kubernetes does rolling updates automatically, so there is no downtime when we deploy.

> A Deployment creates a new ReplicaSet for the new template and shifts replicas from the old one in batches, limited by maxSurge and maxUnavailable, both 25% by default. The old Pods go only when new ones are available, which depends on the readiness probe and minReadySeconds. For real zero downtime you also need graceful shutdown: a preStop sleep for endpoint propagation and an app that handles SIGTERM. We fixed 502s on every deploy by adding exactly those and setting maxUnavailable to 0.

The strong answer explains the mechanism, gives the defaults and names the two signals that make or break a rollout.

---

## 11. Try This Today

About 30 minutes on a free kind cluster or a browser playground such as Killercoda.

- **Create:** run `kubectl create deployment web --image=nginx:1.27 --replicas=4`.
- **Watch Pods swap:** in a second terminal run `kubectl get pods -l app=web -w`, then `kubectl set image deployment/web nginx=nginx:1.28`.
- **Change the pace:** edit the strategy to `maxSurge: 0` and `maxUnavailable: 1`, roll back to 1.27 with set image, and compare.
- **Break it:** set the image to `nginx:does-not-exist`, run `kubectl rollout status` and notice the old Pods keep serving.
- **Read history:** run `kubectl rollout history deployment/web` and count the revisions.

---

## 12. Key Takeaways

- A rolling update replaces Pods in batches by shifting replicas from the old ReplicaSet to a new one.
- Only changes to the Pod template start a rollout; scaling does not.
- maxSurge and maxUnavailable, both 25% by default, set the pace and the capacity dip.
- Readiness probes and minReadySeconds decide when a new Pod counts; graceful shutdown decides how old Pods leave.
- End every pipeline with kubectl rollout status so a stuck rollout fails loudly.
- Next up is **Rollback**, which shows how to return to a previous revision in seconds when a release goes wrong.
