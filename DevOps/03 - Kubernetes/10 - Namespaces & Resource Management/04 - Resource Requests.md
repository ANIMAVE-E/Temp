# Resource Requests

*Kubernetes › Namespaces & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-resource-requests

Kartik was an SRE at a food delivery startup in Hyderabad. The checkout service ran on a Kubernetes cluster of 12 worker nodes, each with 4 vCPU and 16 GiB of memory. Every Friday between 8 and 10 PM orders jumped about four times, and the Horizontal Pod Autoscaler added checkout pods to keep up. It had worked for a year.

Then one Friday at 8:40 PM, the autoscaler asked for 30 replicas and only 16 started. The other 14 sat in `Pending` with the message `Insufficient cpu`. Kartik opened the monitoring dashboard and could not believe it: the nodes were using only 35% of their CPU. Checkout latency crossed 6 seconds, and for about 11 minutes many customers saw a spinner instead of an order confirmation. The cause turned out to be one line copied from an old template months earlier: every checkout container asked for `cpu: "1"` and `memory: 2Gi`, while it really used about 180m of CPU and 300 MiB of memory. The cluster was empty in reality and full on paper.

![Map of this topic. At the top is Resource Requests. Below it are six parts: a reservation, not a usage cap. Writing requests with cpu and memory units. Scheduler math, allocatable minus requests. What requests do after scheduling: CPU weight, eviction and QoS. Right sizing with kubectl top and VPA. And interview questions, what they really ask.](../images/kubernetes-resource-requests/1796028885008-251737416.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Resource Request Is

> 💡 **In one line**
> 
> A resource request is the amount of CPU and memory a container asks Kubernetes to reserve for it, which the scheduler uses to choose a node with enough unreserved capacity and the node uses to share resources fairly under pressure.

A request is a **reservation**, not a cap. A container with a 250m CPU request can use 900m if the node has spare CPU. What the request guarantees is the other direction: once the pod lands on a node, that much is set aside for it, and the scheduler will not promise the same capacity to another pod.

This is the line that confused Kartik's dashboards. The scheduler never looks at actual usage. It only adds up requests. A node can be 35% busy in reality and 100% reserved on paper, and on paper is what decides where new pods go.

> Requests are what you booked. Usage is what you ate. The scheduler only reads the booking.

---

## 2. Writing Requests in a Manifest

Requests live under `resources.requests` on each container. Here is the corrected checkout Deployment.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout-api
  namespace: checkout
spec:
  replicas: 10
  selector:
    matchLabels:
      app: checkout-api
  template:
    metadata:
      labels:
        app: checkout-api
    spec:
      containers:
        - name: app
          image: registry.example.com/checkout-api:3.4.1
          resources:
            requests:
              cpu: 250m
              memory: 384Mi
            limits:
              memory: 768Mi
```

*deployment.yaml: requests sized from real usage, plus a memory limit, which the next topic covers.*

The units are where small typos cause big damage.

| You write | It means | Watch out for |
|---|---|---|
| cpu: "1" | One full vCPU or core | Same as 1000m |
| cpu: 250m | 250 millicores, a quarter of a core | cpu: 250 means 250 cores |
| cpu: "0.5" | Half a core, same as 500m | Values below 1m are not allowed |
| memory: 512Mi | 512 mebibytes, 536,870,912 bytes | Mi and Gi are powers of 2 |
| memory: 512M | 512 megabytes, 512,000,000 bytes | About 5% smaller than 512Mi |
| memory: 512m | 0.512 bytes | Lowercase m is milli, a classic bug |

A Pod's total request is the sum of its app containers, including sidecars such as a logging agent or a service mesh proxy. Init containers run one at a time before the app starts, so the scheduler takes the larger of the init container request and the app container sum. Forgetting a sidecar's request is a common way to under reserve a whole pod.

---

## 3. How the Scheduler Uses Requests

When a new pod arrives, the scheduler runs a filter called NodeResourcesFit. For every node it subtracts the requests of all pods already placed there from the node's **allocatable** capacity. If the new pod's requests do not fit in what remains, that node is out.

![Scheduler flow from top to bottom. A new pod in black requests 500m CPU and 512Mi. It goes to the scheduler filter, highlighted in yellow, which computes allocatable minus all requests. Two branches: Node A in grey has 300m CPU unreserved and leads to a grey box, skipped, Insufficient cpu. Node B in white has 1200m CPU unreserved and leads to the black outcome: scored and bound, the pod runs on Node B.](../images/kubernetes-resource-requests/1796028886755-237546185.png)

*Only nodes that pass the request filter are scored. Real usage plays no part in this step.*

When no node fits, the pod stays Pending and the scheduler explains why in the pod events. This is what Kartik saw on Friday night.

```bash
kubectl describe pod checkout-api-5d8f7c9b6-q7wlm -n checkout | tail -4
```

```plaintext
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  38s   default-scheduler  0/12 nodes are available: 12 Insufficient cpu. preemption: 0/12 nodes are available: 12 No preemption victims found for incoming pod.
```

Read *Insufficient cpu* as "not enough unreserved CPU", not "the CPU is busy". The fix is either smaller requests or more nodes. A cluster autoscaler such as Karpenter or the Cluster Autoscaler reacts to exactly these Pending pods by adding nodes, which costs money if the requests are inflated.

---

## 4. Reading a Node's Reservations

Allocatable is the node's capacity minus what is held back for the operating system, the kubelet and the eviction threshold. On a 4 vCPU node it is usually a little under 4000m. To see how much of it is already reserved, describe the node.

```bash
kubectl describe node ip-10-0-14-27.ap-south-1.compute.internal | grep -A8 'Allocated resources'
```

On an EKS node with 4 vCPU and 16 GiB during Kartik's incident, the output looked like this; your numbers will differ.

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests      Limits
  --------           --------      ------
  cpu                3620m (92%)   2 (51%)
  memory             9876Mi (67%)  14Gi (97%)
  ephemeral-storage  0 (0%)        0 (0%)
  hugepages-1Gi      0 (0%)        0 (0%)
  hugepages-2Mi      0 (0%)        0 (0%)
```

92% of CPU was reserved on a node that was 35% busy. Only 300m was left, so a pod asking for 1 CPU could never fit. To list what each pod asked for, custom columns are quicker than reading YAML:

```bash
kubectl get pods -n checkout -o custom-columns='NAME:.metadata.name,CPU_REQ:.spec.containers[*].resources.requests.cpu,MEM_REQ:.spec.containers[*].resources.requests.memory'
```

```plaintext
NAME                            CPU_REQ   MEM_REQ
checkout-api-5d8f7c9b6-2xkqp    1         2Gi
checkout-api-5d8f7c9b6-8hn4t    1         2Gi
checkout-api-5d8f7c9b6-q7wlm    1         2Gi
```

---

## 5. What Requests Do After Scheduling

Requests keep working after the pod is placed. The kubelet and the Linux kernel use them in three ways.

![What a request does after the pod is placed. At the top in black: container request. It branches three ways. The CPU request, in yellow, becomes the cgroup cpu.weight, and on a busy node CPU is shared by weight. The memory request, in yellow, sets the eviction order, and under memory pressure pods using more than their request go first. The QoS class, in white, comes from requests and limits, and BestEffort pods are evicted first while Guaranteed pods are evicted last.](../images/kubernetes-resource-requests/1796028888278-981564465.png)

*A request is a scheduling input first and a fairness rule on the node second.*

- **CPU:** the request becomes the container's cgroup `cpu.weight`. When the node's CPU is fully busy, each container gets CPU time in proportion to its request. When the node is idle, anyone can use the spare.
- **Memory:** a memory request does not lock RAM. But when the node runs short, the kubelet evicts pods whose usage is above their request first, ranked by priority and by how far over they are.
- **QoS class:** Kubernetes labels each pod from its requests and limits, and the class decides who goes first under pressure.

| QoS class | When a pod gets it | Under node memory pressure |
|---|---|---|
| Guaranteed | Every container sets CPU and memory requests equal to limits | Last to be evicted |
| Burstable | At least one request or limit is set, but not Guaranteed | Evicted if above its request |
| BestEffort | No requests or limits on any container | First to be evicted |

```bash
kubectl get pod checkout-api-5d8f7c9b6-2xkqp -n checkout -o jsonpath='{.status.qosClass}{"\n"}'
```

```plaintext
Burstable
```

---

## 6. Too High, Too Low, and Just Right

| Request setting | Scheduler sees | What happens in production |
|---|---|---|
| Far above real usage | Nodes full on paper | Pending pods, extra nodes, wasted money |
| Far below real usage | Plenty of room | Too many pods packed on a node, CPU contention, memory evictions |
| Missing entirely | Zero for that pod | BestEffort class, first to be evicted |
| Near typical usage, around p90 | Honest picture | Good packing, room to burst, predictable eviction |

Kartik's numbers made the cost concrete. Twelve nodes at 92% reserved and 35% used meant more than half of the paid capacity was booked but idle. On a cloud bill that is lakhs of rupees a year spent on reservations nobody uses.

---

## 7. Kartik's Fix: Right Sizing From Real Usage

On Monday Kartik replaced the guess with data.

```bash
kubectl top pods -n checkout --sort-by=cpu | head -4
```

```plaintext
NAME                           CPU(cores)   MEMORY(bytes)
checkout-api-5d8f7c9b6-8hn4t   212m         318Mi
checkout-api-5d8f7c9b6-2xkqp   187m         301Mi
checkout-api-5d8f7c9b6-q7wlm   164m         296Mi
```

`kubectl top` needs metrics-server and only shows the current moment, so Kartik also ran the Vertical Pod Autoscaler in recommendation only mode for a week. With `updateMode: "Off"` it watches usage and suggests requests without touching any pod.

```yaml
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata:
  name: checkout-api
  namespace: checkout
spec:
  targetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: checkout-api
  updatePolicy:
    updateMode: "Off"
```

*vpa.yaml: recommendations appear under status in kubectl describe vpa checkout-api.*

1. **Collect usage:** a week of Prometheus data and VPA recommendations, including two Friday peaks.
2. **Pick the request:** around the 90th percentile of CPU, 250m, and peak memory with headroom, 384Mi.
3. **Count the sidecars:** the mesh proxy got its own 50m and 64Mi request.
4. **Roll out gradually:** canary on one replica, then the rest with `kubectl apply -f deployment.yaml`.
5. **Check the nodes again:** `kubectl describe node` showed CPU reserved dropping from 92% to 41%.
6. **Test the peak:** a load test at four times traffic scaled to 30 replicas with zero Pending pods.

> 💡 **What changed**
> 
> The cluster did not get bigger. The bookings got honest. The next Friday the autoscaler reached 34 replicas without a single Pending pod, and two months later the team removed three nodes because the requests no longer needed them.

---

## 8. Common Myths

**✅ Pros**

- Reality: a container can use more than its request whenever the node has spare capacity.
- Reality: the scheduler adds up requests and ignores live usage completely.
- Reality: higher requests waste money and block scheduling without making the app faster on an idle node.
- Reality: requests also shape CPU sharing, eviction order and the QoS class after scheduling.

**❌ Cons**

- Myth: a request is the maximum a container can use.
- Myth: the scheduler places pods on the least busy node by CPU usage.
- Myth: bigger requests always mean better performance.
- Myth: requests matter only at scheduling time.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying requests from a template | Pods reserve 5x what they use and nodes fill on paper | Size from kubectl top, Prometheus or VPA |
| Writing memory: 256m | Requests 0.256 bytes, effectively nothing | Use Mi or Gi for memory |
| No requests at all | BestEffort pods are evicted first and packed blindly | Always set CPU and memory requests |
| Forgetting sidecar requests | Pod total is lower than reality | Give every container its own request |
| Reading Insufficient cpu as busy CPU | Hunting a load problem that does not exist | Compare Requests in describe node with real usage |
| Sizing only for quiet hours | Evictions and slow responses at peak | Include peak traffic in the data you size from |

---

## 10. Interview Questions on This Topic

Requests come up in almost every Kubernetes interview, usually followed by limits and QoS.

| Question | What a strong answer includes |
|---|---|
| What is a resource request? | A reservation the scheduler uses, not a usage cap |
| How does the scheduler use it? | Allocatable minus the sum of requests on each node, NodeResourcesFit filter |
| Pods are Pending with Insufficient cpu but nodes look idle. Why? | Requests far above usage; check Allocated resources |
| What does a CPU request do on the node? | Sets cgroup cpu.weight, proportional share under contention |
| How do requests affect eviction? | Pods above their memory request and BestEffort pods go first |
| How do you pick request values? | Measure usage over peaks, kubectl top, Prometheus, VPA in Off mode |

#### A weak answer and a strong one

> Requests are the minimum resources a pod needs, and Kubernetes gives it that much.

> A request is a reservation. The scheduler subtracts the sum of requests from each node's allocatable capacity and only places a pod where its requests fit, without looking at real usage. On the node, the CPU request becomes cgroup weight and the memory request decides eviction order and the QoS class. I once fixed Pending pods on nodes that were 35% busy by cutting a copied 1 CPU request to 250m based on a week of VPA recommendations.

The strong answer explains the scheduler math, what happens on the node and finishes with a real debugging story.

---

## 11. Try This Today

Use a free kind or minikube cluster on your laptop, about 20 minutes.

- **Check your node:** `kubectl describe node` and note the Allocatable cpu and memory values.
- **Book too much:** create a Deployment of 3 replicas with `cpu: "2"` requests on a small node and watch some pods stay Pending.
- **Read the reason:** `kubectl describe pod` on a Pending pod and find the Insufficient cpu event.
- **Fix the booking:** change the request to 100m, apply again and watch every pod start.
- **Compare paper and reality:** install metrics-server, then compare `kubectl top pods` with the Requests column of `kubectl describe node`.
- **Check QoS:** read `.status.qosClass` for a pod with no resources and for one with requests.

---

## 12. Key Takeaways

- A request is a reservation the scheduler uses, not a limit on what the container can use.
- The scheduler fits pods by allocatable minus the sum of requests and never looks at real usage.
- Insufficient cpu means not enough unreserved CPU, which often points at inflated requests.
- On the node, requests set CPU weight, memory eviction order and the pod's QoS class.
- Size requests from measured usage including peaks, and count every sidecar.
- Next up is **Resource Limits**, which covers the ceiling side: what happens when a container hits its CPU or memory limit.
