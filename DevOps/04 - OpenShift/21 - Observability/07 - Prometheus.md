# Prometheus

*OpenShift › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-prometheus-2

Samar was a platform engineer at a digital lending company in Chennai. The company ran its loan apps on an OpenShift cluster with 12 worker nodes. Over two years, four app teams had each installed their own community Prometheus from OperatorHub, in their own namespaces, with their own dashboards. Together these copies used about 46 GB of memory, and no two of them were configured the same way.

One Tuesday at 11:40 AM, the disbursal API started returning HTTP 503 for about 8% of requests after a database password rotation. That team's Prometheus had stopped scraping three weeks earlier because someone renamed a Service port, and nobody noticed. The failures ran for 38 minutes until a customer support lead called. Around 1,200 loan disbursals had to be retried by hand.

Samar's fix was not another tool. OpenShift already had a supported Prometheus stack, and it could watch app metrics too. This lesson follows how Samar switched every team to it.

![Map of this topic. A black header node, Prometheus, points to a dashed box with six parts in two columns. Pull based metrics: scrape, store, query. ServiceMonitor: scrape your own app. Two stacks: platform and user workload. PromQL and alerts: queries and PrometheusRule. Turning it on: one ConfigMap flag. Interview questions: what they really ask, in grey.](../images/openshift-prometheus-2/1796023335408-816054998.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Prometheus Is

> 💡 **In one line**
> 
> Prometheus is an open source monitoring system that regularly pulls numeric metrics over HTTP from the targets it discovers, stores them as time series, and lets you query and alert on them with PromQL.

Prometheus works on a **pull** model. Every app or exporter exposes a plain text page, usually at `/metrics`. Prometheus visits each target on a schedule, called a **scrape**, and stores every value with a timestamp and a set of labels such as `namespace`, `pod` and `status`. One metric name plus one unique set of labels is one **time series**.

There are four metric types. A **counter** only goes up, like total requests. A **gauge** goes up and down, like memory in use. A **histogram** counts values in buckets, so you can calculate percentiles like p95 latency. A **summary** calculates quantiles inside the app and is rarer in new code.

On OpenShift you almost never install Prometheus yourself. The **Cluster Monitoring Operator** runs it for you, along with Alertmanager, Thanos Querier, node exporter and kube state metrics, and Red Hat supports and upgrades it with the cluster.

---

## 2. Two Stacks: Platform and User Workload

OpenShift runs Prometheus in two separate places. Knowing which one you are talking to explains most of the confusion people have.

|  | Platform monitoring | User workload monitoring |
|---|---|---|
| Namespace | openshift-monitoring | openshift-user-workload-monitoring |
| On by default? | Yes, on every cluster | No, one flag turns it on |
| What it scrapes | API server, etcd, kubelets, nodes, cluster operators | Your apps, through ServiceMonitor and PodMonitor |
| Default retention | 15 days | 24 hours |
| Who configures it | Cluster admins, via cluster-monitoring-config | Cluster admins, via user-workload-monitoring-config |
| Who adds targets and rules | Nobody, it is managed | App teams, in their own namespaces |

![Architecture of OpenShift monitoring from top to bottom. Cluster components such as the API server, etcd and kubelets are scraped by the Platform Prometheus in openshift-monitoring. Your app pods, which expose /metrics, are scraped by the User workload Prometheus, which reads your ServiceMonitors. Both Prometheus stacks feed the Thanos Querier, highlighted in yellow, which gives one query endpoint. Both also send alerts to Alertmanager, also yellow, which routes firing alerts. The Thanos Querier serves the black node at the bottom, the Console and API under Observe, Metrics.](../images/openshift-prometheus-2/1796023336197-598732953.png)

*Two Prometheus stacks, one place to query them.*

Each stack runs two Prometheus replicas for high availability. **Thanos Querier** sits in front of all of them, removes the duplicate samples and gives you one endpoint. That is why the console can show a platform metric and your app metric on the same graph.

---

## 3. Checking the Built In Stack

Start by confirming the platform stack is healthy before you build on it.

```bash
oc get clusteroperator monitoring
oc -n openshift-monitoring get pods -l app.kubernetes.io/name=prometheus
oc -n openshift-monitoring get pods | grep -E 'thanos-querier|alertmanager-main'
```

*The label selector shows only the Prometheus pods. The grep picks out Thanos Querier and Alertmanager.*

On an OpenShift 4.19 cluster the output looks roughly like this. Pod suffixes, ages and container counts differ between versions.

```plaintext
NAME         VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
monitoring   4.19.14   True        False         False      21d
NAME               READY   STATUS    RESTARTS   AGE
prometheus-k8s-0   6/6     Running   0          21d
prometheus-k8s-1   6/6     Running   0          21d
alertmanager-main-0                 6/6     Running   0          21d
alertmanager-main-1                 6/6     Running   0          21d
thanos-querier-7c9d8b6f5-4xkqp      6/6     Running   0          21d
thanos-querier-7c9d8b6f5-m2wzr      6/6     Running   0          21d
```

> **Note**
> 
> Never edit the Prometheus or Alertmanager objects in openshift-monitoring directly. The operator puts them back within minutes. All changes go through the two ConfigMaps shown in the next section.

---

## 4. Turning On User Workload Monitoring

A cluster admin enables monitoring for apps with one key in the `cluster-monitoring-config` ConfigMap. Samar also gave the platform Prometheus a persistent volume, so 15 days of history survive pod restarts.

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

*The real settings live inside the config.yaml string. A YAML mistake inside it will not show up in oc apply, so check the cluster operator status afterwards.*

Settings for the user workload stack live in a second ConfigMap in its own namespace. Samar kept 7 days instead of the 24 hour default, because teams wanted to compare today with last week.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: user-workload-monitoring-config
  namespace: openshift-user-workload-monitoring
data:
  config.yaml: |
    prometheus:
      retention: 7d
      volumeClaimTemplate:
        spec:
          storageClassName: gp3-csi
          resources:
            requests:
              storage: 50Gi
```

```bash
oc apply -f cluster-monitoring-config.yaml -f user-workload-monitoring-config.yaml
oc -n openshift-user-workload-monitoring get pods
```

A minute or two later the new stack is up. The output below is from the same 4.19 cluster.

```plaintext
configmap/cluster-monitoring-config configured
configmap/user-workload-monitoring-config created
NAME                                   READY   STATUS    RESTARTS   AGE
prometheus-operator-6b7f9c8d54-tq8lz   2/2     Running   0          94s
prometheus-user-workload-0             6/6     Running   0          81s
prometheus-user-workload-1             6/6     Running   0          81s
thanos-ruler-user-workload-0           4/4     Running   0          80s
thanos-ruler-user-workload-1           4/4     Running   0          80s
```

---

## 5. Scraping Your App With a ServiceMonitor

The disbursal API is a Spring Boot app with Micrometer, which exposes metrics at `/actuator/prometheus`. The team needs two objects in their own namespace: a Service with a **named** port, and a ServiceMonitor that points at that port name.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: disbursal-api
  namespace: lending
  labels:
    app: disbursal-api
spec:
  selector:
    app: disbursal-api
  ports:
    - name: web
      port: 8080
      targetPort: 8080
---
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: disbursal-api
  namespace: lending
spec:
  selector:
    matchLabels:
      app: disbursal-api
  endpoints:
    - port: web
      path: /actuator/prometheus
      interval: 30s
```

*The ServiceMonitor selects Services by label and scrapes the port called web every 30 seconds. Renaming that port without updating the ServiceMonitor silently stops scraping, which is exactly what bit Samar's team.*

Developers need permission to create these objects. OpenShift ships cluster roles for this, and a project admin grants them per namespace.

```bash
oc policy add-role-to-user monitoring-edit priya -n lending
oc policy add-role-to-group monitoring-rules-view qa-team -n lending
```

*monitoring-edit allows ServiceMonitor, PodMonitor and PrometheusRule objects. monitoring-rules-view only allows reading rules.*

To check that scraping works, open **Observe, Targets** in the console as an admin, or run the query `up{namespace="lending"}`. A value of 1 means the last scrape succeeded; 0 means Prometheus found the target but could not scrape it.

---

## 6. PromQL You Will Actually Use

PromQL selects series by name and labels, then applies functions. Counters are almost always wrapped in `rate()`, which turns a running total into a per second rate over a time window.

| Question | PromQL |
|---|---|
| Is my app being scraped? | `up{namespace="lending"}` |
| Requests per second | `sum(rate(http_server_requests_seconds_count{namespace="lending"}[5m]))` |
| Share of 5xx errors | `sum(rate(http_server_requests_seconds_count{status=~"5.."}[5m])) / sum(rate(http_server_requests_seconds_count[5m]))` |
| p95 latency | `histogram_quantile(0.95, sum by (le) (rate(http_server_requests_seconds_bucket[5m])))` |
| Memory per pod | `sum by (pod) (container_memory_working_set_bytes{namespace="lending", container!=""})` |

The p95 query needs histogram buckets. Spring Boot only publishes them when `management.metrics.distribution.percentiles-histogram.http.server.requests=true` is set.

Most of the time you run these in **Observe, Metrics**. For scripts, the Thanos Querier route speaks the standard Prometheus HTTP API. Samar's account has the `cluster-monitoring-view` role, which this route needs.

```bash
TOKEN=$(oc whoami -t)
HOST=$(oc -n openshift-monitoring get route thanos-querier -o jsonpath='{.spec.host}')
curl -sG "https://$HOST/api/v1/query" \
  -H "Authorization: Bearer $TOKEN" \
  --data-urlencode 'query=up{namespace="lending",job="disbursal-api"}'
```

The response is JSON. Timestamps and pod names will differ on your cluster.

```plaintext
{"status":"success","data":{"resultType":"vector","result":[
 {"metric":{"__name__":"up","job":"disbursal-api","namespace":"lending","pod":"disbursal-api-6f9c7d8b4-2kqzp"},"value":[1764498000.123,"1"]},
 {"metric":{"__name__":"up","job":"disbursal-api","namespace":"lending","pod":"disbursal-api-6f9c7d8b4-x7mlt"},"value":[1764498000.123,"1"]}
]}}
```

---

## 7. Alerts With PrometheusRule, and Samar's Fix

A metric nobody watches is only half the job. Teams write alert rules as a `PrometheusRule` in their own namespace. OpenShift adds the namespace label to every query in it, so a team can only alert on its own data.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: disbursal-api-alerts
  namespace: lending
spec:
  groups:
    - name: disbursal-api
      rules:
        - alert: DisbursalApiHighErrorRate
          expr: |
            sum(rate(http_server_requests_seconds_count{job="disbursal-api",status=~"5.."}[5m]))
            /
            sum(rate(http_server_requests_seconds_count{job="disbursal-api"}[5m])) > 0.02
          for: 5m
          labels:
            severity: critical
          annotations:
            summary: Disbursal API 5xx rate above 2 percent
            description: "{{ $value | humanizePercentage }} of requests failed over 5 minutes."
        - alert: DisbursalApiDown
          expr: absent(up{job="disbursal-api"} == 1)
          for: 5m
          labels:
            severity: critical
          annotations:
            summary: No healthy disbursal-api target is being scraped
```

*for: 5m keeps the alert pending until the condition holds for 5 minutes. The second rule catches the silent failure from the story: no successful scrape at all.*

![Alert flow in two rows. First row, left to right: the App counts requests and its status label shows 5xx responses, then Prometheus scrapes every 30 seconds, then the Rule evaluates, highlighted in yellow, checking for an error rate above 2 percent. Second row: the alert is Pending for 5 minutes to ignore short blips, then Alertmanager, in yellow, routes it to on call, then the black final node, Samar is paged within 6 minutes.](../images/openshift-prometheus-2/1796023337213-778447217.png)

*From a counter in the app to a page on a phone.*

Here is how Samar moved all four teams over in one sprint.

1. **Enable:** set `enableUserWorkload: true` and the retention and storage settings shown above.
2. **Grant:** give each team's developers `monitoring-edit` in their namespaces.
3. **Migrate:** each team turned its scrape config into ServiceMonitors and its rules into PrometheusRule objects.
4. **Remove:** uninstall the four community Prometheus operators and delete their instances.
5. **Guard:** add an `absent(up == 1)` style rule for every critical service.
6. **Test:** scale the disbursal API to zero in staging and confirm the page arrives.

A month later, a bad config pushed the disbursal API's error rate to 6%. The alert fired 5 minutes after the first errors, and the team rolled back 4 minutes after that. About 70 disbursals were affected instead of 1,200, and the cluster had 46 GB of memory back.

> 💡 **What changed**
> 
> Samar did not add a smarter tool. One supported stack replaced four unmanaged ones, the rules lived next to the apps in Git, and an alert existed for the case where metrics simply stop arriving.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift ships a supported Prometheus stack, and user workload monitoring covers your apps with one flag.
- Reality: Prometheus pulls metrics from targets; apps only expose a /metrics page.
- Reality: Prometheus is built for numbers over time; logs belong in Loki and traces in Tempo.
- Reality: a target that stops being scraped makes no noise unless you alert on up or absent().

**❌ Cons**

- Myth: every team should install its own Prometheus from OperatorHub.
- Myth: apps push their metrics to Prometheus.
- Myth: Prometheus can replace logs if you add enough labels.
- Myth: no alerts firing means everything is fine.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing Prometheus objects in openshift-monitoring | The operator reverts the change | Use the two monitoring ConfigMaps |
| Unnamed or renamed Service port | ServiceMonitor finds nothing to scrape | Name the port and match it in the ServiceMonitor |
| Using rate() on a gauge or no rate() on a counter | Graphs show nonsense | rate() for counters, raw values for gauges |
| Labels like user ID or order ID | Millions of series, Prometheus runs out of memory | Keep label values to a small fixed set |
| Alerts with no for: clause | Pages on every short blip | Add for: 5m or similar |

---

## 10. Interview Questions on This Topic

Prometheus is one of the most asked topics in SRE and platform interviews, and OpenShift roles add the operator details on top.

| Question | What a strong answer includes |
|---|---|
| Push or pull? | Pull over HTTP, service discovery, exporters, Pushgateway only for short jobs |
| How do you monitor your own app on OpenShift? | enableUserWorkload, Service with named port, ServiceMonitor, monitoring-edit role |
| What does Thanos Querier do here? | One query endpoint across replicas and both stacks, with deduplication |
| Counter vs gauge vs histogram? | Only up, up and down, buckets for percentiles with histogram_quantile |
| Why might an app's metrics be missing? | Port name mismatch, wrong label selector, missing permission, up equals 0 |

#### A weak answer and a strong one

> Prometheus collects metrics and we see them in Grafana.

> On OpenShift the Cluster Monitoring Operator runs Prometheus for the platform, and we enabled user workload monitoring so teams add ServiceMonitors and PrometheusRules in their own namespaces. Thanos Querier gives one endpoint for both. After a renamed Service port silently stopped scraping once, we added absent(up == 1) alerts for every critical service, and the next incident paged us in 5 minutes instead of 38.

The strong answer names the real components, shows the ownership model and ends with a lesson learned from a real outage.

---

## 11. Try This Today

You can do all of this for free on a laptop in about an hour.

- **Get a cluster:** install Red Hat OpenShift Local with a free Red Hat developer account, run `crc config set enable-cluster-monitoring true` and give it at least 14 GB of memory, then `crc setup` and `crc start`.
- **Enable user workloads:** apply the cluster-monitoring-config ConfigMap from section 4 without the storage part.
- **Deploy an app:** run any small app that serves `/metrics`, create a Service with a port named web, and apply a ServiceMonitor.
- **Query it:** in Observe, Metrics run `up{namespace="your-project"}`, then a `rate()` query on one of its counters.
- **Break it:** apply the `absent(up == 1)` rule, scale the app to zero, and watch the alert go from pending to firing under Observe, Alerting.

---

## 12. Key Takeaways

- Prometheus pulls metrics over HTTP, stores them as labelled time series and is queried with PromQL.
- OpenShift runs a platform stack by default; user workload monitoring is one flag in cluster-monitoring-config.
- Apps are scraped through a Service with a named port and a ServiceMonitor in their own namespace.
- Thanos Querier gives one query endpoint across both stacks.
- Alerts live in PrometheusRule objects, and an absent() rule catches metrics that silently stop.
- Next up is **Loki**, which shows how OpenShift collects, stores and queries logs from every pod.
