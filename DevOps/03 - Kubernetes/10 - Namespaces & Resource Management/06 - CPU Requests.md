# CPU Requests

*Kubernetes › Namespaces & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-cpu-requests

Aarav was the only platform engineer at a food delivery startup in Pune. The whole product ran on an Amazon EKS cluster with three worker nodes of 4 vCPU each. The `order-api` Deployment had six replicas, and nobody had ever written a `resources` section for it. It worked fine for months, so nobody worried.

Then one Friday at 8:15 PM, right in the dinner rush, the finance team's new `report-builder` job started on the same nodes. That job had been given a CPU request of 2 full cores. Within minutes the p99 latency of `order-api` jumped from 180 ms to 3.1 seconds, and about 2,300 orders were stuck in checkout for 25 minutes. The Horizontal Pod Autoscaler did nothing at all, and its target column just said `<unknown>`.

Aarav spent that night learning why a few lines of YAML decide who gets the CPU when a node is busy. This lesson walks through exactly what Aarav learned.

![Map of this topic. A black header node, CPU Requests, points to a dashed box with six parts. What a request is, millicores and not a cap. Setting and checking, with YAML, kubectl and QoS. Scheduler placement, allocatable minus requests. Right sizing, with kubectl top and the HPA. Sharing under load, through the cgroup CPU weight. And interview questions, what they really ask.](../images/kubernetes-cpu-requests/1796028718410-694528669.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a CPU Request Actually Is

> 💡 **In one line**
> 
> A CPU request is the amount of CPU a container says it needs, which the scheduler reserves on a node when placing the pod and which the kernel uses as that container's fair share when the node gets busy.

You met requests in general in **Resource Requests**. CPU is special because it is *compressible*. If a container wants more CPU than it can get, it simply runs slower. Nothing gets killed. That makes CPU requests about two things: placement and priority under contention.

Kubernetes measures CPU in cores. One CPU means one vCPU on a cloud VM or one hyperthread on a bare metal machine. You can write fractions with the `m` suffix, which means millicores, one thousandth of a CPU.

| You write | It means | Typical use |
|---|---|---|
| cpu: "2" or 2000m | Two full CPUs | Batch jobs, heavy Java services |
| cpu: "1" or 1000m | One full CPU | A busy API under real load |
| cpu: 500m or 0.5 | Half a CPU | A normal web service replica |
| cpu: 100m | One tenth of a CPU | Sidecars, small agents |
| cpu: 1m | Smallest allowed step | Precision finer than 1m is not allowed |

A request is **not** a maximum. A container with a 500m request can use 3 CPUs if the node has idle CPU. The ceiling is set by a CPU limit, which is a separate field covered in **Resource Limits**.

---

## 2. How the Scheduler Uses CPU Requests

The scheduler never looks at live CPU usage. It only does arithmetic on requests. For each node it takes the **allocatable** CPU, subtracts the requests of every pod already placed there, and checks whether the new pod's request still fits.

![Scheduler flow from top to bottom. A new pod requests cpu 500m. The scheduler filters nodes by allocatable CPU minus what is already requested, shown in yellow. If some nodes have room, it scores them and binds the best one. If no node has 500m free, the pod stays Pending with Insufficient cpu, shown in grey. When a node is chosen, the kubelet starts the pod and sets its cgroup CPU weight, shown as the black final step.](../images/kubernetes-cpu-requests/1796028719124-1754556.png)

*Placement is pure arithmetic on requests, never on live usage.*

Allocatable is smaller than the raw capacity, because the kubelet keeps some CPU back for the operating system and Kubernetes daemons. Check both on any cluster:

```bash
kubectl get nodes -o custom-columns=NAME:.metadata.name,CAPACITY:.status.capacity.cpu,ALLOCATABLE:.status.allocatable.cpu
```

*Raw CPUs versus what pods can actually request on each node.*

```plaintext
NAME                                         CAPACITY   ALLOCATABLE
ip-10-20-1-37.ap-south-1.compute.internal    4          3920m
ip-10-20-2-81.ap-south-1.compute.internal    4          3920m
ip-10-20-3-114.ap-south-1.compute.internal   4          3920m
```

This is from an EKS cluster in Mumbai with m5.xlarge nodes; your names and numbers will differ. To see how much of a node is already promised, look at the bottom of `kubectl describe node`:

```bash
kubectl describe node ip-10-20-1-37.ap-south-1.compute.internal | grep -A 6 "Allocated resources"
```

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests      Limits
  --------           --------      ------
  cpu                3450m (88%)   6 (153%)
  memory             5826Mi (40%)  9Gi (63%)
```

Only 470m is left on this node. A pod asking for 500m will not fit here, even if the node's real CPU usage is 20%. When no node fits, the pod stays Pending and the event says why:

```plaintext
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  12s   default-scheduler  0/3 nodes are available: 3 Insufficient cpu. preemption: 0/3 nodes are available: 3 No preemption victims found for incoming pod.
```

---

## 3. What Requests Do on the Node: Sharing Under Load

Once a pod is running, the kubelet turns its CPU request into a Linux cgroup setting. On older cgroup v1 nodes this is `cpu.shares`, where 1000m becomes 1024 shares and 500m becomes 512. On cgroup v2 nodes, which is the default on current Amazon Linux 2023, Ubuntu and Bottlerocket images, the same value is converted to `cpu.weight`. The idea is identical: a relative weight.

When the node has idle CPU, weights do nothing and everyone runs freely. When every CPU is busy, the kernel's scheduler splits CPU time in proportion to those weights. A container with a 2000m request gets about four times the CPU time of one with 500m.

![Flow in three rows. First row: all 4 CPUs are busy and every pod wants more, shown in black, then the kernel reads weights set from each request, shown in yellow. Second row: time is split by ratio, so 2000m gets four times what 500m gets, then a container with no request at all is BestEffort with the smallest weight, shown in grey. Last row: that container starves first, which is what happened to order-api at 8:15 PM, shown in black.](../images/kubernetes-cpu-requests/1796028719853-299075125.png)

*Requests only matter when the node is busy, and then they decide everything.*

This explains Aarav's Friday night. The `order-api` pods had no requests, so Kubernetes classed them as **BestEffort** and gave them the minimum possible weight. The `report-builder` job had a 2 CPU request and a huge weight. When both wanted CPU, the kernel did exactly what it was told and starved the checkout service.

> 💡 **Requests are a promise, not a speed**
> 
> A CPU request does not make a container faster. It promises that container a fair slice of CPU when the node is crowded. Without a request, a container has no promise at all.

---

## 4. Setting CPU Requests in a Manifest

Requests live per container under `resources.requests`. Here is the `order-api` Deployment as Aarav fixed it. Memory is set too, because a container with only a CPU request is still only partly sized; the next lesson covers memory.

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
      containers:
        - name: api
          image: registry.example.in/orders/order-api:2.14.0
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
            limits:
              memory: 512Mi
```

*Each replica reserves half a CPU. There is no CPU limit, so replicas can still burst into idle CPU.*

For a quick change without editing files, `kubectl set resources` patches the Deployment and triggers a rollout:

```bash
kubectl -n orders set resources deployment order-api -c api --requests=cpu=500m,memory=512Mi
kubectl -n orders get pods -l app=order-api -o custom-columns=NAME:.metadata.name,CPU_REQ:.spec.containers[0].resources.requests.cpu,QOS:.status.qosClass
```

```plaintext
NAME                         CPU_REQ   QOS
order-api-6d9c7b8f5d-2xkqp   500m      Burstable
order-api-6d9c7b8f5d-8hw4n   500m      Burstable
order-api-6d9c7b8f5d-cq7zr   500m      Burstable
```

The QoS class changed from BestEffort to **Burstable**. A pod becomes **Guaranteed** only when every container sets CPU and memory requests equal to their limits. One more rule to remember: if you set a CPU limit but no request, Kubernetes copies the limit into the request.

---

## 5. CPU Requests and the Autoscaler

This was the second half of Aarav's outage. The HPA measures CPU utilisation as a **percentage of the request**. No request means no denominator, so the HPA cannot calculate anything.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: order-api
  namespace: orders
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: order-api
  minReplicas: 6
  maxReplicas: 20
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
```

*Scale out when average usage passes 70% of the 500m request, which is 350m per pod.*

Before the fix, `kubectl get hpa` and `kubectl describe hpa` showed this:

```plaintext
NAME        REFERENCE              TARGETS              MINPODS   MAXPODS   REPLICAS   AGE
order-api   Deployment/order-api   cpu: <unknown>/70%   6         20        6          41d

  Warning  FailedGetResourceMetric  2m (x41 over 22m)  horizontal-pod-autoscaler  failed to get cpu utilization: missing request for cpu in container api of Pod order-api-7f9c6d5b8-k2x9q
```

To stop new pods in a namespace from ever arriving without a request, add a LimitRange that fills in a default:

```yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: default-cpu-request
  namespace: orders
spec:
  limits:
    - type: Container
      defaultRequest:
        cpu: 250m
      min:
        cpu: 50m
```

*Containers without a CPU request get 250m. Anything below 50m is rejected at admission.*

> **Note**
> 
> If the namespace has a ResourceQuota on requests.cpu, the API server rejects any pod that does not set a CPU request. A LimitRange default avoids those confusing rejections.

---

## 6. Right Sizing With Real Numbers

Aarav's first guess was 1 full CPU per replica. Two of the six replicas went Pending with *Insufficient cpu*, because the reservations no longer fitted next to `report-builder`. Guessing high wastes nodes; guessing low brings back starvation. Measure instead. With metrics-server installed:

```bash
kubectl -n orders top pod -l app=order-api
```

```plaintext
NAME                         CPU(cores)   MEMORY(bytes)
order-api-6d9c7b8f5d-2xkqp   412m         298Mi
order-api-6d9c7b8f5d-8hw4n   388m         305Mi
order-api-6d9c7b8f5d-cq7zr   251m         291Mi
```

These were taken at the Friday peak. Normal hours showed 120m to 180m. A good rule is to set the request near typical busy usage, not the absolute spike, and let the HPA add replicas for spikes. Aarav kept 500m: peak pods at 412m were at 82% utilisation, so the HPA would scale before they got squeezed.

| Request choice | What happens | Cost effect |
|---|---|---|
| No request | BestEffort, starves under load, HPA blind | Looks free, costs outages |
| Far too low, like 50m | Scheduler overpacks nodes, constant contention | Cheap until peak traffic |
| Near busy usage, like 500m | Fair share under load, HPA works | Balanced |
| Far too high, like 2 CPU | Pods go Pending, nodes sit idle | You pay for reserved but unused CPU |

For longer term tuning, the Vertical Pod Autoscaler in recommendation mode, or your monitoring stack's history, gives better numbers than a single snapshot.

---

## 7. Aarav's Fix, Step by Step

The following Friday went very differently. Here is what Aarav changed during the week:

1. **Measured:** one week of `kubectl top` and Prometheus data showed `order-api` using 150m normally and up to 420m at peak.
2. **Set requests:** 500m CPU and 512Mi memory on every `order-api` container.
3. **Right sized the job:** `report-builder` dropped from 2 CPU to 1 CPU and moved to 2 AM.
4. **Added a guard rail:** a LimitRange with a 250m default request in every application namespace.
5. **Checked the HPA:** `kubectl get hpa` now showed `cpu: 31%/70%` instead of unknown.
6. **Watched the peak:** at 8:30 PM the HPA scaled to 9 replicas, the cluster autoscaler added one node, and p99 stayed under 220 ms.

Not one order was stuck that night. The total change was about a dozen lines of YAML.

---

## 8. Common Myths

**✅ Pros**

- Reality: a request is a reservation and a weight; a container can use more when CPU is idle.
- Reality: the scheduler only adds up requests, so a node at 20% usage can still be full.
- Reality: without a request, a container is the first to starve when the node is busy.
- Reality: the HPA computes CPU utilisation against the request, so it needs one.

**❌ Cons**

- Myth: a CPU request caps how much CPU a container can use.
- Myth: the scheduler places pods based on how busy nodes really are.
- Myth: skipping requests gives a container more freedom.
- Myth: the HPA works fine on pods that have no requests.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving requests empty | BestEffort pods starve and the HPA shows unknown | Set a CPU request on every container |
| Copying peak usage as the request | Nodes fill up on paper and pods go Pending | Request busy usage and let the HPA handle spikes |
| Writing cpu: 500 instead of 500m | That asks for 500 CPUs and the pod never schedules | Always check the m suffix |
| Forgetting sidecars | Each sidecar container's request adds to the pod total | Size every container, including sidecars |
| Judging capacity by raw cores | Allocatable is lower than capacity | Plan with kubectl describe node numbers |

---

## 10. Interview Questions on This Topic

CPU requests come up in almost every Kubernetes interview, often as a debugging scenario.

| Question | What a strong answer includes |
|---|---|
| What does a CPU request do? | Reserves CPU for scheduling and sets the cgroup weight for sharing under contention |
| Request vs limit for CPU? | Request is a floor and a weight; limit is a ceiling enforced by throttling |
| Pod is Pending with Insufficient cpu but nodes look idle. Why? | Scheduler sums requests against allocatable, not live usage |
| Why does the HPA show unknown? | Utilisation is usage divided by request; missing request means no value |
| What is a millicore? | One thousandth of a CPU; 1m is the smallest precision allowed |

#### A weak answer and a strong one

> A CPU request is the CPU the pod gets. If you request 500m, the pod gets 500m.

> A CPU request does two jobs. The scheduler adds it up against node allocatable to decide placement, and the kubelet turns it into a cgroup weight so that under contention the container gets a fair share. It is not a cap, that is the limit. Our HPA once showed unknown because order-api had no requests, and during a dinner rush a batch job with a 2 CPU request starved it. Adding 500m requests fixed both.

The strong answer names both jobs of a request, separates it from a limit, and backs it up with a real incident.

---

## 11. Try This Today

Everything below runs free on your laptop with minikube, in about 20 minutes.

- **Start a cluster:** `minikube start --cpus=2` and then `minikube addons enable metrics-server`.
- **Check allocatable:** run `kubectl describe node minikube` and note the CPU allocatable and the Allocated resources section.
- **Force Pending:** run `kubectl run greedy --image=nginx --overrides='{"spec":{"containers":[{"name":"greedy","image":"nginx","resources":{"requests":{"cpu":"8"}}}]}}'` and read the FailedScheduling event with `kubectl describe pod greedy`.
- **Fix it:** delete the pod, create a Deployment with a 200m request, and check its QoS class with `kubectl get pod -o custom-columns=NAME:.metadata.name,QOS:.status.qosClass`.
- **Watch the HPA:** add an HPA at 50% and compare `kubectl get hpa` with and without the request.

---

## 12. Key Takeaways

- CPU is measured in cores and millicores; 500m is half a CPU and 1m is the finest step.
- The scheduler places pods by adding up requests against allocatable CPU, never by live usage.
- On the node, requests become cgroup weights that decide each container's share when CPU is scarce.
- Containers without requests are BestEffort, starve first, and break CPU based autoscaling.
- Size requests from measured busy usage, and let the HPA and cluster autoscaler handle peaks.
- Next up is **Memory Requests**, which covers the resource that cannot be squeezed, and why getting it wrong leads to evictions and OOM kills instead of slowdowns.
