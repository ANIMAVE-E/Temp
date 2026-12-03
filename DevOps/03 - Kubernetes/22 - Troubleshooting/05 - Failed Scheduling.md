# Failed Scheduling

*Kubernetes › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-failed-scheduling

Esha was the only SRE on call at an edtech company in Pune on the morning a state board published its Class 12 results. At 9:58 AM traffic on the `results-api` service jumped nine times in two minutes. The Horizontal Pod Autoscaler did its job and asked for 40 replicas instead of 12. Twenty six new Pods came up. Fourteen sat in *Pending* and stayed there.

Students refreshing the page saw slow responses and the odd 503. The cluster autoscaler had already grown the EKS node group to its maximum of 30 nodes, so adding nodes was not an option. Esha's first instinct was to raise the limit and buy more machines, which would have cost about ₹40,000 more that month. Instead Esha opened one Pending Pod and read the line every Kubernetes engineer eventually learns to love: `0/30 nodes are available`. Twenty two minutes later all 40 Pods were Running, and not one extra node was bought. This lesson walks through how.

![Map of this topic. A black header node, Failed Scheduling, points to a dashed box with six parts. The scheduling cycle: filter, score, bind. Reading the message: 0/30 nodes available. Capacity and taints: requests and allocatable. Spread rules: anti-affinity and spread. Priority and events: preemption and event TTL. Interview questions: what they really ask.](../images/kubernetes-failed-scheduling/1796029414251-439743901.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a FailedScheduling Event Means

> 💡 **In one line**
> 
> A FailedScheduling event is the warning kube-scheduler records on a Pod when it checked every node in the cluster and found none that passed all its filters, and its message tells you exactly how many nodes failed and for which reason.

The earlier Pending Pods lesson listed the common causes. This one is about the evidence. When a Pod stays Pending because of scheduling, the scheduler is not silent. It writes an event with reason `FailedScheduling`, sets the Pod condition `PodScheduled` to `False` with reason `Unschedulable`, and puts the Pod back in a queue to retry later.

The key skill is reading that message like a report card. It never says "the cluster is full". It says how many nodes failed each check. Once you can read it, most scheduling problems take minutes, not hours.

---

## 2. How the Scheduler Decides

kube-scheduler watches for Pods with an empty `spec.nodeName`. For each one it runs a scheduling cycle made of plugins.

![The scheduling cycle from top to bottom. A new Pod with no nodeName yet goes into the scheduling queue, ordered by priority, then to the filter plugins, highlighted in yellow, which drop nodes that cannot fit. The flow then splits in two. On the left, when some nodes pass, score plugins rank the nodes left and bind gives the Pod a nodeName, shown in black. On the right, when zero nodes pass, PostFilter tries preemption, highlighted in yellow, and then FailedScheduling is recorded in grey while the Pod waits and retries.](../images/kubernetes-failed-scheduling/1796029415032-421705487.png)

*Filtering decides whether a Pod can run anywhere. Scoring only picks the best of the nodes that passed.*

- **Filter:** plugins such as NodeResourcesFit, TaintToleration, NodeAffinity, InterPodAffinity, PodTopologySpread and VolumeBinding each say yes or no for every node.
- **Score:** the surviving nodes get points, and the highest scorer wins. Scoring never causes a failure.
- **PostFilter:** runs only when zero nodes passed. The default plugin tries preemption, which means evicting lower priority Pods to make room.
- **Bind:** the scheduler writes the chosen node into the Pod, and the kubelet on that node starts it.

So a FailedScheduling event always comes from the filter stage. Your job is to find which filter rejected which nodes.

---

## 3. Finding the Pods and Reading the Message

Esha started by listing only the stuck Pods. The outputs below are from an EKS 1.31 cluster; your names and numbers will differ.

```bash
kubectl get pods -n results --field-selector=status.phase=Pending
kubectl get events -n results --field-selector reason=FailedScheduling
```

*The field selector filters on the server, so this stays fast even with thousands of Pods.*

```plaintext
NAME                           READY   STATUS    RESTARTS   AGE
results-api-6c9f7d8b5d-2kq7x   0/1     Pending   0          22m
results-api-6c9f7d8b5d-8vbnm   0/1     Pending   0          22m
results-api-6c9f7d8b5d-tz4wp   0/1     Pending   0          22m

LAST SEEN   TYPE      REASON             OBJECT                             MESSAGE
41s         Warning   FailedScheduling   pod/results-api-6c9f7d8b5d-2kq7x   0/30 nodes are available: 4 Insufficient cpu, 26 node(s) didn't match pod anti-affinity rules. preemption: 0/30 nodes are available: 30 No preemption victims found for incoming pod.
```

For a single Pod, `kubectl describe pod` shows the same event with a repeat count, plus any message from the cluster autoscaler.

```bash
kubectl describe pod results-api-6c9f7d8b5d-2kq7x -n results | sed -n '/Events:/,$p'
```

```plaintext
Events:
  Type     Reason             Age                   From                Message
  ----     ------             ----                  ----                -------
  Warning  FailedScheduling   3m2s (x7 over 22m)    default-scheduler   0/30 nodes are available: 4 Insufficient cpu, 26 node(s) didn't match pod anti-affinity rules. preemption: 0/30 nodes are available: 30 No preemption victims found for incoming pod.
  Normal   NotTriggerScaleUp  2m40s (x12 over 21m)  cluster-autoscaler  pod didn't trigger scale-up: 1 max node group size reached
```

Read it in three parts. **0/30** means no node passed. Then come buckets: 4 nodes failed on CPU and 26 failed on anti-affinity. The buckets add up to the node count. Finally the **preemption** part says evicting other Pods would not help either. Here is what the common fragments mean.

| Message fragment | Filter that said no | What to check |
|---|---|---|
| Insufficient cpu / Insufficient memory | NodeResourcesFit | Pod requests versus node allocatable minus existing requests |
| node(s) had untolerated taint {key: value} | TaintToleration | Node taints and Pod tolerations |
| node(s) didn't match Pod's node affinity/selector | NodeAffinity | nodeSelector, required nodeAffinity and node labels |
| node(s) didn't match pod anti-affinity rules | InterPodAffinity | Required anti-affinity against Pods already on the node |
| node(s) didn't match pod topology spread constraints | PodTopologySpread | maxSkew, topologyKey and DoNotSchedule |
| node(s) had volume node affinity conflict | VolumeBinding | PersistentVolume zone versus node zone |
| node(s) were unschedulable | NodeUnschedulable | A cordoned node, for example after kubectl cordon |
| Too many pods | NodeResourcesFit | The node's Pod limit, often set by the CNI on cloud nodes |

---

## 4. Checking Capacity and Taints

The 4 nodes with `Insufficient cpu` were not out of CPU in the *top* sense. The scheduler only looks at **requests**, never live usage. Esha checked one node.

```bash
kubectl describe node ip-10-20-31-144.ap-south-1.compute.internal | grep -A 8 'Allocated resources'
```

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests      Limits
  --------           --------      ------
  cpu                3010m (76%)   5 (127%)
  memory             9452Mi (64%)  12Gi (83%)
  ephemeral-storage  0 (0%)        0 (0%)
  hugepages-1Gi      0 (0%)        0 (0%)
```

An m6i.xlarge on EKS has about 3920m of allocatable CPU. With 3010m already requested, only 910m is left, and each `results-api` Pod asked for 1500m. Meanwhile `kubectl top pods -n results` showed each Pod actually using around 380m at peak. The request was copied from an old load test and never revisited.

Taints and labels are the other quick checks. Custom columns keep the output readable.

```bash
kubectl get nodes -L topology.kubernetes.io/zone,node.kubernetes.io/instance-type
kubectl get nodes -o custom-columns=NAME:.metadata.name,TAINTS:.spec.taints[*].key
```

> **Note**
> 
> Requests are a promise, not a measurement. A node can be 20% busy on CPU and still reject every new Pod because its requests are already booked.

---

## 5. Anti-Affinity and Topology Spread

The bigger bucket was 26 nodes rejected by anti-affinity. Someone had added this rule months ago to make sure no two replicas shared a node.

```yaml
affinity:
  podAntiAffinity:
    requiredDuringSchedulingIgnoredDuringExecution:
      - labelSelector:
          matchLabels:
            app: results-api
        topologyKey: kubernetes.io/hostname
```

*Required anti-affinity on hostname means at most one results-api Pod per node, forever.*

With 30 nodes, a rule of one replica per node caps the Deployment at 30 Pods. Asking for 40 means at least 10 can never run, however long you wait. The cluster autoscaler saw this too, which is why it reported `max node group size reached`.

The goal behind the rule was resilience, not one Pod per node. `topologySpreadConstraints` express that goal without a hard cap.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: results-api
  namespace: results
spec:
  replicas: 40
  selector:
    matchLabels:
      app: results-api
  template:
    metadata:
      labels:
        app: results-api
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: results-api
        - maxSkew: 2
          topologyKey: kubernetes.io/hostname
          whenUnsatisfiable: ScheduleAnyway
          labelSelector:
            matchLabels:
              app: results-api
      containers:
        - name: api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/results-api:4.2.1
          resources:
            requests:
              cpu: 600m
              memory: 1Gi
```

*Zones stay balanced as a hard rule. Spread across nodes is a soft preference, so a busy day never blocks scheduling.*

- **maxSkew: 1 on zone with DoNotSchedule:** the three ap-south-1 zones never differ by more than one replica. Losing a zone still leaves two thirds of the Pods.
- **maxSkew: 2 on hostname with ScheduleAnyway:** the scheduler prefers spreading across nodes but will stack Pods rather than leave them Pending.
- **cpu: 600m:** about 1.5 times the measured peak, instead of a number copied from an old test.

---

## 6. Preemption, the Autoscaler and Expiring Events

#### Preemption

The tail of the message, `No preemption victims found for incoming pod`, means the scheduler tried PostFilter and found nothing lower priority to evict. Every Pod in the cluster had the same default priority of 0. A PriorityClass changes that.

```yaml
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: exam-critical
value: 100000
globalDefault: false
preemptionPolicy: PreemptLowerPriority
description: "Student facing APIs that may evict batch jobs"
```

*Pods that set priorityClassName: exam-critical can evict lower priority Pods when nothing else fits.*

Preemption is powerful and blunt. Use it for genuinely critical workloads, and protect important lower priority Pods with PodDisruptionBudgets, which the scheduler tries to respect but may still violate during preemption.

#### Cluster autoscaler

The cluster autoscaler only adds nodes when a new node of an existing group would let a Pending Pod schedule. `NotTriggerScaleUp` events tell you why it refused, for example the group is at its maximum, or a new node would fail the same taint or affinity check.

#### Events expire

Events are short lived. The API server deletes them after `--event-ttl`, which defaults to one hour. A Pod stuck since last night may show no events at all. The Pod condition stays, though.

```bash
kubectl get pod results-api-6c9f7d8b5d-2kq7x -n results -o jsonpath='{.status.conditions[?(@.type=="PodScheduled")].message}'
```

```plaintext
0/30 nodes are available: 4 Insufficient cpu, 26 node(s) didn't match pod anti-affinity rules. preemption: 0/30 nodes are available: 30 No preemption victims found for incoming pod.
```

---

## 7. Esha's Incident, Replayed Properly

![A triage flow in two rows. First row: find Pending Pods with a filter on phase, then read the event with kubectl describe, then group reasons by counting nodes per bucket, highlighted in yellow. Second row: check the big bucket by looking at taints, rules and requests, highlighted in yellow, then fix the cause instead of just adding nodes, and finally the Pod is Running with PodScheduled True, shown in black.](../images/kubernetes-failed-scheduling/1796029415870-394020616.png)

*Read the buckets before touching the node group. The biggest bucket is usually the real cause.*

1. **List:** `kubectl get pods -n results --field-selector=status.phase=Pending` showed 14 Pods.
2. **Read:** one event showed two buckets, 4 on CPU and 26 on anti-affinity, and the autoscaler at its maximum.
3. **Measure:** `kubectl top pods` showed about 380m CPU per Pod against a 1500m request.
4. **Fix the rule:** required anti-affinity was replaced with zone and hostname topology spread.
5. **Fix the request:** CPU request dropped to 600m and memory to 1Gi, based on real usage.
6. **Roll out and verify:** `kubectl rollout status deploy/results-api -n results` finished in about three minutes with 40 of 40 Pods Running.

> 💡 **What changed**
> 
> Esha did not buy a single extra node. The cluster had room all along. One rule capped the Deployment at 30 Pods and an inflated request wasted almost a third of every node. Reading the message first saved about ₹40,000 a month and the next results day too.

---

## 8. Common Myths

**✅ Pros**

- Reality: the scheduler counts requests, so a quiet node can still reject Pods.
- Reality: the message names every failing filter with a node count, so it points to the cause.
- Reality: adding nodes does not help when a rule, taint or selector rejects every node.
- Reality: the PodScheduled condition keeps the reason after events expire.

**❌ Cons**

- Myth: if kubectl top shows spare CPU, new Pods will always fit.
- Myth: FailedScheduling just means the cluster is full.
- Myth: the cluster autoscaler fixes every Pending Pod.
- Myth: no events means the Pod has no problem.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading only the first bucket | You fix CPU while 26 nodes still fail on affinity | Add up every bucket and start with the largest |
| Required anti-affinity on hostname for big Deployments | Replicas are capped at the node count | Use topology spread with ScheduleAnyway on hostname |
| Copying requests from an old load test | Nodes look full while CPU sits idle | Set requests from measured usage plus headroom |
| Raising the node group limit first | Money spent and Pods still Pending | Check NotTriggerScaleUp and the filters first |
| Relying only on kubectl get events | Old failures vanish after one hour | Read the PodScheduled condition or export events |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you debug a FailedScheduling event? | Read the buckets, match each to a filter, check requests, taints, labels and rules |
| Does the scheduler look at actual CPU usage? | No, only requests against allocatable |
| What does the preemption part of the message mean? | PostFilter tried to evict lower priority Pods and found no useful victims |
| Why might events be missing for a stuck Pod? | Default event TTL of one hour; use the PodScheduled condition |
| Anti-affinity or topology spread? | Spread gives balance with maxSkew and soft modes; required anti-affinity caps replicas |

#### A weak answer and a strong one

> If a Pod fails scheduling, the cluster probably does not have enough resources, so I would add more nodes.

> I read the FailedScheduling message as buckets. In one incident it said 4 nodes had Insufficient cpu and 26 failed anti-affinity, with the autoscaler at its maximum. The real cause was a one Pod per node rule and a request four times the real usage. I switched to topology spread, right sized the request, and all 40 replicas ran without new nodes.

The strong answer shows the candidate knows the message format, separates requests from usage, and fixes the cause instead of buying capacity.

---

## 11. Try This Today

Reproduce an anti-affinity failure for free on your laptop with kind. It takes about 15 minutes.

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
  - role: worker
```

*Save as kind.yaml. One control plane node and two workers.*

```bash
kind create cluster --name sched-lab --config kind.yaml
kubectl create deployment spread-lab --image=nginx:1.27 --replicas=3 --dry-run=client -o yaml > lab.yaml
```

- **Edit lab.yaml:** add the required anti-affinity block from section 5, with the label `app: spread-lab`, then run `kubectl apply -f lab.yaml`.
- **Watch:** `kubectl get pods -o wide` shows two Running Pods and one Pending.
- **Read:** `kubectl describe pod` on the Pending Pod. Expect a bucket for the control plane taint and a bucket of 2 for anti-affinity.
- **Fix:** swap the rule for topology spread on hostname with ScheduleAnyway, apply again, and watch the third Pod start.
- **Clean up:** `kind delete cluster --name sched-lab`.

```plaintext
0/3 nodes are available: 1 node(s) had untolerated taint {node-role.kubernetes.io/control-plane: }, 2 node(s) didn't match pod anti-affinity rules. preemption: 0/3 nodes are available: 1 Preemption is not helpful for scheduling, 2 No preemption victims found for incoming pod.
```

---

## 12. Key Takeaways

- FailedScheduling comes from the filter stage: no node passed every check.
- Read the message as buckets that add up to the node count, and start with the biggest one.
- The scheduler compares requests with allocatable, never live usage.
- Required anti-affinity on hostname caps replicas at the node count; topology spread is usually the better tool.
- Events expire after an hour by default, but the PodScheduled condition keeps the reason.
- Next up is **Node Not Ready**, which looks at what happens when a node itself stops reporting healthy and its Pods are at risk.
