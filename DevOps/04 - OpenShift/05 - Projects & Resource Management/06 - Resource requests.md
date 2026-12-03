# Resource requests

*OpenShift › Projects & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-resource-requests

Kian was a platform engineer at an online grocery delivery company in Hyderabad. The apps ran on an OpenShift cluster on AWS with six worker nodes, each with 4 vCPU and 16 GiB of memory. Every Friday at 7 PM the company ran a flash sale, and the team scaled the `order-service` deployment from 5 to 14 replicas half an hour before it started.

One Friday, only 5 of the 14 pods came up. The other 9 sat in *Pending*. Kian ran `oc adm top nodes` and saw every worker at about 35% CPU. The nodes were nearly idle, yet OpenShift refused to place a single extra pod. For 25 minutes of the dinner rush the five running pods were overloaded, about 3,100 orders failed at checkout, and the business lost roughly ₹11 lakh in orders.

The cause was one block of YAML copied from an old template a year earlier: every `order-service` pod asked for 2 full CPUs and 4 GiB of memory, while it really used about 150m CPU and 600 MiB. The scheduler did exactly what it was told. This topic explains what that block means and how to set it properly.

![Map of this topic. A black header node reads Resource requests and points to six parts. What a request is, a reservation and not usage. Requests in YAML, with CPU and memory units. How the scheduler uses them, fit or Pending. Requests on the node, CPU weight, eviction and QoS. Picking the numbers, measure and then reserve. And interview questions, what they really ask.](../images/openshift-resource-requests/1796026806608-585072681.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Resource Request Is

> 💡 **In one line**
> 
> A resource request is the amount of CPU and memory a container asks OpenShift to reserve for it; the scheduler only places the pod on a node that still has that much unreserved capacity, and the node then uses the request to share CPU and decide eviction order.

A request is a **reservation**, not a measurement. When a pod requests 2 CPUs, the scheduler subtracts 2 CPUs from that node's free capacity on paper, whether the app uses 2 CPUs or 0.1 CPU. That is why Kian's nodes looked idle on the graphs but full to the scheduler.

Requests are set per container, under `resources.requests`. A pod's request is the sum of its containers' requests. Requests are a plain Kubernetes feature, and OpenShift adds project level controls on top, such as quotas and limit ranges, which decide what requests a project may use and what defaults it gets.

> Graphs show what pods use. The scheduler only looks at what pods asked for.

---

## 2. Requests in YAML and Their Units

Here is the corrected `order-service` deployment. Only the `resources` block matters for this topic.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-service
  namespace: orders
spec:
  replicas: 14
  selector:
    matchLabels:
      app: order-service
  template:
    metadata:
      labels:
        app: order-service
    spec:
      containers:
        - name: order-service
          image: quay.io/freshkart/order-service:4.12.0
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 300m
              memory: 768Mi
```

*Each container declares its own requests. This pod reserves 300 millicores of CPU and 768 MiB of memory.*

CPU and memory use different units, and mixing them up is one of the most common bugs in production YAML.

| Value | Means | Notes |
|---|---|---|
| cpu: 1 | One vCPU or one core | Same as 1000m |
| cpu: 250m | A quarter of a CPU | m means millicores, 1/1000 of a CPU |
| cpu: 0.5 | Half a CPU | Stored and shown as 500m |
| memory: 768Mi | 768 mebibytes | Mi and Gi are powers of 1024 |
| memory: 768M | 768 megabytes | M and G are powers of 1000, slightly smaller |
| memory: 768m | 0.768 bytes | Lowercase m on memory is a bug, never what you want |

---

## 3. How the Scheduler Uses Requests

When a pod is created, the scheduler looks at every node's **allocatable** capacity, which is the node's total CPU and memory minus what is reserved for the operating system and the kubelet. It subtracts the requests of all pods already placed there. If the new pod's requests fit, the node passes the filter. Among the nodes that pass, the scheduler scores them and binds the pod to the best one.

![Scheduling flow from top to bottom. A white node: a new pod requests cpu 300m and memory 768Mi. It goes to the yellow scheduler filter, which takes each node's allocatable capacity minus requests already placed. A yellow decision asks: room on any node? If yes, the pod is bound to the best node and the kubelet starts the containers, shown in black. If no, the pod stays Pending with a FailedScheduling event, shown in grey.](../images/openshift-resource-requests/1796026807962-853117697.png)

*The scheduler compares requests with what is left on paper. Real usage plays no part.*

This is what Kian saw on one worker that Friday. The output is from an OpenShift 4 worker on AWS; your node names and numbers will differ.

```bash
oc describe node ip-10-0-141-27.ap-south-1.compute.internal | grep -A 9 'Allocated resources'
```

*The Allocated resources section shows the sum of requests and limits of all pods on the node.*

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests       Limits
  --------           --------       ------
  cpu                3410m (97%)    6200m (177%)
  memory             10752Mi (72%)  16Gi (110%)
  ephemeral-storage  0 (0%)         0 (0%)
  hugepages-1Gi      0 (0%)         0 (0%)
  hugepages-2Mi      0 (0%)         0 (0%)
```

CPU requests were at 97% of the 3500m allocatable, so a new pod asking for 2000m could not fit, even though `oc adm top` showed real CPU use near 35%. The Pending pods carried this event:

```bash
oc describe pod order-service-6c9d7f5b8-7xwqp -n orders | tail -4
```

```plaintext
Events:
  Type     Reason            Age   From               Message
  ----     ------            ----  ----               -------
  Warning  FailedScheduling  3m    default-scheduler  0/9 nodes are available: 3 node(s) had untolerated taint {node-role.kubernetes.io/master: }, 6 Insufficient cpu. preemption: 0/9 nodes are available: 3 Preemption is not helpful for scheduling, 6 No preemption victims found for incoming pod.
```

> **Note**
> 
> *Insufficient cpu* in a FailedScheduling event almost always means requests, not real load. Check the Allocated resources section before you add nodes.

---

## 4. What Requests Do on the Node

Requests matter after scheduling too. The kubelet turns them into Linux cgroup settings and uses them when the node runs short.

![How the node uses requests, from top to bottom. A white node: container requests of cpu 300m and memory 768Mi. These go to the yellow kubelet on the node, which turns requests into cgroup settings. It splits into two white nodes. CPU request, which becomes a CPU weight under contention. Memory request, which sets eviction order under pressure. Both lead to the black QoS class node: Guaranteed, Burstable or BestEffort.](../images/openshift-resource-requests/1796026809314-122704066.png)

*One request block drives CPU sharing, eviction order and the pod's QoS class.*

- **CPU request:** becomes a CPU weight in the container's cgroup. When the node's CPU is busy, containers get CPU time in proportion to their requests. When the node is quiet, a container can use spare CPU beyond its request.
- **Memory request:** is not enforced as a cap. It matters when the node runs low on memory: the kubelet evicts pods whose usage is above their request first, and pods using less than they requested are evicted last.
- **QoS class:** OpenShift assigns one of three classes from the requests and limits of all containers in the pod.

| QoS class | When a pod gets it | Under memory pressure |
|---|---|---|
| Guaranteed | Every container has CPU and memory requests equal to limits | Evicted last |
| Burstable | At least one container has a request or limit, but not Guaranteed | Evicted if above its request |
| BestEffort | No container has any request or limit | Evicted first |

---

## 5. Setting and Checking Requests With oc

You can edit YAML in Git, which is the right long term home, or change a live deployment with `oc set resources` during an incident and copy the change back to Git afterwards.

```bash
oc set resources deployment/order-service -n orders -c order-service --requests=cpu=300m,memory=768Mi
```

*This patches the pod template, so the deployment rolls out new pods with the new requests.*

```plaintext
deployment.apps/order-service resource requirements updated
```

#### Read back what is set and the QoS class

```bash
oc get deployment order-service -n orders -o jsonpath='{.spec.template.spec.containers[0].resources}{"\n"}'
oc get pod order-service-7f4b9c6d8-k2mzs -n orders -o jsonpath='{.status.qosClass}{"\n"}'
```

```plaintext
{"requests":{"cpu":"300m","memory":"768Mi"}}
Burstable
```

#### Compare with real usage

```bash
oc adm top pods -n orders -l app=order-service
```

```plaintext
NAME                            CPU(cores)   MEMORY(bytes)
order-service-7f4b9c6d8-k2mzs   152m         598Mi
order-service-7f4b9c6d8-p8vtn   161m         611Mi
order-service-7f4b9c6d8-x4qlr   147m         589Mi
```

If the project has a ResourceQuota on `requests.cpu` or `requests.memory`, a pod with no requests is rejected unless a LimitRange in the project fills in a default. For a deployment the error shows up in the ReplicaSet events, with a message like `failed quota: compute-resources: must specify requests.cpu for: order-service`.

---

## 6. Picking the Right Numbers

A good request is close to what the container really needs at a normal busy time, plus some headroom. Too high wastes nodes and causes Pending pods. Too low packs too many pods on a node, so they fight for CPU and get evicted first when memory runs short.

Measure before you guess. With OpenShift monitoring you can run this query in the console under *Observe* then *Metrics* to see the 95th percentile CPU use over a week:

```plaintext
quantile_over_time(0.95, rate(container_cpu_usage_seconds_total{namespace="orders",container="order-service"}[5m])[7d:5m])
```

*PromQL: per pod CPU use at the 95th percentile over 7 days, sampled every 5 minutes.*

You can also install the Vertical Pod Autoscaler Operator from OperatorHub and run it in recommendation only mode, so it suggests numbers without restarting anything.

```yaml
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata:
  name: order-service-vpa
  namespace: orders
spec:
  targetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: order-service
  updatePolicy:
    updateMode: "Off"
```

*updateMode Off means the VPA only writes recommendations into its status.*

```bash
oc describe vpa order-service-vpa -n orders | grep -A 6 'Target:'
```

```plaintext
      Target:
        Cpu:     182m
        Memory:  641728512
      Uncapped Target:
        Cpu:     182m
        Memory:  641728512
```

641728512 bytes is 612 MiB. Kian rounded up to 300m CPU and 768Mi memory, which leaves room for the Friday peak without reserving 2 full cores per pod.

> 💡 **Requests and autoscaling**
> 
> The Horizontal Pod Autoscaler measures CPU utilisation as a percentage of the request. A pod using 150m with a 2000m request shows 7.5%, so an HPA targeting 70% would never scale it out. Honest requests make autoscaling work too.

---

## 7. Kian's Friday, Replayed Properly

The next Friday went very differently. Here is the order Kian followed, and you can reuse it for any service.

1. **Spot the signal:** pods Pending with *Insufficient cpu* while `oc adm top nodes` shows low use.
2. **Check reservations:** `oc describe node` showed CPU requests at 97% of allocatable.
3. **Measure real need:** `oc adm top pods`, a week of PromQL data and the VPA target, all near 180m CPU and 610 MiB.
4. **Set honest requests:** 300m CPU and 768Mi memory in the deployment YAML in Git.
5. **Roll out:** the pipeline applied the change and the deployment replaced pods one by one.
6. **Verify:** all 14 replicas Running, node CPU requests down to about 45%, no FailedScheduling events.

14 pods at 300m reserve 4.2 CPUs in total, against 28 before. The sale ran with zero failed checkouts, and the team cancelled a request for three extra worker nodes that nobody needed.

---

## 8. Common Myths

**✅ Pros**

- Reality: requests reserve capacity on paper; real usage can be far lower or higher.
- Reality: a container can use spare CPU above its request when the node is quiet.
- Reality: pods without requests are BestEffort and are the first to be evicted.
- Reality: Pending with Insufficient cpu often means inflated requests, not a small cluster.

**❌ Cons**

- Myth: a request is how much the app uses.
- Myth: a CPU request is a hard cap on CPU.
- Myth: leaving requests out is safer because the pod can use anything.
- Myth: Pending pods always mean you need more nodes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying requests from another service | Huge reservations, Pending pods, wasted nodes | Measure each service and size it separately |
| Writing memory: 512m | Means half a byte, so the pod is rejected or useless | Use Mi or Gi for memory |
| No requests at all | BestEffort pods, noisy neighbours, early eviction | Set requests on every container |
| Adding nodes to fix Pending pods | Bills go up while nodes stay idle | Check Allocated resources first |
| Setting requests once and forgetting | Traffic grows and requests drift from reality | Review usage after each big release |

---

## 10. Interview Questions on This Topic

Requests come up in nearly every OpenShift or Kubernetes interview, often as a troubleshooting scenario.

| Question | What a strong answer includes |
|---|---|
| What is a resource request? | A reservation used by the scheduler, set per container, not a cap |
| Why is a pod Pending with Insufficient cpu? | Sum of requests on nodes, allocatable, oc describe node |
| What does a CPU request do at runtime? | CPU weight in the cgroup, shares CPU under contention |
| What are the QoS classes? | Guaranteed, Burstable, BestEffort, and eviction order |
| How do you choose request values? | Measure with metrics or VPA, add headroom, review often |

#### A weak answer and a strong one

> A request is the amount of CPU and memory the pod uses. If pods are Pending we add more nodes.

> A request is a reservation per container. The scheduler only places a pod where allocatable minus existing requests still fits it, so pods can be Pending on idle nodes. At runtime the CPU request becomes a cgroup weight and the memory request sets eviction order. I once found 9 Pending pods caused by a 2 CPU request on a service using 150m, measured the real need with oc adm top and VPA, and set 300m.

The second answer separates reservation from usage, explains both the scheduling and the runtime side, and ends with a real fix with numbers.

---

## 11. Try This Today

You can do this free on the Developer Sandbox for Red Hat OpenShift, or on OpenShift Local on your laptop.

- **Deploy:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=2`.
- **Check the class:** read the pod's `.status.qosClass`. If your project has a LimitRange it may already show Burstable.
- **Set requests:** `oc set resources deployment/web --requests=cpu=100m,memory=128Mi` and read the class again.
- **Break it on purpose:** set `--requests=cpu=50`. On OpenShift Local the new pod goes Pending with a FailedScheduling event; on the Sandbox the project quota or limit range rejects it, and the ReplicaSet events say why.
- **Clean up:** set the request back to 100m and delete the deployment.

---

## 12. Key Takeaways

- A request reserves CPU and memory for a container; it is not a measurement of use.
- The scheduler places a pod only where allocatable minus existing requests still fits it.
- Insufficient cpu on idle nodes usually means inflated requests; check Allocated resources.
- CPU requests set CPU weight under contention, memory requests set eviction order, and both set the QoS class.
- Measure with oc adm top, Prometheus or VPA, then set honest requests with headroom.
- Next up is **Resource limits**, which covers the hard ceilings that stop a container from using too much CPU or memory.
