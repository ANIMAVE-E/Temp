# ReplicationControllers

*OpenShift › Pods & Workloads*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-replicationcontrollers

Viraj joined the platform team of a logistics company in Chennai that moves parcels for about 300 online sellers. One of the first tickets was simple on paper: a rounding bug in GST e invoices had been fixed in version 2.3.2 of the `invoice-pdf` service, so please deploy it. The service ran on OpenShift with 3 pods, managed by a ReplicationController that somebody had created back in 2019 and that had survived two cluster upgrades.

Viraj ran `oc set image rc/invoice-pdf invoice-pdf=quay.io/acme-logistics/invoice-pdf:2.3.2`. The terminal said *image updated*, the ticket was closed, and everyone went home. Two days later the finance team found 1,900 more invoices with the wrong rounding. All 3 pods were still running 2.3.1. Nothing had restarted, because a ReplicationController does not roll out anything. It only keeps a count. That afternoon taught Viraj exactly what this object does, what it does not do, and why OpenShift teams now move away from it.

![Map of this topic. A black header node named ReplicationControllers points to six parts. What an RC is, keep N pods running. The control loop, count, compare, fix. RCs in OpenShift, DeploymentConfig history. RC vs ReplicaSet, selectors and rollouts. Viraj's migration, RC to Deployment. And interview questions, what they really ask.](../images/openshift-replicationcontrollers/1796026685978-719986554.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a ReplicationController Is

> 💡 **In one line**
> 
> A ReplicationController, or RC, is the original Kubernetes object that keeps a fixed number of identical pods running at all times, creating pods when some die and deleting pods when there are too many.

The RC was one of the very first workload objects in Kubernetes, and it still lives in the core `v1` API. You give it three things: how many **replicas** you want, a **selector** that says which pods belong to it, and a **pod template** used to create new pods.

Today the Kubernetes documentation recommends a **Deployment** that manages a **ReplicaSet** instead. Yet RCs still matter for a DevOps engineer on OpenShift. Older clusters are full of them, every DeploymentConfig rollout created one, and interviewers like to ask how the old and new objects differ.

> An RC answers one question only: are there exactly N pods with these labels? It never asks which version they run.

---

## 2. The Control Loop: Count, Compare, Fix

Like every Kubernetes controller, the RC controller runs a reconciliation loop on the control plane. It watches pods and RCs, and whenever something changes it compares the real world with the desired state.

![Control loop from top to bottom. A black node holds the desired state, replicas 3 with label app=invoice-pdf. A yellow node shows the RC controller counting pods that match the selector. A white node compares the count with replicas. Three branches follow: if fewer, create pods from the template. If equal, do nothing and check again on the next change. If more, delete extra pods down to 3.](../images/openshift-replicationcontrollers/1796026688615-984724377.png)

*The RC only counts pods. It never compares their image or version.*

This is why an RC gives you self healing. If a node dies and takes one pod with it, the count drops to 2 and the controller creates a new pod on a healthy node within seconds. It is also why changing the template does nothing to existing pods: the count is still 3, so there is nothing to fix.

> **Note**
> 
> A stray pod with the same labels and no owner can be adopted by the RC. If you start a debug pod labelled app=invoice-pdf, the RC may count it and delete one of your real pods to get back to 3. Give debug pods different labels.

---

## 3. Writing an RC in YAML

This is the RC Viraj inherited, cleaned up. It still applies on a current OpenShift 4 cluster.

```yaml
apiVersion: v1
kind: ReplicationController
metadata:
  name: invoice-pdf
  namespace: billing
spec:
  replicas: 3
  selector:
    app: invoice-pdf
  template:
    metadata:
      labels:
        app: invoice-pdf
    spec:
      containers:
        - name: invoice-pdf
          image: quay.io/acme-logistics/invoice-pdf:2.3.1
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
          resources:
            requests:
              cpu: 200m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*invoice-pdf-rc.yaml*

- **apiVersion: v1:** RCs are in the core API group, not `apps/v1` like ReplicaSets and Deployments.
- **selector:** a plain map of labels. Only equality matching is possible: `app = invoice-pdf`.
- **template labels:** must match the selector, or the API rejects the RC.
- **No strategy field:** there is nothing like `RollingUpdate`. That is the gap that bit Viraj.

---

## 4. Everyday oc Commands for RCs

```bash
oc apply -f invoice-pdf-rc.yaml
oc get rc
oc get pods -l app=invoice-pdf
```

*Create the RC, list it, then list the pods it owns.*

On an OpenShift 4.18 cluster the output looks like this; names and ages will differ.

```plaintext
replicationcontroller/invoice-pdf created
NAME          DESIRED   CURRENT   READY   AGE
invoice-pdf   3         3         3       41s
NAME                READY   STATUS    RESTARTS   AGE
invoice-pdf-7xk2p   1/1     Running   0          41s
invoice-pdf-bq9wd   1/1     Running   0          41s
invoice-pdf-tz4ml   1/1     Running   0          41s
```

#### Scale and watch self healing

```bash
oc scale rc invoice-pdf --replicas=5
oc delete pod invoice-pdf-7xk2p
oc describe rc invoice-pdf | tail -5
```

```plaintext
  Type    Reason            Age   From                    Message
  ----    ------            ----  ----                    -------
  Normal  SuccessfulCreate  52s   replication-controller  Created pod: invoice-pdf-r8nvc
  Normal  SuccessfulCreate  52s   replication-controller  Created pod: invoice-pdf-hm2xs
  Normal  SuccessfulCreate  9s    replication-controller  Created pod: invoice-pdf-w5c6j
```

Two pods came from the scale up, and the third replaced the one Viraj deleted. Notice that the RC did not care which pod was gone or why. It saw 4 where it wanted 5 and fixed the count. The same loop handles a crashed node, an evicted pod or a pod killed for using too much memory.

#### Check which image each pod really runs

```bash
oc get pods -l app=invoice-pdf -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.spec.containers[0].image}{"\n"}{end}'
```

*This one line would have caught Viraj's problem in seconds.*

```plaintext
invoice-pdf-bq9wd	quay.io/acme-logistics/invoice-pdf:2.3.1
invoice-pdf-tz4ml	quay.io/acme-logistics/invoice-pdf:2.3.1
invoice-pdf-w5c6j	quay.io/acme-logistics/invoice-pdf:2.3.2
```

Only the newest pod, created after the template change, runs 2.3.2. The old `kubectl rolling-update` command that once handled RC rollouts from the client side was removed in kubectl 1.18, so no built in command rolls an RC for you today.

---

## 5. RCs in OpenShift: The DeploymentConfig Story

OpenShift has a special history with RCs. Its own **DeploymentConfig** object, used heavily in OpenShift 3, created a new RC for every rollout: `orders-api-1`, `orders-api-2` and so on, each with an annotation pointing back to its DeploymentConfig. The DeploymentConfig did the rolling, and each RC held one version.

![Two columns compared. Left column, the older OpenShift path: a grey DeploymentConfig node, deprecated since 4.14, points to a ReplicationController named orders-api-7, which points to pods such as orders-api-7-x2k9p. Right column, the recommended path: a yellow Deployment node, recommended today, points to a ReplicaSet named orders-api-6d9f7c8b5, which points to pods such as orders-api-6d9f7c8b5-q7m4t, shown in black as the outcome.](../images/openshift-replicationcontrollers/1796026693252-528083415.png)

*DeploymentConfigs drive ReplicationControllers. Deployments drive ReplicaSets.*

Since OpenShift 4.14, Red Hat has deprecated DeploymentConfig objects. They still work, but they get no new features, and new apps should use Deployments. So when you run `oc get rc` on an older project and see a long list of numbered RCs with 0 replicas, you are looking at DeploymentConfig history, not abandoned apps. Delete the DeploymentConfig, never its RCs one by one.

---

## 6. ReplicationController vs ReplicaSet vs Deployment

|  | ReplicationController | ReplicaSet | Deployment |
|---|---|---|---|
| API | v1 (core) | apps/v1 | apps/v1 |
| Selector | Equality only, a plain map | matchLabels and matchExpressions | Same as ReplicaSet |
| Rolling updates | None built in | None on its own | RollingUpdate or Recreate |
| Rollback | Manual | Manual | oc rollout undo |
| Created by | You, or a DeploymentConfig | Usually a Deployment | You |
| Status today | Legacy, still supported | Current, rarely made by hand | Recommended default |

A quick way to remember it: the RC and the ReplicaSet are counters, and the Deployment is the release manager that tells the counters what to count. A ReplicaSet is the direct successor of the RC. Its selector can say things like `tier in (web, api)` or `env notin (test)`, which RCs cannot express. A Deployment sits on top, creates a new ReplicaSet for each template change and shifts pods across step by step.

---

## 7. Viraj's Migration, Step by Step

Fixing the invoices needed two things: get 2.3.2 running now, and make sure the next release cannot repeat this. Viraj moved the service to a Deployment without downtime.

1. **Write a Deployment** with labels `app: invoice-pdf` and `managed-by: deployment`, image 2.3.2 and a RollingUpdate strategy.
2. **Apply it next to the RC.** The Service selects only `app: invoice-pdf`, so it sends traffic to old and new pods. The RC ignores the new pods because they already have an owner.
3. **Wait for readiness:** `oc rollout status deployment/invoice-pdf` until all 3 new pods are ready.
4. **Drain the RC:** `oc scale rc invoice-pdf --replicas=0`, so only 2.3.2 pods serve traffic.
5. **Delete the RC:** `oc delete rc invoice-pdf` once the logs look clean.
6. **Reprocess:** the finance team regenerated the 1,900 affected invoices with the fixed version.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: invoice-pdf
  namespace: billing
spec:
  replicas: 3
  revisionHistoryLimit: 5
  selector:
    matchLabels:
      app: invoice-pdf
      managed-by: deployment
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 0
      maxSurge: 1
  template:
    metadata:
      labels:
        app: invoice-pdf
        managed-by: deployment
    spec:
      containers:
        - name: invoice-pdf
          image: quay.io/acme-logistics/invoice-pdf:2.3.2
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
          resources:
            requests:
              cpu: 200m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*invoice-pdf-deployment.yaml*

The next release, 2.3.3, went out with one `oc set image deployment/invoice-pdf` command. Pods rolled one at a time, and the whole change took under three minutes with zero failed requests.

> 💡 **What changed**
> 
> Viraj stopped expecting a counting object to do a release manager's job. An RC keeps pods alive. A Deployment keeps pods alive and moves them safely from one version to the next.

---

## 8. Common Myths

**✅ Pros**

- Reality: changing an RC template only affects pods created after the change.
- Reality: RCs still work in OpenShift 4; they are legacy, not removed.
- Reality: numbered RCs with 0 replicas are usually DeploymentConfig history.
- Reality: a ReplicaSet adds set based selectors; rollouts come from the Deployment above it.

**❌ Cons**

- Myth: oc set image on an RC restarts all its pods with the new image.
- Myth: ReplicationControllers were removed from Kubernetes and OpenShift.
- Myth: old RCs with 0 replicas are junk you should delete one by one.
- Myth: a ReplicaSet on its own gives you rolling updates.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Updating the RC image and walking away | Old pods keep serving the old version | Use a Deployment, or replace pods and verify images |
| Debug pod with the app's labels | RC may count it and delete a real pod | Use different labels for test pods |
| Deleting DeploymentConfig RCs by hand | Rollback history breaks | Delete or migrate the DeploymentConfig itself |
| Two RCs with overlapping selectors | Ownership confusion and surprise deletes | Keep selectors unique per workload |
| Writing new apps as RCs | No rollouts, no rollback | Start with a Deployment |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does a ReplicationController do? | Keeps N matching pods running through a reconcile loop |
| RC vs ReplicaSet? | Core v1 vs apps/v1, equality vs set based selectors |
| Why don't pods update after changing the RC image? | RC only counts pods; template changes affect new pods only |
| How did DeploymentConfigs use RCs? | One RC per rollout, deprecated since OpenShift 4.14 |
| How would you migrate an RC app safely? | Deployment alongside, wait for ready, scale RC to 0, delete |

#### A weak answer and a strong one

> A ReplicationController makes sure pods are running. It is the old version of ReplicaSet.

> An RC is the original core v1 controller that keeps a set number of pods matching an equality selector. It has no rollout logic, so a template change only reaches new pods. ReplicaSets added set based selectors and Deployments added rolling updates and rollback. On OpenShift, DeploymentConfigs created one RC per rollout, and they are deprecated since 4.14. I once moved an RC managed invoice service to a Deployment with no downtime by running both, then scaling the RC to zero.

The strong answer covers the control loop, the missing rollout, the OpenShift angle and a real migration.

---

## 11. Try This Today

About 20 minutes on the free Developer Sandbox for Red Hat OpenShift or OpenShift Local.

- **Create:** save the RC YAML above with image `registry.access.redhat.com/ubi9/httpd-24` and port 8080, remove the readinessProbe, then `oc apply -f` it.
- **Self heal:** delete one pod and run `oc get pods -w` to watch a replacement appear.
- **See the gap:** run `oc set image rc/invoice-pdf` to a new tag and print each pod's image with the jsonpath command.
- **Migrate:** apply a Deployment alongside, scale the RC to 0 and delete it.

---

## 12. Key Takeaways

- A ReplicationController keeps a fixed number of pods with matching labels running, and nothing more.
- It has no rollout logic; template changes only reach pods created later.
- ReplicaSets add set based selectors, and Deployments add rolling updates and rollback.
- In OpenShift, DeploymentConfigs created one RC per rollout and are deprecated since 4.14.
- Migrate RC apps by running a Deployment alongside, then scaling the RC to zero.
- Next up is **Horizontal Pod Autoscaler**, which changes the replica count for you based on CPU, memory or custom metrics.
