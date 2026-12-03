# OpenShift monitoring

*OpenShift › Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-monitoring

Kabir was an SRE at an edtech company in Hyderabad that ran its exam platform on OpenShift. On result day about two lakh students opened the results page between 10 and 11 in the morning. At 10:07 the `results-api` service, a Spring Boot app with six pods, started answering in four to six seconds instead of 300 milliseconds. Nobody on the team knew. They found out at 10:32 from angry posts on social media and a call from the support head.

The odd part was that the team did have monitoring. A year earlier someone had installed a separate Prometheus with a Helm chart in its own project. Its 20 GB volume had filled up two weeks before, it had stopped storing data, and nothing told anyone. Meanwhile OpenShift had been running a complete, highly available monitoring stack the whole time, already watching every node and pod. Kabir's team had simply never connected their app to it.

After the incident review, Kabir was given one week to fix monitoring properly. This topic follows that week.

![Map of this topic. A black header node, OpenShift monitoring, points to six parts. The built in stack, what ships ready. Your app metrics, ServiceMonitor and rules. Two layers, platform and user. Kabir's result day, 25 silent minutes. Configuration, two ConfigMaps. And interview questions, what they ask.](../images/openshift-openshift-monitoring/1796023394799-972898073.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift Monitoring Is

> 💡 **In one line**
> 
> OpenShift monitoring is the preinstalled, Operator managed monitoring stack built on Prometheus, Alertmanager and Thanos Querier that watches the cluster out of the box and, once user workload monitoring is enabled, also collects metrics and alerts for your own applications.

On plain Kubernetes you install monitoring yourself. On OpenShift it is part of the platform. The **Cluster Monitoring Operator** deploys and upgrades it in the `openshift-monitoring` namespace, and Red Hat supports it as part of the cluster. You get metrics, alerting rules written by Red Hat, and dashboards in the web console under **Observe**.

The stack has two layers. **Platform monitoring** watches the cluster itself: nodes, the API server, etcd, Operators and every container's CPU and memory. **Monitoring for user defined projects**, usually called user workload monitoring, watches the metrics your apps expose. The first is always on. The second is off until an admin turns it on, which is the step Kabir's team had missed.

---

## 2. What Ships in the Box

```bash
oc get pods -n openshift-monitoring
```

On an OpenShift 4.17 cluster with three control plane and three worker nodes the output looks roughly like this; pod name suffixes, container counts and ages will differ on yours.

```plaintext
NAME                                                    READY   STATUS    RESTARTS   AGE
alertmanager-main-0                                     6/6     Running   0          12d
alertmanager-main-1                                     6/6     Running   0          12d
cluster-monitoring-operator-6d8c9b7f5-x2kqp             1/1     Running   0          12d
kube-state-metrics-7f9c6d8b4-lm9vt                      3/3     Running   0          12d
metrics-server-5c8d7b9f6-4qzrn                          1/1     Running   0          12d
monitoring-plugin-6b7c9d5f8-8kq2m                       1/1     Running   0          12d
node-exporter-2xkpl                                     2/2     Running   0          12d
node-exporter-8vbnt                                     2/2     Running   0          12d
openshift-state-metrics-6f8d9c7b5-rt6hn                 3/3     Running   0          12d
prometheus-k8s-0                                        6/6     Running   0          12d
prometheus-k8s-1                                        6/6     Running   0          12d
prometheus-operator-7c9d8b6f5-9vjxm                     2/2     Running   0          12d
thanos-querier-7d6c8b9f5-2hzkq                          6/6     Running   0          12d
```

| Component | What it does | Why you care |
|---|---|---|
| Cluster Monitoring Operator | Deploys and configures the whole stack | You configure monitoring through it, not by editing pods |
| Prometheus (prometheus-k8s) | Scrapes and stores cluster metrics, two replicas | Source of every graph and alert |
| Alertmanager (alertmanager-main) | Groups, silences and routes alerts | Sends alerts to Slack, email or PagerDuty |
| Thanos Querier | One query endpoint over both Prometheus layers | Console and API queries go through it |
| node-exporter | Runs on every node, exposes OS metrics | Disk, CPU, memory and network per node |
| kube-state-metrics | Turns object state into metrics | Pod restarts, deployment replicas, job failures |
| metrics-server | Serves the resource metrics API | Feeds oc adm top and Horizontal Pod Autoscalers |

> **Note**
> 
> Older OpenShift releases shipped Grafana inside this namespace. It was removed in 4.11, and dashboards now live in the console under Observe, Dashboards. If you want Grafana, run it yourself against Thanos Querier.

---

## 3. Two Layers, One View

![Architecture of OpenShift monitoring from top to bottom. Cluster targets such as nodes, the API server and etcd are scraped by the platform Prometheus in openshift-monitoring, highlighted in yellow. Beside them, your app's metrics endpoint is scraped by the user workload Prometheus in a separate namespace, also yellow. Below, both Prometheus layers feed Thanos Querier, which gives one query view, and both send alerts to Alertmanager, which routes them. Thanos Querier feeds the console Observe section, shown in black, with metrics, alerts and dashboards.](../images/openshift-openshift-monitoring/1796023395544-709401918.png)

*Two Prometheus layers keep your app metrics away from the cluster's own, while Thanos Querier lets you query both together.*

When user workload monitoring is enabled, the Operator creates a second namespace, `openshift-user-workload-monitoring`, with its own Prometheus, its own Prometheus Operator and a Thanos Ruler. Your app metrics go there, so a noisy app cannot crowd out the metrics that keep the cluster healthy.

|  | Platform monitoring | User workload monitoring |
|---|---|---|
| Namespace | openshift-monitoring | openshift-user-workload-monitoring |
| On by default | Yes | No, admin sets enableUserWorkload |
| Watches | Nodes, control plane, Operators, containers | Your apps through ServiceMonitor and PodMonitor |
| Config ConfigMap | cluster-monitoring-config | user-workload-monitoring-config |
| Default retention | 15 days | 24 hours |
| Who edits rules | Red Hat ships them; do not change | Project teams with monitoring roles |

---

## 4. Configuring the Stack

You never edit the Prometheus pods directly; the Operator would undo it. Configuration lives in a ConfigMap that the Operator reads. Kabir's first change turned on user workload monitoring and gave platform Prometheus a persistent volume, because by default it stores data on an emptyDir that is lost when the pod moves.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: cluster-monitoring-config
  namespace: openshift-monitoring
data:
  config.yaml: |
    enableUserWorkload: true
    prometheusK8s:
      retention: 15d
      volumeClaimTemplate:
        spec:
          storageClassName: gp3-csi
          resources:
            requests:
              storage: 100Gi
```

*cluster-monitoring-config: turns on user workload monitoring and keeps 15 days of platform metrics on a 100 GiB volume.*

```bash
oc apply -f cluster-monitoring-config.yaml
oc get pods -n openshift-user-workload-monitoring
```

```plaintext
NAME                                   READY   STATUS    RESTARTS   AGE
prometheus-operator-5b8c7d9f6-k2mzt    2/2     Running   0          94s
prometheus-user-workload-0             6/6     Running   0          81s
prometheus-user-workload-1             6/6     Running   0          81s
thanos-ruler-user-workload-0           4/4     Running   0          80s
thanos-ruler-user-workload-1           4/4     Running   0          80s
```

Settings for the user layer, such as its retention and storage, go into the `user-workload-monitoring-config` ConfigMap in that new namespace. The storage class name above is the AWS default on recent releases; use whatever `oc get storageclass` shows on your cluster.

---

## 5. Connecting Your App: ServiceMonitor and PrometheusRule

Spring Boot exposes Prometheus metrics at `/actuator/prometheus` once Micrometer's Prometheus registry is on the classpath. A **ServiceMonitor** tells Prometheus which Service to scrape, on which port and how often.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: results-api
  namespace: results
spec:
  selector:
    matchLabels:
      app: results-api
  endpoints:
    - port: web
      path: /actuator/prometheus
      interval: 30s
```

*Scrape every Service labelled app=results-api on its port named web, every 30 seconds.*

A **PrometheusRule** holds alerting rules. This one fires when the 95th percentile latency stays above one second for five minutes. It needs histogram buckets, which Spring Boot publishes when `management.metrics.distribution.percentiles-histogram.http.server.requests=true` is set.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: results-api-alerts
  namespace: results
spec:
  groups:
    - name: results-api
      rules:
        - alert: ResultsApiSlow
          expr: |
            histogram_quantile(0.95,
              sum by (le) (rate(http_server_requests_seconds_bucket{job="results-api"}[5m]))
            ) > 1
          for: 5m
          labels:
            severity: warning
          annotations:
            summary: "results-api p95 latency is above 1 second"
            description: "p95 has been {{ $value | humanizeDuration }} for 5 minutes."
```

*Alert when p95 latency of results-api stays above 1 second for 5 minutes.*

![Steps to monitor an app, in two rows. Top row: edit the ConfigMap with enableUserWorkload true. The Operator reacts and the user workload stack starts. You create a ServiceMonitor in your project, highlighted in yellow. Bottom row: Prometheus scrapes the app every 30 seconds. A PrometheusRule checks for p95 above 1 second, highlighted in yellow. The alert fires and the team is told, shown in black.](../images/openshift-openshift-monitoring/1796023396276-7682836.png)

*Once user workload monitoring is on, project teams only write two small YAML files.*

Developers need roles to create these objects: `monitoring-edit` for ServiceMonitors, PodMonitors and rules, or `monitoring-rules-edit` for rules only. Granting looks like `oc policy add-role-to-user monitoring-edit dev1 -n results`.

---

## 6. Querying From the Console and the API

In the console, **Observe, Metrics** takes a PromQL query, **Observe, Alerts** lists firing alerts and silences, and **Observe, Dashboards** shows ready made views for nodes, namespaces and workloads. The same data is reachable from a script through the Thanos Querier route. The user needs the `cluster-monitoring-view` cluster role for this route.

```bash
#!/usr/bin/env bash
set -euo pipefail
token="$(oc whoami -t)"
host="$(oc -n openshift-monitoring get route thanos-querier -o jsonpath='{.spec.host}')"
curl -sk -G "https://${host}/api/v1/query" \
  -H "Authorization: Bearer ${token}" \
  --data-urlencode 'query=sum by (namespace) (rate(container_cpu_usage_seconds_total{namespace="results"}[5m]))'
```

*query.sh: CPU cores used by the results project over the last 5 minutes. It passed shellcheck.*

```plaintext
{"status":"success","data":{"resultType":"vector","result":[{"metric":{"namespace":"results"},"value":[1796031125.512,"2.4137"]}]}}
```

For a quick look without PromQL, `oc adm top pods -n results` reads the resource metrics API that metrics-server serves.

> 💡 **Why built in beats do it yourself here**
> 
> Kabir's Helm Prometheus died silently because nobody watched the watcher. The built in stack runs two replicas, is upgraded with the cluster, and ships alerts about its own health, such as a Prometheus that cannot scrape or is running out of space. Your app metrics inherit all of that for free.

---

## 7. Kabir's Week, Step by Step

1. **Turn on the user layer:** apply `cluster-monitoring-config` with `enableUserWorkload: true` and persistent storage.
2. **Expose metrics:** add the Micrometer Prometheus registry and histogram setting to `results-api`.
3. **Scrape:** create the ServiceMonitor and check the target is up under Observe, Targets.
4. **Alert:** create the PrometheusRule for p95 latency and another for pod restarts.
5. **Route:** point Alertmanager at the team's Slack channel, covered in the Alertmanager topic.
6. **Retire the old Prometheus:** uninstall the Helm release and delete its volume.

A month later the next result day had a smaller slowdown at 10:04. The `ResultsApiSlow` alert reached Slack at 10:09, the team scaled the deployment from six to twelve pods by 10:13, and students barely noticed. The 25 silent minutes became five.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift ships Prometheus, Alertmanager and Thanos Querier, already running.
- Reality: app metrics need user workload monitoring turned on first.
- Reality: changes go in the ConfigMaps; the Operator reverts direct edits.
- Reality: dashboards are in the console; Grafana is optional and self managed.

**❌ Cons**

- Myth: you must install Prometheus yourself on OpenShift.
- Myth: the platform Prometheus automatically scrapes your app.
- Myth: you tune monitoring by editing the Prometheus StatefulSet.
- Myth: OpenShift still bundles a Grafana you can customise.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a second Prometheus Operator | It clashes with the built in one over the same CRDs | Use user workload monitoring |
| No persistent volume for Prometheus | Metrics vanish when the pod reschedules | Set volumeClaimTemplate in the ConfigMap |
| Putting app ServiceMonitors in openshift-* namespaces | They are not picked up by the user layer | Create them in your own project |
| ServiceMonitor port number instead of name | Target never appears | Name the Service port and use that name |
| Editing Red Hat alert rules | Changes are reverted on upgrade | Write your own PrometheusRule |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What monitoring comes with OpenShift? | CMO, Prometheus, Alertmanager, Thanos Querier, node-exporter, kube-state-metrics, console Observe |
| How do you monitor your own app? | enableUserWorkload, ServiceMonitor or PodMonitor, PrometheusRule, roles |
| Why two Prometheus layers? | Isolation of app metrics from cluster health, separate config and retention |
| Where do you change retention? | cluster-monitoring-config or user-workload-monitoring-config, not the pods |
| What replaced the bundled Grafana? | Console dashboards; self managed Grafana against Thanos Querier |

#### A weak answer and a strong one

> OpenShift has Prometheus, so I would just install Grafana and look at the graphs.

> OpenShift ships a monitoring stack managed by the Cluster Monitoring Operator, with Prometheus, Alertmanager and Thanos Querier. For apps I enable user workload monitoring in cluster-monitoring-config, then teams add a ServiceMonitor and a PrometheusRule in their project. On my last team that replaced a self installed Prometheus that had silently filled its disk, and our latency alert now reaches Slack within five minutes.

The strong answer names the Operator and both layers, gives the exact objects and ends with a measurable result.

---

## 11. Try This Today

- **Get a cluster:** OpenShift Local runs a single node cluster on your laptop, free with a Red Hat developer account; its monitoring is off by default and is enabled with `crc config set enable-cluster-monitoring true` and at least 14 GiB of memory.
- **Look around:** run `oc get pods -n openshift-monitoring` and open Observe, Metrics. Try `sum by (namespace) (kube_pod_container_status_restarts_total)`.
- **Enable apps:** apply the ConfigMap above without the storage block and watch the new namespace appear.
- **Scrape something:** deploy any app with a /metrics endpoint, add a ServiceMonitor and find its target.
- **No laptop room?:** the free Developer Sandbox shows the Observe pages for your own project, though you cannot change cluster config there.

---

## 12. Key Takeaways

- OpenShift ships a supported monitoring stack in openshift-monitoring, managed by the Cluster Monitoring Operator.
- Platform monitoring is always on; user workload monitoring must be enabled with enableUserWorkload.
- Configure through cluster-monitoring-config and user-workload-monitoring-config, never by editing pods.
- Teams connect apps with a ServiceMonitor and add alerts with a PrometheusRule in their own project.
- Thanos Querier gives one view over both layers in the console and the API.
- Next up is **Prometheus**, which opens the engine itself: scraping, the time series database, metric types and PromQL.
