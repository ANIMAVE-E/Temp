# Node Affinity

*Kubernetes › Scheduling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-node-affinity

Aadhya was an SRE at a UPI payments startup in Pune. The company ran its stack on Amazon EKS in the Mumbai region with six worker nodes: three on demand `m7i.xlarge` nodes and three cheaper spot nodes. The spot nodes saved about ₹27,000 a month, and nobody had thought much about which pods landed where. The scheduler usually picked the spot nodes because they had the most free room.

At 8:40 PM on a Saturday, AWS reclaimed all three spot nodes, which came from the same instance pool, with the usual two minute warning. Eleven of the twenty `payments-api` pods were running on those three nodes. The remaining nine pods could not carry the evening rush, the replacement pods sat in Pending while new nodes came up, and in six minutes about 2,300 UPI payments failed. The post mortem had one line that stung: "Our most critical service had no say in where it ran." This lesson is about giving it that say.

![Map of this topic. A black header node labelled Node Affinity points to six parts. Yellow: required rules, a hard filter on nodes, and preferred rules, where weights add to the score. White: node labels, what the rules match, and Aadhya's spot outage, where 11 payment pods were lost. White: operators and logic, In, NotIn, Gt, AND and OR. Grey: interview questions, what they really ask.](../images/kubernetes-node-affinity/1796028760865-858716167.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Node Affinity Actually Is

> 💡 **In one line**
> 
> Node affinity is a set of rules in a pod spec that tells the Kubernetes scheduler which nodes the pod must run on, or would prefer to run on, based on the labels those nodes carry.

You met `nodeSelector` in the previous topic. It works, but it only says "the node must have exactly this label with exactly this value". Node affinity is the richer version. It lives under `spec.affinity.nodeAffinity` and adds two big things: real operators such as `In`, `NotIn` and `Exists`, and the ability to say "I would like this, but do not block me if you cannot".

There are two rule types, and their long names describe exactly how they behave:

- **requiredDuringSchedulingIgnoredDuringExecution:** a hard rule. If no node matches, the pod stays Pending.
- **preferredDuringSchedulingIgnoredDuringExecution:** a soft rule with a weight. The scheduler tries to honour it but will place the pod elsewhere if it must.

The *IgnoredDuringExecution* part matters. The rules are checked only when the pod is scheduled. If someone changes a node's labels later, pods already running there are not evicted.

> nodeSelector says "only here". Node affinity can say "only here", "anywhere but there" and "here if possible".

---

## 2. Node Labels: What Affinity Matches Against

Affinity rules only look at labels. Kubernetes and your cloud provider put many labels on every node automatically, and you can add your own. Before writing any rule, check what labels your nodes really have.

```bash
kubectl get nodes -L eks.amazonaws.com/capacityType,topology.kubernetes.io/zone
```

*`-L` adds a column for each label key you list.*

On Aadhya's EKS cluster the output looked like this; your node names and versions will differ.

```plaintext
NAME                                         STATUS   ROLES    AGE   VERSION               CAPACITYTYPE   ZONE
ip-10-0-11-24.ap-south-1.compute.internal    Ready    <none>   41d   v1.33.5-eks-113cf36   ON_DEMAND      ap-south-1a
ip-10-0-12-87.ap-south-1.compute.internal    Ready    <none>   41d   v1.33.5-eks-113cf36   ON_DEMAND      ap-south-1b
ip-10-0-13-142.ap-south-1.compute.internal   Ready    <none>   41d   v1.33.5-eks-113cf36   ON_DEMAND      ap-south-1c
ip-10-0-11-201.ap-south-1.compute.internal   Ready    <none>   3d    v1.33.5-eks-113cf36   SPOT           ap-south-1a
ip-10-0-12-56.ap-south-1.compute.internal    Ready    <none>   3d    v1.33.5-eks-113cf36   SPOT           ap-south-1b
ip-10-0-13-9.ap-south-1.compute.internal     Ready    <none>   2d    v1.33.5-eks-113cf36   SPOT           ap-south-1c
```

| Label key | Set by | Typical values |
|---|---|---|
| kubernetes.io/hostname | Kubelet | The node's own name |
| kubernetes.io/arch | Kubelet | amd64, arm64 |
| kubernetes.io/os | Kubelet | linux, windows |
| topology.kubernetes.io/zone | Cloud provider | ap-south-1a, centralindia-1 |
| node.kubernetes.io/instance-type | Cloud provider | m7i.xlarge, Standard_D4s_v5 |
| eks.amazonaws.com/capacityType | EKS managed node groups | ON_DEMAND, SPOT |
| karpenter.sh/capacity-type | Karpenter | on-demand, spot |

Notice the case. Managed node groups use `SPOT` in capitals, while Karpenter uses lowercase `spot`. Label values are case sensitive, so copy them from the real output, never from memory. To add your own label, use `kubectl label nodes <node-name> team=payments`, though in the cloud it is better to set labels on the node group so new nodes get them too.

---

## 3. Required Rules: Hard Placement

Here is the rule Aadhya added to `payments-api`. It says the pod may only run on on demand nodes with an `amd64` CPU.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments-api
  namespace: payments
spec:
  replicas: 20
  selector:
    matchLabels:
      app: payments-api
  template:
    metadata:
      labels:
        app: payments-api
    spec:
      affinity:
        nodeAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            nodeSelectorTerms:
              - matchExpressions:
                  - key: eks.amazonaws.com/capacityType
                    operator: In
                    values:
                      - ON_DEMAND
                  - key: kubernetes.io/arch
                    operator: In
                    values:
                      - amd64
      containers:
        - name: api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments-api:4.12.0
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
```

*The affinity block sits in the pod template, so every replica gets the same rule.*

- **nodeSelectorTerms:** a list of terms. A node passes if it matches any one term.
- **matchExpressions:** the conditions inside one term. All of them must match.
- **key, operator, values:** the label key to check, how to compare it, and the values to compare against.

If no node satisfies a required rule, the pod does not fail. It waits in Pending, and the events tell you why.

```bash
kubectl -n payments describe pod payments-api-6d9f7b8c4-kq2lx | sed -n '/Events:/,$p'
```

```plaintext
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  14s   default-scheduler  0/6 nodes are available: 3 Insufficient cpu, 3 node(s) didn't match Pod's node affinity/selector. preemption: 0/6 nodes are available: 3 No preemption victims found for incoming pod, 3 Preemption is not helpful for scheduling.
```

Read it node by node: three spot nodes failed the affinity rule, and the three on demand nodes were full. Aadhya saw exactly this on the first rollout, which led to the node group change in section 7.

---

## 4. Preferred Rules: Soft Placement With Weights

Not every workload needs a hard rule. The nightly settlement report is a batch job that can retry, so it should use spot nodes when possible but still run if they are full.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: settlement-report
  namespace: reports
spec:
  schedule: "30 1 * * *"
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          affinity:
            nodeAffinity:
              preferredDuringSchedulingIgnoredDuringExecution:
                - weight: 90
                  preference:
                    matchExpressions:
                      - key: eks.amazonaws.com/capacityType
                        operator: In
                        values:
                          - SPOT
                - weight: 10
                  preference:
                    matchExpressions:
                      - key: topology.kubernetes.io/zone
                        operator: In
                        values:
                          - ap-south-1c
          containers:
            - name: report
              image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/settlement-report:2.3.1
              resources:
                requests:
                  cpu: "1"
                  memory: 2Gi
```

*Each preference has a weight from 1 to 100. A spot node in ap-south-1c matches both and collects 100.*

![How the scheduler uses node affinity, in two rows. Top row: a pod with affinity waits in the queue, the filter step, highlighted yellow, uses required rules to drop nodes, and the nodes left are those whose labels match. Bottom row: the score step, highlighted yellow, adds preferred weights, the highest total wins together with scores from other plugins, and finally the bind step, shown in black, places the pod there.](../images/kubernetes-node-affinity/1796028761779-28120028.png)

*Required rules act in the filter step. Preferred rules only add points in the score step.*

For every node that passed filtering, the scheduler adds up the weights of the preferences that node matches. That total is normalised and combined with scores from other plugins, such as the one that favours less loaded nodes. So a preferred rule tilts the decision; it does not dictate it. If the spot nodes are packed, the report runs on an on demand node and nobody gets paged.

---

## 5. Operators and How Terms Combine

| Operator | Node passes when | Example |
|---|---|---|
| In | The label value is one of the listed values | zone In ap-south-1a, ap-south-1b |
| NotIn | The label value is not in the list, or the label is missing | capacityType NotIn SPOT |
| Exists | The label key is present, any value | key gpu.example.com/model, no values |
| DoesNotExist | The label key is absent | key maintenance, no values |
| Gt | The value, read as an integer, is greater than the one given | example.com/disk-gb Gt 200 |
| Lt | The value, read as an integer, is less than the one given | example.com/cpu-gen Lt 6 |

`NotIn` and `DoesNotExist` give you anti affinity behaviour against nodes: "keep away from anything labelled spot". `Gt` and `Lt` need exactly one value that parses as an integer.

The logic rule that trips most people: terms are joined with OR, expressions inside a term are joined with AND.

![How nodeSelectorTerms combine. A black node labelled nodeSelectorTerms, a list of terms, points to two white terms side by side. Term 1 holds two expressions, capacityType In ON_DEMAND and arch In amd64, joined by AND. Term 2 holds node-role In payments. Both terms point, through arrows labelled OR, to a yellow result: the node passes if any one term matches.](../images/kubernetes-node-affinity/1796028762618-739394591.png)

*Inside a term everything must match. Across terms, any one is enough.*

So if you want "on demand AND amd64", both expressions go in the same `matchExpressions` list. If you accidentally write them as two separate terms, the rule becomes "on demand OR amd64", and an `amd64` spot node passes. Also, if a pod has both `nodeSelector` and required node affinity, the node must satisfy both.

---

## 6. Node Affinity Compared With Other Placement Tools

| Tool | Who decides | Hard or soft | Use it for |
|---|---|---|---|
| nodeSelector | The pod | Hard only | One or two simple exact label matches |
| Node affinity | The pod | Hard or soft | Choosing node groups, zones, arch, spot or on demand |
| Taints and tolerations | The node | Hard (NoSchedule) or soft (PreferNoSchedule) | Keeping other pods off special nodes |
| Pod affinity and anti affinity | The pod, based on other pods | Hard or soft | Placing pods near or away from other pods |
| Topology spread constraints | The pod | Hard or soft | Spreading replicas evenly across zones or nodes |

> **Note**
> 
> Node affinity attracts. It never repels. A rule on payments-api pulls those pods to on demand nodes, but it does nothing to stop a noisy batch pod from also landing there. For dedicated nodes you combine node affinity on your pods with a taint on the nodes.

---

## 7. Aadhya's Fix, Step by Step

Here is how the change went out the week after the outage.

1. **Check the labels:** `kubectl get nodes -L eks.amazonaws.com/capacityType` confirmed the exact value `ON_DEMAND`.
2. **Size the on demand group:** twenty pods at 500m CPU plus the other services already there did not fit on three nodes, so the managed node group grew from 3 to 5 nodes, about ₹26,000 more a month.
3. **Add the required rule** to `payments-api` and the preferred spot rule to the settlement CronJob.
4. **Roll out and watch:** `kubectl -n payments rollout status deploy/payments-api` until every new pod is running.
5. **Verify placement** with the command below.
6. **Add a policy check** in CI so any Deployment in the payments namespace without the rule fails review.

```bash
kubectl -n payments get pods -l app=payments-api -o custom-columns=NODE:.spec.nodeName --no-headers | sort | uniq -c
```

*Counts how many payments-api pods sit on each node.*

```plaintext
      4 ip-10-0-11-24.ap-south-1.compute.internal
      4 ip-10-0-11-77.ap-south-1.compute.internal
      4 ip-10-0-12-87.ap-south-1.compute.internal
      4 ip-10-0-13-142.ap-south-1.compute.internal
      4 ip-10-0-13-210.ap-south-1.compute.internal
```

Every pod was on one of the five on demand nodes. Because of IgnoredDuringExecution, the old pods on spot nodes did not move by themselves; the rollout replaced them, which is why step 4 matters.

> 💡 **What changed**
> 
> Nothing about the nodes themselves. The same spot nodes still saved money. What changed was that the critical service now declared where it was allowed to run, and the batch job declared where it preferred to run. Three weeks later AWS reclaimed two spot nodes during the evening peak. Two report pods restarted on their own, and the payments dashboard showed zero failed transactions.

---

## 8. Common Myths

**✅ Pros**

- Reality: preferred rules only add score; the pod can still land on a node that matches none of them.
- Reality: changing node labels later does not evict running pods; you need a rollout or a drain.
- Reality: node affinity only pulls your pods in; taints are what keep other pods out.
- Reality: separate terms are OR; put conditions in one matchExpressions list for AND.

**❌ Cons**

- Myth: a preferred rule with weight 100 guarantees placement.
- Myth: relabelling a node moves pods off it straight away.
- Myth: node affinity reserves nodes for your service.
- Myth: every expression anywhere in the rule must match.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Typing label values from memory, like Spot or on-demand | No node matches and every new pod stays Pending | Copy values from kubectl get nodes -L output |
| Splitting AND conditions into two terms | The rule becomes OR and pods land on wrong nodes | Keep related conditions in one matchExpressions list |
| Pinning with kubernetes.io/hostname | Pods go Pending when that node is replaced in an upgrade | Match a node group, zone or custom role label |
| Required rule without enough matching capacity | Rollouts stall with Insufficient cpu on the few matching nodes | Size the matching node group before switching the rule on |
| Expecting affinity to keep others off | Batch pods still fill the dedicated nodes | Add a taint to the nodes and a toleration to your pods |

---

## 10. Interview Questions on This Topic

Node affinity comes up whenever an interviewer moves from basic pods to scheduling, often with a spot instance or GPU scenario.

| Question | What a strong answer includes |
|---|---|
| Node affinity vs nodeSelector? | Operators, OR across terms, soft rules with weights; both must match if both are set |
| Required vs preferred? | Filter versus score, Pending versus best effort, weights 1 to 100 |
| What does IgnoredDuringExecution mean? | Rules are checked only at scheduling; label changes later do not evict pods |
| Pods are Pending after you add affinity. What do you check? | FailedScheduling events, exact label values, capacity on matching nodes |
| How do you dedicate nodes to one team? | Taint the nodes, tolerate in the pods, plus node affinity to pull them in |

#### A weak answer and a strong one

> Node affinity is like nodeSelector but more advanced. You use it to put pods on certain nodes.

> Node affinity matches pods to nodes by label, with operators like In, NotIn, Exists and Gt. Required rules filter nodes, so a pod stays Pending if nothing matches. Preferred rules add weighted points during scoring, so they are best effort. Terms are ORed and expressions inside a term are ANDed. After a spot reclaim took out half our payment pods, I made the payments service require on demand nodes and let batch jobs prefer spot.

The strong answer explains the scheduler phases, gets the AND and OR logic right and ends with a real reason the candidate used it.

---

## 11. Try This Today

Use kind, which runs a whole cluster inside Docker for free, to watch required affinity and IgnoredDuringExecution in action in about 15 minutes.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
  - role: worker
  - role: worker
```

*Save as kind-lab.yaml: one control plane and three workers.*

```bash
kind create cluster --name affinity-lab --config kind-lab.yaml
kubectl label node affinity-lab-worker disktype=ssd
kubectl label node affinity-lab-worker2 disktype=ssd
kubectl get nodes -L disktype
```

- **Step 1:** write a Deployment with 4 replicas of `nginx:1.27` and a required rule `disktype In ssd`, apply it and run `kubectl get pods -o wide`. No pod should land on `affinity-lab-worker3`.
- **Step 2:** change the value to `nvme` and apply again. The new pods stay Pending; read the FailedScheduling event.
- **Step 3:** put it back to `ssd`, then remove a label with `kubectl label node affinity-lab-worker disktype-`. The running pods stay where they are.
- **Step 4:** change it to a preferred rule with weight 50 and scale to 8 replicas. Some pods may now land on worker3.
- **Clean up:** `kind delete cluster --name affinity-lab`.

---

## 12. Key Takeaways

- Node affinity places pods on nodes by matching node labels, with richer operators than nodeSelector.
- Required rules filter nodes and leave pods Pending if nothing matches; preferred rules only add weighted score.
- Terms are ORed, expressions inside a term are ANDed, and label values are case sensitive.
- Rules are checked only at scheduling time, so label changes need a rollout to take effect.
- Node affinity attracts pods but never repels others; pair it with taints for dedicated nodes.
- Next up is **Pod Affinity**, which places pods based on where other pods are already running instead of on node labels.
