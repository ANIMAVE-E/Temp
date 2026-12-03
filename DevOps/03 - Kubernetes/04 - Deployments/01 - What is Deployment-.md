# What is Deployment?

*Kubernetes › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-what-is-deployment

Harsh had moved from backend work into DevOps at a logistics startup in Gurugram. The rider tracking API ran on an Amazon EKS cluster as three Pods, created one by one from `pod-1.yaml`, `pod-2.yaml` and `pod-3.yaml`. It worked, mostly. Every release meant deleting the Pods and applying new files, and the tracking page went blank for about four minutes each time, twice a week.

Then, at 2:40 AM on a Tuesday, AWS reclaimed one of the cluster's Spot nodes with its usual two minute warning. Two of the three Pods were on that node. They were gone, and nothing in the cluster tried to bring them back. The last Pod survived the night, but when the 7 AM rush hit, it maxed out its CPU and requests started timing out. For 47 minutes, around 22,000 delivery riders could not update their location until Harsh woke up and reapplied the YAML files by hand. The missing piece was not more Pods. It was something to look after them: a **Deployment**.

![Map of this topic. A black header node reads What is Deployment? and points to a dashed box with six parts. Desired state, declare it, then Kubernetes keeps it. Why not bare Pods, nobody revives them. Three layers, from Deployment to Pods. Everyday commands, scale, set image and undo. Deployments at work, Harsh's Spot night. And interview questions, what they really ask.](../images/kubernetes-what-is-deployment/1796028545080-878181244.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Deployment Actually Is

> 💡 **In one line**
> 
> A Deployment is a Kubernetes object that declares how many copies of a Pod should run and which version they should run, and its controller keeps the cluster matching that declaration, replacing lost Pods and rolling out new versions step by step.

You do not tell a Deployment *what to do*. You tell it *what you want*: three replicas of this image with these settings. The Deployment controller, running inside kube-controller-manager, then keeps comparing what you asked for with what actually exists and fixes any difference. That idea is called **desired state**, and it runs through almost everything in Kubernetes.

Deployments are the standard way to run stateless applications: web servers, APIs, workers that keep no data on local disk. Most of the workloads you will run in your career will be Deployments.

---

## 2. Why Bare Pods Are Not Enough

Here is one of the Pods Harsh used to run. Nothing is wrong with the YAML itself.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: tracking-api-1
  namespace: logistics
  labels:
    app: tracking-api
spec:
  containers:
    - name: api
      image: registry.example.in/tracking-api:1.8.4
      ports:
        - containerPort: 8080
```

*A bare Pod. Kubernetes runs it, but nothing owns it.*

The problem is what happens around it. A Pod's restart policy lets the kubelet restart a crashed container, but only while the Pod still exists on that node. If the node dies, is drained, or the Pod is deleted, the Pod is simply gone.

| Situation | Bare Pod | Pod managed by a Deployment |
|---|---|---|
| Container crashes | kubelet restarts it on the same node | Same, kubelet restarts it |
| Node is lost or drained | Pod is gone for good | A new Pod is created on another node |
| Someone deletes a Pod | Gone until you reapply | Replaced within seconds |
| Need more copies | Write and apply more files | Change one number: replicas |
| Release a new version | Delete and recreate by hand, with downtime | Rolling update, old Pods replaced gradually |
| Bad release | Find the old YAML and reapply | kubectl rollout undo |

---

## 3. The Three Layers: Deployment, ReplicaSet, Pods

A Deployment does not create Pods directly. It creates a **ReplicaSet**, and the ReplicaSet creates the Pods. Each time the Pod template changes, the Deployment creates a new ReplicaSet and shifts Pods from the old one to the new one.

![A black Deployment node, tracking-api with replicas 3, points to two ReplicaSets. The new ReplicaSet, in yellow, runs image 1.9.0 with 3 Pods. The old ReplicaSet, in grey, runs image 1.8.4 and is kept at 0 replicas. The new ReplicaSet points to a dashed box with three white Pods, ready on node 1, node 2 and node 3.](../images/kubernetes-what-is-deployment/1796028545801-488962664.png)

*After a release, the new ReplicaSet owns all Pods. The old one stays at zero so you can roll back.*

You can see all three layers with one command. This output is from Harsh's cluster right after the first apply; your names and ages will differ.

```bash
kubectl apply -f deployment.yaml
kubectl get deploy,rs,pods -n logistics -l app=tracking-api
```

```plaintext
deployment.apps/tracking-api created

NAME                           READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/tracking-api   3/3     3            3           52s

NAME                                      DESIRED   CURRENT   READY   AGE
replicaset.apps/tracking-api-5f6d8b7c9d   3         3         3       52s

NAME                                READY   STATUS    RESTARTS   AGE
pod/tracking-api-5f6d8b7c9d-4kq8z   1/1     Running   0          52s
pod/tracking-api-5f6d8b7c9d-p7m2x   1/1     Running   0          52s
pod/tracking-api-5f6d8b7c9d-wz9tn   1/1     Running   0          52s
```

Look at the names. The ReplicaSet is named after the Deployment plus `5f6d8b7c9d`, a hash of the Pod template. Each Pod adds a random five character suffix. When you change the image, the hash changes, and that is how you can tell old and new Pods apart at a glance. The columns matter too: `READY` is ready Pods over desired, `UP-TO-DATE` counts Pods on the latest template, and `AVAILABLE` counts Pods that have been ready long enough to serve.

---

## 4. Your First Deployment, Field by Field

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tracking-api
  namespace: logistics
  labels:
    app: tracking-api
spec:
  replicas: 3
  revisionHistoryLimit: 5
  selector:
    matchLabels:
      app: tracking-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app: tracking-api
    spec:
      containers:
        - name: api
          image: registry.example.in/tracking-api:1.8.4
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*deployment.yaml for the tracking API.*

- **apiVersion: apps/v1:** Deployments live in the apps API group. Old tutorials with extensions/v1beta1 no longer work.
- **replicas:** how many Pods you want. If you leave it out, the default is 1.
- **selector.matchLabels:** which Pods this Deployment owns. It must match the template labels and cannot be changed later.
- **strategy:** RollingUpdate is the default, with maxSurge and maxUnavailable at 25%. Here maxSurge 1 and maxUnavailable 0 mean one extra Pod starts before any old one stops, so capacity never drops.
- **revisionHistoryLimit:** how many old ReplicaSets to keep for rollback. The default is 10.
- **template:** a full Pod spec. Every Pod the Deployment creates is stamped from it.
- **readinessProbe:** tells Kubernetes when a new Pod can take traffic, which makes rolling updates safe.

> **Note**
> 
> The template has no Pod name. Pods get generated names because the Deployment may create and delete many of them over time. Never rely on a Pod's exact name in scripts; use labels.

---

## 5. Desired State and the Reconcile Loop

Controllers in Kubernetes run a loop: watch the current state, compare it with the desired state, and act on the difference. For a Deployment, two controllers share the work.

![Two rows. First row from left to right: you declare replicas 3. The API server saves it in etcd. The Deployment controller, in yellow, owns a ReplicaSet. Second row: the ReplicaSet controller, in yellow, counts Pods and finds 1 of 3. It creates 2 Pods from the template. Back to 3, in black, as the scheduler places them and the kubelet starts them.](../images/kubernetes-what-is-deployment/1796028546451-371999712.png)

*This loop is what would have saved Harsh's night: lost Pods are noticed and replaced without anyone waking up.*

You can watch the loop work by deleting a Pod on purpose.

```bash
kubectl delete pod tracking-api-5f6d8b7c9d-4kq8z -n logistics
kubectl get pods -n logistics -l app=tracking-api
```

```plaintext
NAME                            READY   STATUS              RESTARTS   AGE
tracking-api-5f6d8b7c9d-p7m2x   1/1     Running             0          6m
tracking-api-5f6d8b7c9d-wz9tn   1/1     Running             0          6m
tracking-api-5f6d8b7c9d-xb8vh   0/1     ContainerCreating   0          3s
```

Within three seconds a replacement Pod with a new suffix is starting. The same thing happens when a whole node disappears, with one difference: Kubernetes first has to decide the node is really gone, which by default takes a few minutes for Pods on an unreachable node. If a tool such as Karpenter or the AWS Node Termination Handler drains a Spot node when the interruption notice arrives, replacements start much sooner.

---

## 6. Everyday Deployment Commands

These are the commands you will use most. Rolling Updates, Rollback and Scaling each get a full topic later in this module.

| Task | Command | What it does |
|---|---|---|
| Create or update | kubectl apply -f deployment.yaml | Creates the Deployment or applies changes |
| Quick create | kubectl create deployment web --image=nginx:1.27 --replicas=2 | Handy for practice, not for production |
| Scale | kubectl scale deployment/tracking-api --replicas=5 | Changes the replica count |
| New version | kubectl set image deployment/tracking-api api=registry.example.in/tracking-api:1.9.0 | Changes the image and starts a rollout |
| Watch a rollout | kubectl rollout status deployment/tracking-api | Waits until the rollout finishes or fails |
| See history | kubectl rollout history deployment/tracking-api | Lists revisions |
| Go back | kubectl rollout undo deployment/tracking-api | Returns to the previous revision |
| Restart all Pods | kubectl rollout restart deployment/tracking-api | Replaces Pods gradually with the same spec |

Here is a release of version 1.9.0, as Harsh now does it. Output from the same cluster:

```bash
kubectl set image deployment/tracking-api -n logistics api=registry.example.in/tracking-api:1.9.0
kubectl rollout status deployment/tracking-api -n logistics
```

```plaintext
deployment.apps/tracking-api image updated
Waiting for deployment "tracking-api" rollout to finish: 1 out of 3 new replicas have been updated...
Waiting for deployment "tracking-api" rollout to finish: 2 out of 3 new replicas have been updated...
Waiting for deployment "tracking-api" rollout to finish: 1 old replicas are pending termination...
deployment "tracking-api" successfully rolled out
```

In a real pipeline you would change the image tag in Git and let `kubectl apply` or a GitOps tool roll it out, so the YAML in Git always matches the cluster. `set image` is shown here because it makes the mechanism easy to see.

---

## 7. Harsh's Tracking API, Fixed Properly

1. **Replace the files:** the three Pod files became one `deployment.yaml` with `replicas: 3`.
2. **Move traffic safely:** the existing Service kept its `app: tracking-api` selector, so it picked up the new Pods automatically.
3. **Remove the old Pods:** once the Deployment's Pods were ready, Harsh deleted the three bare Pods one at a time.
4. **Add a readiness probe:** new Pods get traffic only after `/healthz` answers.
5. **Set a zero downtime strategy:** maxSurge 1 and maxUnavailable 0, so a release never lowers capacity.
6. **Release through the pipeline:** the image tag changes in Git, the pipeline applies it and runs `kubectl rollout status`.

> 💡 **What changed**
> 
> Two weeks later another Spot node was reclaimed at 3 AM. The ReplicaSet saw one Pod missing and started a replacement on a healthy node within a minute. Nobody was paged, and riders never noticed. Releases stopped causing the four minute blank page too.

One gap was left: two Pods had landed on the same node, which is why one reclaim took out two. Spreading Pods across nodes and zones comes later in this course, but the Deployment had already turned a 47 minute outage into a non event.

---

## 8. Common Myths

**✅ Pros**

- Reality: a Deployment manages ReplicaSets, and ReplicaSets manage the Pods.
- Reality: Deployments suit stateless apps; databases usually need a StatefulSet.
- Reality: changing the Pod template, not just the image, triggers a rollout.
- Reality: a Deployment replaces lost Pods, but there is a gap while they start, so spread replicas across nodes.

**❌ Cons**

- Myth: a Deployment creates and watches Pods directly.
- Myth: every workload, including databases, should be a Deployment.
- Myth: only a new image version starts a new rollout.
- Myth: with a Deployment, an app can never go down.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running production as bare Pods | Lost Pods never come back | Always use a Deployment for stateless apps |
| No readiness probe | Traffic hits Pods that are still starting | Add a readinessProbe on a real health endpoint |
| Using the latest tag | Rollouts and rollbacks become unpredictable | Use a fixed version tag or image digest |
| Editing the ReplicaSet directly | The Deployment controller overwrites your change | Change the Deployment and let it roll out |
| Relying on kubectl scale alone | The next apply from Git resets replicas | Change replicas in Git, or let an autoscaler own it |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a Deployment? | Desired state for stateless Pods, replicas, rolling updates, rollback |
| Deployment vs ReplicaSet vs Pod? | Deployment owns ReplicaSets, one per template version; ReplicaSet keeps the count |
| What happens when a node with your Pods dies? | Pods marked for deletion, ReplicaSet creates replacements elsewhere |
| Why not run bare Pods? | No self healing across nodes, no scaling, no rollout or rollback |
| When would you not use a Deployment? | Stateful apps (StatefulSet), one Pod per node (DaemonSet), run to completion (Job) |

#### A weak answer and a strong one

> A Deployment is used to deploy Pods in Kubernetes and it manages replicas.

> A Deployment declares the desired state for a stateless app: how many replicas and which Pod template. It creates a ReplicaSet per template version, and the ReplicaSet keeps the Pod count right, so lost Pods are replaced on other nodes. Changing the template starts a rolling update, and old ReplicaSets are kept for rollout undo. We moved a tracking API from bare Pods to a Deployment after a Spot node loss caused a 47 minute outage; the next reclaim healed itself in about a minute.

The strong answer explains the layers and the reconcile loop, mentions rollouts and rollback, and backs it all with a real before and after.

---

## 11. Try This Today

Use kind or minikube on your laptop, or a free Killercoda Kubernetes playground. It takes about 20 minutes.

- **Create:** `kubectl create deployment web --image=nginx:1.27 --replicas=3`, then `kubectl get deploy,rs,pods`. Note the hash in the names.
- **Self heal:** delete one Pod and run `kubectl get pods` straight away to see the replacement starting.
- **Scale:** `kubectl scale deployment/web --replicas=5` and back to 3.
- **Roll out:** `kubectl set image deployment/web nginx=nginx:1.28` and `kubectl rollout status deployment/web`. Run `kubectl get rs` to see two ReplicaSets.
- **Roll back:** `kubectl rollout undo deployment/web` and check which ReplicaSet now has the Pods.

---

## 12. Key Takeaways

- A Deployment declares the desired state of a stateless app, and its controller keeps the cluster matching it.
- Bare Pods are not replaced when a node is lost; Pods owned by a Deployment are.
- The chain is Deployment to ReplicaSet to Pods, with one ReplicaSet per Pod template version.
- Changing the template starts a rolling update, and old ReplicaSets make rollout undo possible.
- Use readiness probes, fixed image tags and replicas kept in Git for safe, repeatable releases.
- Next up is **ReplicaSet**, which looks closely at the middle layer that counts Pods and creates or removes them.
