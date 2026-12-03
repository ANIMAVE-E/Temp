# Recreate deployment

*OpenShift › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-recreate-deployment

Diya is a platform engineer at a health tech company in Pune that sells a hospital reporting product. One of its services, `report-engine`, runs on a Red Hat OpenShift Service on AWS cluster in Mumbai. It builds PDF reports for about 2,000 hospital staff and keeps its working files on a 50 GiB EBS volume. There is one replica, because the app keeps a lock file and must never have two copies writing to the same folder.

On a Tuesday evening Diya shipped version 2.8.0 with `oc set image`. The rollout did not finish. The new pod landed on a different worker node and sat in `ContainerCreating` for 22 minutes with a `Multi-Attach` error, because the old pod was still holding the volume. The old version kept serving, so nobody noticed at first, but the release was stuck, the pipeline timed out, and two other teams waited behind it.

The fix was not a bigger node or a new storage class. It was one line in the Deployment: `strategy: type: Recreate`. This lesson explains what that line does, why it fixed Diya's problem, and when it is the wrong choice.

![Map of this topic. A black header node, Recreate deployment, points to six parts. What Recreate does, old pods out then new. When to choose it, RWO volumes and single writers. The YAML, strategy type Recreate. Watching a rollout, pods, events and status. Downtime math, grace period, image pull and readiness. Interview questions, what they really ask.](../images/openshift-recreate-deployment/1796026386868-934452753.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Recreate Deployment Is

> 💡 **In one line**
> 
> Recreate is a Deployment strategy where OpenShift stops every pod of the old version first and only then starts pods of the new version, so the two versions never run together and the app is down for a short window in between.

A Kubernetes **Deployment**, which is the standard workload type on OpenShift 4, supports exactly two built in strategies in `spec.strategy.type`: `RollingUpdate` (the default) and `Recreate`. Rolling replaces pods a few at a time, so old and new overlap. Recreate does the opposite. It is an all at once switch.

Older OpenShift clusters also had **DeploymentConfig** objects with their own Recreate strategy and lifecycle hooks. DeploymentConfig has been deprecated since OpenShift 4.14, so new work should use a plain Deployment. Everything in this lesson uses `apps/v1` Deployments.

> Rolling asks: can I swap pods without anyone noticing? Recreate asks: can I make sure two versions never touch the same thing?

---

## 2. How the Controller Runs a Recreate Rollout

When the pod template changes, for example a new image tag, the Deployment controller creates a new ReplicaSet for the new template. With Recreate, it then works in a strict order.

![Recreate rollout in two rows. Top row: a new image is set, which changes the pod template. The old ReplicaSet is scaled down to 0. The controller waits until every old pod is gone, highlighted in yellow. Bottom row: the new ReplicaSet is scaled up to the desired replicas. The readiness probe passes on the new pods. The route sends traffic to the new version, shown in black.](../images/openshift-recreate-deployment/1796026387783-342382825.png)

*Nothing new starts until the last old pod has fully terminated.*

1. **Scale down:** the old ReplicaSet goes to 0 replicas and every old pod gets a SIGTERM.
2. **Wait:** the controller waits until all old pods have actually terminated, not just started terminating.
3. **Scale up:** the new ReplicaSet goes to the full replica count in one step.
4. **Become ready:** the Service only adds new pods to its endpoints once their readiness probe passes, and the Route follows the Service.

During steps 1 to 4 the Service has no ready endpoints. The OpenShift router answers requests on that Route with its default *Application is not available* page and an HTTP 503. That is the downtime you are choosing.

> **Note**
> 
> The Kubernetes guarantee is specific: on a rollout, all old pods are terminated before new ones are created. If you delete a pod by hand, the ReplicaSet replaces it straight away, which is normal ReplicaSet behaviour and has nothing to do with the strategy.

---

## 3. When Recreate Is the Right Choice

| Situation | Why rolling fails | Why Recreate works |
|---|---|---|
| ReadWriteOnce volume such as EBS gp3 | New pod on another node cannot attach the volume | Old pod releases the volume before the new one starts |
| App that must be a single writer | Two copies write the same files or queue | Only one version is ever running |
| Breaking database schema change | Old pods crash or corrupt data on the new schema | Old code is gone before the new schema is used |
| Licence or port bound to one instance | Second copy fails to start or gets blocked | The single slot is free when the new pod starts |
| Dev and test namespaces | Extra surge pods waste quota | No extra pods, simpler and cheaper |

Notice the pattern. Recreate is about *exclusive* resources and *incompatible* versions. If neither applies, RollingUpdate is almost always better because users never see a 503.

![Decision flow. First yellow question: can old and new run at the same time? If no, use Recreate and plan a short outage, shown in black. If yes, a second yellow question: is there a shared ReadWriteOnce volume or a single writer? If yes, use Recreate. If no, use RollingUpdate, the default with no outage.](../images/openshift-recreate-deployment/1796026388621-41859948.png)

*Two quick questions decide the strategy for most services.*

---

## 4. The Deployment YAML

This is the manifest Diya ended up with. The important part is only three lines long, but the rest matters for how short the outage is.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: report-engine
  namespace: reports
  labels:
    app: report-engine
spec:
  replicas: 1
  revisionHistoryLimit: 5
  strategy:
    type: Recreate
  selector:
    matchLabels:
      app: report-engine
  template:
    metadata:
      labels:
        app: report-engine
    spec:
      terminationGracePeriodSeconds: 30
      containers:
        - name: report-engine
          image: quay.io/acme-health/report-engine:2.8.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz/ready
              port: 8080
            initialDelaySeconds: 5
            periodSeconds: 5
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 1Gi
          volumeMounts:
            - name: work
              mountPath: /var/lib/report-engine
      volumes:
        - name: work
          persistentVolumeClaim:
            claimName: report-engine-work
```

*A Deployment using Recreate with a ReadWriteOnce volume, a readiness probe and a 30 second grace period.*

- **strategy.type: Recreate:** the whole switch. There is no `recreateParams` block on a Deployment, and `maxSurge` or `maxUnavailable` do not apply.
- **terminationGracePeriodSeconds:** how long the old pod gets to finish work after SIGTERM. A longer grace period means a longer outage.
- **readinessProbe:** decides the moment traffic returns. Without one, the Route may send requests to a pod that is still loading.
- **persistentVolumeClaim:** the RWO claim that made rolling impossible. Its YAML is below.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: report-engine-work
  namespace: reports
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: gp3-csi
  resources:
    requests:
      storage: 50Gi
```

*gp3-csi is the default EBS storage class on OpenShift clusters running on AWS.*

---

## 5. Switching an Existing Deployment to Recreate

Most Deployments start life with the default RollingUpdate, so you usually switch an existing one. First check what it uses now.

```bash
oc get deployment report-engine -n reports -o jsonpath='{.spec.strategy}{"\n"}'
```

```plaintext
{"rollingUpdate":{"maxSurge":"25%","maxUnavailable":"25%"},"type":"RollingUpdate"}
```

A simple merge patch that only changes `type` fails, because the API server keeps the old `rollingUpdate` block and rejects the mix. This is the error you get:

```plaintext
The Deployment "report-engine" is invalid: spec.strategy.rollingUpdate: Forbidden: may not be specified when strategy `type` is 'Recreate'
```

Replace the whole `strategy` object instead with a JSON patch:

```bash
oc patch deployment/report-engine -n reports --type=json \
  -p '[{"op":"replace","path":"/spec/strategy","value":{"type":"Recreate"}}]'
```

*Replacing the full strategy object drops the old rollingUpdate settings in one step.*

```plaintext
deployment.apps/report-engine patched
```

Changing the strategy alone does not start a rollout, because the pod template did not change. The new strategy is used the next time the template changes. In a GitOps setup, change the YAML in Git instead, otherwise Argo CD puts the old value back on its next sync.

---

## 6. Watching a Recreate Rollout

Now Diya ships the release. These outputs are from the same OpenShift 4.18 cluster on AWS; your names and timings will differ.

```bash
oc set image deployment/report-engine -n reports \
  report-engine=quay.io/acme-health/report-engine:2.8.0
oc rollout status deployment/report-engine -n reports --timeout=5m
```

```plaintext
deployment.apps/report-engine image updated
Waiting for deployment "report-engine" rollout to finish: 0 of 1 updated replicas are available...
deployment "report-engine" successfully rolled out
```

In a second terminal, watching the pods shows the strict order. The old pod is fully gone before the new one even appears.

```bash
oc get pods -n reports -l app=report-engine -w
```

```plaintext
NAME                             READY   STATUS              RESTARTS   AGE
report-engine-7c9d8f6b5d-x2kqp   1/1     Running             0          6d
report-engine-7c9d8f6b5d-x2kqp   1/1     Terminating         0          6d
report-engine-7c9d8f6b5d-x2kqp   0/1     Completed           0          6d
report-engine-5f7b9c4d8e-m8wzt   0/1     Pending             0          0s
report-engine-5f7b9c4d8e-m8wzt   0/1     ContainerCreating   0          1s
report-engine-5f7b9c4d8e-m8wzt   0/1     Running             0          9s
report-engine-5f7b9c4d8e-m8wzt   1/1     Running             0          16s
```

The Deployment events tell the same story in two lines:

```bash
oc describe deployment report-engine -n reports | sed -n '/^Events:/,$p'
```

```plaintext
Events:
  Type    Reason             Age   From                   Message
  ----    ------             ----  ----                   -------
  Normal  ScalingReplicaSet  2m    deployment-controller  Scaled down replica set report-engine-7c9d8f6b5d to 0 from 1
  Normal  ScalingReplicaSet  98s   deployment-controller  Scaled up replica set report-engine-5f7b9c4d8e to 1
```

Compare that with the stuck rolling update from the story. There, `oc rollout status` kept printing *1 old replicas are pending termination* while the new pod waited on a volume the old pod would never release.

---

## 7. Doing the Downtime Math

Recreate always costs an outage, so measure it and make it small. The window is roughly the sum of four parts.

| Part of the outage | Diya's number | How to shrink it |
|---|---|---|
| Old pod shutting down after SIGTERM | 6 seconds | Handle SIGTERM and exit fast; keep the grace period honest |
| Volume detach and attach on a new node | about 20 seconds | Accept it, or keep the pod on the same node with affinity |
| Image pull on the new node | 8 seconds | Smaller images, pinned tags, a registry close to the cluster |
| App start until readiness passes | 15 seconds | Fast startup and a readiness probe that checks real dependencies |

For `report-engine` the total was about 50 seconds. Diya ran releases at 11 PM, when report traffic is close to zero, and posted the window in the hospital support channel a day ahead.

> 💡 **What changed**
> 
> The service, the volume and the cluster stayed the same. Diya simply stopped asking Kubernetes to run two copies of an app that was built to run as one. A planned 50 second outage replaced a 22 minute stuck rollout.

---

## 8. Common Myths

**✅ Pros**

- Reality: Recreate is a deliberate choice for apps that cannot run two versions at once.
- Reality: the outage is usually under a minute when the app starts fast and probes are right.
- Reality: rollbacks with oc rollout undo also use Recreate, so they cause the same short outage.
- Reality: Recreate works on plain Deployments; DeploymentConfig is not needed and is deprecated.

**❌ Cons**

- Myth: Recreate is an outdated strategy nobody should use any more.
- Myth: Recreate means many minutes of downtime on every release.
- Myth: a rollback skips the strategy and is instant.
- Myth: you need a DeploymentConfig to get the Recreate strategy on OpenShift.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Merge patching only the type field | API rejects it because rollingUpdate is still set | Replace the whole strategy object with a JSON patch |
| Using Recreate on a busy public API | Every release shows customers a 503 page | Use RollingUpdate, or blue green for big changes |
| No readiness probe | Traffic hits the pod before it can serve | Add a readiness probe on a real health endpoint |
| Huge terminationGracePeriodSeconds | Outage grows to minutes on every release | Exit quickly on SIGTERM and use a realistic grace period |
| Patching the cluster while Git says otherwise | Argo CD reverts the strategy on next sync | Change the strategy in the Git manifest |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does the Recreate strategy do? | Old ReplicaSet to 0, wait for every old pod to terminate, then scale up the new one |
| When would you pick Recreate over rolling? | RWO volumes, single writer apps, incompatible schema changes |
| Why can a rolling update hang with an EBS volume? | New pod on another node gets a Multi Attach error while the old pod holds the volume |
| What do users see during the gap? | Service has no ready endpoints, so the router returns a 503 |
| How do you reduce Recreate downtime? | Fast shutdown, small images, quick startup, good readiness probe, quiet release window |

#### A weak answer and a strong one

> Recreate deletes the old pods and creates new ones. It is used when you do not care about downtime.

> Recreate scales the old ReplicaSet to zero, waits until every old pod has terminated, then scales up the new ReplicaSet, so two versions never overlap. I use it for apps with a ReadWriteOnce volume or a single writer. On one service a rolling update hung for 22 minutes on a Multi Attach error; switching to Recreate turned that into a planned 50 second window at night.

The strong answer explains the exact order, gives the real reasons to choose it, and backs it with an incident and numbers.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or OpenShift Local on your laptop. Plan on 20 minutes.

1. Create a Deployment with `oc create deployment web --image=quay.io/openshift/origin-hello-openshift --replicas=3`.
2. Switch it to Recreate with the JSON patch from Section 5.
3. Open a second terminal and run `oc get pods -l app=web -w`.
4. Trigger a rollout with `oc rollout restart deployment/web` and watch all three pods terminate before any new pod appears.
5. Run `oc describe deployment web` and find the two ScalingReplicaSet events.
6. Switch back to `RollingUpdate`, restart again, and compare how the pods overlap.

---

## 12. Key Takeaways

- Recreate stops every old pod before any new pod starts, so two versions never run together.
- It is the right choice for ReadWriteOnce volumes, single writer apps and breaking schema changes.
- The price is a short outage where the router returns 503, so measure it and keep it small.
- Switch strategies by replacing the whole strategy object, and keep Git as the source of truth.
- Next up is **Blue-green deployment**, which runs the new version beside the old one and switches traffic in one step, with no outage and an instant way back.
