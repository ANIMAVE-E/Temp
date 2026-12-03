# top

*Kubernetes › kubectl*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-top

Aadhya was a platform engineer at an edtech company in Pune that ran live coding classes every evening. The platform sat on an Amazon EKS cluster in Mumbai with 6 worker nodes, each an `m5.xlarge` with 4 vCPUs and 16 GiB of memory. At 7 PM on a Thursday, about 38,000 students joined classes at once, and the `live-class-api` response time jumped from 180 ms to 2.4 seconds. Students saw a spinning wheel instead of their teacher's screen.

The team lead's first idea was simple: add 4 more nodes before the weekend batch, at roughly ₹13,000 a month each. Aadhya was not convinced. The Grafana dashboards showed the cluster as a whole at only 48% memory, which did not look like a cluster that needed more machines. Something was hot, but the averages were hiding where.

Aadhya opened a terminal and typed two short commands. In under a minute the answer was on the screen, and it had nothing to do with student traffic. This lesson walks through those two commands, what their numbers really mean, and how the same evening went once the cause was fixed properly.

![Map of this topic. A black header node, kubectl top, points to a dashed box with six parts. What top shows, live CPU and memory. Where numbers come from, the Metrics Server pipeline. The Node view, percent of allocatable. The Pod view, with sort, filter and containers. Usage versus requests, Aadhya's 7 PM slowdown. And interview questions, what they really ask.](../images/kubernetes-top/1796029292687-452004887.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl top Actually Does

> 💡 **In one line**
> 
> `kubectl top` shows the current CPU and memory usage of Nodes or Pods, read from the Kubernetes Metrics API, so you can see in seconds which machine or workload is consuming resources right now.

It has two forms. `kubectl top node` shows each Node, and `kubectl top pod` shows Pods in a namespace, or in all namespaces with `-A`. Each call prints one snapshot and exits. There is no history, no graph and no refresh loop.

That snapshot is the whole point. When something is slow at 7 PM, you do not need a week of data first. You need to know which Node is busy and which Pod on it is eating the CPU or memory. `top` answers that faster than any dashboard, because it needs nothing except kubectl access to the cluster.

> Dashboards tell you the cluster is unhappy. `kubectl top` tells you who is responsible.

---

## 2. Where the Numbers Come From

kubectl does not measure anything itself. It asks the API server for the `metrics.k8s.io` API, and that API is served by an add-on called **Metrics Server**.

![The metrics pipeline in two rows. Top row from left to right: containers, where Linux cgroups count usage. Then the kubelet on each node, which serves the /metrics/resource endpoint. Then Metrics Server, highlighted in yellow, which scrapes every kubelet every 15 seconds. An arrow goes down to the second row: the API server, which serves the metrics.k8s.io API. Then kubectl top and the HPA, shown in black, which read the latest numbers.](../images/kubernetes-top/1796029293481-712268096.png)

*Metrics Server keeps only the latest sample in memory. kubectl top reads that one sample.*

- **Kubelet:** on every Node collects CPU and memory for each container from the Linux cgroups and exposes them at `/metrics/resource`.
- **Metrics Server:** scrapes every kubelet, every 15 seconds by default, and keeps only the most recent values in memory. It is not a database.
- **API aggregation:** registers Metrics Server behind the API server as `v1beta1.metrics.k8s.io`, so it looks like any other Kubernetes API.
- **Consumers:** `kubectl top`, the Horizontal Pod Autoscaler and the Vertical Pod Autoscaler all read this same API.

GKE and AKS run Metrics Server for you. On EKS and on clusters you build yourself, you often install it. Check whether it is healthy before you trust any number. The output below is from Aadhya's EKS cluster; your age column will differ.

```bash
kubectl get apiservice v1beta1.metrics.k8s.io
kubectl get deployment metrics-server -n kube-system
```

*If AVAILABLE is not True, kubectl top will fail.*

```plaintext
NAME                     SERVICE                      AVAILABLE   AGE
v1beta1.metrics.k8s.io   kube-system/metrics-server   True        214d
NAME             READY   UP-TO-DATE   AVAILABLE   AGE
metrics-server   2/2     2            2           214d
```

If Metrics Server is missing, every top command prints `error: Metrics API not available`. For a Pod created a few seconds ago you may see `error: metrics not available yet`, because no scrape has happened since it started.

---

## 3. Reading kubectl top node

```bash
kubectl top node --sort-by=memory
```

*Sorting puts the busiest Node first.*

```plaintext
NAME                                        CPU(cores)   CPU(%)   MEMORY(bytes)   MEMORY(%)
ip-10-0-12-41.ap-south-1.compute.internal   3580m        91%      14318Mi         94%
ip-10-0-13-17.ap-south-1.compute.internal   1460m        37%      8120Mi          53%
ip-10-0-11-84.ap-south-1.compute.internal   1210m        30%      7012Mi          46%
ip-10-0-12-95.ap-south-1.compute.internal   1105m        28%      6844Mi          44%
ip-10-0-11-30.ap-south-1.compute.internal   990m         25%      6390Mi          41%
ip-10-0-13-62.ap-south-1.compute.internal   870m         22%      5902Mi          38%
```

This was the output Aadhya saw at 7:04 PM. Five Nodes were relaxed. One was at 94% memory and 91% CPU. The cluster average of 48% was true, and completely useless.

- **CPU(cores):** in millicores. `3580m` means 3.58 cores busy.
- **CPU(%) and MEMORY(%):** calculated against the Node's **allocatable** resources, not the raw hardware. An m5.xlarge reports about 3920m CPU and roughly 15 GiB memory as allocatable, because the kubelet and system daemons reserve the rest. Add `--show-capacity` to divide by raw capacity instead.
- **MEMORY(bytes):** the *working set*: memory the containers actively use, which is close to what the kernel looks at before an OOM kill. It is not the same as `free` on the Node.

Older kubectl versions printed the headers as `CPU%` and `MEMORY%`. The meaning is the same.

---

## 4. Reading kubectl top pod

```bash
kubectl top pod -A --sort-by=memory | head -5
```

*`-A` covers all namespaces. Sorting by memory brings the heaviest Pods to the top.*

```plaintext
NAMESPACE    NAME                               CPU(cores)   MEMORY(bytes)
reports      report-generator-29386245-7kq2m    1840m        5939Mi
live         live-class-api-7b5c9d6f8-k4wzt     410m         1186Mi
live         live-class-api-7b5c9d6f8-p9rtn     395m         1172Mi
monitoring   prometheus-k8s-0                   220m         1040Mi
```

Notice there is no percentage column. A Pod has no single natural total to divide by, so kubectl shows raw usage and leaves the comparison to you. Here the culprit was obvious: a `report-generator` Pod from a CronJob, using 5.8 GiB and nearly 2 cores, in the middle of class time.

#### Looking inside one Pod

```bash
kubectl top pod live-class-api-7b5c9d6f8-k4wzt -n live --containers
```

*`--containers` splits a Pod's usage per container, which matters when a sidecar is involved.*

```plaintext
POD                              NAME    CPU(cores)   MEMORY(bytes)
live-class-api-7b5c9d6f8-k4wzt   api     385m         1124Mi
live-class-api-7b5c9d6f8-k4wzt   envoy   25m          62Mi
```

#### Useful flags

| Flag | Works with | What it does |
|---|---|---|
| -A or --all-namespaces | pod | Shows Pods from every namespace |
| -l app=live-class-api | pod, node | Filters by label selector |
| --sort-by=cpu or memory | pod, node | Sorts with the biggest first |
| --containers | pod | Shows each container separately |
| --sum | pod | Adds a total row for the listed Pods |
| --show-capacity | node | Uses raw capacity for the percentages |
| --no-headers | pod, node | Drops the header line for scripts |

For a refreshing view, wrap it: `watch -n 5 kubectl top pod -n live`. Refreshing faster than every 15 seconds only shows you the same sample again.

---

## 5. Usage Versus Requests and Limits

A usage number means little alone. 5.8 GiB is fine for a Pod that asked for 6 GiB, and a disaster for a Pod that asked for nothing. So the next step is always to compare usage with what the Pod declared.

```bash
kubectl get pods -n reports -o 'custom-columns=NAME:.metadata.name,NODE:.spec.nodeName,MEM_REQ:.spec.containers[0].resources.requests.memory,MEM_LIM:.spec.containers[0].resources.limits.memory'
```

*Quote the column spec so zsh and bash do not treat the square brackets as a pattern.*

```plaintext
NAME                              NODE                                        MEM_REQ   MEM_LIM
report-generator-29386245-7kq2m   ip-10-0-12-41.ap-south-1.compute.internal   <none>    <none>
```

That explained everything. The report job had no requests, so the scheduler thought it needed nothing and placed it on a Node already running four `live-class-api` replicas. It had no limit either, so it was free to grow until the Node choked. The CronJob ran at 6:45 PM because a developer had picked a time when the office was quiet, without thinking about students.

![Debugging flow from top to bottom. It starts with an alert in black: app slow or Pods evicted. Next, kubectl top node to find the hot node. Then kubectl top pod with all namespaces, sorted by memory or CPU. Then, highlighted in yellow, compare with the requests and limits of that Pod. Two branches follow. If no limits are set, set requests and limits so the scheduler can plan. If it is real growth, scale or resize the replicas, nodes or limits. Both branches end at a black node: run top again and confirm the node cooled.](../images/kubernetes-top/1796029294305-130520927.png)

*The same five minute loop works for most resource incidents.*

> 💡 **Two different questions**
> 
> `kubectl describe node` shows *Allocated resources*, which is the sum of requests: what the scheduler has promised. `kubectl top node` shows real usage: what is actually being consumed. A Node can be 40% allocated and 94% used when Pods have no requests, exactly like Aadhya's.

---

## 6. Aadhya's 7 PM Slowdown, Fixed Properly

Here is how the evening went once the cause was clear. Nothing needed new Nodes.

1. **Find the hot Node:** `kubectl top node --sort-by=memory` showed one Node at 94% memory.
2. **Find the heavy Pod:** `kubectl top pod -A --sort-by=memory` showed `report-generator` at 5.8 GiB.
3. **Check its declaration:** custom columns showed no requests and no limits.
4. **Stop the bleeding:** the report was not urgent, so Aadhya deleted that one Job's Pod and the live classes recovered within two minutes.
5. **Fix the CronJob:** move it to 2:30 AM India time and give it honest requests and limits.
6. **Verify:** the next evening, `kubectl top node` at 7:05 PM showed the busiest Node at 61% memory.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: report-generator
  namespace: reports
spec:
  schedule: "30 2 * * *"
  timeZone: "Asia/Kolkata"
  concurrencyPolicy: Forbid
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          containers:
            - name: report
              image: registry.example.in/reports/generator:4.2.1
              resources:
                requests:
                  cpu: "1"
                  memory: 6Gi
                limits:
                  memory: 6Gi
```

*Requests now match the measured 5.8 GiB, so the scheduler places the Pod on a Node with real room.*

The 4 extra Nodes were never ordered, which saved about ₹52,000 a month. The real fix took one YAML change, and the evidence came from `kubectl top`.

---

## 7. kubectl top Compared With Other Tools

| Tool | What it shows | History | Best for |
|---|---|---|---|
| kubectl top | Current CPU and memory per Node, Pod or container | None, one sample | First look during an incident |
| kubectl describe node | Requests and limits promised on the Node | None | Scheduling and capacity planning |
| Prometheus and Grafana | Many metrics over time | Days to months | Trends, alerts, post incident review |
| docker stats | Live usage of containers on one Docker host | None | Local Docker, not Kubernetes Pods |
| top or htop on a Node | Every Linux process on that one machine | None | Deep dive on a single Node |

---

## 8. Common Myths

**✅ Pros**

- Reality: top reads Metrics Server, a separate add-on that must be installed and healthy.
- Reality: Node percentages use allocatable, so 94% means truly close to the real limit.
- Reality: top shows only the latest sample; use Prometheus for anything over time.
- Reality: a low cluster average can hide one Node that is nearly full.

**❌ Cons**

- Myth: kubectl top works on every cluster out of the box.
- Myth: Node percentages are measured against the full hardware.
- Myth: top can tell you what happened an hour ago.
- Myth: if the cluster average is fine, every Node is fine.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Looking only at cluster averages | One hot Node stays hidden | Run kubectl top node and sort it |
| Reading Pod usage without requests | You cannot tell normal from runaway | Compare usage with requests and limits |
| Forgetting -A | The heavy Pod is in another namespace | Use -A when hunting for a culprit |
| Refreshing every second | Same 15 second sample, no new info | Use watch -n 5 or longer |
| Trusting top during a Metrics Server outage | Errors or stale numbers mislead you | Check the APIService shows AVAILABLE True |
| Using top for capacity planning | One snapshot misses peaks | Use Prometheus history for sizing |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| kubectl top says Metrics API not available. Why? | Metrics Server missing or unhealthy, check the v1beta1.metrics.k8s.io APIService |
| What does MEMORY(%) on top node mean? | Working set divided by allocatable memory, not raw capacity |
| Why does top pod show no percentage? | A Pod has no single total; compare with its requests and limits yourself |
| describe node versus top node? | Requests promised versus actual usage |
| How is top related to HPA? | Both read the same metrics.k8s.io API from Metrics Server |

#### A weak answer and a strong one

> kubectl top shows how much CPU and memory pods are using, like the top command in Linux.

> kubectl top reads the metrics.k8s.io API, which Metrics Server fills by scraping each kubelet every 15 seconds. Node percentages are against allocatable, and Pod numbers are raw, so I compare them with requests and limits. Last month a Node hit 94% memory because a CronJob had no requests; top node and top pod sorted by memory found it in a minute, and we fixed the CronJob instead of adding Nodes.

The strong answer explains the pipeline, gets the percentage detail right and ends with a real decision the candidate made from the numbers.

---

## 11. Try This Today

This works on a free local cluster in about 15 minutes.

- **Start a cluster:** `minikube start` on your laptop.
- **Enable metrics:** `minikube addons enable metrics-server`, then wait about a minute.
- **Create some Pods:** `kubectl create deployment web --image=nginx --replicas=3`, then run `kubectl top node` and `kubectl top pod --sort-by=cpu`.
- **Break it on purpose:** `minikube addons disable metrics-server`, run `kubectl top node` again and read the error. Then enable it back.
- **Compare views:** run `kubectl describe node minikube` and compare *Allocated resources* with what top shows.

---

## 12. Key Takeaways

- `kubectl top node` and `kubectl top pod` show one live snapshot of CPU and memory usage.
- The numbers come from Metrics Server through the metrics.k8s.io API, refreshed about every 15 seconds.
- Node percentages are against allocatable; Pod numbers are raw and must be compared with requests and limits.
- `--sort-by`, `-A` and `--containers` find the culprit fast.
- top is for the first five minutes of an incident; Prometheus is for history and sizing.
- Next up is **cp**, which shows how to copy files such as logs and heap dumps between your laptop and a running container.
