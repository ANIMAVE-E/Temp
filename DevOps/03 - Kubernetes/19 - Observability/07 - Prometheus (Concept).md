# Prometheus (Concept)

*Kubernetes › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-prometheus-concept

Aadhya ran the platform team at an edtech company in Pune. Once a year the company hosted mock board exam results for about 2.1 lakh students, all opening the results page within the same hour. At 10:05 AM on results day, the results API Pods started getting OOMKilled one after another. Pages took 14 seconds to load, and support received over 6,000 tickets before lunch.

The cluster had the Metrics Server, so `kubectl top pods` worked. It showed each Pod near its 1Gi memory limit. That was the problem with it: it only showed *now*. Nobody could answer the questions that mattered. When did memory start climbing? Was it the release on Monday? Did it happen on every Pod or one? It took two hours of guesswork to find a small memory leak in a PDF library added three days earlier.

The next week Aadhya installed Prometheus. The first graph told the whole story in one glance: memory per Pod had been rising by about 40 MB every hour since Monday's release. This lesson explains what Prometheus is, how it collects and stores that history, and how it would have paged the team two days before results day.

![Map of this topic. A black header node reads Prometheus (Concept) and points to six parts. Pull model, scraping /metrics endpoints. Time series and labels, how data is stored. PromQL, asking real questions. Alerts, rules and Alertmanager. Prometheus on Kubernetes, Helm and ServiceMonitor. And interview questions, what they really ask.](../images/kubernetes-prometheus-concept/1796029408340-670626575.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Prometheus Is

> 💡 **In one line**
> 
> Prometheus is an open source monitoring system that regularly pulls numeric metrics from your applications and infrastructure over HTTP, stores them as time series with labels, lets you query them with PromQL and fires alerts when a rule becomes true.

Prometheus started at SoundCloud in 2012 and joined the Cloud Native Computing Foundation in 2016, as the second project after Kubernetes. It graduated in 2018 and is now the default metrics system for Kubernetes clusters. Prometheus 3.0 came out in late 2024 with a new web UI and better support for OpenTelemetry data.

It is not a logging tool and not a tracing tool. Prometheus deals with **numbers over time**: requests per second, error counts, memory in bytes, queue length. That narrow focus is what makes it fast and cheap enough to collect thousands of metrics from every Pod every few seconds.

---

## 2. Why the Metrics Server Is Not Enough

The Metrics Server you met earlier and Prometheus both read numbers from the cluster, so they are easy to confuse. They solve different problems, and most production clusters run both.

|  | Metrics Server | Prometheus |
|---|---|---|
| History | Only the latest value | Every sample, kept for a retention period (15 days by default) |
| What it collects | CPU and memory of Pods and nodes | Anything exposed as a metric, including app metrics |
| Main user | HPA and kubectl top | Engineers, dashboards and alerts |
| Query language | None | PromQL |
| Alerting | None | Alert rules plus Alertmanager |
| Footprint | One small Deployment | A server with disk, plus exporters |

Aadhya's team was not missing data. They were missing *yesterday's* data. History is the single biggest reason teams add Prometheus.

---

## 3. The Pull Model, Time Series and Labels

Prometheus **pulls**. Each target exposes a plain text page, usually at `/metrics`, and Prometheus fetches it on a schedule called the **scrape interval**, commonly 15 or 30 seconds. The app does not need to know where Prometheus lives. A client library such as `prometheus_client` for Python or Micrometer for Spring Boot serves the page.

```bash
kubectl port-forward -n results deploy/results-api 8000:8000
curl -s localhost:8000/metrics | grep -A 4 'http_requests_total'
```

*Run the port-forward in one terminal and curl in another to see exactly what Prometheus sees.*

A Python service using prometheus_client returns lines like these; your names will differ.

```plaintext
# HELP http_requests_total Total HTTP requests handled
# TYPE http_requests_total counter
http_requests_total{method="GET",route="/result",status="200"} 1.842117e+06
http_requests_total{method="GET",route="/result",status="500"} 3921.0
http_requests_total{method="POST",route="/login",status="200"} 214508.0
```

Each unique combination of a metric name and its labels is one **time series**. Above, there are three series under one metric name. Every scrape adds a new timestamped sample to each series, and Prometheus stores them in its own local time series database (TSDB) on disk.

- **Counter:** only goes up, such as total requests or total errors. It resets to zero when the process restarts.
- **Gauge:** goes up and down, such as memory in use or queue length.
- **Histogram:** counts observations into buckets, such as request durations, so you can calculate percentiles.
- **Summary:** calculates quantiles inside the app; less flexible to combine across Pods than a histogram.

> **Note**
> 
> Labels are powerful but every new label value creates a new series. Never put user IDs, order IDs or full URLs in labels. This is called high cardinality, and it is the most common way to make Prometheus run out of memory.

---

## 4. PromQL: Asking Real Questions

PromQL is the query language. A raw counter like 1.8 million requests is not useful on its own; what you want is how fast it is growing. These queries are the ones you will use every week. Paste them into the Prometheus UI or Grafana.

```plaintext
sum by (route) (rate(http_requests_total{namespace="results"}[5m]))

sum(rate(http_requests_total{status=~"5.."}[5m])) / sum(rate(http_requests_total[5m]))

histogram_quantile(0.99, sum by (le) (rate(http_request_duration_seconds_bucket[5m])))

increase(kube_pod_container_status_restarts_total{namespace="results"}[1h])
```

*Requests per second per route, the share of 5xx errors, the p99 latency, and container restarts in the last hour.*

`rate()` turns a counter into a per second rate over a window and handles counter resets after restarts. `sum by` adds series together while keeping the labels you name. `histogram_quantile` estimates a percentile from histogram buckets. And the last query uses a metric from kube-state-metrics, which turns Kubernetes object state into metrics.

#### The query that would have saved results day

```plaintext
max by (namespace, pod, container) (container_memory_working_set_bytes{namespace="results", container="results-api"})
/
max by (namespace, pod, container) (kube_pod_container_resource_limits{namespace="results", container="results-api", resource="memory"})
```

*Memory in use as a share of the memory limit for each Pod. cAdvisor in the kubelet provides the first metric, kube-state-metrics the second.*

```plaintext
{container="results-api", namespace="results", pod="results-api-6d8f7c9b4-2kq7m"}  0.71
{container="results-api", namespace="results", pod="results-api-6d8f7c9b4-8wz5n"}  0.69
{container="results-api", namespace="results", pod="results-api-6d8f7c9b4-tq2dx"}  0.73
```

That is what the table view showed on the Wednesday before results day, two days into the leak: every Pod above 70 percent and climbing.

---

## 5. Alerts and Alertmanager

Prometheus evaluates **alerting rules** on a schedule. A rule is a PromQL expression plus a `for` duration: the condition must stay true for that long before the alert fires, which avoids paging on one noisy spike. Prometheus then sends firing alerts to **Alertmanager**, a separate component that groups related alerts, removes duplicates, applies silences and routes them to Slack, PagerDuty, email or a webhook.

![The scrape to alert cycle in two rows. First row: Prometheus discovers targets from the Kubernetes API, scrapes every 30 seconds with GET /metrics, and stores samples in the local TSDB. Second row: rules are evaluated, PromQL against a threshold; an alert fires after the for window; and Alertmanager sends one grouped page.](../images/kubernetes-prometheus-concept/1796029409967-697058411.png)

*Collecting and alerting run continuously. Nobody has to open a dashboard for an alert to fire.*

This is the rule Aadhya added, written as a PrometheusRule resource for the Prometheus Operator.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: results-api-memory
  namespace: results
  labels:
    release: kps
spec:
  groups:
    - name: results-api.memory
      rules:
        - alert: ResultsApiMemoryNearLimit
          expr: |
            max by (namespace, pod, container) (container_memory_working_set_bytes{namespace="results", container="results-api"})
            /
            max by (namespace, pod, container) (kube_pod_container_resource_limits{namespace="results", container="results-api", resource="memory"})
            > 0.85
          for: 15m
          labels:
            severity: warning
          annotations:
            summary: "{{ $labels.pod }} is above 85 percent of its memory limit"
            runbook: "Check memory growth since the last release before it reaches OOMKilled"
```

*Fires when any results-api Pod stays above 85 percent of its memory limit for 15 minutes.*

---

## 6. Running Prometheus on Kubernetes

Almost nobody writes Prometheus manifests by hand. The common path is the **kube-prometheus-stack** Helm chart from the prometheus-community project. It installs the Prometheus Operator, Prometheus, Alertmanager, Grafana, node-exporter and kube-state-metrics, along with ready made alert rules.

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm install kps prometheus-community/kube-prometheus-stack --namespace monitoring --create-namespace
kubectl get pods -n monitoring
```

On a three node kind cluster the Pods look roughly like this a minute later; the hash suffixes will differ.

```plaintext
NAME                                                   READY   STATUS    RESTARTS   AGE
alertmanager-kps-kube-prometheus-stack-alertmanager-0  2/2     Running   0          62s
kps-grafana-7b9c6d5f8-xk2lp                            3/3     Running   0          75s
kps-kube-prometheus-stack-operator-5d8f9b7c6-q4wzn     1/1     Running   0          75s
kps-kube-state-metrics-6c7d8f9b5-m2kts                 1/1     Running   0          75s
kps-prometheus-node-exporter-8hj4f                     1/1     Running   0          75s
kps-prometheus-node-exporter-n7q2c                     1/1     Running   0          75s
kps-prometheus-node-exporter-t5x9w                     1/1     Running   0          75s
prometheus-kps-kube-prometheus-stack-prometheus-0      2/2     Running   0          62s
```

![Architecture of Prometheus in a cluster. Three white target nodes at the top: your app with /metrics on its own port, node-exporter with node CPU, disk and network, and kube-state-metrics with Pods, restarts and limits. All three are scraped by the yellow Prometheus server node, which scrapes, stores and evaluates rules. Prometheus sends alerts to Alertmanager, which groups, routes and silences, and Grafana builds dashboards over PromQL. Alertmanager leads to a black node: Slack, PagerDuty or email, where a human gets paged.](../images/kubernetes-prometheus-concept/1796029409030-866215254.png)

*Prometheus sits in the middle: exporters feed it, Alertmanager and Grafana read from it.*

With the Operator, you tell Prometheus what to scrape using a **ServiceMonitor**. It selects Services by label and names the port to scrape. In this chart, Prometheus only picks up ServiceMonitors with the label `release: kps` by default, a detail that catches many beginners.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: results-api
  namespace: results
  labels:
    release: kps
spec:
  selector:
    matchLabels:
      app: results-api
  endpoints:
    - port: metrics
      path: /metrics
      interval: 30s
```

*Scrape every Service labelled app: results-api on its port named metrics, every 30 seconds.*

Under the hood, the Operator turns ServiceMonitors into Prometheus scrape configuration that uses Kubernetes service discovery, so new Pods are picked up and deleted Pods dropped without anyone editing a file. For long term storage beyond local disk, teams use remote write to systems like Thanos, Grafana Mimir or a managed service such as Amazon Managed Service for Prometheus.

---

## 7. Aadhya's Results Day, Replayed Properly

Here is how the same week goes with Prometheus in place.

1. **Monday:** the release with the new PDF library goes out. Memory per Pod starts rising about 40 MB an hour.
2. **Tuesday night:** Pods cross 85 percent of the 1Gi limit and stay there for 15 minutes.
3. **The alert fires:** Alertmanager sends one grouped message to the team's Slack channel with the Pod names.
4. **Wednesday morning:** a Grafana panel shows the climb started exactly at Monday's deploy, which points straight at the release.
5. **Fix:** the team upgrades the PDF library and redeploys; memory stays flat near 450 MB.
6. **Results day:** 2.1 lakh students open their results with no OOM kills and no ticket spike.

> 💡 **What changed**
> 
> The leak was the same and the cluster was the same. What changed was history plus a rule. Prometheus remembered every sample, so the trend was visible, and an alert rule watched that trend at 2 AM when nobody was looking at a dashboard.

---

## 8. Common Myths

**✅ Pros**

- Reality: Prometheus stores numeric time series; logs belong in a log system like Loki.
- Reality: pull works well in Kubernetes because service discovery finds every Pod.
- Reality: local storage is fine for weeks; remote write handles long term history.
- Reality: Prometheus fires alerts on its own; dashboards are optional for alerting.

**❌ Cons**

- Myth: Prometheus can collect and search application logs.
- Myth: pull based monitoring cannot handle Pods that come and go.
- Myth: Prometheus keeps all data forever by default.
- Myth: you need Grafana before you can get any alerts.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting user IDs or URLs in labels | Millions of series and Prometheus runs out of memory | Keep label values to a small, fixed set |
| Graphing a raw counter | A line that only goes up and hides spikes | Wrap counters in rate() or increase() |
| Alert rules without for | Pages on every short spike, so people ignore them | Add a for window such as 5m or 15m |
| ServiceMonitor without the release label | Prometheus silently never scrapes the app | Match the chart's serviceMonitorSelector |
| Alerting on causes like CPU alone | Noisy pages that do not affect users | Alert on symptoms: errors, latency, saturation |

---

## 10. Interview Questions on This Topic

Prometheus comes up in nearly every Kubernetes or SRE interview, usually with a follow up about cardinality or alerting.

| Question | What a strong answer includes |
|---|---|
| Pull or push, and why? | Prometheus pulls /metrics; service discovery finds targets; Pushgateway only for short batch jobs |
| Prometheus vs Metrics Server? | History, custom metrics, PromQL and alerts vs a current snapshot for HPA and kubectl top |
| What is a time series? | Metric name plus a unique set of labels, with timestamped samples |
| Why use rate() on a counter? | Counters only increase and reset on restart; rate gives per second change |
| What does Alertmanager do? | Groups, deduplicates, silences and routes alerts to Slack or PagerDuty |

#### A weak answer and a strong one

> Prometheus is a monitoring tool that shows graphs of CPU and memory for Kubernetes.

> Prometheus pulls metrics from /metrics endpoints on a scrape interval, stores each metric and label set as a time series in its own TSDB, and answers PromQL queries. Alert rules with a for window go to Alertmanager, which routes them to Slack or PagerDuty. In Kubernetes I install it with kube-prometheus-stack and add apps with ServiceMonitors. We once caught a slow memory leak two days early with a memory to limit ratio alert.

The strong answer explains how data flows, names the real Kubernetes pieces and ends with a concrete result. Mentioning cardinality as a risk is a good extra point if the interviewer digs deeper.

---

## 11. Try This Today

Run the full stack on your laptop for free in about 20 minutes.

- **Create a cluster:** install kind and run `kind create cluster --name obs`.
- **Install the stack:** run the three helm commands from section 6 and wait until every Pod is Running.
- **Open the UI:** `kubectl port-forward -n monitoring svc/prometheus-operated 9090:9090`, then open `http://localhost:9090`.
- **Query:** try `up`, then `sum by (namespace) (kube_pod_info)`, then the restarts query from section 4.
- **Break something:** start a crashing Pod with `kubectl run crash --image=busybox:1.36 -- sh -c 'sleep 5; exit 1'` and watch its restart count rise in Prometheus.

---

## 12. Key Takeaways

- Prometheus pulls metrics over HTTP and stores them as labelled time series with history.
- The Metrics Server shows now; Prometheus shows how you got here.
- Use rate() on counters, sum by to group, and keep label values low in cardinality.
- Alert rules with a for window feed Alertmanager, which groups and routes the page.
- On Kubernetes, kube-prometheus-stack and ServiceMonitors are the usual setup.
- Next up is **Grafana (Concept)**, which turns these PromQL queries into dashboards the whole team can read at a glance.
