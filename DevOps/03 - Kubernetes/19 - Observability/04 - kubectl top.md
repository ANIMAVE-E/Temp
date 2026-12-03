# kubectl top

*Kubernetes › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kubectl-top

Aarav was a DevOps engineer at an ed tech company in Pune that ran live mock tests for engineering entrance exams. Every Sunday at 10 AM, around 60,000 students logged in at the same time. One Sunday, ten minutes into the test, Pods on two of the six worker nodes started getting evicted. Students saw spinning loaders, about 3,400 of them were dropped from their tests, and the support inbox filled up fast.

The Grafana dashboards were slow to load under the same pressure, and Aarav had no idea which workload was eating the nodes. `kubectl get pods` only showed Pods going from *Running* to *Evicted*. Aarav needed one quick answer: right now, which node and which Pod is using the most memory? That is the question `kubectl top` answers in about two seconds, and this lesson shows how Aarav used it to find the culprit.

![Map of this topic. A black header node, kubectl top, points to a dashed box with six parts in two rows. What top shows, live CPU and memory. The data source, metrics-server. top nodes, who is under pressure. top pods, sort, containers and sum. Reading it right, usage versus requests. Interview questions, what they really ask.](../images/kubernetes-kubectl-top/1796029380273-79228320.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl top Shows

> 💡 **In one line**
> 
> `kubectl top` shows the current CPU and memory usage of nodes, Pods and containers, read from the Kubernetes Metrics API, so you can see what is actually being consumed right now rather than what was requested.

It is the Kubernetes version of the Linux `top` command, but for a whole cluster. There are two forms: `kubectl top node` for machines and `kubectl top pod` for workloads. Both give you a snapshot of the last few seconds, not a history.

That snapshot is very useful during an incident. Requests and limits in a manifest are only promises and caps. `kubectl top` tells you the truth about usage, which is what decides whether a node runs out of memory.

> Requests tell you what a Pod asked for. kubectl top tells you what it is really using.

---

## 2. Where the Numbers Come From

kubectl does not measure anything itself. The numbers travel through a small pipeline built around **metrics-server**, a cluster add on maintained by the Kubernetes SIG Instrumentation group.

![Pipeline in two rows. First row: the kubelet on every node exposes resource metrics, metrics-server, highlighted in yellow, scrapes them every 15 seconds, and serves them through the API server as the metrics.k8s.io API. Second row: two consumers read from that API. kubectl top, shown in black, is what you read, and the Horizontal Pod Autoscaler scales workloads from the same numbers.](../images/kubernetes-kubectl-top/1796029381388-60610105.png)

*metrics-server collects from kubelets and serves the Metrics API that both kubectl top and the HPA read.*

- **kubelet:** exposes CPU and memory figures for the node, its Pods and containers on the `/metrics/resource` endpoint, using stats from the container runtime.
- **metrics-server:** scrapes every kubelet, by default every 15 seconds, and keeps only the latest values in memory. It stores no history.
- **Metrics API:** metrics-server registers `metrics.k8s.io` with the API server through API aggregation, so it looks like any other Kubernetes API.
- **Consumers:** `kubectl top`, the Horizontal Pod Autoscaler and the Vertical Pod Autoscaler all read this API.

CPU is shown as an average rate over the recent scrape window, in millicores, where `1000m` equals one full CPU core. Memory is the container's *working set*: memory in use minus inactive file cache. That is the same figure the kubelet watches when it decides to evict Pods under memory pressure.

---

## 3. Installing and Checking metrics-server

Managed clusters such as GKE and AKS ship metrics-server by default. On Amazon EKS it is available as a community add on you can enable, and on self built clusters you install it yourself. Without it, top fails straight away:

```plaintext
error: Metrics API not available
```

```bash
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl -n kube-system rollout status deployment/metrics-server
kubectl get apiservice v1beta1.metrics.k8s.io
```

*Install the official manifest, wait for the Deployment, then confirm the aggregated API is available.*

```plaintext
deployment "metrics-server" successfully rolled out
NAME                     SERVICE                      AVAILABLE   AGE
v1beta1.metrics.k8s.io   kube-system/metrics-server   True        94s
```

If `AVAILABLE` shows `False`, read the metrics-server logs. On local kind clusters, kubelet certificates are self signed, so the usual lab fix is to add the `--kubelet-insecure-tls` argument. Never do that on a production cluster.

```bash
kubectl -n kube-system logs deploy/metrics-server --tail=20
kubectl -n kube-system patch deployment metrics-server --type=json \
  -p '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
```

*Lab only: lets metrics-server accept self signed kubelet certificates on kind.*

> **Note**
> 
> You can also read the raw API: `kubectl get --raw /apis/metrics.k8s.io/v1beta1/nodes` returns JSON with the same numbers. That is handy when you want to check that metrics-server works without involving kubectl's formatting.

---

## 4. kubectl top node: Which Machine Is Hot

```bash
kubectl top node
kubectl top node --sort-by=memory
kubectl top node -l node.kubernetes.io/instance-type=m6i.xlarge
```

This is what Aarav saw on an EKS cluster of m6i.xlarge nodes with 4 vCPUs and 16 GiB each. Your node names and numbers will differ.

```plaintext
NAME                                          CPU(cores)   CPU(%)   MEMORY(bytes)   MEMORY(%)
ip-10-0-12-41.ap-south-1.compute.internal     3105m        79%      13965Mi         95%
ip-10-0-14-88.ap-south-1.compute.internal     2870m        73%      13820Mi         94%
ip-10-0-11-17.ap-south-1.compute.internal     1940m        49%      8970Mi          61%
ip-10-0-13-52.ap-south-1.compute.internal     1802m        45%      8674Mi          59%
```

The percentages are measured against the node's **allocatable** resources, which is the capacity minus what is reserved for the operating system and the kubelet. Add `--show-capacity` to measure against total capacity instead. Two nodes at 94% and 95% memory explained the evictions, but not who was responsible.

---

## 5. kubectl top pod: Which Workload Is Responsible

```bash
kubectl top pod -A --sort-by=memory | head -6
kubectl top pod -n reports --containers
kubectl top pod -n exam -l app=exam-api --sum
```

*All namespaces sorted by memory, per container usage, and a total for a label selector.*

```plaintext
NAMESPACE   NAME                              CPU(cores)   MEMORY(bytes)
reports     report-worker-6b8d9f7c4-qk2lm     412m         6120Mi
reports     report-worker-6b8d9f7c4-tz9wd     398m         5874Mi
exam        exam-api-5f6c8d9b7-2xkpl          640m         910Mi
exam        exam-api-5f6c8d9b7-8hd4w          615m         884Mi
monitoring  prometheus-k8s-0                  220m         2310Mi
```

| Flag | What it does | Example |
|---|---|---|
| -A | Lists Pods in every namespace | kubectl top pod -A |
| --sort-by | Sorts by cpu or memory, highest first | --sort-by=cpu |
| --containers | Splits each Pod into its containers | Spot a hungry sidecar |
| -l | Filters by label selector | -l app=exam-api |
| --sum | Adds a total line for the listed Pods | Total memory of one app |
| --no-headers | Drops the header row for scripts | Pipe into awk or sort |

A brand new Pod may show an error such as *metrics not available yet* for its first few seconds. That is normal: metrics-server has not scraped it even once.

---

## 6. Reading the Numbers Correctly

A number from top means little on its own. Compare it with what the Pod requested and its limit.

![Investigation flow in two rows. First row: run top nodes to find which node is hot, then top pods across all namespaces sorted by memory, highlighted in yellow, then the containers flag to find which container. Second row: compare the usage with requests and limits, highlighted in yellow, then fix the spec or the code, shown as the final black node.](../images/kubernetes-kubectl-top/1796029382621-71483497.png)

*From a hot node down to the one container that needs fixing.*

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:-default}"

echo "Live usage in ${ns}:"
kubectl top pod -n "${ns}" --containers --sort-by=memory

echo "Requests and limits in ${ns}:"
kubectl get pods -n "${ns}" -o custom-columns='POD:.metadata.name,MEM_REQ:.spec.containers[*].resources.requests.memory,MEM_LIM:.spec.containers[*].resources.limits.memory'
```

*usage-vs-requests.sh puts live usage next to what each Pod asked for. Run it as ./usage-vs-requests.sh reports.*

```plaintext
Requests and limits in reports:
POD                             MEM_REQ   MEM_LIM
report-worker-6b8d9f7c4-qk2lm   512Mi     <none>
report-worker-6b8d9f7c4-tz9wd   512Mi     <none>
```

This is the classic pattern. The scheduler placed each report worker based on a 512 MiB request, but each one was using about 6 GiB with no limit. The node looked half empty on paper and was nearly full in reality.

| Tool | What it tells you | History? |
|---|---|---|
| kubectl top | Live usage of nodes, Pods, containers | No, latest values only |
| kubectl describe node | Sum of requests and limits on the node | No, it is not usage |
| Prometheus and Grafana | Usage over time, alerts, trends | Yes, weeks or months |
| Linux top inside a node | Every process on one machine | No |

> 💡 **Why both views matter**
> 
> The scheduler places Pods by *requests*. The kernel and the kubelet react to *usage*. When usage is far above requests and there is no limit, a node can be packed with Pods that each look small on paper, and eviction becomes a matter of time.

---

## 7. Aarav's Sunday, Solved Properly

1. **Find the hot nodes:** `kubectl top node --sort-by=memory` showed two nodes above 94% memory.
2. **Find the workload:** `kubectl top pod -A --sort-by=memory` put two `report-worker` Pods at the top with about 6 GiB each.
3. **Compare with the spec:** the script above showed a 512 MiB request and no limit. A batch job generating last week's PDF reports had been scheduled at the same hour as the test.
4. **Stop the bleeding:** `kubectl scale deploy/report-worker -n reports --replicas=0` freed about 12 GiB, and evictions stopped within a minute.
5. **Fix it properly:** the team set honest requests and a limit, and moved the job to 2 AM as a CronJob.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: report-worker
  namespace: reports
spec:
  replicas: 2
  selector:
    matchLabels:
      app: report-worker
  template:
    metadata:
      labels:
        app: report-worker
    spec:
      containers:
        - name: worker
          image: registry.example.com/report-worker:2.4.1
          resources:
            requests:
              cpu: 500m
              memory: 2Gi
            limits:
              memory: 3Gi
```

*Requests close to real usage so the scheduler plans correctly, and a memory limit so one leak cannot sink a node.*

The next Sunday, Aarav kept `watch -n 5 kubectl top node` open in one terminal during the test. All six nodes stayed under 70% memory, and not a single student was dropped.

---

## 8. Common Myths

**✅ Pros**

- Reality: top shows live usage; requests and limits are only what the spec declares.
- Reality: top needs metrics-server or another Metrics API provider to be installed and healthy.
- Reality: top keeps no history, so use Prometheus for trends and capacity planning.
- Reality: memory in top is the working set, which excludes inactive page cache.

**❌ Cons**

- Myth: kubectl top shows the requests and limits from your manifests.
- Myth: kubectl top works on every cluster out of the box.
- Myth: kubectl top can tell you what happened an hour ago.
- Myth: top memory must match free -h on the node exactly.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading CPU(%) as total capacity | Numbers look higher than expected | Remember it is against allocatable, or add --show-capacity |
| Trusting one snapshot | A short spike looks like a steady problem | Run it a few times or check Prometheus |
| Using top to size requests | Requests set from one busy minute waste nodes | Use days of data from Prometheus or the VPA recommender |
| Ignoring --containers | A sidecar's usage is blamed on the app | Split usage per container |
| Adding --kubelet-insecure-tls in production | metrics-server skips kubelet certificate checks | Fix kubelet serving certificates instead |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where does kubectl top get its data? | kubelet resource metrics, metrics-server, metrics.k8s.io via API aggregation |
| top says Metrics API not available. Why? | metrics-server missing or unhealthy; check the APIService and its logs |
| What is 250m in the CPU column? | 250 millicores, a quarter of one CPU core |
| Why can a node evict Pods when requests look low? | Usage above requests with no limits; scheduler uses requests, kubelet reacts to usage |
| top or Prometheus? | top for a live snapshot, Prometheus for history, alerts and sizing |

#### A weak answer and a strong one

> kubectl top shows the CPU and memory of pods, like the top command in Linux.

> kubectl top reads the metrics.k8s.io API, which metrics-server serves after scraping each kubelet every 15 seconds. It shows live usage only, CPU in millicores and memory as working set, against allocatable for nodes. In an incident I start with top node, then top pod -A sorted by memory, then compare with requests. Once that showed a batch worker using 6 GiB against a 512 MiB request, which was why our nodes were evicting Pods.

The strong answer explains the pipeline, the units, the limits of the tool and a real case where it mattered.

---

## 11. Try This Today

Use minikube or kind on your laptop. It is free and takes about 20 minutes.

- **Enable metrics:** on minikube run `minikube addons enable metrics-server`; on kind apply the official manifest and add the lab only TLS argument shown above.
- **Create load:** `kubectl run hog --image=polinux/stress --command -- stress --vm 1 --vm-bytes 150M --vm-hang 1`.
- **Watch it:** after 30 seconds run `kubectl top pod hog` and `kubectl top node`, and note how the memory column grows.
- **Read the raw API:** `kubectl get --raw /apis/metrics.k8s.io/v1beta1/namespaces/default/pods` and find the same numbers in the JSON.
- **Clean up:** `kubectl delete pod hog`.

---

## 12. Key Takeaways

- `kubectl top` shows live CPU and memory usage of nodes, Pods and containers.
- It needs metrics-server, which scrapes kubelets every 15 seconds and serves the `metrics.k8s.io` API.
- CPU is in millicores, memory is the working set, and node percentages are against allocatable.
- Usage far above requests with no limit is a common reason for node pressure and evictions.
- top has no history; use Prometheus for trends and for sizing requests.
- Next up is **Events**, which shows how Kubernetes records what happened to your objects and how to read that record during an incident.
