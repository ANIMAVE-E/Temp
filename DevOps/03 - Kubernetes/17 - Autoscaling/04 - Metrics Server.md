# Metrics Server

*Kubernetes › Autoscaling*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-metrics-server

Saanvi was the only platform engineer at a quick commerce startup in Hyderabad. The team had just moved from a managed cluster to a self built kubeadm cluster on 6 virtual machines to save about ₹1.8 lakh a month. Before the Friday evening rush, Saanvi wrote a HorizontalPodAutoscaler for the order API: minimum 3 Pods, maximum 30, scale out at 70% CPU. The YAML applied cleanly and `kubectl get hpa` showed the object. Saanvi went home feeling good.

At 8:15 PM orders jumped from 400 a minute to 2,600. The 3 order API Pods hit 100% CPU, p95 latency climbed past 4 seconds and around 11% of checkouts failed for 25 minutes. The HPA never added a single Pod. When Saanvi finally looked, the TARGETS column said `cpu: <unknown>/70%`. The autoscaler had been blind all evening, because the one component that tells Kubernetes how much CPU a Pod is using was not working. That component is the Metrics Server, and this lesson is about making sure it never fails silently again.

![Map of this topic. A black header node, Metrics Server, points to a dashed box of six parts. What it is: live CPU and memory. Who reads it: HPA, VPA and kubectl top. Data source: the kubelets, scraped every 15 seconds. When it breaks: TLS and the APIService. Install and verify: manifest or Helm. Interview questions: what they really ask.](../images/kubernetes-metrics-server/1796029226232-623991140.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Metrics Server Actually Is

> 💡 **In one line**
> 
> The Metrics Server is a small cluster add on that collects the current CPU and memory usage of every node and Pod from the kubelets and serves it through the Kubernetes Metrics API, `metrics.k8s.io`, so that autoscalers and `kubectl top` can read it.

It is a single Deployment, usually in the `kube-system` namespace, maintained by the Kubernetes SIG Instrumentation group in the `kubernetes-sigs/metrics-server` project. It keeps only the latest reading in memory. There is no database, no history, no dashboard and no alerting.

That narrow job is deliberate. The project describes itself as a source of container resource metrics for autoscaling pipelines, and it is light: roughly 1 millicore of CPU and 2 MB of memory per node in the cluster. It is not meant to be your monitoring system. For graphs, history and alerts you run something like Prometheus next to it.

> If the Metrics Server is down, the HPA does not crash. It just stops making decisions, and nobody notices until traffic arrives.

---

## 2. Where the Numbers Come From

The Metrics Server never talks to containers directly. The data travels through a short chain of components.

![Flow of resource metrics in two rows. Top row from left to right: containers on each node, then the kubelet on port 10250, then the Metrics Server, highlighted in yellow, which scrapes every 15 seconds. The Metrics Server feeds the second row: the kube-apiserver, also yellow, which serves the metrics.k8s.io API, and then the HPA and kubectl top, shown in black, which read the latest snapshot.](../images/kubernetes-metrics-server/1796029227182-581747823.png)

*Kubelet to Metrics Server to API server. Clients never call the Metrics Server by name.*

- **kubelet:** on every node already tracks CPU and memory for each container, using cAdvisor or the container runtime through CRI stats. It exposes a small summary at `/metrics/resource` on its HTTPS port, 10250.
- **Metrics Server:** scrapes every kubelet on a fixed interval. The default is 15 seconds, set by `--metric-resolution=15s`. Each scrape replaces the previous snapshot.
- **APIService:** an object named `v1beta1.metrics.k8s.io` tells the API server that requests for this API group belong to the `metrics-server` Service. This is the aggregation layer.
- **Clients:** the HPA controller, the VPA recommender and `kubectl top` call the normal API server URL and get routed to the Metrics Server behind the scenes.

CPU is a rate averaged over a short window. Memory is the working set, the number the kubelet uses for eviction.

---

## 3. Installing and Verifying It

Many managed clusters ship it already. GKE and AKS run it by default, and minikube has an add on. On EKS and on kubeadm clusters you usually install it yourself.

| Cluster type | Metrics Server by default? | How to get it |
|---|---|---|
| GKE | Yes, managed by Google | Nothing to do |
| AKS | Yes, managed by Azure | Nothing to do |
| EKS | Not in a basic cluster | Manifest, Helm chart or the EKS add ons page |
| kubeadm (self managed) | No | Manifest or Helm, plus working kubelet certificates |
| minikube | No | `minikube addons enable metrics-server` |
| kind | No | Manifest plus `--kubelet-insecure-tls` for local labs only |

#### Option 1: the official manifest

```bash
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl -n kube-system rollout status deployment/metrics-server
```

*The manifest creates the ServiceAccount, RBAC, Service, Deployment and the APIService in one go.*

#### Option 2: the Helm chart

```bash
helm repo add metrics-server https://kubernetes-sigs.github.io/metrics-server/
helm upgrade --install metrics-server metrics-server/metrics-server \
  --namespace kube-system -f metrics-server-values.yaml
```

*Helm is easier to keep in Git and upgrade later.*

```yaml
replicas: 2
podDisruptionBudget:
  enabled: true
  minAvailable: 1
resources:
  requests:
    cpu: 100m
    memory: 200Mi

```

*metrics-server-values.yaml: two replicas and a PodDisruptionBudget so a node drain never takes autoscaling offline.*

Production clusters should run at least two replicas. With one replica, a node upgrade or eviction leaves every HPA blind for a minute or two, exactly the kind of gap Saanvi fell into.

---

## 4. Reading Metrics With kubectl top

Wait about a minute after install so the first scrapes finish. The outputs below are from a 6 node kubeadm cluster running Kubernetes 1.34 with kubectl 1.34; your numbers will differ.

```bash
kubectl top nodes
```

```plaintext
NAME       CPU(cores)   CPU(%)   MEMORY(bytes)   MEMORY(%)
cp-1       238m         11%      2214Mi          29%
worker-1   1820m        46%      9876Mi          64%
worker-2   1544m        39%      8410Mi          55%
worker-3   902m         23%      6120Mi          40%
```

CPU is in millicores, so `1820m` means 1.82 cores. The percentages are measured against the node's *allocatable* capacity, not the raw machine size.

```bash
kubectl top pods -n orders --sort-by=cpu
kubectl top pod order-api-7d9f8c6b5d-2kxlp -n orders --containers
```

```plaintext
NAME                         CPU(cores)   MEMORY(bytes)
order-api-7d9f8c6b5d-2kxlp   412m         618Mi
order-api-7d9f8c6b5d-9qwtm   398m         604Mi
order-api-7d9f8c6b5d-hx7rd   377m         611Mi

POD                          NAME          CPU(cores)   MEMORY(bytes)
order-api-7d9f8c6b5d-2kxlp   order-api     405m         590Mi
order-api-7d9f8c6b5d-2kxlp   istio-proxy   7m           28Mi
```

#### The raw API behind kubectl top

```bash
kubectl get --raw /apis/metrics.k8s.io/v1beta1/namespaces/orders/pods/order-api-7d9f8c6b5d-2kxlp | jq '.window, .containers'
```

*`kubectl top` is a thin client over this endpoint. The HPA reads the same API.*

```plaintext
"15.012s"
[
  {
    "name": "order-api",
    "usage": {
      "cpu": "405187322n",
      "memory": "604160Ki"
    }
  },
  {
    "name": "istio-proxy",
    "usage": {
      "cpu": "7034118n",
      "memory": "28672Ki"
    }
  }
]
```

CPU comes back in nanocores (`405187322n` is about 405m) and memory in kibibytes (`604160Ki` is 590Mi). The `window` field shows the time span the CPU rate was averaged over.

---

## 5. How the HPA Uses It

Every 15 seconds by default, the HPA controller in kube-controller-manager asks the Metrics API for the usage of every Pod the target selects. It divides that usage by the Pod's CPU *request* to get a utilisation percentage, averages it, and compares it to the target.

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
  minReplicas: 3
  maxReplicas: 30
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70

```

*A resource metric HPA. The type Resource is exactly what the Metrics Server serves.*

Two things must be true for this to work. The Metrics API must answer, and every container in the Pod must have a CPU request, because utilisation is usage divided by request. Without a request the HPA reports `missing request for cpu` and refuses to scale.

```bash
kubectl get hpa -n orders
kubectl describe hpa order-api -n orders | sed -n '/Conditions/,/Events/p'
```

```plaintext
NAME        REFERENCE              TARGETS              MINPODS   MAXPODS   REPLICAS   AGE
order-api   Deployment/order-api   cpu: <unknown>/70%   3         30        3          2d

Conditions:
  Type           Status  Reason                   Message
  ----           ------  ------                   -------
  AbleToScale    True    SucceededGetScale        the HPA controller was able to get the target's current scale
  ScalingActive  False   FailedGetResourceMetric  the HPA was unable to compute the replica count: failed to get cpu utilization: unable to get metrics for resource cpu: unable to fetch metrics from resource metrics API: the server is currently unable to handle the request (get pods.metrics.k8s.io)
Events:
```

This is what Saanvi's HPA looked like on Friday night. `ScalingActive False` means the controller has stopped deciding and keeps the current replica count. The VPA recommender reads the same API, so it goes blind too.

---

## 6. Metrics Server Compared With a Full Monitoring Stack

Kubernetes defines three metrics APIs. The Metrics Server fills only the first one.

|  | metrics.k8s.io | custom.metrics.k8s.io | external.metrics.k8s.io |
|---|---|---|---|
| Served by | Metrics Server | An adapter such as Prometheus Adapter or KEDA | An adapter such as KEDA or a cloud adapter |
| What it gives | Current CPU and memory of Pods and nodes | Any metric tied to a Kubernetes object, like requests per second | Metrics from outside the cluster, like SQS queue length |
| History | None, latest snapshot only | Whatever the backing store keeps | Whatever the source keeps |
| Used by | HPA Resource metrics, VPA, kubectl top | HPA Pods and Object metrics | HPA External metrics |
| Typical cost | Tiny, one small Deployment | A full Prometheus setup | Depends on the source |

> 💡 **Keep the jobs separate**
> 
> Prometheus answers what happened over the last week. The Metrics Server answers what is happening right now, cheaply, for the controllers that must act on it every 15 seconds. You almost always want both, and neither replaces the other.

---

## 7. When It Breaks: Saanvi's Night, Replayed Properly

On Monday Saanvi worked through the problem step by step. The same path solves most Metrics Server issues.

![Troubleshooting flow from top to bottom. A black symptom node: kubectl top fails and the HPA shows unknown. Then check the Pod: is metrics-server Ready. Then check the APIService: is v1beta1.metrics.k8s.io Available. Then read the logs, highlighted in yellow: look for x509 or timeout errors on port 10250. Then fix the cause, also yellow: signed kubelet serving certificates. The final black node: metrics flow again and the HPA scales on real CPU.](../images/kubernetes-metrics-server/1796029228031-637030799.png)

*Pod, APIService, logs, cause. Four checks find almost every Metrics Server failure.*

```bash
kubectl -n kube-system get pods -l k8s-app=metrics-server
kubectl get apiservice v1beta1.metrics.k8s.io
kubectl -n kube-system logs deploy/metrics-server --tail=2
```

```plaintext
NAME                              READY   STATUS    RESTARTS   AGE
metrics-server-5f9f776df5-xk2pq   0/1     Running   0          3d

NAME                     SERVICE                      AVAILABLE                  AGE
v1beta1.metrics.k8s.io   kube-system/metrics-server   False (MissingEndpoints)   3d

E1128 20:16:04.512193       1 scraper.go:149] "Failed to scrape node" err="Get \"https://10.20.1.14:10250/metrics/resource\": tls: failed to verify certificate: x509: cannot validate certificate for 10.20.1.14 because it doesn't contain any IP SANs" node="worker-2"
E1128 20:16:04.517840       1 scraper.go:149] "Failed to scrape node" err="Get \"https://10.20.1.15:10250/metrics/resource\": tls: failed to verify certificate: x509: cannot validate certificate for 10.20.1.15 because it doesn't contain any IP SANs" node="worker-3"
```

The Pod was Running but never Ready, so the Service had no endpoints and the APIService was unavailable. The logs explained why: kubeadm kubelets use self signed serving certificates by default, and the Metrics Server correctly refused to trust them.

The quick hack is the `--kubelet-insecure-tls` flag, which skips certificate checks. Saanvi chose the proper fix instead: ask the kubelets to request certificates signed by the cluster CA.

```yaml
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
serverTLSBootstrap: true

```

*Add serverTLSBootstrap: true to /var/lib/kubelet/config.yaml on each node, and to the kubelet-config ConfigMap in kube-system so new nodes get it too.*

1. **Edit the kubelet config:** add `serverTLSBootstrap: true` on each node and run `sudo systemctl restart kubelet`.
2. **List the requests:** `kubectl get csr` shows one `kubernetes.io/kubelet-serving` request per node, in `Pending` state.
3. **Check and approve:** confirm each requestor is a real node such as `system:node:worker-2`, then run `kubectl certificate approve <csr-name>`.
4. **Verify:** within a minute the Metrics Server Pod turns Ready and the APIService shows `True`.
5. **Alert on it:** add an alert when the APIService is unavailable for more than 5 minutes, so a blind HPA never goes unnoticed again.

The next Friday, orders peaked at 2,900 a minute. The HPA read 84% CPU at 8:09 PM, scaled the order API from 3 to 11 Pods in under 3 minutes, and p95 latency stayed below 350 ms. Not one checkout failed.

---

## 8. Common Myths

**✅ Pros**

- Reality: the Metrics Server keeps only the latest snapshot, so it cannot replace Prometheus for history or alerts.
- Reality: an HPA with no metrics keeps the current replica count and only reports a condition, so it fails quietly.
- Reality: kubectl top shows working set memory, which is what eviction uses, not everything the process ever touched.
- Reality: managed clusters differ; GKE and AKS ship it, while EKS and kubeadm clusters often need you to add it.

**❌ Cons**

- Myth: the Metrics Server is a lightweight Prometheus with graphs and history.
- Myth: if metrics are missing, the HPA will throw an error you cannot miss.
- Myth: kubectl top memory should match exactly what docker stats or free -h shows.
- Myth: every Kubernetes cluster comes with the Metrics Server installed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using --kubelet-insecure-tls in production | Scrapes work but kubelet identity is never checked | Enable signed kubelet serving certificates |
| Running a single replica | A node drain leaves every HPA blind for minutes | Run 2 replicas with a PodDisruptionBudget |
| No CPU requests on containers | HPA reports missing request for cpu and never scales | Set requests on every container, sidecars included |
| Treating it as monitoring | No history when you need to investigate yesterday | Run Prometheus or a managed service alongside |
| Only checking that the Pod is Running | Running but not Ready means the API is still down | Check READY and the APIService AVAILABLE column |
| Blocking port 10250 in firewalls | Scrapes time out and nodes show no metrics | Allow the Metrics Server to reach kubelets on 10250 |

---

## 10. Interview Questions on This Topic

This comes up whenever autoscaling is discussed, often as a troubleshooting question.

| Question | What a strong answer includes |
|---|---|
| What does the Metrics Server do? | Scrapes kubelets, serves metrics.k8s.io, current CPU and memory only, no history |
| How does kubectl top get its data? | API server aggregation layer, APIService v1beta1.metrics.k8s.io, routed to metrics-server |
| HPA shows unknown targets. What do you check? | Metrics Server Ready, APIService Available, logs for TLS errors, CPU requests set |
| Metrics Server vs Prometheus? | Live snapshot for controllers versus time series storage for dashboards and alerts |
| Why is --kubelet-insecure-tls risky? | Skips kubelet certificate checks; fine for kind or minikube, not for production |

#### A weak answer and a strong one

> The Metrics Server is used for monitoring in Kubernetes. You install it and then you can see CPU usage.

> The Metrics Server scrapes each kubelet's /metrics/resource endpoint every 15 seconds and serves the latest CPU and memory through metrics.k8s.io using the API aggregation layer. The HPA, the VPA and kubectl top read that API. It keeps no history, so we use Prometheus for dashboards. Once our HPA showed unknown targets on a kubeadm cluster; the APIService was unavailable because of kubelet x509 errors, and we fixed it with serverTLSBootstrap and approved CSRs instead of insecure TLS.

The strong answer explains the data path, names the consumers, separates it from monitoring and ends with a real incident and a proper fix.

---

## 11. Try This Today

This takes about 20 minutes on a laptop and costs nothing.

- **Start a cluster:** `minikube start` and then `minikube addons enable metrics-server`.
- **Check it:** wait a minute, then run `kubectl top nodes` and `kubectl get apiservice v1beta1.metrics.k8s.io`.
- **Create load:** `kubectl create deployment web --image=nginx`, then `kubectl set resources deployment web --requests=cpu=100m` and `kubectl autoscale deployment web --cpu-percent=50 --min=1 --max=5`.
- **Watch it work:** run `kubectl get hpa -w` and confirm TARGETS shows a real percentage.
- **Watch it fail:** `minikube addons disable metrics-server`, wait a minute, and see TARGETS turn to `<unknown>` and `kubectl top` report that the Metrics API is not available.

---

## 12. Key Takeaways

- The Metrics Server scrapes every kubelet's /metrics/resource endpoint, every 15 seconds by default, and keeps only the latest snapshot.
- It serves metrics.k8s.io through the API aggregation layer; the HPA, the VPA and kubectl top all depend on it.
- A broken Metrics Server makes the HPA freeze silently with unknown targets, so check the Pod, the APIService and the logs.
- Fix kubelet certificate errors with signed serving certificates, not --kubelet-insecure-tls, in production.
- Run two replicas with a PodDisruptionBudget, and use Prometheus alongside it for history and alerts.
- Next up is **Scaling Strategies**, which puts HPA, VPA, the Cluster Autoscaler and event driven scaling side by side and shows when to use each.
