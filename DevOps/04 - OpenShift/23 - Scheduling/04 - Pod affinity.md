# Pod affinity

*OpenShift › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pod-affinity

Vanya was a platform engineer at a food delivery company in Hyderabad. The order service ran on an OpenShift 4.16 cluster on AWS in the Mumbai region, with nine worker nodes spread across three availability zones. Every order request made about 30 calls to a Redis cache that ran as a single pod. On a normal afternoon nobody noticed anything. During the 1 PM lunch rush, when traffic climbed past 4,000 orders a minute, the p99 latency of the order API jumped from 210 ms to 340 ms.

Vanya pulled the pod list with node names and found the pattern in ten minutes. Redis sat on a node in `ap-south-1a`. Of the six order API pods, four were in `ap-south-1b` and `ap-south-1c`. Every one of their Redis calls crossed a zone boundary, adding roughly a millisecond each time, and the AWS bill showed about 8 TB a month of inter zone data transfer, close to ₹13,000 that bought nothing. The scheduler had placed the pods perfectly well by its own rules. It just did not know that order API and Redis wanted to be neighbours. Pod affinity is how you tell it.

![Map of this topic. A black header node, Pod affinity, points to a dashed box with six parts in two rows. Top row: What it is, pods near pods; Required vs preferred, filter or score; topologyKey, node, zone or region. Bottom row: Writing the YAML, selectors and weights; At work, Vanya's lunch rush; Interview questions, what they ask.](../images/openshift-pod-affinity/1796032220708-834253551.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Pod Affinity Actually Is

> 💡 **In one line**
> 
> Pod affinity is a scheduling rule that tells OpenShift to place a pod in the same topology domain, such as the same node or the same zone, as other pods that carry certain labels.

Most placement rules look at the *node*: its labels, its taints, its free CPU. Pod affinity is different. It looks at the *pods already running* on a node. The rule reads like a sentence: "schedule me only where a pod with label `app=redis-cache` is already running, within the same zone."

OpenShift uses the standard Kubernetes scheduler, so pod affinity is plain Kubernetes. You write it under `spec.affinity.podAffinity` in the pod template of a Deployment, StatefulSet, Job or any other workload. Nothing needs to be installed, and it works the same on self managed OpenShift, ROSA, ARO and OpenShift Dedicated.

---

## 2. Required and Preferred Rules

Every affinity rule comes in two strengths. The long field names are worth reading slowly once, because each half means something.

| Field | Strength | What happens if no node fits |
|---|---|---|
| requiredDuringSchedulingIgnoredDuringExecution | Hard rule, a filter | The pod stays Pending until a matching pod appears |
| preferredDuringSchedulingIgnoredDuringExecution | Soft rule, a score with a weight from 1 to 100 | The pod is placed on the best node available anyway |

- **DuringScheduling:** the rule is checked only when the pod is being placed.
- **IgnoredDuringExecution:** once the pod is running, it is never moved because of this rule. If the Redis pod later moves to another zone, existing order API pods stay where they are.
- **One special case:** if a required rule matches the pod's own labels and no matching pod exists anywhere yet, the scheduler lets the first pod through so a self referencing group can start.

Required rules are honest about what you need but can leave pods stuck. Preferred rules bend when the cluster is busy. In production, preferred is the safer default unless the workload truly cannot work apart.

---

## 3. topologyKey: What "Near" Means

The `topologyKey` is a node label. Nodes that share the same value for that label form one **topology domain**. The rule is satisfied when the new pod lands in a domain where a matching pod already runs.

![A black node, topologyKey, what counts as near, branches into three options. hostname, same node, highlighted yellow, leads to Tightest, least room. zone, same zone, leads to Common, no zone hops. region, same region, leads to Loosest, rarely useful.](../images/openshift-pod-affinity/1796032222161-581756462.png)

*The same rule with a different topologyKey gives very different placement.*

On OpenShift clusters installed on AWS, Azure, GCP and vSphere with zones configured, the installer and cloud provider set the well known labels for you. Check them before you write any rule:

```bash
oc get nodes -l node-role.kubernetes.io/worker -L topology.kubernetes.io/zone
```

*The `-L` flag adds a column for the label value.*

On Vanya's cluster the output looked like this; your node names and versions will differ.

```plaintext
NAME                                         STATUS   ROLES    AGE   VERSION            ZONE
ip-10-0-14-77.ap-south-1.compute.internal    Ready    worker   41d   v1.29.10+67d3387   ap-south-1a
ip-10-0-21-130.ap-south-1.compute.internal   Ready    worker   41d   v1.29.10+67d3387   ap-south-1a
ip-10-0-33-18.ap-south-1.compute.internal    Ready    worker   41d   v1.29.10+67d3387   ap-south-1a
ip-10-0-49-201.ap-south-1.compute.internal   Ready    worker   41d   v1.29.10+67d3387   ap-south-1b
ip-10-0-52-9.ap-south-1.compute.internal     Ready    worker   41d   v1.29.10+67d3387   ap-south-1b
ip-10-0-60-144.ap-south-1.compute.internal   Ready    worker   41d   v1.29.10+67d3387   ap-south-1b
ip-10-0-71-56.ap-south-1.compute.internal    Ready    worker   41d   v1.29.10+67d3387   ap-south-1c
ip-10-0-85-212.ap-south-1.compute.internal   Ready    worker   41d   v1.29.10+67d3387   ap-south-1c
ip-10-0-90-37.ap-south-1.compute.internal    Ready    worker   41d   v1.29.10+67d3387   ap-south-1c
```

> **Note**
> 
> Every node must carry the topologyKey label. If some nodes lack it, those nodes never satisfy a required rule, and placement becomes confusing to debug.

---

## 4. How the Scheduler Applies the Rules

The scheduler handles every new pod in two main phases, and the two kinds of affinity plug into different phases.

![Scheduling flow in two rows. Top row: a new pod with no node yet goes to Filter, which applies required rules, then to Score, which adds preferred weights. Bottom row: pick the winner with the highest score, then Bind, and the pod starts there on a black outcome node.](../images/openshift-pod-affinity/1796032221435-658588513.png)

*Required rules remove nodes. Preferred rules only change the ranking.*

- **Filter:** the InterPodAffinity plugin removes every node that breaks a required rule. If no node is left, the pod is Pending and an event explains why.
- **Score:** for each preferred rule a node satisfies, its weight is added to that node's affinity score. This score is combined with other plugins such as resource balance, so a weight of 100 is strong but not absolute.
- **Bind:** the pod is assigned to the highest scoring node and the kubelet starts it.

Inter pod affinity is expensive to calculate because the scheduler must look at pods on every node. The upstream Kubernetes documentation advises against it in clusters larger than several hundred nodes. On OpenShift, the cluster wide scheduler profile also matters: the `NoScoring` profile turns off scoring plugins, so preferred rules stop influencing placement.

---

## 5. Writing Pod Affinity on OpenShift

This is the rule Vanya wrote first: a hard requirement that every order API pod lands in the same zone as the Redis pod.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-api
  namespace: orders
spec:
  replicas: 6
  selector:
    matchLabels:
      app: order-api
  template:
    metadata:
      labels:
        app: order-api
    spec:
      affinity:
        podAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            - labelSelector:
                matchLabels:
                  app: redis-cache
              topologyKey: topology.kubernetes.io/zone
      containers:
        - name: order-api
          image: quay.io/example/order-api:2.4.1
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
```

*`labelSelector` finds the pods to be near. `topologyKey` says near means the same zone.*

It worked until a Friday when Redis was restarted during an HPA scale up. For about four minutes no `app=redis-cache` pod existed, and the two new order API pods could not be placed.

```bash
oc get pods -n orders -l app=order-api -o wide
oc describe pod order-api-6c9f7d8b54-q2xkp -n orders | tail -4
```

```plaintext
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  3m    default-scheduler  0/12 nodes are available: 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 9 node(s) didn't match pod affinity rules. preemption: 0/12 nodes are available: 12 Preemption is not helpful for scheduling.
```

So Vanya switched to a preferred rule. The scheduler still pulls order API pods toward the Redis zone, but never refuses to run them.

```yaml
affinity:
  podAffinity:
    preferredDuringSchedulingIgnoredDuringExecution:
      - weight: 100
        podAffinityTerm:
          labelSelector:
            matchExpressions:
              - key: app
                operator: In
                values:
                  - redis-cache
          namespaces:
            - orders
            - cache
          topologyKey: topology.kubernetes.io/zone
```

*Preferred terms wrap the selector in `podAffinityTerm` and add a `weight`.*

- **matchExpressions:** supports `In`, `NotIn`, `Exists` and `DoesNotExist`, so one term can match several label values.
- **namespaces:** by default the selector only looks at pods in the new pod's own project. Here Redis lives in the `cache` project, so it must be listed.
- **namespaceSelector:** selects projects by their labels instead of by name. An empty selector `{}` means every project in the cluster.

`oc explain deployment.spec.template.spec.affinity.podAffinity --recursive` prints every field without opening the docs.

---

## 6. Pod Affinity Compared With Other Placement Tools

| Tool | Looks at | Typical use | Covered in |
|---|---|---|---|
| nodeSelector | Node labels, exact match | Run only on nodes labelled for this app | Earlier in this module |
| Node affinity | Node labels, with operators and weights | Prefer SSD nodes, require a zone | Earlier in this module |
| Pod affinity | Labels of pods already running | Keep an API near its cache | This topic |
| Pod anti-affinity | Labels of pods already running | Keep replicas apart for high availability | Next topic |
| Taints and tolerations | Node taints, pod tolerations | Reserve GPU or infra nodes | Later in this module |
| Topology spread constraints | Count of matching pods per domain | Even spread across zones | Later in this module |

These tools combine. A real deployment often has pod affinity toward its cache, anti-affinity against its own replicas and a toleration for a dedicated node pool, all in the same pod spec.

---

## 7. Vanya's Lunch Rush, Fixed Properly

Here is the full change Vanya shipped, start to finish, in about an hour including review.

1. **Measure first:** list pods with node names and map each node to its zone with `oc get nodes -L topology.kubernetes.io/zone`.
2. **Check the labels:** confirm the Redis pod carries `app=redis-cache` with `oc get pods -n cache --show-labels`.
3. **Write a preferred rule:** weight 100, topologyKey zone, and both the `orders` and `cache` projects in `namespaces`.
4. **Roll it out:** commit the change to Git and let the pipeline apply it. Because the rule is ignored during execution, existing pods only move when the rollout replaces them.
5. **Verify placement:** list pods with `-o wide` again and confirm new pods sit in the Redis zone.
6. **Watch the numbers:** compare p99 latency and inter zone transfer for a week.

```bash
oc rollout status deployment/order-api -n orders
oc get pods -n orders -l app=order-api -o custom-columns=POD:.metadata.name,NODE:.spec.nodeName
```

```plaintext
deployment "order-api" successfully rolled out
POD                          NODE
order-api-7d5b8c9f66-2hx4m   ip-10-0-14-77.ap-south-1.compute.internal
order-api-7d5b8c9f66-8kq7d   ip-10-0-21-130.ap-south-1.compute.internal
order-api-7d5b8c9f66-c9rtz   ip-10-0-33-18.ap-south-1.compute.internal
order-api-7d5b8c9f66-fw2pn   ip-10-0-14-77.ap-south-1.compute.internal
order-api-7d5b8c9f66-m6vjs   ip-10-0-21-130.ap-south-1.compute.internal
order-api-7d5b8c9f66-xl8bq   ip-10-0-33-18.ap-south-1.compute.internal
```

All six pods now ran on the three `ap-south-1a` nodes next to Redis. The next lunch rush peaked at 4,300 orders a minute with p99 latency at 205 ms, and the following month's inter zone transfer charge fell by more than 80 percent.

> 💡 **The trade off Vanya accepted**
> 
> Putting every replica in one zone removes zone redundancy for the order API. Vanya accepted it because the API could not work without that single Redis pod anyway, and because the rule is preferred: if ap-south-1a fails, new pods simply start in the other zones. For services with no single zone dependency, pod affinity is the wrong tool for spreading, which is exactly what anti-affinity solves.

---

## 8. Common Myths

**✅ Pros**

- Reality: running pods are never moved; the rule only applies when a pod is scheduled.
- Reality: a preferred rule is a weighted score, so other factors can still win.
- Reality: by default the selector only sees pods in the same project.
- Reality: pod affinity says nothing about node size or type; combine it with node affinity for that.

**❌ Cons**

- Myth: if the target pod moves, the affinity rule drags the other pods after it.
- Myth: weight 100 guarantees the pod lands next to its match.
- Myth: a labelSelector searches the whole cluster automatically.
- Myth: pod affinity also picks the right kind of node for you.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using required rules for a soft wish | Pods stay Pending whenever the target pod is restarting | Use preferred with a high weight unless co-location is truly mandatory |
| Forgetting the target's project | The selector finds nothing and the rule never matches | List the project in namespaces or use namespaceSelector |
| Typo in the label value | Required rule blocks every node; preferred rule silently does nothing | Copy labels from `oc get pods --show-labels` |
| Using hostname when zone is enough | All replicas crowd onto one node and fight for its CPU | Pick the widest topologyKey that still gives the benefit |
| Expecting existing pods to move | Placement looks unchanged after the edit | Let a rollout replace pods, then verify with -o wide |

---

## 10. Interview Questions on This Topic

Scheduling questions come up in most OpenShift interviews, usually right after node affinity. The strong answer below names the fields, explains the trade off and backs it with a real decision.

| Question | What a strong answer includes |
|---|---|
| What is pod affinity? | Placement based on labels of pods already running, within a topology domain |
| Required vs preferred? | Filter versus weighted score, Pending versus best effort |
| What does topologyKey do? | Names a node label; nodes sharing its value form one domain |
| What does IgnoredDuringExecution mean? | Running pods are not evicted or moved if the rule stops being true |
| Why is my pod Pending? | Read FailedScheduling events; check labels, project scope and that the target pod exists |

#### A weak answer and a strong one

> Pod affinity is used to put pods together on the same node so they work faster.

> Pod affinity schedules a pod into a topology domain, chosen by topologyKey, where pods matching a label selector already run. Required terms filter nodes and can leave pods Pending; preferred terms add a weight from 1 to 100 to the score. I used a preferred zone rule to keep an API in the same AWS zone as its Redis cache, which cut p99 latency and inter zone transfer, and I chose preferred because a required rule left pods Pending while Redis restarted.

---

## 11. Try This Today

Practise pod affinity for free in about 20 minutes on the Red Hat Developer Sandbox, a free OpenShift environment you sign up for with a Red Hat account.

- **Start a target pod:** `oc create deployment cache --image=registry.access.redhat.com/ubi9/ubi-minimal -- sleep infinity`, which labels it `app=cache`.
- **Write a follower:** create a Deployment with 3 replicas and a required pod affinity rule on `app=cache` with `topologyKey: kubernetes.io/hostname`.
- **Check placement:** run `oc get pods -o wide` and confirm every follower shows the same NODE as the cache pod.
- **Break it on purpose:** scale the cache to 0, delete one follower pod and read the FailedScheduling event with `oc describe pod`.
- **Then soften it:** change the rule to preferred with weight 100 and watch the Pending pod start.

The sandbox does not let you list nodes, but the NODE column on your own pods is enough for this exercise.

---

## 12. Key Takeaways

- Pod affinity places a pod near pods that match a label selector, within a domain set by topologyKey.
- Required rules filter nodes and can leave pods Pending; preferred rules add a weight from 1 to 100 to the score.
- Running pods are never moved by affinity rules; changes apply only when pods are scheduled again.
- The selector only sees the pod's own project unless you set namespaces or namespaceSelector.
- Choose the widest topologyKey that still gives the benefit, and verify placement with oc get pods -o wide.
- Next up is **Pod anti-affinity**, which uses the same fields in reverse to keep replicas apart so one node or zone failure cannot take them all down.
