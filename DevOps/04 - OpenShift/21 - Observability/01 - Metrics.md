# Metrics

*OpenShift › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-metrics-2

Meher was an SRE at a food delivery startup in Hyderabad. The ordering platform ran on an OpenShift 4.18 cluster on AWS with 18 worker nodes. One Friday at 8:15 PM, right in the dinner rush, the support team reported that checkout was hanging. Meher opened the console. CPU across the checkout pods sat at 35%, memory was flat, and every pod was Running. By every graph Meher had, the system was healthy.

Customers did not agree. Over the next 50 minutes about 1,200 carts were abandoned, roughly ₹6 lakh of orders. The cause turned out to be the checkout service waiting for a free database connection: its pool had 10 connections and at peak 40 requests were queued for one. Nothing in the cluster's built in graphs could show that, because those graphs only knew about CPU, memory and pods, not about the app.

The week after, Meher turned on monitoring for user workloads, exposed the app's own metrics and wrote three PromQL queries that would have shown the problem in two minutes. This topic walks through the same work.

![Map of this topic. A black header node, Metrics, points to a dashed box with six parts. Time series: name, labels and value. App metrics: ServiceMonitor. Metric types: counter, gauge and histogram. PromQL you use: rate, sum and quantiles. Built in monitoring: Prometheus and Thanos. Interview questions: what they really ask.](../images/openshift-metrics-2/1796023345921-846069401.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Metrics Are

> 💡 **In one line**
> 
> A metric is a number measured again and again over time, identified by a name and a set of labels, such as requests per second for one service or memory used by one pod, stored as a time series that you can graph, compare and alert on.

Metrics are the cheapest of the three observability signals. A log line describes one event; a metric summarises thousands of events into one number every few seconds. That is why metrics are what you look at first, and why alerts are almost always built on metrics.

On OpenShift, metrics follow the Prometheus model. A target exposes plain text on an HTTP endpoint, usually `/metrics`, and Prometheus *scrapes* it on an interval. Each line is one sample of one time series.

```plaintext
http_server_requests_seconds_count{method="POST",status="200",uri="/api/checkout"} 918244
hikaricp_connections_active{pool="HikariPool-1"} 10
hikaricp_connections_pending{pool="HikariPool-1"} 37
```

*Three time series from the checkout app. The part in braces is labels; the last number is the current value.*

---

## 2. The Four Metric Types

| Type | What it does | Example | How you query it |
|---|---|---|---|
| Counter | Only goes up, resets to zero on restart | `http_server_requests_seconds_count` | Always wrap in `rate()` or `increase()` |
| Gauge | Goes up and down | `hikaricp_connections_pending`, memory in bytes | Use the value directly, or `avg_over_time()` |
| Histogram | Counts observations into buckets | `http_server_requests_seconds_bucket` | `histogram_quantile()` over `rate()` of buckets |
| Summary | Quantiles computed inside the app | `_count`, `_sum` and quantile series | Read as is; cannot be combined across pods |

Two simple frameworks tell you which metrics matter. For services, use **RED**: rate, errors and duration. For resources such as nodes, disks and connection pools, use **USE**: utilisation, saturation and errors. Meher's problem was saturation of a connection pool, and nobody was measuring it.

---

## 3. How OpenShift Collects Metrics

Every OpenShift cluster ships with a monitoring stack run by the **Cluster Monitoring Operator**. You do not install it, and you should not edit its pods by hand.

![Architecture from top to bottom. Platform targets such as the kubelet and node exporter feed the platform Prometheus in openshift-monitoring, highlighted in yellow. Your app pods expose /metrics and are selected by a ServiceMonitor in your namespace, which feeds the user workload Prometheus for your projects, highlighted in yellow. Both Prometheus instances feed the Thanos Querier, one query endpoint, highlighted in yellow. The Thanos Querier feeds the console and API, the Observe menu and alerts, shown in black.](../images/openshift-metrics-2/1796023347471-407126870.png)

*Two Prometheus stacks, one for the platform and one for your apps, joined by one query endpoint.*

| Component | Namespace | Job |
|---|---|---|
| Prometheus (prometheus-k8s) | openshift-monitoring | Scrapes nodes, kubelets, the API server and cluster operators |
| node-exporter, kube-state-metrics | openshift-monitoring | Expose node level and object level metrics |
| Alertmanager | openshift-monitoring | Groups alerts and sends them to Slack, email or PagerDuty |
| Thanos Querier | openshift-monitoring | Merges platform and user metrics behind one PromQL endpoint |
| metrics-server | openshift-monitoring | Serves the resource metrics API used by `oc adm top` and autoscaling |
| Prometheus (user workload) | openshift-user-workload-monitoring | Scrapes your ServiceMonitors and PodMonitors once enabled |

#### Quick numbers without PromQL

```bash
oc adm top nodes | head -4
oc adm top pods -n checkout --sort-by=cpu | head -4
```

```plaintext
NAME                           CPU(cores)   CPU%   MEMORY(bytes)   MEMORY%
ip-10-0-141-27.ec2.internal    1288m        16%    14820Mi         47%
ip-10-0-152-90.ec2.internal    2410m        30%    19044Mi         61%
ip-10-0-167-13.ec2.internal    986m         12%    11208Mi         36%
NAME                            CPU(cores)   MEMORY(bytes)
checkout-api-6b8d9c7f4-2kq7x    412m         1260Mi
checkout-api-6b8d9c7f4-9xw2m    398m         1231Mi
checkout-api-6b8d9c7f4-tt5bn    377m         1198Mi
```

*Output from a cluster on AWS during normal load; your numbers will differ. This is all Meher could see that Friday.*

---

## 4. Turn On Monitoring for Your Apps

Platform monitoring is on by default. Monitoring for your own projects is one setting in a ConfigMap, and a cluster admin sets it once.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: cluster-monitoring-config
  namespace: openshift-monitoring
data:
  config.yaml: |
    enableUserWorkload: true
```

*Apply with `oc apply -f`. If the ConfigMap already exists, add the key instead of replacing other settings in it.*

```bash
oc get pods -n openshift-user-workload-monitoring
```

```plaintext
NAME                                   READY   STATUS    RESTARTS   AGE
prometheus-operator-6f7b748d5b-t7nbg   2/2     Running   0          4m
prometheus-user-workload-0             6/6     Running   0          3m
prometheus-user-workload-1             6/6     Running   0          3m
thanos-ruler-user-workload-0           4/4     Running   0          3m
thanos-ruler-user-workload-1           4/4     Running   0          3m
```

*Container counts vary between OpenShift releases. What matters is that every pod is Running.*

App teams then need permission to create monitoring resources in their own namespace. The built in `monitoring-edit` role covers ServiceMonitors, PodMonitors and PrometheusRules.

```bash
oc policy add-role-to-user monitoring-edit meher -n checkout
```

---

## 5. Expose App Metrics and Add a ServiceMonitor

The checkout service is Spring Boot, so Micrometer with the `micrometer-registry-prometheus` dependency does the work. Two settings expose the endpoint and add latency buckets.

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,prometheus
  metrics:
    distribution:
      slo:
        "[http.server.requests]": 100ms,250ms,500ms,1s,2s,5s
```

*application.yml. The SLO list becomes histogram buckets, so you can compute percentiles in PromQL.*

Prometheus finds targets through a Service, and the ServiceMonitor picks that Service by label and names its port.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: checkout-api
  namespace: checkout
  labels:
    app: checkout-api
spec:
  selector:
    app: checkout-api
  ports:
    - name: http
      port: 8080
      targetPort: 8080
---
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: checkout-api
  namespace: checkout
spec:
  selector:
    matchLabels:
      app: checkout-api
  endpoints:
    - port: http
      path: /actuator/prometheus
      interval: 30s
```

*The ServiceMonitor's `port` must match the Service port *name*, not the number.*

![Scrape flow in two rows. First row from left to right: the Spring Boot app serves /actuator/prometheus. The Service has a named port called http. The ServiceMonitor selects the Service by label, highlighted in yellow. Second row: Prometheus scrapes every 30 seconds. The Thanos Querier is the PromQL endpoint, highlighted in yellow. A dashboard or alert fires when p95 is above 1 second, shown in black. The ServiceMonitor feeds Prometheus.](../images/openshift-metrics-2/1796023348810-95117170.png)

*From an app endpoint to an alert. If any link has the wrong label or port name, the target never appears.*

Within a minute the target should show as up. In the console, open the Observe menu, then Targets, or run the query `up{namespace="checkout"}` on the Metrics page.

---

## 6. PromQL You Will Actually Use

These queries work on the Metrics page in the console. Each one answers a question Meher needed answered that Friday.

```plaintext
sum(rate(http_server_requests_seconds_count{namespace="checkout",uri="/api/checkout"}[5m]))

sum(rate(http_server_requests_seconds_count{namespace="checkout",status=~"5.."}[5m]))
  / sum(rate(http_server_requests_seconds_count{namespace="checkout"}[5m]))

histogram_quantile(0.95, sum by (le) (rate(http_server_requests_seconds_bucket{namespace="checkout",uri="/api/checkout"}[5m])))

max by (pod) (hikaricp_connections_pending{namespace="checkout"})
```

*Requests per second, error ratio, p95 latency in seconds, and requests waiting for a database connection per pod.*

You can run the same queries from a terminal through the Thanos Querier route. Your user needs the `cluster-monitoring-view` cluster role for cluster wide queries.

```bash
HOST=$(oc get route thanos-querier -n openshift-monitoring -o jsonpath='{.spec.host}')
curl -s -G -H "Authorization: Bearer $(oc whoami -t)" "https://$HOST/api/v1/query" --data-urlencode 'query=max(hikaricp_connections_pending{namespace="checkout"})'
```

```plaintext
{"status":"success","data":{"resultType":"vector","result":[{"metric":{},"value":[1764251712.481,"37"]}]}}
```

*The value pair is a Unix timestamp and the sample value as a string.*

> **Note**
> 
> Watch label cardinality. Every unique combination of labels is a new time series. A label holding user IDs or order IDs can create millions of series and slow the user workload Prometheus for every team. Put IDs in logs and traces, not in metric labels.

---

## 7. Meher's Friday, Replayed Properly

Two weeks later the dinner rush came again. This is how it went with app metrics in place.

1. **8:06 PM:** an alert fires because checkout p95 latency has been above 1 second for 5 minutes.
2. **8:07 PM:** the error ratio query shows under 0.5%, so requests are slow, not failing.
3. **8:08 PM:** `hikaricp_connections_pending` shows 20 to 30 waiting requests per pod against a pool of 10.
4. **8:12 PM:** after checking the database allows 300 connections, Meher raises the pool to 30 per pod across 6 pods and rolls it out.
5. **8:20 PM:** pending connections drop to 0 and p95 falls from 3.8 seconds to 420 milliseconds.
6. **Next day:** a PrometheusRule alerts when pending connections stay above 5, before customers feel it.

> 💡 **What changed**
> 
> The cluster was the same and CPU was still 35%. What changed was measuring the thing that was actually saturated. Platform metrics tell you the machines are fine; only app metrics tell you the customers are fine.

---

## 8. Common Myths

**✅ Pros**

- Reality: low CPU and memory say nothing about queues, pools or latency inside the app.
- Reality: OpenShift already runs Prometheus; you enable user workload monitoring instead of installing your own.
- Reality: a counter alone is meaningless; its rate over time is the useful number.
- Reality: averages hide slow requests; percentiles from histograms show what users feel.

**❌ Cons**

- Myth: if CPU and memory look fine, the service is fine.
- Myth: every team should deploy its own Prometheus in its namespace.
- Myth: a counter value of 918,244 tells you how busy the service is.
- Myth: average latency is enough to set an alert.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Port number in the ServiceMonitor | Target never appears, no error anywhere obvious | Use the Service port name, such as http |
| Labels with user or order IDs | Millions of series, slow queries for everyone | Keep labels low cardinality; put IDs in logs |
| Graphing a raw counter | A line that only climbs and tells you nothing | Use `rate()` over a 5 minute window |
| Running a private Prometheus | Duplicate cost, no support, separate alerts | Use user workload monitoring |
| Editing pods in openshift-monitoring | The operator reverts changes or the stack breaks | Change only the documented ConfigMaps |

---

## 10. Interview Questions on This Topic

Metrics questions come up in nearly every SRE and platform round, often with a small PromQL task.

| Question | What a strong answer includes |
|---|---|
| Counter vs gauge vs histogram? | Counter only rises and needs rate; gauge goes up and down; histogram buckets give percentiles |
| How do you monitor your own app on OpenShift? | Enable user workload monitoring, expose /metrics, create a Service and ServiceMonitor |
| Why is my ServiceMonitor target missing? | Label selector mismatch, port name vs number, wrong path, missing monitoring-edit |
| How do you get p95 latency? | histogram_quantile(0.95, sum by (le) (rate(bucket[5m]))) |
| What is cardinality and why does it matter? | Each label combination is a series; high cardinality slows and bloats Prometheus |

#### A weak answer and a strong one

> I would check CPU and memory graphs in the console, and if they are high I would scale the pods.

> Platform metrics come from the built in Prometheus in openshift-monitoring. For the app, I enable user workload monitoring, expose a Micrometer endpoint and add a ServiceMonitor. I track RED for the service and USE for resources like the connection pool, and I alert on p95 from a histogram, not on averages. In one incident CPU was 35% but pending pool connections showed the real saturation.

The strong answer names the real components, uses a framework and backs it with an example where CPU was misleading.

---

## 11. Try This Today

The free Developer Sandbox for Red Hat OpenShift shows metrics for your own project in the console. If your sandbox does not let you create a ServiceMonitor, use OpenShift Local and set `enableUserWorkload: true` yourself.

- **Deploy:** any app that exposes Prometheus metrics, for example a Spring Boot app with the Micrometer Prometheus registry.
- **Wire it:** create a Service with a named port and a ServiceMonitor that selects it.
- **Check:** run `up{namespace="YOUR-NAMESPACE"}` on the Metrics page and confirm the value is 1.
- **Query:** write the rate, error ratio and p95 queries from this topic, and break the ServiceMonitor port name to see the target vanish.

---

## 12. Key Takeaways

- A metric is a named, labelled number sampled over time; it is the cheapest signal and the base of alerts.
- Counters need `rate()`, gauges are read directly, and histograms give percentiles.
- OpenShift runs platform Prometheus by default; enable user workload monitoring for your apps.
- A Service with a named port plus a ServiceMonitor is how your app gets scraped.
- Measure saturation inside the app, such as pools and queues, not just CPU and memory.
- Next up is **Logs**, which looks at the second signal: how to write logs that are easy to search, and how to read them next to your metrics on OpenShift.
