# Cluster metrics

*OpenShift › Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cluster-metrics

Aadhya ran the OpenShift platform at a general insurance company in Pune. The cluster lived on AWS in Mumbai: three control plane nodes and twelve m6i.2xlarge workers, each with 8 vCPU and 32 GiB of memory. On the last day of every month the claims team launched a settlement batch of 46 pods, and that batch had always started within a minute.

In October it did not start at all. At 11:05 PM the claims lead messaged: "46 pods Pending for 50 minutes, is the cluster full?" Aadhya opened the CPU graph in the console, saw 38% usage across the cluster, and replied that there was plenty of room. The scheduler disagreed. Every pod showed the same event: `0/15 nodes are available: 3 node(s) had untolerated taint, 12 Insufficient cpu`. The batch finished at 4 AM, three hours late, after someone deleted a test namespace by hand. Aadhya had been looking at the wrong cluster number, and this topic is about reading the right ones.

![Map of this topic. A black header node, Cluster metrics, points to a dashed box with six parts. Where they come from: exporters, Prometheus. Requests vs usage: the number that bites. Quick views: oc adm top and dashboards. Control plane health: API server and etcd. Key PromQL queries: nodes, CPU and pods. Interview questions: what they really ask.](../images/openshift-cluster-metrics/1796023292337-587193550.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cluster Metrics Are

> 💡 **In one line**
> 
> Cluster metrics are the numbers that describe the whole OpenShift cluster at once, such as total and allocatable CPU and memory, how much of it pods have requested and really use, how many nodes are Ready, how many pods are Pending, and whether the API server, etcd and cluster operators are healthy.

Node metrics look inside one machine and pod metrics look inside one workload. Cluster metrics zoom out. They answer the questions a platform team, a manager or an on call engineer asks first: *Can we fit more work? Is the control plane healthy? Is anything broken across the board?*

OpenShift collects them for you. The platform monitoring stack in the `openshift-monitoring` namespace is installed with every cluster, scrapes the cluster components out of the box and keeps the data for 15 days by default. You do not deploy anything to start reading cluster metrics, but you do need to know which numbers matter.

---

## 2. Where Cluster Metrics Come From

No single component knows everything about the cluster. Several exporters each report one slice, and Prometheus pulls them together.

![Where cluster metrics come from, top to bottom. A dashed box holds five white source nodes in two rows. Top row: kube-state-metrics reports nodes, pods and requests, and node-exporter reports CPU, memory and disk. Bottom row: API server and etcd report control plane health, Version operator reports operator status, and kubelet cAdvisor reports container usage. The box feeds a yellow node, prometheus-k8s, two replicas that scrape all targets. That feeds a yellow node, Thanos Querier, one endpoint with no duplicates. That feeds a black node, console, curl and Grafana, where you read them.](../images/openshift-cluster-metrics/1796023293435-424250025.png)

*Five kinds of sources, one Prometheus pair, one query endpoint.*

| Source | Runs as | Gives you |
|---|---|---|
| kube-state-metrics | Deployment in openshift-monitoring | Object state: node conditions, allocatable, pod phase, resource requests and limits |
| node-exporter | DaemonSet on every node | Machine level CPU, memory, disk and network counters |
| kubelet (cAdvisor) | Part of every node's kubelet | CPU and memory used by each container |
| kube-apiserver and etcd | Control plane pods | Request rates, errors, latency, leader status, disk sync times |
| Cluster version operator | Pod in openshift-cluster-version | cluster_operator_up and cluster_operator_conditions for every operator |

The two `prometheus-k8s` pods scrape the same targets so that losing one pod loses no data. **Thanos Querier** sits in front of both, merges their answers and removes duplicates. The console, your `curl` calls and any Grafana you connect all query Thanos Querier, never a single Prometheus pod.

---

## 3. Quick Views Without Writing a Query

Start with three commands that need only a cluster admin login. The outputs below are from an OpenShift 4.19 cluster on AWS; your names and numbers will differ.

```bash
oc get nodes
oc adm top nodes
oc get clusteroperators | awk 'NR==1 || $3!="True" || $5!="False"'
```

*The awk filter keeps the header and any operator that is not Available or is Degraded. An empty list below the header is good news.*

```plaintext
NAME                                         STATUS   ROLES                  AGE    VERSION
ip-10-0-14-201.ap-south-1.compute.internal   Ready    control-plane,master   210d   v1.32.7
ip-10-0-41-17.ap-south-1.compute.internal    Ready    worker                 210d   v1.32.7
ip-10-0-52-88.ap-south-1.compute.internal    Ready    worker                 210d   v1.32.7
...

NAME                                         CPU(cores)   CPU%   MEMORY(bytes)   MEMORY%
ip-10-0-14-201.ap-south-1.compute.internal   1412m        40%    9874Mi          70%
ip-10-0-41-17.ap-south-1.compute.internal    2980m        39%    14211Mi         48%
ip-10-0-52-88.ap-south-1.compute.internal    2734m        36%    12807Mi         43%
...

NAME   VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
```

`oc adm top nodes` reads the Kubernetes Metrics API, which in recent OpenShift releases is served by metrics-server in `openshift-monitoring`. The percentages are *usage divided by allocatable*. Notice that nothing here says anything about requests. That is exactly how Aadhya missed the problem.

For a wider picture, open **Observe** and then **Dashboards** in the web console and pick **Kubernetes / Compute Resources / Cluster**. Its top row shows CPU utilisation, CPU requests commitment, CPU limits commitment and the same three for memory. The **API Performance** and **etcd** dashboards cover the control plane.

---

## 4. The Cluster Metrics Worth Knowing by Heart

Each query below runs as is in **Observe**, **Metrics**. The metric names come from the sources in section 2.

| Question | PromQL | Healthy looks like |
|---|---|---|
| How many nodes are Ready? | `sum(kube_node_status_condition{condition="Ready",status="true"})` | Equal to your node count |
| CPU cores in use? | `sum(rate(node_cpu_seconds_total{mode!="idle"}[5m]))` | Well below allocatable, with room for peaks |
| CPU cores requested? | `sum(kube_pod_container_resource_requests{resource="cpu"})` | Below about 85% of allocatable |
| CPU cores schedulable? | `sum(kube_node_status_allocatable{resource="cpu"})` | Grows only when you add nodes |
| Memory in use? | `sum(container_memory_working_set_bytes{container!=""})` | Below allocatable memory with headroom |
| Pods waiting for a node? | `sum(kube_pod_status_phase{phase="Pending"})` | Zero or close to zero most of the time |
| Operators broken? | `cluster_operator_conditions{condition="Degraded"} == 1` | No results |
| What is firing now? | `ALERTS{alertstate="firing"}` | Only Watchdog and known info alerts |

> **Note**
> 
> The plain requests query also counts pods that have finished, such as completed Jobs. For an exact commitment number, keep only Pending and Running pods, as the script in the next section does. The console dashboard already applies this filter.

---

## 5. Querying Cluster Metrics From the Command Line

Aadhya wanted a number the claims lead could read in Slack, without opening a browser. Thanos Querier has a route, and your login token works against it if you have the `cluster-monitoring-view` cluster role.

```bash
oc adm policy add-cluster-role-to-user cluster-monitoring-view aadhya
```

*Run once by a cluster admin. The role is read only and covers every platform metric.*

The script below asks four questions and prints a short capacity report for the worker nodes only, so control plane nodes do not inflate the totals.

```bash
#!/usr/bin/env bash
set -euo pipefail

TOKEN=$(oc whoami -t)
HOST=$(oc -n openshift-monitoring get route thanos-querier -o jsonpath='{.spec.host}')
WORKERS='kube_node_role{role="worker"}'

query() {
  curl -sk -G -H "Authorization: Bearer ${TOKEN}" \
    "https://${HOST}/api/v1/query" \
    --data-urlencode "query=$1" | jq -r '.data.result[0].value[1] // "0"'
}

alloc=$(query "sum(kube_node_status_allocatable{resource=\"cpu\"} * on (node) group_left() ${WORKERS})")
requested=$(query "sum(kube_pod_container_resource_requests{resource=\"cpu\"} * on (namespace, pod) group_left() (kube_pod_status_phase{phase=~\"Pending|Running\"} == 1) * on (node) group_left() ${WORKERS})")
used=$(query "sum(label_replace(rate(node_cpu_seconds_total{mode!=\"idle\"}[5m]), \"node\", \"\$1\", \"instance\", \"(.*)\") * on (node) group_left() ${WORKERS})")
pending=$(query 'sum(kube_pod_status_phase{phase="Pending"})')

pct() { echo "scale=1; $1 * 100 / $2" | bc; }

printf 'Worker CPU allocatable : %.1f cores\n' "$alloc"
printf 'Worker CPU requested   : %.1f cores (%s%%)\n' "$requested" "$(pct "$requested" "$alloc")"
printf 'Worker CPU in use      : %.1f cores (%s%%)\n' "$used" "$(pct "$used" "$alloc")"
printf 'Pods pending           : %.0f\n' "$pending"
```

*capacity-report.sh. kube_node_role keeps only workers. The label_replace copies node-exporter's instance label, which holds the node name, into a node label so the join works. Needs oc, curl, jq and bc.*

Run on the night of the incident, it would have shown the real story in two seconds:

```plaintext
Worker CPU allocatable : 90.0 cores
Worker CPU requested   : 84.6 cores (94.0%)
Worker CPU in use      : 34.2 cores (38.0%)
Pods pending           : 46
```

---

## 6. Usage Versus Requests: The Number That Bites

The scheduler never looks at usage. When a pod asks for `cpu: 500m`, the scheduler finds a node whose *allocatable* CPU minus the *requests* of pods already placed there is at least 500m. A node can be 20% busy and still be completely full for scheduling.

- **Capacity:** what the machine has, for example 8 cores.
- **Allocatable:** capacity minus what OpenShift reserves for the kubelet, CRI-O and the operating system. This is what pods can be given.
- **Requested:** the sum of requests of pods placed on the node. The scheduler uses this.
- **Used:** what containers actually consume right now. Autoscaling and throttling care about this, the scheduler does not.

In Aadhya's cluster, two teams had copied a template with `cpu: 2` requests into every Deployment, while their pods used about 200m each. Those requests reserved 22 cores that sat idle. When the batch arrived, the scheduler saw a full cluster.

![Decision flow, top to bottom. A black node, pods stuck in Pending with FailedScheduling events, leads to a yellow node: compare CPU requests with worker allocatable. That splits into three white nodes in one row. High requests, low usage: right size the requests. High requests, high usage: add worker nodes. Requests are low: check quotas, taints and selectors. All three lead to a black node: alert at 85 percent before the next rush.](../images/openshift-cluster-metrics/1796023294346-778556494.png)

*Pending pods are a requests problem first. Usage decides which fix is right.*

---

## 7. Control Plane Health Metrics

Capacity is half of cluster health. The other half is the control plane, because if the API server or etcd struggles, every `oc` command, deployment and operator slows down together.

| What to watch | PromQL | Warning sign |
|---|---|---|
| API server error rate | `sum(rate(apiserver_request_total{code=~"5.."}[5m])) / sum(rate(apiserver_request_total[5m]))` | Above about 1% for more than a few minutes |
| API server latency | `histogram_quantile(0.99, sum by (le, verb) (rate(apiserver_request_duration_seconds_bucket{verb!~"WATCH\|CONNECT"}[5m])))` | Seconds instead of milliseconds for GET and LIST |
| etcd has a leader | `etcd_server_has_leader` | Any member reporting 0 |
| etcd disk sync time | `histogram_quantile(0.99, rate(etcd_disk_wal_fsync_duration_seconds_bucket[5m]))` | p99 above about 10 ms, the etcd project's guidance |
| etcd database size | `etcd_mvcc_db_total_size_in_bytes` | Steady growth toward the quota |

OpenShift already ships alerts for these, such as `etcdNoLeader`, `etcdHighFsyncDurations` and `KubeAPIErrorBudgetBurn`. It also ships `KubeCPUOvercommit` and `KubeMemoryOvercommit`, which fire when the cluster could no longer fit all requested resources if one node failed. Aadhya's cluster had shown `KubeCPUOvercommit` for nine days, and nobody was routing it anywhere.

> 💡 **Why a cluster can look calm and still be full**
> 
> Dashboards default to usage because usage is what users feel. Scheduling runs on promises, not on reality. A healthy platform team watches both lines on the same graph: requested and used. The gap between them is either waste to reclaim or headroom you are counting on.

---

## 8. Aadhya's Month End, Fixed Properly

The week after the incident, Aadhya turned cluster metrics into a routine.

1. **Grant read access:** gave the platform group `cluster-monitoring-view` so everyone on call could query Thanos Querier.
2. **Find the waste:** ran `sum by (namespace) (kube_pod_container_resource_requests{resource="cpu"})` next to real usage per namespace and found the two over requesting teams.
3. **Right size:** worked with both teams to cut requests from `2` to `300m`, based on two weeks of p95 usage. That freed 22 cores.
4. **Alert early:** added an alert on worker CPU requests above 85% for 30 minutes.
5. **Route the built in alerts:** sent `KubeCPUOvercommit` and the new alert to the platform Slack channel through Alertmanager.
6. **Report:** scheduled `capacity-report.sh` to post every morning before 10 AM.

OpenShift lets admins write alerts on platform metrics with the `AlertingRule` resource in the `openshift-monitoring` namespace. The monitoring operator turns it into a normal Prometheus rule.

```yaml
apiVersion: monitoring.openshift.io/v1
kind: AlertingRule
metadata:
  name: worker-capacity
  namespace: openshift-monitoring
spec:
  groups:
    - name: worker-capacity
      rules:
        - alert: WorkerCPURequestsHigh
          expr: |
            sum(kube_pod_container_resource_requests{resource="cpu"}
              * on (namespace, pod) group_left() (kube_pod_status_phase{phase=~"Pending|Running"} == 1)
              * on (node) group_left() kube_node_role{role="worker"})
            /
            sum(kube_node_status_allocatable{resource="cpu"}
              * on (node) group_left() kube_node_role{role="worker"})
            > 0.85
          for: 30m
          labels:
            severity: warning
          annotations:
            summary: Worker CPU requests are above 85 percent of allocatable
            description: New pods may stay Pending. Right size requests or add worker nodes.
```

*worker-capacity.yaml. Apply with oc apply -f. The for field ignores short spikes during deployments.*

At the November month end the report read 62.6 of 90 cores requested, 70%. All 46 batch pods were Running within 40 seconds, and the claims lead did not message anyone.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: pods are placed by requests, so a cluster at 38% usage can still refuse new pods.
- Reality: the platform stack collects cluster metrics on every OpenShift cluster from day one.
- Reality: a few well chosen queries and alerts beat a wall of thirty dashboards.
- Reality: control plane metrics warn you before users notice slow deployments.

**❌ Cons**

- Myth: low CPU usage means there is room for more pods.
- Myth: you must install Prometheus yourself to see cluster metrics.
- Myth: more dashboards means better monitoring.
- Myth: the control plane is managed, so its metrics do not matter.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading only usage graphs | Pending pods surprise you on busy days | Plot requests and usage together |
| Counting control plane nodes as capacity | Totals look bigger than what apps can use | Filter with kube_node_role{role="worker"} |
| Querying one prometheus-k8s pod directly | Gaps and duplicate series after a pod restart | Always query Thanos Querier |
| Editing the Prometheus object to add rules | The operator reverts the change | Use AlertingRule or cluster-monitoring-config |
| Leaving built in alerts unrouted | KubeCPUOvercommit fires for days unseen | Configure Alertmanager receivers on day one |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where do cluster metrics come from in OpenShift? | kube-state-metrics, node-exporter, kubelet cAdvisor, control plane, two prometheus-k8s replicas, Thanos Querier |
| Pods are Pending but CPU usage is low. Why? | Scheduler uses requests against allocatable, not usage; check requests commitment |
| Capacity vs allocatable? | Allocatable is capacity minus system and kubelet reservations |
| How do you check control plane health? | API server 5xx rate and latency, etcd leader, fsync p99, operator Degraded conditions |
| How would you alert on cluster capacity? | Requests over allocatable above a threshold with a for window, plus KubeCPUOvercommit routed |

#### A weak answer and a strong one

> I check the CPU and memory graph of the cluster in Grafana, and if it is high I add more nodes.

> I watch two lines: requested and used, against worker allocatable. Scheduling runs on requests, so Pending pods with low usage mean wasted requests, not a full cluster. On OpenShift I query Thanos Querier for kube_pod_container_resource_requests and kube_node_status_allocatable, alert at 85% commitment, and keep an eye on API server errors and etcd fsync latency. That approach once freed 22 cores for us without buying a node.

The strong answer names real metric names, explains the scheduler and ends with a measurable result.

---

## 11. Try This Today

You can practise every query here for free on a laptop with 16 GB or more of memory.

- **Get a cluster:** install Red Hat OpenShift Local with a free Red Hat developer account. Run `crc config set enable-cluster-monitoring true` and `crc config set memory 14336`, then `crc setup` and `crc start`.
- **Look first:** log in as kubeadmin and run `oc adm top nodes` and `oc get clusteroperators`.
- **Query:** open Observe, Metrics and run the requests, allocatable and usage queries from section 4. Write down the three numbers.
- **Break it:** create a Deployment with `cpu: 2` requests and scale it up until a replica goes Pending. Watch requests reach allocatable while usage barely moves.

---

## 12. Key Takeaways

- Cluster metrics describe the whole cluster: capacity, requests, usage, node and pod counts, and control plane health.
- kube-state-metrics, node-exporter, kubelet cAdvisor and the control plane feed two prometheus-k8s replicas, read through Thanos Querier.
- The scheduler places pods by requests against allocatable, so always track requests commitment next to usage.
- API server error rate, etcd leader status and etcd fsync latency tell you whether the control plane is healthy.
- Alert on commitment early and route built in alerts like KubeCPUOvercommit before you need them.
- Next up is **Node metrics**, which zooms into a single worker to read its CPU, memory, disk and pressure signals.
