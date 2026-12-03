# Pod Affinity

*Kubernetes › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pod-affinity

Yuvan was a platform engineer at an ad tech startup in Bengaluru that ran a real time bidding service. Every bid request from an ad exchange had to be answered within 80 milliseconds, or the bid was simply dropped. Each bid made about 12 lookups to `feature-cache`, a Redis based store that held user segments. The cache needed 12 GB of memory per replica, so it ran as four pods on a cluster of ten nodes spread across three zones in Mumbai.

The 16 `bidder` pods landed wherever the scheduler found room. Most of them were on nodes with no cache pod, many in a different zone, so every lookup crossed the network. During the 8 PM to 11 PM peak, cache calls took around 2.4 ms each, a bid spent nearly 30 ms just on lookups, and about 7% of bids timed out. Sales estimated that was roughly ₹3 lakh of lost revenue a month. The code was fine. The bidders were just sitting in the wrong place.

![Map of this topic. A black header node labelled Pod Affinity points to six parts. Yellow: follow other pods, not node labels, and topologyKey, what together means. White: required or preferred, hard filter or weights, Yuvan's slow bids with 7% timeouts every evening, and namespaces, where matches are searched. Grey: interview questions, what they really ask.](../images/kubernetes-pod-affinity/1796028948835-773536995.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod Affinity Actually Is

> 💡 **In one line**
> 
> Pod affinity is a scheduling rule that tells Kubernetes to place a pod in the same topology domain, such as the same node or the same zone, as other pods that match a label selector.

In the previous topic, node affinity matched a pod against *node* labels. Pod affinity looks at something different: which *pods* are already running, and where. The rule reads like "put me on a node that already runs a pod labelled `app=feature-cache`".

It lives under `spec.affinity.podAffinity` and comes in the same two flavours you already know:

- **requiredDuringSchedulingIgnoredDuringExecution:** a hard rule. If no node is near a matching pod, the new pod stays Pending.
- **preferredDuringSchedulingIgnoredDuringExecution:** a soft rule with a weight from 1 to 100 that only adds score.

As with node affinity, the rule is checked only at scheduling time. If the cache pod moves later, the bidders already running stay where they are.

> Node affinity asks "what kind of node is this?". Pod affinity asks "who are my neighbours?"

---

## 2. The Parts of a Pod Affinity Rule

Every pod affinity term has three parts. Getting each one right is the whole skill.

- **labelSelector:** which pods you want to be near, using `matchLabels` or `matchExpressions`.
- **topologyKey:** a node label key that defines what "near" means. Nodes with the same value for this key form one topology domain.
- **namespaces or namespaceSelector:** where to look for those pods. If you set neither, only the new pod's own namespace is searched.

| topologyKey | Together means | Typical use |
|---|---|---|
| kubernetes.io/hostname | On the very same node | App plus a local cache or sidecar style helper |
| topology.kubernetes.io/zone | Anywhere in the same zone | App near its database to cut cross zone traffic |
| topology.kubernetes.io/region | Anywhere in the same region | Rarely needed inside one cluster |
| A custom label such as rack | On nodes sharing that value | On premises clusters grouped by rack or switch |

The `topologyKey` must be a label that every node carries. If some nodes lack it, they can never be part of a matching domain, and placement becomes confusing. Check with `kubectl get nodes -L topology.kubernetes.io/zone` first.

---

## 3. A Required Rule: Same Node as the Cache

Here is the rule Yuvan added to the bidder Deployment. It says every bidder must run on a node that already has a `feature-cache` pod.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: bidder
  namespace: rtb
spec:
  replicas: 16
  selector:
    matchLabels:
      app: bidder
  template:
    metadata:
      labels:
        app: bidder
    spec:
      affinity:
        podAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            - labelSelector:
                matchLabels:
                  app: feature-cache
              topologyKey: kubernetes.io/hostname
      containers:
        - name: bidder
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/bidder:7.2.0
          ports:
            - containerPort: 9000
          resources:
            requests:
              cpu: 750m
              memory: 1Gi
```

*A required term is a list item with a labelSelector and a topologyKey. No weight here.*

![How the scheduler checks a required pod affinity rule, in two rows. Top row: a new bidder pod with required affinity, then a candidate node whose topologyKey is read, then the topology domain, the nodes with the same value, highlighted yellow. Bottom row: search for pods there using the selector and namespaces, highlighted yellow, a match is found so the node stays in, and finally the bind step, shown in black, places the pod next to the cache.](../images/kubernetes-pod-affinity/1796028949767-116513663.png)

*For every candidate node, the scheduler asks whether a matching pod already runs in that node's domain.*

If no domain contains a matching pod, the node is filtered out. When every node is filtered out, the event says so clearly.

```bash
kubectl -n rtb describe pod bidder-5c7b9d6f8-r4vzm | sed -n '/Events:/,$p'
```

```plaintext
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  21s   default-scheduler  0/10 nodes are available: 4 Insufficient cpu, 6 node(s) didn't match pod affinity rules. preemption: 0/10 nodes are available: 4 No preemption victims found for incoming pod, 6 Preemption is not helpful for scheduling.
```

This is what Yuvan saw during the first rollout: the six nodes without a cache pod failed the rule, and the four nodes with one were out of CPU. A required same node rule ties your app's capacity to wherever the other pods live, so plan for it.

---

## 4. Preferred Rules and Zone Level Affinity

Same node is the tightest option. Often you only want to stay in the same zone, and only when possible. The reporting API at the same company reads a lot from a PostgreSQL primary, so it leans toward that primary's zone without being forced there.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: reports-api
  namespace: analytics
spec:
  replicas: 4
  selector:
    matchLabels:
      app: reports-api
  template:
    metadata:
      labels:
        app: reports-api
    spec:
      affinity:
        podAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:
            - weight: 70
              podAffinityTerm:
                labelSelector:
                  matchExpressions:
                    - key: app
                      operator: In
                      values:
                        - postgres
                    - key: role
                      operator: In
                      values:
                        - primary
                namespaceSelector:
                  matchLabels:
                    kubernetes.io/metadata.name: databases
                topologyKey: topology.kubernetes.io/zone
      containers:
        - name: api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/reports-api:1.9.4
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
```

*Preferred terms wrap the selector in podAffinityTerm and add a weight.*

Note the shape difference: a required term is the selector and key directly, while a preferred term nests them under `podAffinityTerm` next to a `weight`. The scheduler adds the weight to every node in a zone that runs the primary, then combines it with other scores. If that zone is full, the pods still run elsewhere.

---

## 5. Namespaces and the First Pod Problem

By default the selector only searches the new pod's namespace. Yuvan's bidders and cache both lived in `rtb`, so nothing extra was needed. The reports example above needed `namespaceSelector` because the database ran in `databases`.

- **namespaces:** a fixed list of namespace names to search.
- **namespaceSelector:** selects namespaces by label. Every namespace has the automatic label `kubernetes.io/metadata.name`. An empty selector `{}` means all namespaces.
- **Both set:** the search covers the union of the two.

There is also a chicken and egg case. Suppose a pod's affinity points at its own label, for example `app=bidder` wanting to be near other bidders. The first replica has no one to follow. Kubernetes handles this: if no pod anywhere matches and the new pod matches its own selector, the first one is allowed to schedule, and the rest follow it. If the target pods belong to a different app and none exist yet, the pod simply stays Pending until they appear.

> **Note**
> 
> Inter pod affinity is heavier work for the scheduler than node affinity, because it must check running pods across topology domains. The Kubernetes docs advise against it in clusters larger than several hundred nodes. Use it where it really pays off, not everywhere.

---

## 6. Pod Affinity Compared With Other Placement Tools

| Tool | Looks at | Effect | Best for |
|---|---|---|---|
| Node affinity | Node labels | Pulls pods to kinds of nodes | Spot or on demand, zone, arch, GPU nodes |
| Pod affinity | Labels of running pods | Pulls pods near other pods | Chatty pairs such as app and cache |
| Pod anti affinity | Labels of running pods | Pushes pods away from other pods | Spreading replicas for high availability |
| Taints and tolerations | Node taints | Keeps pods off nodes | Dedicated or special hardware nodes |
| DaemonSet | Every eligible node | Runs one pod per node | Node agents, log shippers |

If the helper is small enough to run on every node, a DaemonSet is simpler than pod affinity. Yuvan's cache needed 12 GB per copy, which is exactly why only four nodes ran it and pod affinity was the right tool.

---

## 7. Yuvan's Fix, Step by Step

Affinity alone puts a bidder next to a cache pod, but the Service could still send traffic to a cache pod on another node. So the fix had two parts.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: feature-cache
  namespace: rtb
spec:
  selector:
    app: feature-cache
  internalTrafficPolicy: Local
  ports:
    - name: redis
      port: 6379
      targetPort: 6379
```

*internalTrafficPolicy Local sends in cluster traffic only to endpoints on the caller's own node.*

![Request path after the fix, in two rows. Top row: the ad exchange with an 80 ms budget, shown in black, sends a request to a bidder pod on ip-10-0-21-14, which calls the cache Service with traffic policy Local, highlighted yellow. Bottom row: the cache pod on the same node answers in about 0.3 ms, highlighted yellow, and the bid is answered inside the budget, shown in black.](../images/kubernetes-pod-affinity/1796028950814-341417497.png)

*Pod affinity guarantees a local cache pod exists. The Local traffic policy makes sure the bidder actually uses it.*

1. **Check where caches run:** `kubectl -n rtb get pods -l app=feature-cache -o wide` showed four cache pods on four nodes.
2. **Size those nodes:** the four cache nodes were moved to a larger instance type so each had room for the cache plus four bidders.
3. **Add the required pod affinity** to the bidder Deployment with `topologyKey: kubernetes.io/hostname`.
4. **Switch the Service** to `internalTrafficPolicy: Local` only after every bidder sat beside a cache, since a node without a local endpoint would drop the traffic.
5. **Verify placement** with the command below, then watch bid latency through one evening peak.

```bash
kubectl -n rtb get pods -l 'app in (bidder,feature-cache)' -o custom-columns=APP:.metadata.labels.app,NODE:.spec.nodeName --no-headers | sort -k2 | uniq -c
```

*Counts each app per node so co-location is easy to see.*

```plaintext
      4 bidder          ip-10-0-21-14.ap-south-1.compute.internal
      1 feature-cache   ip-10-0-21-14.ap-south-1.compute.internal
      4 bidder          ip-10-0-22-63.ap-south-1.compute.internal
      1 feature-cache   ip-10-0-22-63.ap-south-1.compute.internal
      4 bidder          ip-10-0-23-108.ap-south-1.compute.internal
      1 feature-cache   ip-10-0-23-108.ap-south-1.compute.internal
      4 bidder          ip-10-0-23-191.ap-south-1.compute.internal
      1 feature-cache   ip-10-0-23-191.ap-south-1.compute.internal
```

> 💡 **What changed**
> 
> Not a line of bidder code. Cache calls dropped from about 2.4 ms to about 0.3 ms because they no longer left the node. Twelve lookups now took under 5 ms in total, and the next week evening timeouts fell from 7% to under 0.5%. Yuvan also added a PodDisruptionBudget for the cache, since losing one cache pod now meant those bidders had no local cache until it came back.

---

## 8. Common Myths

**✅ Pros**

- Reality: pod affinity only decides placement; routing to the nearby pod needs something like internalTrafficPolicy.
- Reality: by default only the pod's own namespace is searched for matching pods.
- Reality: a required rule can leave pods Pending if the pods they follow do not exist or their nodes are full.
- Reality: moving or deleting the target pod later does not move pods that already scheduled.

**❌ Cons**

- Myth: once pods share a node, traffic between them automatically stays local.
- Myth: pod affinity finds matching pods in every namespace.
- Myth: pod affinity is always safe because it only makes pods closer.
- Myth: pods keep following their target as it moves around.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Target pods are in another namespace | No match is found and pods stay Pending | Add namespaces or a namespaceSelector |
| Hostname affinity on a big Deployment | All replicas pile onto a few nodes and run out of room | Use zone level or preferred affinity, or size those nodes |
| Using a topologyKey some nodes lack | Those nodes never match, so placement looks random | Pick a label every node carries |
| Forgetting the podAffinityTerm wrapper in preferred rules | kubectl apply fails with an unknown field error | Nest labelSelector and topologyKey under podAffinityTerm |
| Assuming co-location means local traffic | Calls still go to pods on other nodes | Pair it with internalTrafficPolicy Local or a local endpoint |

---

## 10. Interview Questions on This Topic

Pod affinity questions usually arrive as a latency or cost scenario rather than a definition.

| Question | What a strong answer includes |
|---|---|
| Pod affinity vs node affinity? | Pod labels and where they run versus node labels; same required and preferred split |
| What does topologyKey do? | Defines the domain, such as node or zone, in which a matching pod must exist |
| Which namespaces are searched? | The pod's own by default; namespaces and namespaceSelector widen it |
| Pods are Pending with didn't match pod affinity rules. Next step? | Check the target pods exist, labels and namespace match, and their nodes have room |
| App and cache on the same node, but latency did not improve. Why? | Service routing still picks any endpoint; use internalTrafficPolicy Local |

#### A weak answer and a strong one

> Pod affinity is used to put pods together on the same node so they are faster.

> Pod affinity places a pod in the same topology domain as pods matching a label selector. The topologyKey sets the domain, hostname for the same node or zone for the same zone. Required rules filter nodes, preferred rules add weight. It only searches the pod's own namespace unless you widen it. We used hostname affinity to keep bidders beside a large cache and set the Service to internalTrafficPolicy Local, which cut bid timeouts from 7% to under 0.5%.

The strong answer covers the selector, the topology and the namespace scope, and it shows the candidate knows placement and routing are two separate problems.

---

## 11. Try This Today

Use a free kind cluster with three workers, the same setup as the previous topic, and spend about 15 minutes on this.

```bash
kind create cluster --name podaff-lab --config kind-lab.yaml
kubectl create deployment cache --image=redis:7.4 --replicas=1
kubectl get pods -l app=cache -o wide
```

*kubectl create deployment labels the pods app=cache automatically.*

- **Step 1:** write a Deployment `web` with 3 replicas of `nginx:1.27` and required pod affinity to `app: cache` with `topologyKey: kubernetes.io/hostname`. Apply it and check that all three land on the cache's node.
- **Step 2:** run `kubectl scale deployment cache --replicas=0`, then `kubectl rollout restart deployment web`. The new web pods stay Pending; read the FailedScheduling event.
- **Step 3:** scale the cache back to 1 and watch the Pending pods schedule.
- **Step 4:** label the cache's node and one other worker `zone=a` and the last worker `zone=b`, switch topologyKey to `zone` and scale web to 6. Pods can now use both zone a nodes, but never the zone b node.
- **Clean up:** `kind delete cluster --name podaff-lab`.

---

## 12. Key Takeaways

- Pod affinity places a pod near other pods that match a label selector, not near certain kinds of nodes.
- topologyKey defines what near means: hostname for the same node, zone for the same zone.
- Required rules filter nodes and can leave pods Pending; preferred rules add a weight from 1 to 100.
- Only the pod's own namespace is searched unless you set namespaces or namespaceSelector.
- Placement is not routing; pair same node affinity with internalTrafficPolicy Local when traffic must stay local.
- Next up is **Pod Anti-Affinity**, which does the opposite and keeps pods away from each other so one failure cannot take out every replica.
