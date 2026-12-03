# Monitoring Kubernetes

*Monitoring & Logging › Monitoring in Kubernetes & Docker*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-monitoring-kubernetes

Arnav ran the platform team at a payroll software company in Gurugram. Production lived on Amazon EKS: 6 worker nodes, about 140 pods, and one Grafana dashboard showing CPU and memory for each node. On the last working day of the month, payroll day for 1,100 client companies, the dashboard was all green at 9 AM. Every node sat between 40% and 70% memory.

At 12:40 PM a client's HR head called the CEO directly. No payslips had arrived. Arnav found that the `invoice-worker` deployment had been in `CrashLoopBackOff` since 9:31 AM, after a database password rotation. All 6 replicas were restarting every few minutes, so nothing processed. On top of that, one node had hit memory pressure around noon and evicted four report pods. About 38,000 payslips went out more than three hours late.

Nothing in the node graphs was wrong. Nodes were fine; the *workloads* were broken. Arnav realised the cluster had no view of Kubernetes objects at all: no restart counts, no replica counts, no pod states. This lesson builds that view.

![Map of this topic. A black header node reads Monitoring Kubernetes and points to six parts in a dashed box, in two rows. The first row: Four layers, cluster, node, pod and app. Where data comes from, kubelet and kube-state-metrics. The Helm stack, kube-prometheus-stack. The second row: State metrics, crash loops and replicas. Your own alerts, ServiceMonitor and PrometheusRule. Interview questions, metrics-server versus kube-state-metrics.](../images/monitoring-logging-monitoring-kubernetes/1796024255308-812501007.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Monitoring Kubernetes Means

> 💡 **In one line**
> 
> Monitoring Kubernetes means watching four layers at once, the control plane, the nodes, the workloads such as pods and deployments, and the applications inside them, because a cluster can look healthy at one layer while it is failing at another.

- **Control plane:** API server, scheduler, controller manager and etcd. If the API server is slow, every kubectl command and every deployment is slow.
- **Nodes:** CPU, memory, disk and conditions like `MemoryPressure`, `DiskPressure` and `Ready`.
- **Workloads:** pod phases, restarts, crash loops, pending pods, deployment replicas available versus desired, job failures.
- **Applications:** request rate, errors and latency that your own code exposes.

Arnav's team watched only the second layer. The outage lived entirely in the third. Everything you learned about containers in the last lesson still applies, because every pod is made of containers, but Kubernetes adds objects with their own state that need their own metrics.

---

## 2. Where the Data Comes From

No single component sees everything. A complete setup combines several sources, all scraped by Prometheus.

![Kubernetes metrics architecture. The top row has three sources: the kubelet with built in cAdvisor, which gives container usage. node-exporter, which gives node disk and network. kube-state-metrics, highlighted yellow, which gives object state. All three feed Prometheus in the middle, highlighted yellow, which scrapes them and runs rules. Prometheus feeds the bottom row: Grafana with dashboards and Alertmanager which pages on call, both in black.](../images/monitoring-logging-monitoring-kubernetes/1796024256053-527779044.png)

*Resource usage comes from the nodes. Object state comes from the API server through kube-state-metrics.*

| Source | What it tells you | Runs as |
|---|---|---|
| metrics-server | Current CPU and memory for kubectl top and the HPA; no history | One small deployment |
| kubelet and cAdvisor | Container CPU, memory, throttling, network, per pod | Built into every kubelet |
| node-exporter | Node level disk, filesystem, CPU, memory, network | DaemonSet, one pod per node |
| kube-state-metrics | Object state: restarts, waiting reasons, replicas, node conditions | One deployment that watches the API server |
| Control plane metrics | API server latency and errors, etcd health, scheduler queues | Endpoints on the control plane |
| Kubernetes events | Evictions, failed scheduling, image pull errors, back off | Stored by the API server for about an hour by default |

On managed clusters such as EKS, GKE and AKS, the provider runs the control plane, so you see less of it. Each cloud also offers a managed path: Amazon Managed Service for Prometheus with CloudWatch Container Insights on AWS, Google Cloud Managed Service for Prometheus on GKE, and Azure Monitor managed service for Prometheus on AKS. The metrics and queries in this lesson work the same way on all of them.

---

## 3. Quick Checks With kubectl

Before any dashboard, kubectl answers the first questions. The outputs below come from Arnav's EKS cluster on the afternoon of the incident, using kubectl 1.33; your names and numbers will differ.

#### Which pods are unhappy?

```bash
kubectl get pods -n payroll
```

```plaintext
NAME                              READY   STATUS             RESTARTS        AGE
invoice-worker-7c9d8b6f54-2xkqp   0/1     CrashLoopBackOff   37 (2m11s ago)  3h9m
invoice-worker-7c9d8b6f54-8hfzr   0/1     CrashLoopBackOff   36 (4m40s ago)  3h9m
payroll-api-5f6b9c7d8-qk2mz       1/1     Running            0               6d
report-api-6d84c5b7f9-wt4vn       0/1     Pending            0               37m
```

*Trimmed to four pods. All six invoice-worker replicas looked like the first two.*

#### Why is it crashing?

```bash
kubectl logs -n payroll invoice-worker-7c9d8b6f54-2xkqp --previous --tail=3
```

*`--previous` shows logs from the container run that just died, which is where the error is. The current run may have printed nothing yet.*

```plaintext
INFO  connecting to postgres at payroll-db.internal:5432
psycopg.OperationalError: connection failed: FATAL:  password authentication failed for user "payroll_app"
INFO  worker exiting with code 1
```

#### What has the cluster been complaining about?

```bash
kubectl get events -n payroll --field-selector type=Warning --sort-by=.lastTimestamp
```

```plaintext
LAST SEEN   TYPE      REASON             OBJECT                                MESSAGE
38m         Warning   Evicted            pod/report-api-6d84c5b7f9-m2l7d       The node was low on resource: memory. Threshold quantity: 100Mi, available: 91232Ki.
37m         Warning   FailedScheduling   pod/report-api-6d84c5b7f9-wt4vn       0/6 nodes are available: 1 node(s) had untolerated taint {node.kubernetes.io/memory-pressure: }, 5 Insufficient memory.
2m11s       Warning   BackOff            pod/invoice-worker-7c9d8b6f54-2xkqp   Back-off restarting failed container worker in pod invoice-worker-7c9d8b6f54-2xkqp_payroll
```

#### How are the nodes?

```bash
kubectl top nodes
kubectl get nodes -o custom-columns='NAME:.metadata.name,READY:.status.conditions[?(@.type=="Ready")].status,MEMORY_PRESSURE:.status.conditions[?(@.type=="MemoryPressure")].status'
```

*kubectl top needs metrics-server. The custom columns pull two node conditions straight from the node objects.*

```plaintext
NAME                                          CPU(cores)   CPU(%)   MEMORY(bytes)   MEMORY(%)
ip-10-20-31-114.ap-south-1.compute.internal   1210m        31%      13118Mi         92%
ip-10-20-44-87.ap-south-1.compute.internal    1645m        42%      9874Mi          69%

NAME                                          READY   MEMORY_PRESSURE
ip-10-20-31-114.ap-south-1.compute.internal   True    True
ip-10-20-44-87.ap-south-1.compute.internal    True    False
```

*Trimmed to two of the six nodes. MEMORY(%) is measured against the node's allocatable memory, not its full RAM.*

> **Note**
> 
> Events are kept for about one hour by default. If you only look the next morning, the evidence is gone. That is one more reason to turn object state into metrics that Prometheus stores for weeks.

---

## 4. Installing kube-prometheus-stack

The most common way to get all of this at once is the **kube-prometheus-stack** Helm chart from the prometheus-community project. It installs the Prometheus Operator, Prometheus, Alertmanager, Grafana, node-exporter and kube-state-metrics, plus ready made dashboards and alert rules from the kubernetes-mixin project.

```yaml
prometheus:
  prometheusSpec:
    retention: 15d
    resources:
      requests:
        cpu: 500m
        memory: 2Gi
    storageSpec:
      volumeClaimTemplate:
        spec:
          storageClassName: gp3
          accessModes: ["ReadWriteOnce"]
          resources:
            requests:
              storage: 50Gi
alertmanager:
  alertmanagerSpec:
    replicas: 2
grafana:
  persistence:
    enabled: true
    size: 10Gi
```

*values.yaml. Without a storageSpec, Prometheus keeps data on an emptyDir and loses all history when its pod moves. gp3 is a StorageClass name you must have created on EKS; use your cluster's class.*

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring --create-namespace -f values.yaml
kubectl get pods -n monitoring
```

*Add `--version` with the chart version you tested, so upgrades happen on purpose.*

```plaintext
NAME                                                     READY   STATUS    RESTARTS   AGE
alertmanager-monitoring-kube-prometheus-alertmanager-0   2/2     Running   0          94s
alertmanager-monitoring-kube-prometheus-alertmanager-1   2/2     Running   0          94s
monitoring-grafana-6b8f7d9c5-x7kpl                       3/3     Running   0          101s
monitoring-kube-prometheus-operator-5d4f9b8c7-lq9wd      1/1     Running   0          101s
monitoring-kube-state-metrics-7f6c8d5b94-r8tjz           1/1     Running   0          101s
monitoring-prometheus-node-exporter-4hx2k                1/1     Running   0          101s
monitoring-prometheus-node-exporter-9qzvn                1/1     Running   0          101s
prometheus-monitoring-kube-prometheus-prometheus-0       2/2     Running   0          94s
```

*Trimmed to two of the six node-exporter pods, one per node.*

```bash
kubectl get secret -n monitoring monitoring-grafana -o jsonpath='{.data.admin-password}' | base64 -d; echo
kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80
```

*Read the generated Grafana admin password, then open http://localhost:3000 and log in as admin.*

---

## 5. The State Metrics That Would Have Caught It

kube-state-metrics turns Kubernetes objects into metrics. These are the ones Arnav now has on the main dashboard.

| Question | PromQL |
|---|---|
| Which containers are crash looping? | kube_pod_container_status_waiting_reason{reason="CrashLoopBackOff"} == 1 |
| Who restarted a lot recently? | increase(kube_pod_container_status_restarts_total[30m]) > 3 |
| Which deployments are short of replicas? | kube_deployment_status_replicas_available < kube_deployment_spec_replicas |
| Which pods are stuck Pending? | kube_pod_status_phase{phase="Pending"} == 1 |
| Which nodes are under memory pressure? | kube_node_status_condition{condition="MemoryPressure",status="true"} == 1 |
| Pod memory against its limit | sum by (pod) (container_memory_working_set_bytes{container!=""}) / sum by (pod) (kube_pod_container_resource_limits{resource="memory"}) |

The last query mixes both worlds: usage from the kubelet's cAdvisor and limits from kube-state-metrics. The `container!=""` filter drops the pod level cgroup series so containers are not counted twice.

> 💡 **Usage versus state**
> 
> cAdvisor and node-exporter answer "how much is being used". kube-state-metrics answers "what does Kubernetes think is going on": 0 of 6 replicas available, 37 restarts, waiting reason CrashLoopBackOff. Arnav's outage used almost no CPU or memory at all, which is exactly why only state metrics could see it.

---

## 6. Your Own Alerts and App Metrics

The chart ships many sensible alerts already, such as `KubePodCrashLooping`, `KubeDeploymentReplicasMismatch` and `KubeNodeNotReady`. Arnav added rules for the payroll namespace that page immediately, because payroll day cannot wait for a warning to be noticed.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: payroll-alerts
  namespace: monitoring
  labels:
    release: monitoring
spec:
  groups:
    - name: payroll.rules
      rules:
        - alert: PayrollPodCrashLooping
          expr: max by (namespace, pod, container) (kube_pod_container_status_waiting_reason{namespace="payroll",reason="CrashLoopBackOff"}) == 1
          for: 5m
          labels:
            severity: page
          annotations:
            summary: "{{ $labels.pod }} in payroll is crash looping"
        - alert: PayrollDeploymentDegraded
          expr: kube_deployment_status_replicas_available{namespace="payroll"} < kube_deployment_spec_replicas{namespace="payroll"}
          for: 10m
          labels:
            severity: page
          annotations:
            summary: "{{ $labels.deployment }} has fewer replicas than desired"
        - alert: NodeUnderMemoryPressure
          expr: kube_node_status_condition{condition="MemoryPressure",status="true"} == 1
          for: 2m
          labels:
            severity: warning
          annotations:
            summary: "{{ $labels.node }} is under memory pressure and may evict pods"
```

*payroll-alerts.yaml. The `release: monitoring` label matters: by default the chart's Prometheus only loads rules and monitors labelled with its own release name.*

For application metrics, the operator uses a **ServiceMonitor** instead of editing `prometheus.yml`. It selects a Service by label and scrapes the named port.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: invoice-worker
  namespace: payroll
  labels:
    app: invoice-worker
spec:
  selector:
    app: invoice-worker
  ports:
    - name: metrics
      port: 8000
      targetPort: 8000
---
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: invoice-worker
  namespace: payroll
  labels:
    release: monitoring
spec:
  selector:
    matchLabels:
      app: invoice-worker
  endpoints:
    - port: metrics
      interval: 30s
      path: /metrics
```

*invoice-worker-monitor.yaml. Prometheus discovers every pod behind the Service and scrapes /metrics on port 8000 every 30 seconds.*

```bash
kubectl apply -f payroll-alerts.yaml -f invoice-worker-monitor.yaml
kubectl get prometheusrules,servicemonitors -A | grep -E 'payroll|invoice'
```

```plaintext
monitoring   prometheusrule.monitoring.coreos.com/payroll-alerts   12s
payroll      servicemonitor.monitoring.coreos.com/invoice-worker   12s
```

---

## 7. From Alert to Cause

A good alert tells you where to look. A good habit tells you in which order.

![Triage flow for a Kubernetes alert. A black node reads Alert fires, KubePodCrashLooping, and points to a yellow decision: which layer? The node branch leads to node conditions, using describe node to check pressure. The pod branch leads to pod events, using describe pod and the last state. The app branch leads to app evidence, logs with the previous flag and app metrics. All three lead to a black node: fix and watch, the alert resolves itself.](../images/monitoring-logging-monitoring-kubernetes/1796024256835-415946512.png)

*Decide the layer first, then use the matching tool.*

1. **Read the alert labels:** namespace, pod, container or node tell you the layer immediately.
2. **Node layer:** `kubectl describe node` and look at Conditions, Allocated resources and recent events.
3. **Pod layer:** `kubectl describe pod` and read Last State, Reason and Exit Code, plus the events at the bottom.
4. **App layer:** `kubectl logs --previous` and the app's own error and latency metrics.
5. **Fix, then watch:** the alert should resolve on its own once the condition clears. If it does not, the fix did not work.

---

## 8. Arnav's Next Payroll Day

A month later, the database password rotated again because of a mistake in the rotation script. This time `PayrollPodCrashLooping` paged Arnav at 9:37 AM, six minutes after the first crash. The alert named `invoice-worker`, `kubectl logs --previous` showed the same authentication error, and the Secret was corrected by 9:48 AM. Payslips were 17 minutes late instead of three hours, and no client noticed.

At 11:05 AM `NodeUnderMemoryPressure` fired as a warning for one node. Arnav cordoned it and moved two memory heavy report pods before any eviction happened. The node graphs, as usual, showed nothing dramatic.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: metrics-server keeps only current values for kubectl top and autoscaling; it has no history or alerts.
- Reality: healthy nodes can run broken workloads; you need object state from kube-state-metrics.
- Reality: events expire after about an hour by default, so they cannot replace stored metrics.
- Reality: the stack works the same on EKS, GKE and AKS, with less control plane visibility.

**❌ Cons**

- Myth: metrics-server is enough to monitor a cluster.
- Myth: if node CPU and memory are green, the cluster is fine.
- Myth: kubectl get events is a reliable history of what happened.
- Myth: managed Kubernetes means there is nothing to monitor.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Only node dashboards | Crash loops and missing replicas go unseen | Install kube-state-metrics and alert on object state |
| Prometheus without persistent storage | History vanishes when the pod restarts or moves | Set storageSpec with a PersistentVolumeClaim |
| ServiceMonitor without the release label | Prometheus silently ignores it | Match the chart's selector, release: monitoring by default |
| Reading current logs of a crashing pod | The error is in the run that already died | Use kubectl logs --previous |
| Summing container metrics without container!="" | Pod level series double the numbers | Filter out the empty container label |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How would you monitor a Kubernetes cluster? | Four layers, kube-prometheus-stack, storage, state and usage metrics, alerts that page |
| metrics-server vs kube-state-metrics? | Current resource usage for top and HPA versus object state as Prometheus metrics |
| How do you detect a crash loop? | kube_pod_container_status_waiting_reason or restarts increase, then logs --previous |
| What is a ServiceMonitor? | Prometheus Operator CRD that selects Services by label and defines scrape endpoints |
| Why might a pod be evicted? | Node pressure on memory or disk, requests too low, kubelet eviction thresholds |

#### A weak answer and a strong one

> I would install Prometheus and Grafana and make a dashboard for CPU and memory of the nodes.

> I watch four layers: control plane, nodes, workloads and apps. I usually install kube-prometheus-stack with persistent storage, so the kubelet's cAdvisor and node-exporter give usage, and kube-state-metrics gives object state like restarts, waiting reasons and available replicas. Then I page on crash loops and degraded deployments in critical namespaces. On a payroll cluster, node graphs were green during a three hour crash loop, and state alerts brought detection down to six minutes.

The strong answer names the data sources and their jobs, and shows why usage metrics alone miss real outages.

---

## 11. Try This Today

Everything here runs free on a laptop with Docker, kind, kubectl and Helm, in about 30 minutes.

- **Create a cluster:** `kind create cluster --name mon`.
- **Install the stack:** run the helm repo add and helm upgrade --install commands above without the storage section, then wait for `kubectl get pods -n monitoring` to show all pods Running.
- **Break something:** `kubectl create deployment crashy --image=busybox:1.36 -- sh -c 'echo starting; exit 1'`.
- **Watch it:** port forward Grafana, open the Kubernetes / Compute Resources / Pod dashboard, and in Prometheus run `kube_pod_container_status_waiting_reason{reason="CrashLoopBackOff"}`. After about 15 minutes, check the Alerts page for KubePodCrashLooping. Delete the cluster with `kind delete cluster --name mon` when done.

---

## 12. Key Takeaways

- Kubernetes needs monitoring at four layers: control plane, nodes, workloads and applications.
- The kubelet's cAdvisor and node-exporter give usage; kube-state-metrics gives object state.
- metrics-server powers kubectl top and the HPA but stores no history and sends no alerts.
- kube-prometheus-stack installs the whole toolset; give Prometheus persistent storage and match the release label.
- Alert on crash loops, missing replicas and node pressure, then triage by layer with describe and logs --previous.
- Next up is **Node Metrics**, which looks closely at the CPU, memory, disk and network numbers node-exporter collects from every machine in the cluster.
