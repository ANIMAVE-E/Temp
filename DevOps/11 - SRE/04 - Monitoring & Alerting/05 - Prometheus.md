# Prometheus

*SRE › Monitoring & Alerting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-prometheus

Meher ran the platform team at an online test prep company in Gurugram. Monitoring meant Nagios: a hand written list of 40 servers, checked every 5 minutes for ping, CPU and disk. Then the company moved its exam engine to Amazon EKS, where worker nodes scaled from 6 to 30 on mock test days and pods lived for a few hours at most.

On the Sunday of a full length JEE mock test, with about 60,000 students writing at once, one autoscaled node filled its disk with container logs. Nagios had never heard of that node, so it checked nothing. The exam pods on it crashed, students in two cities lost 25 minutes, and the support team handled more than 3,000 refund requests worth about ₹4.5 lakh.

The post incident review had one clear line: "Our monitoring only knows about machines we typed into a file." Meher's fix was Prometheus, and this lesson walks through it the same way.

![Map of this topic. A black header node labelled Prometheus points to six parts arranged in two columns. How it works: pull, store, query. Config and exporters: what gets scraped. PromQL: the queries you need. Alerting: rules and Alertmanager. Kubernetes and scale: Meher's mock test. Interview questions: what they really ask.](../images/sre-prometheus/1796025368598-983817144.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Prometheus Is

> 💡 **In one line**
> 
> Prometheus is an open source monitoring system that discovers targets, pulls their metrics over HTTP on a schedule, stores them in a local time series database, and lets you query and alert on them with PromQL.

Prometheus started at SoundCloud in 2012 and became the second project to graduate from the CNCF, after Kubernetes. Version 3 brought a new web UI, UTF-8 metric names and a built in OTLP receiver, but the core idea has not changed: a single server binary that scrapes, stores and evaluates rules, with no external database needed.

Its data model is the one you met in the Metrics topic: a metric name plus labels, sampled over time. What Prometheus adds is the machinery to find targets automatically, collect them reliably, and turn queries into alerts.

> Nagios asks "is this host up?". Prometheus asks "what are all my targets saying right now, and how has that changed?"

---

## 2. How Prometheus Works

![Prometheus architecture from top to bottom. Service discovery from Kubernetes or EC2 gives a target list to the Prometheus server, highlighted in yellow, which scrapes, stores and evaluates rules. From the server three arrows go down: it pulls /metrics from targets, meaning apps and exporters; Grafana runs PromQL against it for dashboards; and it sends firing alerts to Alertmanager, which groups and routes them to Slack and PagerDuty, shown in black, so on call is told.](../images/sre-prometheus/1796025369338-810261221.png)

*Prometheus pulls from targets. Only alerts are pushed, and only to Alertmanager.*

- **Service discovery:** asks Kubernetes, EC2, Consul, DNS or a file for the current list of targets, so new nodes and pods are scraped without anyone editing config.
- **Scraping:** every `scrape_interval`, Prometheus sends an HTTP GET to each target's `/metrics` and stores the samples. It also records a synthetic `up` metric: 1 if the scrape worked, 0 if not.
- **TSDB:** the local time series database on disk. Recent data sits in memory in the head block and is compacted into 2 hour blocks on disk.
- **Rules:** recording rules precompute expensive queries; alerting rules decide when something is wrong.
- **Alertmanager:** a separate component, default port 9093, that groups, silences and routes alerts to people.

Short lived batch jobs that finish before a scrape can push to the **Pushgateway** on port 9091, which Prometheus then scrapes. Use it only for batch jobs, not as a general push channel.

---

## 3. Config and Your First Run

Everything starts in `prometheus.yml`. This is close to what Meher deployed on day one.

```yaml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

rule_files:
  - /etc/prometheus/rules/*.yml

alerting:
  alertmanagers:
    - static_configs:
        - targets: ["alertmanager:9093"]

scrape_configs:
  - job_name: prometheus
    static_configs:
      - targets: ["localhost:9090"]

  - job_name: node
    static_configs:
      - targets: ["10.0.1.11:9100", "10.0.1.12:9100", "10.0.1.13:9100"]
        labels:
          env: prod

  - job_name: kubernetes-pods
    kubernetes_sd_configs:
      - role: pod
    relabel_configs:
      - source_labels: [__meta_kubernetes_pod_annotation_prometheus_io_scrape]
        action: keep
        regex: "true"
      - source_labels: [__meta_kubernetes_namespace]
        target_label: namespace
      - source_labels: [__meta_kubernetes_pod_name]
        target_label: pod

```

*Static targets for fixed VMs, Kubernetes discovery for pods. The relabel rules keep only pods annotated prometheus.io/scrape: "true", a common convention rather than a built in feature.*

Always check the file before loading it. `promtool` ships with Prometheus.

```bash
promtool check config prometheus.yml

docker run -d --name prometheus -p 9090:9090 \
  -v "$PWD/prometheus.yml:/etc/prometheus/prometheus.yml" \
  -v "$PWD/rules:/etc/prometheus/rules" \
  prom/prometheus:v3.5.0 \
  --config.file=/etc/prometheus/prometheus.yml \
  --storage.tsdb.retention.time=30d \
  --web.enable-lifecycle

curl -X POST http://localhost:9090/-/reload
```

*`--web.enable-lifecycle` allows the reload endpoint, so config changes apply without a restart. Default retention is 15 days.*

```plaintext
Checking prometheus.yml
  SUCCESS: 1 rule files found
 SUCCESS: prometheus.yml is valid prometheus config file syntax

Checking /etc/prometheus/rules/node.yml
  SUCCESS: 2 rules found
```

That is the promtool output on a machine where the rules folder exists; paths will match your own setup.

---

## 4. Exporters: Metrics From Things You Did Not Write

Your own services expose metrics through a client library. For everything else there are **exporters**, small programs that read a system's internal stats and serve them as `/metrics`.

| Exporter | Default port | What it exposes | Example metric |
|---|---|---|---|
| node_exporter | 9100 | Linux host CPU, memory, disk, network | node_filesystem_avail_bytes |
| blackbox_exporter | 9115 | HTTP, TCP, DNS and ICMP probes from outside | probe_success |
| mysqld_exporter | 9104 | MySQL connections, queries, replication | mysql_up |
| postgres_exporter | 9187 | PostgreSQL connections, locks, replication lag | pg_up |
| kube-state-metrics | 8080 | Kubernetes object state: pods, deployments | kube_pod_container_status_restarts_total |
| cAdvisor (in kubelet) | via kubelet | Container CPU, memory, filesystem use | container_memory_working_set_bytes |

> **Note**
> 
> node_exporter tells you a disk is filling. blackbox_exporter tells you users cannot reach the site. You usually want both, because the inside view and the outside view fail differently.

---

## 5. PromQL: The Queries You Will Actually Use

| Question | PromQL |
|---|---|
| Which targets are down? | up == 0 |
| Requests per second per service | sum by (service) (rate(http_requests_total[5m])) |
| Error ratio | sum(rate(http_requests_total{code=~"5.."}[5m])) / sum(rate(http_requests_total[5m])) |
| p99 latency | histogram_quantile(0.99, sum by (le) (rate(http_request_duration_seconds_bucket[5m]))) |
| Root disk percent free | 100 * node_filesystem_avail_bytes{mountpoint="/"} / node_filesystem_size_bytes{mountpoint="/"} |
| Will the disk fill in 4 hours? | predict_linear(node_filesystem_avail_bytes{mountpoint="/"}[1h], 4 * 3600) < 0 |
| Traffic compared with last week | sum(rate(http_requests_total[5m])) / sum(rate(http_requests_total[5m] offset 1w)) |

`predict_linear` was the query Meher cared about most. It fits a straight line through the last hour of free space and asks where it will be in 4 hours. A disk at 30% free but losing 10% an hour is more urgent than one sitting at 8% for a month.

Everything in the UI is also available over the HTTP API, which is handy in scripts.

```bash
curl -s 'http://localhost:9090/api/v1/query?query=up' | jq -c '.data.result[] | {job: .metric.job, instance: .metric.instance, up: .value[1]}'
```

```plaintext
{"job":"prometheus","instance":"localhost:9090","up":"1"}
{"job":"node","instance":"10.0.1.11:9100","up":"1"}
{"job":"node","instance":"10.0.1.12:9100","up":"0"}
{"job":"node","instance":"10.0.1.13:9100","up":"1"}
```

This is from the config above with one node switched off; your instances will differ. Values come back as strings, which is how the API encodes sample values.

---

## 6. Alerting Rules and Alertmanager

Alerting rules live in files listed under `rule_files`. Meher started with two.

```yaml
groups:
  - name: node
    rules:
      - alert: InstanceDown
        expr: up == 0
        for: 2m
        labels:
          severity: page
        annotations:
          summary: "{{ $labels.instance }} of job {{ $labels.job }} is down"
      - alert: DiskWillFillIn4Hours
        expr: predict_linear(node_filesystem_avail_bytes{mountpoint="/"}[1h], 4 * 3600) < 0
        for: 10m
        labels:
          severity: page
        annotations:
          summary: "Root disk on {{ $labels.instance }} will fill within 4 hours"

```

*Check rule files with `promtool check rules rules/node.yml` before reloading.*

![Alert lifecycle in two rows. Top row: the rule is evaluated every 15 seconds, then the alert becomes pending and waits for the for time, highlighted in yellow, then it becomes firing once the condition has held, highlighted in yellow. Bottom row: Alertmanager groups and dedupes the alert, routes it by labels such as severity=page, and the on call engineer is paged with one clear message, shown in black.](../images/sre-prometheus/1796025370158-286700307.png)

*The for clause keeps a single bad scrape from waking anyone up.*

An alert is *inactive* while the condition is false, *pending* while it is true but the `for` time has not passed, and *firing* after that. Prometheus then sends it to Alertmanager, which decides who hears about it.

```yaml
route:
  receiver: slack-sre
  group_by: [alertname, cluster]
  group_wait: 30s
  group_interval: 5m
  repeat_interval: 4h
  routes:
    - matchers:
        - severity="page"
      receiver: pagerduty-oncall

receivers:
  - name: slack-sre
    slack_configs:
      - api_url_file: /etc/alertmanager/slack_url
        channel: "#sre-alerts"
        send_resolved: true
  - name: pagerduty-oncall
    pagerduty_configs:
      - routing_key_file: /etc/alertmanager/pd_key

```

*Everything goes to Slack by default; severity=page goes to PagerDuty. Secrets are read from files, not written into the config.*

Grouping is what keeps a 30 node outage from sending 30 pages. Silences mute alerts during planned work, and inhibition rules stop warning alerts while a related critical one is already firing.

---

## 7. Prometheus on Kubernetes and at Scale

On Kubernetes most teams install the **kube-prometheus-stack** Helm chart. It bundles the Prometheus Operator, Prometheus, Alertmanager, Grafana, node_exporter and kube-state-metrics with ready made dashboards and alerts.

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring --create-namespace
```

With the Operator you stop editing `prometheus.yml` by hand. Each team describes what to scrape with a **ServiceMonitor** custom resource next to its own app.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: exam-engine
  namespace: exams
  labels:
    release: monitoring
spec:
  selector:
    matchLabels:
      app: exam-engine
  endpoints:
    - port: http-metrics
      path: /metrics
      interval: 15s

```

*The `release: monitoring` label matches the chart's default selector, so the Operator picks this up. `port` is the named port on the Service.*

One Prometheus server is fast but has limits: storage is local, there is no built in clustering, and very large setups outgrow one machine. These are the usual next steps.

| Need | Common answer | Notes |
|---|---|---|
| Survive one server failing | Run two identical Prometheus replicas | Alertmanager dedupes the duplicate alerts |
| Months or years of history | remote_write to Thanos, Grafana Mimir or Cortex | Object storage such as Amazon S3 holds old blocks |
| One query across many clusters | Thanos Query or Mimir | Global view without merging servers |
| No servers to run | Amazon Managed Service for Prometheus, Google Cloud Managed Service for Prometheus, Azure Monitor managed service for Prometheus | PromQL compatible, billed by samples or queries |

---

## 8. Meher's Mock Test, Done Properly

Three weeks after the bad Sunday, the next full length mock test ran on the same EKS cluster with Prometheus in place.

1. **Install the stack:** kube-prometheus-stack in its own namespace, with node_exporter running as a DaemonSet on every node, including autoscaled ones.
2. **Let discovery do the work:** new nodes and pods appeared as targets within one scrape interval, with nobody editing a host list.
3. **Add app metrics:** the exam engine team added a ServiceMonitor for request rate, errors and answer save latency.
4. **Alert on trends:** the `DiskWillFillIn4Hours` rule replaced the old "disk above 90%" check.
5. **Route sensibly:** severity=page went to PagerDuty, everything else to the #sre-alerts Slack channel.
6. **Keep history:** remote_write to Amazon Managed Service for Prometheus kept 6 months of data for capacity planning.

> 💡 **What changed**
> 
> Meher stopped telling monitoring what exists. Prometheus asked Kubernetes instead, scraped whatever was really running, and alerted on where the numbers were heading rather than where they already were.

At 11:40 AM during the test, `DiskWillFillIn4Hours` fired for a node that had joined 20 minutes earlier. The on call engineer cordoned it and fixed the log rotation setting in the node template. No student noticed anything.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: pull plus service discovery tells you when a target is missing, through up == 0.
- Reality: Prometheus is built for metrics; logs belong in Loki or a similar tool.
- Reality: one server handles millions of active series; scale out only when you must.
- Reality: local storage is fine for weeks; add remote_write for long history.

**❌ Cons**

- Myth: pull based monitoring cannot work for dynamic cloud servers.
- Myth: Prometheus can store logs and events too if you add labels.
- Myth: you need a big cluster before Prometheus is worth running.
- Myth: Prometheus is a long term archive out of the box.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Alerts without a for clause | Every blip pages someone at night | Use for: 2m to 10m on most alerts |
| Static target lists on autoscaled nodes | New machines are never monitored | Use kubernetes_sd_configs or ec2_sd_configs |
| Pushgateway for long running services | Stale values stay forever, no up metric | Let Prometheus scrape the service directly |
| Editing config without promtool | A typo stops the reload and nobody notices | Run promtool check config and check rules in CI |
| Alerting on static thresholds only | Disk alerts fire when it is already too late | Add predict_linear for trends |

---

## 10. Interview Questions on This Topic

Almost every SRE or DevOps interview includes Prometheus.

| Question | What a strong answer includes |
|---|---|
| Pull vs push, and why pull? | Service discovery, up metric for free, Pushgateway for batch jobs |
| What does Alertmanager do? | Grouping, deduplication, routing, silences, inhibition |
| How do you monitor pods that come and go? | kubernetes_sd_configs or ServiceMonitors via the Operator |
| How do you keep a year of metrics? | remote_write to Thanos, Mimir or a managed Prometheus service |
| What is the for clause? | Pending vs firing states, avoiding flapping alerts |

#### A weak answer and a strong one

> Prometheus is a monitoring tool. We install it and it shows CPU graphs in Grafana.

> Prometheus pulls metrics from targets it finds through service discovery, stores them in a local TSDB, and evaluates recording and alerting rules written in PromQL. Alertmanager groups and routes alerts. On EKS we used kube-prometheus-stack with ServiceMonitors, a predict_linear disk alert, and remote_write for long term storage. That disk alert caught a filling node during a 60,000 student mock test before anyone was affected.

The strong answer explains the architecture, the Kubernetes setup and a real alert that worked.

---

## 11. Try This Today

A free local lab in about 40 minutes with Docker.

- **Run node_exporter:** start `prom/node-exporter` with `-p 9100:9100` and open `http://localhost:9100/metrics`.
- **Run Prometheus:** use the docker run from section 3 with a config that scrapes `host.docker.internal:9100`.
- **Explore:** in the UI on port 9090, run `up`, then the disk free and `predict_linear` queries from section 5.
- **Break a target:** stop node_exporter and watch `up` drop to 0 and InstanceDown move from pending to firing on the Alerts page.
- **Bonus:** on a free kind or minikube cluster, install kube-prometheus-stack with Helm and open the bundled Grafana dashboards.

---

## 12. Key Takeaways

- Prometheus discovers targets, pulls /metrics on a schedule, stores samples locally and evaluates rules in PromQL.
- Exporters such as node_exporter and blackbox_exporter cover systems you did not write.
- Alerts move from pending to firing after the for time; Alertmanager groups, silences and routes them.
- On Kubernetes, kube-prometheus-stack and ServiceMonitors replace hand edited scrape configs.
- Use remote_write to Thanos, Mimir or a managed service when you need long history or a global view.
- Next up is **Grafana**, which turns these PromQL queries into dashboards your whole team can read.
