# Pod Anti-Affinity

*Kubernetes › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pod-anti-affinity

Esha was an SRE at an online pharmacy in Hyderabad. The `checkout-api` ran on an Amazon EKS cluster with nine nodes across three zones, and a HorizontalPodAutoscaler scaled it from 2 to 6 replicas every evening. One Tuesday at 6:50 PM the existing nodes were nearly full, so the Cluster Autoscaler added one fresh node. The four new checkout pods, all Pending at the same moment, landed on that empty node together. On paper there were six replicas. In reality four of them shared one machine.

At 7:40 PM that EC2 instance failed a status check and went NotReady. It took about a minute for Kubernetes to notice and pull those pods out of the Service, and by default pods on an unreachable node are only evicted after 300 seconds. For about seven minutes two pods carried the whole evening rush, response times shot past 8 seconds, and roughly 1,900 orders failed at the payment step. Esha's manager asked a fair question: "Why did six replicas behave like two?"

![Map of this topic. A black header node labelled Pod Anti-Affinity points to six parts. Yellow: keep pods apart, so one failure means one loss, and required versus preferred, Pending or best effort. White: topologyKey, node or zone, Esha's outage with 4 of 6 pods on one node, and rollout traps, where surge pods get stuck. Grey: interview questions, what they really ask.](../images/kubernetes-pod-anti-affinity/1796029165577-50259944.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod Anti-Affinity Actually Is

> 💡 **In one line**
> 
> Pod anti-affinity is a scheduling rule that tells Kubernetes not to place a pod in the same topology domain, such as the same node or zone, as other pods that match a label selector.

Pod affinity, from the previous topic, pulls a pod toward other pods. Anti-affinity does the opposite: it pushes pods away. The most common use is to point a Deployment's anti-affinity at its own label, so replicas of the same app avoid each other. Then losing one node or one zone costs you one replica, not most of them.

It lives under `spec.affinity.podAntiAffinity` and has the same two flavours:

- **requiredDuringSchedulingIgnoredDuringExecution:** a hard rule. A node that breaks it is filtered out, and the pod can stay Pending.
- **preferredDuringSchedulingIgnoredDuringExecution:** a soft rule with a weight from 1 to 100. Nodes that would break it lose score but are still allowed.

The other parts are exactly as before: a `labelSelector`, a `topologyKey` and an optional `namespaces` or `namespaceSelector`.

> Replicas only protect you if they fail independently. Anti-affinity is how you make sure they do.

---

## 2. Why Replicas End Up Together

The default scheduler does try to spread pods of one Deployment, but only as a soft score among many. Several everyday situations beat it:

- **Autoscaler scale up:** a burst of Pending pods all fit on the one new, empty node, exactly as in Esha's case.
- **Bin packing:** when most nodes are nearly full, the only node with room wins every time.
- **Node drains:** evicted pods all reschedule at once onto whichever nodes have space.
- **Small clusters:** with few nodes, resource scores can outweigh the spreading score.

The next evening, before the fix was out, the same stacking happened again after a scale up. This count is from Esha's cluster; your node names will differ.

```bash
kubectl -n shop get pods -l app=checkout-api -o custom-columns=NODE:.spec.nodeName --no-headers | sort | uniq -c
```

*Counts checkout pods on each node.*

```plaintext
      4 ip-10-0-2-91.ap-south-1.compute.internal
      1 ip-10-0-1-118.ap-south-1.compute.internal
      1 ip-10-0-3-204.ap-south-1.compute.internal
```

---

## 3. A Required Rule: One Replica per Node

Here is the Deployment after Esha's change. The anti-affinity selector matches the pod's own label, so no two checkout pods may share a node.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout-api
  namespace: shop
spec:
  replicas: 6
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 1
  selector:
    matchLabels:
      app: checkout-api
  template:
    metadata:
      labels:
        app: checkout-api
    spec:
      affinity:
        podAntiAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            - labelSelector:
                matchLabels:
                  app: checkout-api
              topologyKey: kubernetes.io/hostname
          preferredDuringSchedulingIgnoredDuringExecution:
            - weight: 100
              podAffinityTerm:
                labelSelector:
                  matchLabels:
                    app: checkout-api
                topologyKey: topology.kubernetes.io/zone
      containers:
        - name: api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/checkout-api:3.8.2
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 768Mi
```

*Hard rule per node, soft rule per zone. The preferred term still uses the field name podAffinityTerm.*

![How the scheduler checks required anti-affinity, From top to bottom: a new checkout pod with required anti-affinity, then a candidate node whose hostname is read, then a yellow step that looks for pods labelled app=checkout-api on it. An arrow labelled found leads to a grey node, node filtered out because it already has one. An arrow labelled none leads to a yellow node, node stays in and is scored with the rest, which leads to the black bind step, one replica per node.](../images/kubernetes-pod-anti-affinity/1796029166593-25316460.png)

*Required anti-affinity removes any node that already hosts a matching pod.*

Note one detail: the preferred anti-affinity block uses `podAffinityTerm`, not a field with "anti" in the name. The term type is shared; only the parent decides whether it attracts or repels.

The hard rule has a ceiling. With `kubernetes.io/hostname`, you can never run more replicas than you have eligible nodes. Scale beyond that and the extra pods wait:

```plaintext
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  9s    default-scheduler  0/9 nodes are available: 9 node(s) didn't match pod anti-affinity rules. preemption: 0/9 nodes are available: 9 Preemption is not helpful for scheduling.
```

That event came from scaling to 10 replicas on nine nodes. The Cluster Autoscaler will usually add a node for such a pod, but on a fixed size cluster it simply stays Pending.

---

## 4. Choosing Between Required and Preferred

| Situation | Better choice | Why |
|---|---|---|
| Few replicas, many nodes, must survive a node loss | Required, hostname | Guarantees separation and capacity exists |
| Replicas may exceed node count | Preferred, hostname | Spreads when possible, never blocks scaling |
| Spread across zones | Preferred, zone | Three zones but six replicas would break a hard rule |
| Two stateful members that must never share a node | Required, hostname | Losing both together means losing the data quorum |
| Batch workers | Usually none | Throughput matters more than separation |

Zone level required anti-affinity is a classic trap. It allows only one matching pod per zone, so a three zone cluster can never run more than three replicas. For spreading across zones, use a preferred rule or topology spread constraints.

---

## 5. Symmetry and Rollout Traps

Anti-affinity has a property that surprises people: it works both ways. When the scheduler places a new pod, it also checks the required anti-affinity rules of pods *already running*. If an existing pod says "no pods labelled `tier=noisy` on my node", a new noisy pod cannot land there even if the new pod has no rules at all.

Rollouts are the second trap. During a rolling update, old and new pods carry the same `app` label, so they repel each other too. If replicas equal the number of nodes and the strategy has `maxUnavailable: 0`, the surge pod has nowhere to go and the rollout stalls forever. Esha set `maxUnavailable: 1`, so Kubernetes removes one old pod, frees a node, and the new pod takes its place.

```bash
kubectl -n shop rollout status deploy/checkout-api --timeout=10m
```

*Watch a rollout and fail after ten minutes instead of waiting silently.*

```plaintext
Waiting for deployment "checkout-api" rollout to finish: 2 out of 6 new replicas have been updated...
Waiting for deployment "checkout-api" rollout to finish: 4 out of 6 new replicas have been updated...
Waiting for deployment "checkout-api" rollout to finish: 1 old replicas are pending termination...
deployment "checkout-api" successfully rolled out
```

> **Note**
> 
> Like pod affinity, anti-affinity makes the scheduler check running pods across topology domains, and the Kubernetes docs advise against it in clusters larger than several hundred nodes. For simple even spreading, topology spread constraints are lighter and easier to reason about.

---

## 6. Anti-Affinity Compared With Related Tools

| Tool | What it controls | Hard or soft | Best for |
|---|---|---|---|
| Pod anti-affinity | Never share a domain with matching pods | Both | Strict one per node separation |
| Topology spread constraints | Difference in pod count between domains, set by maxSkew | Both, via whenUnsatisfiable | Even spread across zones and nodes at any replica count |
| Pod affinity | Must share a domain with matching pods | Both | Co-locating chatty pairs |
| PodDisruptionBudget | How many pods voluntary evictions may remove | Hard for drains | Safe node drains and upgrades |
| Taints | Which pods a node accepts | Both | Reserving nodes |

Here is the topology spread version of the zone rule, for comparison. It allows six replicas over three zones, as long as no zone has more than one pod above another.

```yaml
topologySpreadConstraints:
  - maxSkew: 1
    topologyKey: topology.kubernetes.io/zone
    whenUnsatisfiable: ScheduleAnyway
    labelSelector:
      matchLabels:
        app: checkout-api
```

*This sits under the pod spec, next to affinity.*

---

## 7. Esha's Fix, Step by Step

1. **Measure the damage:** count checkout pods per node and per zone with the custom columns command from section 2.
2. **Check capacity:** nine nodes and six replicas meant a required hostname rule could always be met, with three spare nodes for surges.
3. **Add the rules:** required anti-affinity per node and preferred anti-affinity per zone, as in section 3.
4. **Fix the rollout strategy:** `maxUnavailable: 1` so a rollout never deadlocks.
5. **Add a PodDisruptionBudget** with `minAvailable: 4` so node drains during upgrades take pods one at a time.
6. **Verify** placement by zone and node after the rollout.

```bash
kubectl -n shop get pods -l app=checkout-api -o wide --sort-by=.spec.nodeName
```

```plaintext
NAME                            READY   STATUS    RESTARTS   AGE   IP            NODE                                         NOMINATED NODE   READINESS GATES
checkout-api-7f6c9d5b8-2xkqp    1/1     Running   0          6m    10.0.1.52     ip-10-0-1-118.ap-south-1.compute.internal    <none>           <none>
checkout-api-7f6c9d5b8-h8wzt    1/1     Running   0          5m    10.0.1.197    ip-10-0-1-63.ap-south-1.compute.internal     <none>           <none>
checkout-api-7f6c9d5b8-m4rjv    1/1     Running   0          6m    10.0.2.88     ip-10-0-2-140.ap-south-1.compute.internal    <none>           <none>
checkout-api-7f6c9d5b8-q9nfd    1/1     Running   0          4m    10.0.2.31     ip-10-0-2-91.ap-south-1.compute.internal     <none>           <none>
checkout-api-7f6c9d5b8-t7bcs    1/1     Running   0          5m    10.0.3.144    ip-10-0-3-204.ap-south-1.compute.internal    <none>           <none>
checkout-api-7f6c9d5b8-w2lmd    1/1     Running   0          4m    10.0.3.19     ip-10-0-3-77.ap-south-1.compute.internal     <none>           <none>
```

![Layout after the fix. A black node labelled checkout-api with 6 replicas points to three white zone nodes: ap-south-1a with 2 pods on 2 nodes, ap-south-1b with 2 pods on 2 nodes, and ap-south-1c with 2 pods on 2 nodes. All three point to a yellow result: if any one node fails, only 1 of 6 pods is lost.](../images/kubernetes-pod-anti-affinity/1796029167419-538471759.png)

*Six pods on six different nodes, two in each zone.*

> 💡 **What changed**
> 
> The app, the nodes and the replica count stayed the same. What changed was that the replicas could no longer share a fate. Five weeks later another node failed during the 8 PM peak. It took exactly one checkout pod with it, the other five absorbed the load with a small rise in latency, and the order dashboard showed zero failed payments.

---

## 8. Common Myths

**✅ Pros**

- Reality: the default spreading is only a soft score, and autoscaling or full nodes can still stack replicas.
- Reality: required zone anti-affinity caps you at one pod per zone; use preferred rules or spread constraints.
- Reality: running pods' required anti-affinity also blocks incoming pods, even ones without rules.
- Reality: a required hostname rule can stall rollouts when replicas equal nodes and maxUnavailable is 0.

**❌ Cons**

- Myth: Kubernetes always spreads replicas of a Deployment on its own.
- Myth: required anti-affinity per zone is the safe way to use all zones.
- Myth: anti-affinity only affects the pod that declares it.
- Myth: anti-affinity never interferes with deployments.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Required hostname rule with more replicas than nodes | Extra pods stay Pending | Use preferred, or plan node count with the autoscaler |
| Required rule on topology.kubernetes.io/zone | Only three replicas can ever run in three zones | Use preferred zone anti-affinity or maxSkew |
| maxUnavailable 0 with replicas equal to nodes | Surge pod has no node and the rollout hangs | Allow maxUnavailable 1 or keep a spare node |
| Selector that matches nothing, like a typo in the label | Rule silently does nothing and pods stack again | Copy the exact pod template label |
| Relying on anti-affinity alone for drains | A drain can still evict several pods quickly | Add a PodDisruptionBudget too |

---

## 10. Interview Questions on This Topic

This topic is a favourite for high availability questions, usually framed as "how do you make sure replicas are not on the same node?"

| Question | What a strong answer includes |
|---|---|
| How do you keep replicas on different nodes? | Required podAntiAffinity on the app's own label with hostname topologyKey |
| Required or preferred? | Required caps replicas at domain count; preferred spreads without blocking |
| Anti-affinity vs topology spread constraints? | One per domain versus a maximum skew between domains |
| New pods Pending with didn't match pod anti-affinity rules? | Too few domains for replicas, existing pods' rules, or zone level hard rules |
| Why might a rollout hang after adding anti-affinity? | Surge pods repel old pods; replicas equal nodes with maxUnavailable 0 |

#### A weak answer and a strong one

> I would use anti-affinity so the pods go on different nodes.

> I add podAntiAffinity matching the app's own label with topologyKey kubernetes.io/hostname. If I always have more nodes than replicas I make it required; otherwise preferred, so scaling is never blocked. For zones I use a preferred rule or topology spread constraints, since a hard zone rule caps replicas at the zone count. I set maxUnavailable to at least 1 so rollouts cannot deadlock, and add a PodDisruptionBudget for drains. After four of six checkout pods died with one node, this setup limited the next node failure to one pod.

The strong answer knows the limits of each option and connects scheduling to rollouts and drains, which is what an on call engineer actually has to think about.

---

## 11. Try This Today

Use a free kind cluster with three workers, the same `kind-lab.yaml` as the node affinity topic. It takes about 15 minutes.

```bash
kind create cluster --name anti-lab --config kind-lab.yaml
kubectl create deployment web --image=nginx:1.27 --replicas=3
kubectl get pods -l app=web -o wide
```

- **Step 1:** edit the `web` Deployment and add required pod anti-affinity on `app: web` with `topologyKey: kubernetes.io/hostname`. After the rollout, each worker should run exactly one pod.
- **Step 2:** run `kubectl scale deployment web --replicas=4`. The fourth pod stays Pending; read its FailedScheduling event. The control plane node is skipped because of its taint.
- **Step 3:** set the rolling update to `maxSurge: 1` and `maxUnavailable: 0` with 3 replicas, then run `kubectl rollout restart deployment web` and watch it hang.
- **Step 4:** change the rule to preferred with weight 100 and scale to 6. All pods run, spread as evenly as the scheduler can manage.
- **Clean up:** `kind delete cluster --name anti-lab`.

---

## 12. Key Takeaways

- Pod anti-affinity keeps a pod out of any topology domain that already runs matching pods.
- Point it at the app's own label with hostname topologyKey so one node failure costs one replica.
- Required rules cap replicas at the number of domains; preferred rules spread without blocking.
- Anti-affinity is symmetric, and it can stall rollouts when replicas equal nodes and maxUnavailable is 0.
- For even spreading across zones, preferred rules or topology spread constraints beat hard zone rules.
- Next up is **Taints**, which lets a node itself refuse pods instead of pods choosing where to go.
