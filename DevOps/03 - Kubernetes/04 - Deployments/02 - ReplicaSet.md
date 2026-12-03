# ReplicaSet

*Kubernetes › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-replicaset

Samar was a backend engineer at a food delivery startup in Hyderabad, and had recently been handed the Kubernetes cluster because the only platform engineer had moved to another team. The order API ran as three Pods. Samar had created them from three separate Pod manifests, `order-api-1`, `order-api-2` and `order-api-3`, because that was how the tutorial did it.

On the evening of an IPL final, orders were coming in at about 900 a minute. At 8:42 PM one of the three worker nodes stopped responding. Two of the three Pods had been running on it. Samar waited for Kubernetes to bring them back, because everyone said Kubernetes heals itself. Nothing came back. The single surviving Pod choked under the load, and for 22 minutes checkout kept failing. Roughly 3,100 orders worth about ₹14 lakh were lost before Samar copied the manifests and recreated the Pods by hand.

The postmortem had one line that stung: *bare Pods are not managed by anything.* The object that would have saved the night is the ReplicaSet.

![Map of this topic. A black header node reads ReplicaSet and points to six parts. The desired count, always keep N Pods. Hands on, create, scale and break it. Why bare Pods fail, nothing brings them back. ReplicaSet at work, Samar's IPL night. The manifest, selector and template. And interview questions, what they really ask.](../images/kubernetes-replicaset/1796028325844-376831311.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a ReplicaSet Is

> 💡 **In one line**
> 
> A ReplicaSet is a Kubernetes object whose only job is to make sure a fixed number of identical Pods, matched by a label selector, are running at all times, creating new ones when some disappear and deleting extras when there are too many.

You tell the ReplicaSet three things: how many copies you want (`replicas`), how to recognise its Pods (`selector`) and what a new Pod should look like (`template`). A controller inside the control plane then compares that wish with reality, again and again, and fixes any difference.

In real projects you rarely write a ReplicaSet by hand. A **Deployment** creates and manages ReplicaSets for you, one per version of your app. But every Deployment you will ever debug has ReplicaSets underneath, so understanding this layer is what lets you read `kubectl get rs` output during an incident and know what you are looking at.

---

## 2. Why Bare Pods Are Not Enough

A Pod is a single, mortal thing. Once it is gone, Kubernetes does not recreate it on its own. The kubelet can restart a crashed *container* inside a Pod on the same node, but it cannot move the Pod anywhere.

| Event | Bare Pod | Pod owned by a ReplicaSet |
|---|---|---|
| Container crashes | kubelet restarts it on the same node | Same, kubelet restarts it |
| Someone runs kubectl delete pod | Gone for good | A replacement is created within seconds |
| Node dies or is drained | Gone for good | Replacements scheduled on healthy nodes |
| Traffic doubles | You write more manifests by hand | Change replicas from 3 to 6 |
| Pod evicted for memory pressure | Gone for good | A replacement is created |

That middle column is exactly what happened to Samar. The node died, the Pods on it were eventually deleted, and nothing owned them, so nothing replaced them.

---

## 3. Anatomy of a ReplicaSet Manifest

Here is a small ReplicaSet that keeps three nginx Pods running. Save it as `web-rs.yaml`.

```yaml
apiVersion: apps/v1
kind: ReplicaSet
metadata:
  name: web
  labels:
    app: web
spec:
  replicas: 3
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
        - name: nginx
          image: nginx:1.27
          ports:
            - containerPort: 80
          resources:
            requests:
              cpu: 100m
              memory: 64Mi
```

*A ReplicaSet in the apps/v1 API group with three replicas.*

- **apiVersion: apps/v1:** ReplicaSets live in the apps group, the same group as Deployments, StatefulSets and DaemonSets.
- **spec.replicas:** the desired number of Pods. If you leave it out, it defaults to 1.
- **spec.selector:** required. It tells the ReplicaSet which Pods count as its own. In apps/v1 it cannot be changed after creation.
- **spec.template:** a full Pod spec without a name. Every new Pod is stamped from it and gets a name like `web-` plus five random characters.
- **template labels:** must satisfy the selector. If they do not, the API server rejects the object, because the ReplicaSet would create Pods it could never count.

> **Note**
> 
> The selector can also use matchExpressions, such as key app with operator In and values web and web-canary. The labels and selectors topic covers those in detail. For ReplicaSets, keep selectors simple and unique.

---

## 4. How the Controller Keeps the Count

The logic does not live in the ReplicaSet object. It lives in the **ReplicaSet controller**, one of many loops running inside `kube-controller-manager` on the control plane. The object is just a record of what you want; the controller is the worker.

![The ReplicaSet controller loop from top to bottom. Watch, Pods that match the selector. Count, active Pods compared with spec.replicas, highlighted in yellow. From the count two branches: too few, create Pods from the template, and too many, delete the extra Pods. Both branches lead to a black node, count matches, status updated, loop again.](../images/kubernetes-replicaset/1796028326714-783660532.png)

*The controller never stops. Every change to a matching Pod triggers another round.*

A few details that matter in practice:

- Only *active* Pods count. A Pod that is terminating, has failed or has succeeded is not counted, so the controller creates a replacement right away.
- The controller reacts to watch events from the API server, so a deleted Pod is usually replaced in a second or two.
- On scale down, the controller prefers to delete Pods that are pending or not ready before healthy running ones, so the cleanup hurts traffic as little as possible.
- It only writes Pod objects. The scheduler still picks a node, and the kubelet on that node still starts the containers.

---

## 5. Hands On: Create, Scale and Break It

The outputs below come from a three node kind cluster on a laptop. Your Pod names and ages will differ.

#### Create it and look

```bash
kubectl apply -f web-rs.yaml
kubectl get rs web
kubectl get pods -l app=web
```

```plaintext
replicaset.apps/web created
NAME   DESIRED   CURRENT   READY   AGE
web    3         3         3       24s
NAME        READY   STATUS    RESTARTS   AGE
web-4kx9p   1/1     Running   0          24s
web-9tq2m   1/1     Running   0          24s
web-zl7bd   1/1     Running   0          24s
```

**DESIRED** is `spec.replicas`, **CURRENT** is how many Pods exist, and **READY** is how many pass their readiness checks. When the three numbers differ, something is wrong and `kubectl describe rs` is the next stop.

#### Delete a Pod and watch it come back

```bash
kubectl delete pod web-4kx9p
kubectl get pods -l app=web
```

```plaintext
pod "web-4kx9p" deleted
NAME        READY   STATUS    RESTARTS   AGE
web-9tq2m   1/1     Running   0          61s
web-hx5vw   1/1     Running   0          4s
web-zl7bd   1/1     Running   0          61s
```

#### Scale up and read the events

```bash
kubectl scale rs web --replicas=5
kubectl describe rs web | tail -7
```

```plaintext
replicaset.apps/web scaled
Events:
  Type    Reason            Age   From                   Message
  ----    ------            ----  ----                   -------
  Normal  SuccessfulCreate  45s   replicaset-controller  Created pod: web-hx5vw
  Normal  SuccessfulCreate  6s    replicaset-controller  Created pod: web-r8d2c
  Normal  SuccessfulCreate  6s    replicaset-controller  Created pod: web-w7n4j
```

Every create and delete is recorded as an event with reason `SuccessfulCreate` or `SuccessfulDelete`. If Pods cannot be created, for example because a namespace quota is full, you will see `FailedCreate` here with the exact reason.

---

## 6. Labels, Selectors and Ownership

When the ReplicaSet creates a Pod, it stamps an **owner reference** on it. This is how Kubernetes knows who is responsible for that Pod.

```bash
kubectl get pod web-9tq2m -o yaml | grep -A6 ownerReferences
```

```plaintext
  ownerReferences:
  - apiVersion: apps/v1
    blockOwnerDeletion: true
    controller: true
    kind: ReplicaSet
    name: web
    uid: 6f1c2d3e-8a47-4b19-9c5e-2d7f0a1b3c88
```

Two behaviours follow from this, and both surprise people:

- **Adoption:** if a Pod matches the selector and has no controller owner, the ReplicaSet adopts it. Run `kubectl run stray --image=nginx:1.27 --labels=app=web` and the ReplicaSet now sees one Pod too many, so it deletes one to get back to five.
- **Cascading delete:** `kubectl delete rs web` deletes the Pods too, through the garbage collector. Add `--cascade=orphan` to delete only the ReplicaSet and leave the Pods running with no owner.

There is one more limit worth knowing. If you change the template, for example with `kubectl set image rs/web nginx=nginx:1.28`, the running Pods keep the old image. Only Pods created after the change use the new one. A ReplicaSet keeps a count; it does not roll out versions.

![What happens when a node fails, in two rows. Top row: node goes down, no more heartbeats. Node controller marks it NotReady. Eviction after 300 seconds, highlighted in yellow. Bottom row: ReplicaSet counts 1 of 3 active, highlighted in yellow. Scheduler picks healthy nodes. Back to 3, Pods running again, in black.](../images/kubernetes-replicaset/1796028327515-553888576.png)

*With a ReplicaSet, a dead node costs you a few minutes of reduced capacity, not an outage.*

The 300 seconds come from default tolerations that Kubernetes adds to every Pod for the `node.kubernetes.io/not-ready` and `node.kubernetes.io/unreachable` taints. You can lower `tolerationSeconds` per Pod if your app needs faster failover.

---

## 7. ReplicaSet Compared With Its Relatives

|  | ReplicationController | ReplicaSet | Deployment |
|---|---|---|---|
| API group | core v1 | apps/v1 | apps/v1 |
| Selector types | Equality only | Equality and set based | Equality and set based |
| Keeps N Pods running | Yes | Yes | Yes, through ReplicaSets |
| Rolling updates | No (old kubectl rolling-update is removed) | No | Yes, with history |
| Rollback | No | No | Yes, kubectl rollout undo |
| Use it today? | No, legacy | Rarely by hand | Yes, the normal choice |

Write Deployments for stateless apps. Read ReplicaSets when you debug them. A Deployment named `web` creates ReplicaSets named like `web-7d4b9c8f6`, where the suffix is a hash of the Pod template.

---

## 8. Samar's Fix, Done Properly

After the postmortem, Samar rebuilt the order API the right way before the next big match:

1. **Delete the bare Pods** and replace them with a Deployment named `order-api`, which created a ReplicaSet underneath.
2. **Raise replicas to 6**, so losing one node out of three still leaves at least four Pods serving traffic.
3. **Spread the Pods** with a topology spread constraint on `kubernetes.io/hostname`, so no single node holds most of them.
4. **Lower the unreachable toleration** to 60 seconds, so replacements start a minute after a node vanishes instead of five.
5. **Test it** on staging by stopping a worker node and watching `kubectl get rs -w` go from 4 ready back to 6.

Three weeks later, during a weekend match, a worker node failed again at peak time. The dashboard showed a short bump in latency, the ReplicaSet created two new Pods on healthy nodes, and no orders were lost. Samar found out from the alert history the next morning.

> 💡 **What changed**
> 
> Same cluster, same nodes, same app. The only difference was that something now owned the Pods. A ReplicaSet turns a dead node from an outage into a capacity dip.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: only Pods owned by a controller like a ReplicaSet are recreated elsewhere.
- Reality: changing the template affects only Pods created after the change.
- Reality: a ReplicaSet counts any matching Pod without an owner, even one you made by hand.
- Reality: Deployments are the normal tool, and they use ReplicaSets underneath.

**❌ Cons**

- Myth: Kubernetes heals every Pod automatically.
- Myth: editing the ReplicaSet image updates the running Pods.
- Myth: a ReplicaSet only manages the Pods it created itself.
- Myth: ReplicaSets are obsolete, so there is no need to learn them.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running production apps as bare Pods | A node failure deletes them for good | Always use a Deployment or another controller |
| Reusing a label like app=web for a test Pod | The ReplicaSet adopts it and deletes a real Pod | Keep selectors unique per app |
| Scaling the ReplicaSet a Deployment owns | The Deployment resets the count right away | Scale the Deployment instead |
| Deleting the ReplicaSet to restart Pods | All Pods vanish at once and traffic drops | Use kubectl rollout restart on the Deployment |
| Setting replicas to 1 for a live service | Any node problem means downtime | Run at least 2, ideally spread across nodes |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does a ReplicaSet do? | Keeps N matching Pods running using replicas, selector and template |
| ReplicaSet vs Deployment? | Deployment manages ReplicaSets and adds rolling updates and rollback |
| ReplicaSet vs ReplicationController? | apps/v1, set based selectors, RC is legacy |
| What happens when a node dies? | Pods evicted after the toleration, ReplicaSet creates replacements elsewhere |
| How does it know which Pods are its own? | Label selector plus ownerReferences, and orphans get adopted |

#### A weak answer and a strong one

> A ReplicaSet makes copies of a Pod so the app is highly available.

> A ReplicaSet keeps a desired number of Pods running. The controller in kube-controller-manager watches Pods matching its selector, and creates or deletes Pods from the template until the count matches. It does not roll out new versions, which is why we use Deployments that manage ReplicaSets. I once saw a test Pod with the same app label get adopted, and the ReplicaSet deleted a real Pod to stay at the desired count.

The strong answer names the controller, the three fields, the limit that leads to Deployments and a real behaviour the candidate has seen.

---

## 11. Try This Today

This takes about 20 minutes on a laptop and costs nothing.

- **Get a cluster:** install kind and run `kind create cluster`, or use a free browser playground such as Killercoda.
- **Create the ReplicaSet:** apply `web-rs.yaml` from section 3 and run `kubectl get rs,pods -l app=web`.
- **Break it:** delete one Pod and watch a new one appear with `kubectl get pods -l app=web -w`.
- **See adoption:** run `kubectl run stray --image=nginx:1.27 --labels=app=web` and check the events with `kubectl describe rs web`.
- **Orphan the Pods:** run `kubectl delete rs web --cascade=orphan`, confirm the Pods still run, then clean up with `kubectl delete pods -l app=web`.

---

## 12. Key Takeaways

- A ReplicaSet keeps a fixed number of Pods running using replicas, a selector and a Pod template.
- The real work happens in the ReplicaSet controller inside kube-controller-manager, which loops forever.
- Bare Pods are never recreated after a node failure; Pods owned by a ReplicaSet are.
- Owner references, adoption of matching orphans and cascading delete all come from the selector and ownership model.
- A ReplicaSet does not roll out new versions, so use Deployments and read ReplicaSets when debugging.
- Next up is **Desired State**, which explains the idea behind every controller: you declare what you want and Kubernetes keeps working until reality matches.
