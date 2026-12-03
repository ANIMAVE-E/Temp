# Resource requests

*OpenShift › Performance Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-resource-requests-2

Esha ran the OpenShift platform at a lending app company in Chennai. Two days before the Diwali campaign, the marketing team was ready to launch personalised loan offers, and the `offer-engine` needed 30 new pods. Only 8 started. The other 22 sat in Pending with a message Esha would remember for a long time: `0/23 nodes are available: 20 Insufficient cpu`.

The cluster had 20 worker nodes, each with 8 vCPUs. Grafana showed real CPU use across all of them at just 18%. Yet the scheduler insisted the cluster was full, and the cluster autoscaler had already hit its maximum of 20 nodes. The quick fix on the table was to raise the maximum to 30 nodes, which would add about ₹2.4 lakh a month to the AWS bill. Esha wanted to know how a cluster could be 82% idle and 100% full at the same time.

![Map of this topic. A black header node says Resource requests and points to six parts. What requests drive, scheduling and scaling. Requests versus usage, the node view and PromQL. Setting good numbers, p95 plus headroom. Namespace guardrails, defaults and quotas. Esha's Diwali launch, 22 Pending pods placed. Interview questions, what they really ask.](../images/openshift-resource-requests-2/1796029247857-542012405.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Resource Request Is

> 💡 **In one line**
> 
> A resource request is the amount of CPU, memory or ephemeral storage that a container asks OpenShift to reserve for it; the scheduler only places a pod on a node with that much unreserved capacity, and the reservation holds whether the container uses it or not.

The key word is **reserve**. A request is not a measurement of what the container uses. It is a promise the scheduler makes and keeps. If a pod requests 2 CPUs and uses 0.2, those 2 CPUs are still gone from the node's books. No other pod can be scheduled into them.

That was Esha's mystery. Every service in the cluster had been created from one template that requested `cpu: 2` and `memory: 4Gi` "to be safe". The cluster was full of promises, not of work.

---

## 2. What Requests Drive

Requests feed into more parts of OpenShift than most people expect.

![How requests drive scheduling. A new pod asks for 500m CPU and 1Gi memory. The scheduler filters nodes, highlighted in yellow, by allocatable capacity minus existing requests. If some nodes fit, it scores them and picks the best fit, then the black Bind node shows the node reserving the request. If no node fits, a dashed arrow leads to Pending with an Insufficient cpu event, which leads to the cluster autoscaler, in yellow, adding a worker node.](../images/openshift-resource-requests-2/1796029248558-727449177.png)

*Free capacity is allocatable minus the sum of requests, never minus real usage.*

- **Scheduling:** for each node, the scheduler subtracts the requests of every pod already there from the node's allocatable CPU and memory. If what is left is smaller than the new pod's request, the node is filtered out.
- **CPU sharing:** when a node is busy, CPU time is split in proportion to requests.
- **Eviction order:** under memory pressure, the kubelet evicts pods that use more memory than they requested first.
- **Horizontal Pod Autoscaler:** a target of 70% CPU means 70% of the request, so wrong requests make the HPA scale at the wrong time.
- **Cluster autoscaler:** adds nodes when pods are Pending for lack of requested capacity, and treats a node as underused based on its requests, not its real usage.
- **Quotas and cost reports:** ResourceQuota and most chargeback tools count requests, because requests are what a team actually takes from the cluster.

---

## 3. Requests Versus Real Usage

#### One node

```bash
oc describe node ip-10-0-48-201.ap-south-1.compute.internal | grep -A 8 'Allocated resources'
oc adm top node ip-10-0-48-201.ap-south-1.compute.internal
```

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests       Limits
  --------           --------       ------
  cpu                7310m (97%)    7 (93%)
  memory             19776Mi (66%)  18432Mi (61%)
  ephemeral-storage  0 (0%)         0 (0%)
NAME                                         CPU(cores)   CPU%   MEMORY(bytes)   MEMORY%
ip-10-0-48-201.ap-south-1.compute.internal   1288m        17%    11904Mi         40%
```

*From one of Esha's 8 vCPU workers. Requests say 97% full; real use is 17%.*

#### The whole cluster, by namespace

In the web console, open **Observe** and then **Metrics**. This query divides real CPU use by CPU requests for each namespace. A value of 0.1 means the namespace uses one tenth of what it reserved.

```plaintext
sum by (namespace) (rate(container_cpu_usage_seconds_total{container!=""}[30m]))
  /
sum by (namespace) (kube_pod_container_resource_requests{resource="cpu"})
```

```plaintext
{namespace="offers"}         0.09
{namespace="loans"}          0.14
{namespace="kyc"}            0.21
{namespace="notifications"}  0.06
```

*Results during a weekday afternoon peak. Anything under about 0.4 is worth a closer look.*

#### One namespace, pod by pod

```bash
oc get pods -n offers -o custom-columns='NAME:.metadata.name,CPU_REQ:.spec.containers[*].resources.requests.cpu,MEM_REQ:.spec.containers[*].resources.requests.memory'
oc adm top pods -n offers
```

```plaintext
NAME                            CPU_REQ   MEM_REQ
offer-engine-5c7d8f9b6-4hzkq    2         4Gi
offer-engine-5c7d8f9b6-m2x8d    2         4Gi
NAME                            CPU(cores)   MEMORY(bytes)
offer-engine-5c7d8f9b6-4hzkq    174m         612Mi
offer-engine-5c7d8f9b6-m2x8d    191m         640Mi
```

---

## 4. Setting Requests Correctly

A good request is close to what the container really needs at a normal busy time, with a little headroom. Too low and pods fight for CPU and get evicted first. Too high and you pay for empty reservations, as Esha was.

![Flow for choosing a request. Start at the black node: new or changed service. A yellow question asks whether there is usage data from a real peak. If no, load test first and rely on LimitRange defaults meanwhile, which then leads to the same next step. If yes, take the p95 usage at peak from the VPA or PromQL, in yellow. Then add 10 to 20 percent headroom and set the request. Finally, a black node: review every month, comparing requests against usage.](../images/openshift-resource-requests-2/1796029249351-31342056.png)

*Requests come from measurement, then get reviewed. Never from a template.*

Two rules surprise people when they write the YAML:

- **Init containers:** they run one at a time before the app starts, so the pod's effective request is the larger of the biggest init container request and the sum of the app containers. Below, that is `max(1, 0.3 + 0.05)`, so the pod reserves 1 full CPU on the node.
- **Sidecars count:** a log shipper or a service mesh proxy adds its own request to every pod. With 30 replicas, a 50m sidecar is 1.5 CPUs.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: offer-engine
  namespace: offers
spec:
  replicas: 4
  selector:
    matchLabels:
      app: offer-engine
  template:
    metadata:
      labels:
        app: offer-engine
    spec:
      initContainers:
        - name: db-migrate
          image: image-registry.openshift-image-registry.svc:5000/offers/offer-migrate:3.2.0
          resources:
            requests:
              cpu: "1"
              memory: 512Mi
      containers:
        - name: api
          image: image-registry.openshift-image-registry.svc:5000/offers/offer-engine:3.2.0
          resources:
            requests:
              cpu: 300m
              memory: 768Mi
              ephemeral-storage: 1Gi
            limits:
              memory: 768Mi
        - name: log-shipper
          image: image-registry.openshift-image-registry.svc:5000/offers/log-shipper:1.4.0
          resources:
            requests:
              cpu: 50m
              memory: 64Mi
            limits:
              memory: 128Mi
```

*An init container for migrations, the API with CPU, memory and ephemeral storage requests, and a small log shipper.*

```bash
oc set resources deployment/offer-engine -n offers -c api --requests=cpu=300m,memory=768Mi
oc rollout status deployment/offer-engine -n offers
```

*Changing requests changes the pod template, so OpenShift rolls out new pods.*

> **Note**
> 
> Ephemeral storage requests matter for pods that write a lot to their own filesystem, such as temporary upload files or local caches. Without one, the scheduler cannot account for that disk use, and the kubelet may evict the pod under disk pressure.

---

## 5. Namespace and Cluster Guardrails

Teams forget requests, copy old values, or ask for far too much. OpenShift gives you three tools to keep requests sane without reviewing every YAML by hand.

#### LimitRange: defaults for containers that set nothing

```yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: container-defaults
  namespace: offers
spec:
  limits:
    - type: Container
      defaultRequest:
        cpu: 100m
        memory: 256Mi
      default:
        memory: 512Mi
```

*Any container created without a request gets 100m CPU and 256Mi memory.*

#### ResourceQuota: a budget per namespace

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: compute-quota
  namespace: offers
spec:
  hard:
    requests.cpu: "16"
    requests.memory: 32Gi
    limits.memory: 40Gi
```

```bash
oc describe quota compute-quota -n offers
```

```plaintext
Name:            compute-quota
Namespace:       offers
Resource         Used   Hard
--------         ----   ----
limits.memory    18Gi   40Gi
requests.cpu     7400m  16
requests.memory  14Gi   32Gi
```

Once a quota tracks `requests.cpu`, every new pod in that namespace must declare a CPU request, or get one from a LimitRange. Otherwise the API server rejects it, and the ReplicaSet shows a `FailedCreate` event.

#### Cluster Resource Override Operator: deliberate overcommit

On clusters such as development environments where developers set only limits, the Cluster Resource Override Operator can calculate requests as a percentage of limits. Namespaces opt in with the label `clusterresourceoverrides.admission.autoscaling.openshift.io/enabled: "true"`.

```yaml
apiVersion: operator.autoscaling.openshift.io/v1
kind: ClusterResourceOverride
metadata:
  name: cluster
spec:
  podResourceOverride:
    spec:
      memoryRequestToLimitPercent: 50
      cpuRequestToLimitPercent: 25
      limitCPUToMemoryPercent: 200
```

*Requests become 50% of the memory limit and 25% of the CPU limit.*

| Tool | Scope | What it does to requests | Typical use |
|---|---|---|---|
| LimitRange | Namespace | Fills in defaults, can set min and max | Containers that forget requests |
| ResourceQuota | Namespace | Caps the total requested by a team | Fair sharing between teams |
| ClusterResourceOverride | Opted in namespaces | Derives requests from limits | Planned overcommit in dev clusters |
| VerticalPodAutoscaler | Workload | Recommends or applies requests | Right sizing from real usage |

---

## 6. Esha's Diwali Launch, Fixed Properly

Esha had less than two days, so the plan had to be quick and safe.

1. **Proved the gap:** the namespace PromQL showed every namespace using between 6% and 21% of its requested CPU.
2. **Found the source:** a shared Helm values file gave every service `cpu: 2` and `memory: 4Gi`.
3. **Measured real peaks:** VPAs in Off mode had been running for a month in the biggest namespaces, so their recommendations were ready.
4. **Set new requests:** p95 at peak plus 15% headroom; `offer-engine` went from 2 CPUs to 300m.
5. **Added guardrails:** a LimitRange with 100m and 256Mi defaults and a ResourceQuota in every team namespace.
6. **Let the autoscaler work:** once requests dropped, it removed nodes whose requested capacity fell below its threshold.

All 30 `offer-engine` pods were Running within an hour of the rollout, and the campaign launched on time. Over the next week, total CPU requests in the cluster fell from 138 cores to 58. The cluster autoscaler settled at 12 workers instead of 20, which saved about ₹1.9 lakh a month instead of adding ₹2.4 lakh.

> 💡 **What changed**
> 
> No pod became faster or slower. Real CPU use stayed at about 27 cores the whole time. Esha only changed what the pods promised to need, and the scheduler, the autoscaler and the bill all followed those promises.

---

## 7. Common Myths

**✅ Pros**

- Reality: the scheduler counts requests, so idle reserved CPU still blocks new pods.
- Reality: bigger requests than needed waste nodes and money without making anything safer.
- Reality: a pod with no request can be scheduled on a full node and evicted first.
- Reality: requests should be reviewed as traffic changes, not set once and forgotten.

**❌ Cons**

- Myth: if real CPU use is low, the cluster must have room for more pods.
- Myth: requesting extra CPU and memory is always the safe choice.
- Myth: leaving requests empty means the pod can use anything it likes, safely.
- Myth: requests are set once at launch and never need to change.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Same request for every service | Some pods starve, most waste capacity | Size each service from its own usage |
| No requests at all | Pods land on full nodes, get evicted first | Set requests or a LimitRange default |
| Forgetting init containers | Pods reserve far more than expected | Keep init requests modest, check the effective request |
| Ignoring sidecar requests | Small numbers multiply across replicas | Count sidecars in capacity planning |
| Judging capacity by usage graphs | Pending pods on a cluster that looks idle | Compare requests with allocatable too |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does a resource request do? | Reserves capacity, used by the scheduler, CPU sharing, eviction, HPA and quotas |
| Why can pods be Pending on an idle cluster? | Scheduler compares requests with allocatable, not real usage |
| How is a pod's effective request calculated? | Max of the largest init container and the sum of app containers, plus any pod overhead |
| How do you choose request values? | p95 at peak from VPA or PromQL, plus headroom, reviewed regularly |
| How do you enforce requests across teams? | LimitRange defaults, ResourceQuota budgets, override operator for planned overcommit |

#### A weak answer and a strong one

> Requests are the minimum resources a pod needs. I usually set them a bit high to be safe.

> A request is a reservation: the scheduler only places a pod where allocatable minus existing requests covers it, and the HPA, eviction order and quotas all use it too. Over requesting wastes nodes. On my last cluster, every service asked for 2 CPUs while using about 0.2, so 22 pods were Pending at 18% real usage. We set requests from VPA p95 values plus 15%, added LimitRanges and quotas, and went from 20 workers to 12.

The strong answer explains the mechanism, shows the cost of getting it wrong and backs it with numbers from real work.

---

## 10. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, which sets up a LimitRange and a ResourceQuota in your namespace, or OpenShift Local. About 15 minutes.

```bash
oc describe limitrange
oc describe quota
oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24
oc get pods -l app=web -o jsonpath='{.items[0].spec.containers[0].resources}'
```

*The last command shows the requests the LimitRange filled in for you.*

- **Step 1:** note the default requests the pod received even though you set none.
- **Step 2:** run `oc set resources deployment/web --requests=cpu=50`. In the sandbox the quota rejects it, so read the `FailedCreate` event with `oc get events`. On OpenShift Local the new pod goes Pending instead; read the `FailedScheduling` message with `oc describe pod`.
- **Step 3:** set a sensible request such as `cpu=100m`, confirm the pod runs, then compare it with `oc adm top pods`.
- **Clean up:** `oc delete deployment web`.

---

## 11. Key Takeaways

- A request is a reservation, held whether the container uses it or not.
- The scheduler, CPU sharing, eviction, the HPA, the cluster autoscaler and quotas all read requests.
- Pending pods on an idle looking cluster usually mean inflated requests.
- Set requests from p95 usage at peak plus headroom, and review them as traffic changes.
- Use LimitRange defaults and ResourceQuota budgets so no team can forget or hoard capacity.
- Next up is **Resource limits**, which covers the other half of the pod spec: the hard ceilings that throttle CPU and OOM kill containers, and when to set them.
