# Recreate

*Kubernetes › Rolling Updates*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-recreate

Yuvan was the only platform engineer at a logistics startup in Chennai that handled deliveries for about 40 online sellers. One small service did a big job: `report-builder` created the shipping manifests and labels that the Sriperumbudur warehouse printed every evening. It ran as a single Pod on an Amazon EKS cluster, with a 50 GB EBS volume holding its template cache and half built PDF batches.

Releases were strange. Some went through in a minute. Others hung with the new Pod stuck in `ContainerCreating` until the pipeline failed with *exceeded its progress deadline*. One Thursday at 6:40 PM, right in the dispatch rush, a release hung for the third time. A teammate scaled the Deployment to zero and back to unstick it, the volume took ages to move, and the warehouse could not print labels for 47 minutes. Around 1,800 parcels missed the evening trucks, and the startup paid about ₹38,000 in late delivery penalties to sellers.

The cause was simple once Yuvan saw it. A default rolling update starts the new Pod before stopping the old one, but an EBS volume can be attached to only one node at a time. Whenever the scheduler picked a different node, the new Pod waited forever for a disk the old Pod still held. The service did not need cleverness. It needed the Recreate strategy.

![Map of this topic. A black header node named Recreate points to six parts. Stop all, then start, so two versions never run at once. The YAML, strategy type Recreate. How a rollout runs, scale to 0 and then up. When to choose it, for volumes, locks and schemas. The downtime gap, how to measure it and shrink it. And interview questions, what they really ask.](../images/kubernetes-recreate/1796029224866-662994561.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Recreate Strategy Is

> 💡 **In one line**
> 
> Recreate is a Deployment strategy that terminates every Pod of the old version, waits until they are all gone, and only then creates the Pods of the new version, so two versions never run at the same time during an update.

A Deployment has exactly two built in strategies, set in `spec.strategy.type`: `RollingUpdate`, the default, and `Recreate`. Rolling update swaps Pods in small batches so the app stays up. Recreate gives up that zero downtime on purpose and buys one guarantee in return: no overlap between old and new.

Why choose downtime? Because some apps break or corrupt data when two versions run together. For them, a planned one minute gap beats an unplanned 47 minutes.

---

## 2. How a Recreate Rollout Runs

A rollout starts when the Pod template changes, for example a new image tag. The Deployment controller then does the following, in this order.

![Recreate rollout in two rows. First row: the template changes with new image 2.9.0, highlighted in yellow. The old ReplicaSet is scaled down to 0. The controller waits until every old Pod is gone. Second row: zero Pods, the downtime gap, shown in grey. The new ReplicaSet is scaled up to the full replica count. Readiness passes and the Service sends traffic, shown as the black final outcome.](../images/kubernetes-recreate/1796029225996-895862485.png)

*Recreate never overlaps versions. The grey box is the price you pay for that.*

- **Scale down:** the old ReplicaSet goes straight to 0 replicas. Every old Pod gets SIGTERM and its grace period, just like any Pod deletion.
- **Wait:** the controller waits until the old Pods are actually removed, not merely marked Terminating. Only then does it move on.
- **Scale up:** the new ReplicaSet goes straight to the full replica count. There is no batching, so all new Pods start together.
- **Ready:** each new Pod joins the Service endpoints only when its readiness probe passes. Until the first one is ready, the Service has nothing to send traffic to.

The old ReplicaSet is kept at 0 replicas, up to `revisionHistoryLimit`, exactly as with rolling updates. So `kubectl rollout undo` still works. Note that a rollback is also a Recreate rollout, so it brings the same short gap.

---

## 3. Writing a Recreate Deployment

Here is the manifest Yuvan ended up with. The claim stays the same; only the strategy and a few timing fields changed.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: report-builder-cache
  namespace: dispatch
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: gp3
  resources:
    requests:
      storage: 50Gi
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: report-builder
  namespace: dispatch
spec:
  replicas: 1
  strategy:
    type: Recreate
  revisionHistoryLimit: 5
  progressDeadlineSeconds: 300
  selector:
    matchLabels:
      app: report-builder
  template:
    metadata:
      labels:
        app: report-builder
    spec:
      terminationGracePeriodSeconds: 30
      containers:
        - name: report-builder
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/report-builder:2.9.0
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
          volumeMounts:
            - name: cache
              mountPath: /var/lib/report-builder
      volumes:
        - name: cache
          persistentVolumeClaim:
            claimName: report-builder-cache
```

*report-builder.yaml: a ReadWriteOnce claim on gp3 and a Deployment that uses the Recreate strategy.*

- **strategy.type: Recreate:** the only line needed to switch strategy. There is nothing to tune, so Recreate takes no extra settings.
- **No rollingUpdate block:** `maxSurge` and `maxUnavailable` belong to rolling updates only. If you add them with Recreate, the API server rejects the object.
- **progressDeadlineSeconds: 300:** if the new Pods are not available within 5 minutes, the rollout is marked failed instead of hanging quietly. The default is 600.
- **terminationGracePeriodSeconds: 30:** how long the old Pod gets to finish work after SIGTERM. This time is part of your downtime, so keep it honest.
- **readinessProbe:** decides when the new Pod receives traffic. Without it, traffic arrives the moment the container starts.

If you add a `rollingUpdate` block by mistake, `kubectl apply` fails with this message:

```plaintext
The Deployment "report-builder" is invalid: spec.strategy.rollingUpdate: Forbidden: may not be specified when strategy `type` is 'Recreate'
```

The same error often appears when you switch an existing Deployment from RollingUpdate to Recreate, because the live object still holds the default `rollingUpdate` values. Clearing them in the same patch fixes it:

```bash
kubectl patch deployment report-builder -n dispatch \
  -p '{"spec":{"strategy":{"type":"Recreate","rollingUpdate":null}}}'
```

*Setting rollingUpdate to null removes the old values while the type changes.*

---

## 4. Watching a Recreate Rollout

Open two terminals. In the first, watch the Pods. In the second, roll out a new image and wait for it.

```bash
kubectl get pods -n dispatch -l app=report-builder -w
```

*Terminal 1: stream Pod changes as they happen.*

```bash
kubectl set image deployment/report-builder -n dispatch \
  report-builder=123456789012.dkr.ecr.ap-south-1.amazonaws.com/report-builder:2.9.1
kubectl rollout status deployment/report-builder -n dispatch --timeout=5m
```

*Terminal 2: change the image and block until the rollout finishes or times out.*

On an EKS 1.33 cluster the watch looks roughly like this; your names and timings will differ. Notice that the new Pod appears only after the old one has gone.

```plaintext
NAME                              READY   STATUS              RESTARTS   AGE
report-builder-6d9f7c5b8c-x2kqp   1/1     Running             0          3d4h
report-builder-6d9f7c5b8c-x2kqp   1/1     Terminating         0          3d4h
report-builder-6d9f7c5b8c-x2kqp   0/1     Terminating         0          3d4h
report-builder-7b4c8d9f6d-m8wzt   0/1     Pending             0          0s
report-builder-7b4c8d9f6d-m8wzt   0/1     ContainerCreating   0          0s
report-builder-7b4c8d9f6d-m8wzt   0/1     Running             0          29s
report-builder-7b4c8d9f6d-m8wzt   1/1     Running             0          41s
```

The second terminal prints:

```plaintext
deployment.apps/report-builder image updated
Waiting for deployment "report-builder" rollout to finish: 0 of 1 updated replicas are available...
deployment "report-builder" successfully rolled out
```

To confirm the strategy and see the order of events, describe the Deployment:

```bash
kubectl describe deployment report-builder -n dispatch
```

```plaintext
Name:               report-builder
Namespace:          dispatch
Replicas:           1 desired | 1 updated | 1 total | 1 available | 0 unavailable
StrategyType:       Recreate
MinReadySeconds:    0
...
Events:
  Type    Reason             Age   From                   Message
  ----    ------             ----  ----                   -------
  Normal  ScalingReplicaSet  96s   deployment-controller  Scaled down replica set report-builder-6d9f7c5b8c from 1 to 0
  Normal  ScalingReplicaSet  58s   deployment-controller  Scaled up replica set report-builder-7b4c8d9f6d from 0 to 1
```

The 38 seconds between the two events went on graceful shutdown and detaching the EBS volume. The new Pod then needed about 41 seconds to attach the disk, start and pass readiness. So the real downtime was a little over a minute per release, and that is the number you plan around.

---

## 5. Recreate Compared With RollingUpdate

|  | RollingUpdate | Recreate |
|---|---|---|
| Default? | Yes | No, you set it explicitly |
| Downtime | None when probes are right | Yes, from last old Pod gone to first new Pod ready |
| Old and new together | Yes, during the rollout | Never during an update |
| Extra capacity needed | Up to maxSurge extra Pods | None, Pod count never exceeds replicas |
| Tuning fields | maxSurge, maxUnavailable | None |
| RWO volume on one replica | Can hang with Multi-Attach errors | Works, disk moves after old Pod stops |
| Rollback with rollout undo | Gradual, no downtime | Another short gap |
| Typical fit | Stateless web APIs | Singletons, RWO disks, breaking schema changes |

Recreate also helps on a full cluster: a GPU node that fits one model server cannot run a surge Pod, so Recreate frees the GPU first.

---

## 6. When Recreate Is the Right Choice

Ask one question first: can version 1 and version 2 run together without harm? If not, decide whether a short planned gap is acceptable.

![Decision flow from top to bottom. A yellow question node asks: can v1 and v2 run side by side safely? If yes, use RollingUpdate, the zero downtime default. If no, ask why not: a volume, a lock, a schema or a licence. Then a second yellow question asks: is a short gap OK, during a window or at low traffic? If yes, the black outcome is Recreate, stop all and then start. If no, fix the app first or use a blue green switch.](../images/kubernetes-recreate/1796029226926-580917816.png)

*Recreate is the answer only when overlap is unsafe and a short gap is acceptable.*

| Situation | Why overlap hurts | Recreate helps because |
|---|---|---|
| One replica with a ReadWriteOnce EBS or Azure Disk volume | New Pod on another node gets a Multi-Attach error | The disk is released before the new Pod needs it |
| A breaking database migration | Old Pods crash or write bad rows against the new schema | No old code is running when the schema changes |
| A singleton worker or scheduler | Two copies pick the same jobs and send duplicate SMS or payments | Only one version processes work at any time |
| Per instance licence limits | Vendor licence server refuses the second instance | Instance count never goes above the limit |
| Dev and test environments | Nobody cares about a minute of downtime | Simpler, faster, needs no spare capacity |

> **Note**
> 
> Recreate guarantees no overlap only during an update. If a node dies or someone deletes a Pod, the ReplicaSet creates a replacement right away, and for a short time the old Pod may still be terminating. If your app needs strict "at most one" at all times, use a StatefulSet with one replica, a ReadWriteOncePod volume (stable since Kubernetes 1.29 for CSI drivers) or a leader election lock in the app.

---

## 7. Yuvan's Release, Done Properly

With the cause clear, Yuvan changed the release process, not just one line of YAML.

1. **Switch strategy:** patch `report-builder` to Recreate with `rollingUpdate: null`, then commit the same change to the Git manifest.
2. **Measure the gap:** run three releases on staging with `kubectl get pods -w` and note the time from Terminating to 1/1 Ready. It came to 70 to 80 seconds.
3. **Shrink it:** confirm that a PDF batch always finishes well inside the 30 second grace period, slim the image from 1.1 GB to 240 MB so pulls are quick, and set a readiness probe that passes as soon as the template cache loads.
4. **Pick the window:** releases go out at 11:30 PM, after the warehouse closes at 11 PM, through a pipeline job that refuses to run between 5 PM and 10 PM.
5. **Fail loudly:** `progressDeadlineSeconds: 300` and `kubectl rollout status --timeout=5m` make a stuck rollout fail the pipeline in 5 minutes instead of 10.
6. **Plan the rollback:** `kubectl rollout undo deployment/report-builder -n dispatch` is in the runbook, with a note that it brings another short gap.

> 💡 **What changed**
> 
> The same Pod, the same disk and the same cluster. Yuvan stopped asking Kubernetes to overlap two versions that could not share a disk, and turned an unpredictable outage into a predictable 75 second gap at a time when nobody was printing labels. Six weeks and eleven releases later, there had not been a single stuck rollout.

---

## 8. Common Myths

**✅ Pros**

- Reality: Recreate is a deliberate tool for apps that cannot run two versions at once.
- Reality: the gap is usually a minute or less, and you can measure it on staging before production.
- Reality: rollout history and rollout undo work exactly as with rolling updates.
- Reality: Recreate controls only updates; node failures and manual deletes can still overlap briefly.

**❌ Cons**

- Myth: Recreate is an outdated strategy nobody should use in production.
- Myth: Recreate means long outages of many minutes on every release.
- Myth: you cannot roll back a Deployment that uses Recreate.
- Myth: Recreate guarantees only one Pod ever exists, even during failures.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving maxSurge and maxUnavailable in the manifest | The API rejects the Deployment as Forbidden | Remove the rollingUpdate block or patch it to null |
| Using Recreate for a busy public API | Every deploy drops all traffic for a minute | Fix version compatibility and use rolling update |
| No readiness probe | Traffic hits the new Pod before the app is ready, so the gap looks longer | Add a readiness probe on a real health endpoint |
| Huge grace period like 300 seconds | Downtime stretches by up to five minutes | Set it to what shutdown really needs |
| Deploying in peak hours | Users and staff see the gap | Use a release window or check traffic first |
| Assuming no overlap ever | A node failure starts a second copy of a singleton | Add leader election or ReadWriteOncePod |

---

## 10. Interview Questions on This Topic

Recreate usually comes up right after rolling updates, often as "when would you not use the default?"

| Question | What a strong answer includes |
|---|---|
| What does Recreate do? | Old ReplicaSet to 0, wait for removal, new ReplicaSet to full count, no overlap |
| When would you choose it? | RWO volume with one replica, breaking schema change, singleton worker, licence limits, no spare capacity |
| What does it cost? | A downtime gap from last old Pod gone to first new Pod ready, plus the same gap on rollback |
| Why does a rolling update hang with an EBS volume? | RWO disk attaches to one node; surge Pod on another node gets Multi-Attach error |
| Does Recreate guarantee a single Pod always? | No, only during updates; use StatefulSet, ReadWriteOncePod or leader election for strict cases |

#### A weak answer and a strong one

> Recreate deletes the old Pods and creates new ones. It causes downtime so we do not use it.

> Recreate scales the old ReplicaSet to zero, waits until those Pods are fully gone, then scales the new one up, so versions never overlap. It costs a short gap, so I use it only when overlap is unsafe. In my last role a single replica service with an EBS volume kept hanging with Multi-Attach errors under rolling updates. Switching to Recreate and releasing after warehouse hours gave a predictable 75 second gap and no more stuck rollouts.

---

## 11. Try This Today

You can see the gap with your own eyes in about 15 minutes on a free local cluster.

- **Create a cluster:** install kind and run `kind create cluster --name lab`, or use minikube.
- **Deploy:** `kubectl create deployment web --image=nginx:1.27 --replicas=3`, then `kubectl patch deployment web -p '{"spec":{"strategy":{"type":"Recreate","rollingUpdate":null}}}'`.
- **Watch:** in one terminal run `kubectl get pods -l app=web -w`.
- **Update:** in another run `kubectl set image deployment/web nginx=nginx:1.28` and note that all three old Pods terminate before any new Pod appears.
- **Compare:** patch the strategy back to RollingUpdate, update to `nginx:1.29`, and see the old and new Pods overlap. Write down the gap you measured for Recreate.

---

## 12. Key Takeaways

- Recreate stops every old Pod, waits until they are gone, then starts all the new Pods.
- It trades a short, predictable downtime gap for a guarantee that versions never overlap during an update.
- Use it for ReadWriteOnce volumes on one replica, breaking schema changes, singleton workers and tight capacity.
- It takes no tuning fields; remove or null the rollingUpdate block when you switch.
- Measure the gap, shrink it with honest grace periods and readiness probes, and release in a quiet window.
- Next up is **Blue-Green Deployment (Concept)**, which keeps a full second copy of the app ready so you can switch versions without any gap at all.
