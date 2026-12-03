# Monitoring Architecture

*Monitoring & Logging › Observability Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-monitoring-architecture

Prisha ran the platform team at an edtech company in Noida. Their monitoring was one Prometheus server on a single 16 GB virtual machine. It scraped 60 EC2 instances and a 40 node EKS cluster, kept 30 days of data, and also ran Alertmanager and Grafana. It had worked fine for two years, so nobody worried about it.

Then came board exam results day. Traffic jumped eight times, the results API autoscaled from 12 to 90 pods, and a developer had recently added a `student_id` label to a request metric. Active time series shot from about 900,000 to 3.4 million. Prometheus ran out of memory, was killed, restarted, spent 12 minutes replaying its write ahead log, and was killed again. Because Alertmanager and Grafana lived on the same machine, everything went dark together.

For 52 minutes the results API failed for about 18% of students, roughly 2 lakh failed result checks, and not one alert fired. The team learned about it from the support line. The monitoring system had a single point of failure, and it failed at the worst possible time. This lesson is about designing monitoring so that it does not.

![Map of this topic. A black header node says Monitoring Architecture and points to a dashed box with six parts in two rows. Top row: the five layers, source to people, in yellow; collection, pull or push, in white; storage, retention and cardinality, in white. Bottom row: the alerting path, group, route and notify, in yellow; high availability, watch the watcher, in white; interview questions, what they really ask, in grey.](../images/monitoring-logging-monitoring-architecture/1796023919047-261227821.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Monitoring Architecture Is

> 💡 **In one line**
> 
> A monitoring architecture is the set of components, and the paths between them, that carry telemetry from your systems through collection, storage, dashboards and alerting to the people who act on it, designed so that it keeps working when the systems it watches are under stress.

Every tool you will learn in this course, Prometheus, Grafana, Loki, Alertmanager, the OpenTelemetry Collector, CloudWatch, is one box in this picture. Knowing the picture first makes each tool easier to place, and it makes design questions answerable: where does data come from, where is it kept, who looks at it, and what happens when one box fails.

> Your monitoring has to be more reliable than the thing it monitors. Otherwise it fails exactly when you need it.

---

## 2. The Five Layers

Almost every monitoring setup, open source or managed, has the same five layers.

![Monitoring architecture layers from top to bottom. Sources: apps, nodes, databases and cloud services. Collection: Prometheus, the OTel Collector and Fluent Bit. Storage, highlighted in yellow: the Prometheus TSDB, Loki, Tempo and Mimir. Storage feeds two boxes side by side: dashboards, where Grafana queries, and alerting, with rules and Alertmanager. Both lead to the final black node, people and tools: Slack, PagerDuty and tickets.](../images/monitoring-logging-monitoring-architecture/1796023920736-744553953.png)

*Data flows down from sources to people. Dashboards and alerting both read from storage.*

| Layer | Its job | Open source examples | Managed examples |
|---|---|---|---|
| Sources | Expose or emit telemetry | node_exporter, app /metrics, OTel SDKs | Cloud service metrics built in |
| Collection | Gather, label, filter, forward | Prometheus, OTel Collector, Fluent Bit, Grafana Alloy | CloudWatch agent, Azure Monitor Agent |
| Storage | Keep data and answer queries | Prometheus TSDB, Mimir, Thanos, Loki, Tempo | Amazon Managed Service for Prometheus, CloudWatch Logs |
| Query and dashboards | Show trends and drill down | Grafana | Amazon Managed Grafana, Azure Managed Grafana |
| Alerting | Evaluate rules, route notifications | Prometheus rules, Alertmanager | CloudWatch alarms, Azure Monitor alerts |

Prisha's old setup squeezed four of these layers onto one machine. That is fine for a lab, and a real risk in production.

---

## 3. Collection: Pull or Push

Data reaches storage in one of two ways. In the **pull** model, the collector scrapes an HTTP endpoint on each target on a schedule. In the **push** model, the source sends data to a receiver.

|  | Pull (Prometheus scraping) | Push (OTLP, Fluent Bit, Pushgateway) |
|---|---|---|
| Who starts the connection | The collector | The source |
| Knows a target is dead? | Yes, the scrape fails and up becomes 0 | Only if you alert on missing data |
| Short lived jobs | Can finish before being scraped | Fit well; Pushgateway exists for batch jobs |
| Network direction | Collector must reach every target | Sources only need to reach the receiver |
| Typical use | Metrics from services and nodes | Logs, traces, metrics from behind firewalls |

In Kubernetes, Prometheus finds pods itself through service discovery. The two limits at the top protect it from exactly the label explosion that hit Prisha.

```yaml
scrape_configs:
  - job_name: kubernetes-pods
    sample_limit: 50000
    label_limit: 30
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

*Discover every pod, keep only those annotated prometheus.io/scrape: "true", and copy namespace and pod name into labels.*

- **sample_limit:** if one scrape returns more than 50,000 samples, the whole scrape fails instead of flooding the database. The target shows as down with an error you can alert on.
- **label_limit:** rejects scrapes where a series has more than 30 labels.
- **relabel_configs:** decide which discovered targets to keep and which metadata becomes labels.

To see what Prometheus is scraping and whether each target is healthy, ask its HTTP API:

```bash
curl -s 'http://localhost:9090/api/v1/targets?state=active' \
  | jq -r '.data.activeTargets[] | "\(.labels.job)\t\(.scrapeUrl)\t\(.health)"'
```

```plaintext
node	http://10.0.1.11:9100/metrics	up
node	http://10.0.1.12:9100/metrics	up
kubernetes-pods	http://10.20.3.14:8080/metrics	down
```

Output from a small Prometheus server; your targets will differ. A `down` target is often the first clue during an incident.

---

## 4. Storage, Retention and Cardinality

Prometheus keeps data in its local time series database (TSDB) on disk, with recent data in memory. Two flags control how much it keeps:

```bash
prometheus --config.file=/etc/prometheus/prometheus.yml \
  --storage.tsdb.path=/prometheus \
  --storage.tsdb.retention.time=15d \
  --storage.tsdb.retention.size=180GB
```

*Data is deleted when it is older than 15 days or when the database passes 180 GB, whichever comes first.*

Memory use depends mostly on the number of **active series**, not on traffic. Every unique combination of metric name and labels is one series, and each one costs memory. That is why a single `student_id` label can take a server down. Check the count often:

```bash
curl -s 'http://localhost:9090/api/v1/query?query=prometheus_tsdb_head_series' | jq -r '.data.result[0].value[1]'
```

```plaintext
3412877
```

That was Prisha's number on results day, nearly four times normal. For data you need longer than a few weeks, Prometheus sends a copy of every sample to long term storage with `remote_write`:

```yaml
global:
  external_labels:
    cluster: prod-ap-south-1
    __replica__: prom-a

remote_write:
  - url: http://mimir-distributor.monitoring.svc:8080/api/v1/push
    queue_config:
      capacity: 10000
      max_samples_per_send: 2000
```

*Every sample is labelled with its cluster and replica, then pushed to Grafana Mimir, which stores it cheaply in S3.*

| Long term option | Type | Notes |
|---|---|---|
| Grafana Mimir | Open source, self hosted | Horizontally scalable, object storage, deduplicates HA replicas |
| Thanos | Open source, self hosted | Sidecar uploads blocks to object storage, global query view |
| VictoriaMetrics | Open source, self hosted | Accepts remote_write, known for low resource use |
| Amazon Managed Service for Prometheus | Managed on AWS | Prometheus compatible, pay per sample and query |
| Google Cloud Managed Service for Prometheus | Managed on GCP | Built on Monarch, works with GKE |

---

## 5. The Alerting Path

Prometheus only decides that an alert is firing. **Alertmanager** decides who hears about it, how often and in what form. Without it, a database outage that affects 40 services would send 40 separate pages.

![Alert path in two rows. First row left to right: rule true for 3 minutes, Prometheus fires. Alertmanager receives from both replicas. Group and dedupe, one message not 40, highlighted in yellow. An arrow leads down to the second row: route by labels, severity and team, then notify through PagerDuty or Slack, in black.](../images/monitoring-logging-monitoring-architecture/1796023922603-299979411.png)

*Alertmanager turns many raw alerts into a few useful notifications for the right people.*

```yaml
route:
  receiver: slack-platform
  group_by: ["alertname", "cluster", "namespace"]
  group_wait: 30s
  group_interval: 5m
  repeat_interval: 4h
  routes:
    - matchers:
        - severity="page"
      receiver: pagerduty-oncall

inhibit_rules:
  - source_matchers:
      - alertname="NodeDown"
    target_matchers:
      - severity="warning"
    equal: ["instance"]

receivers:
  - name: slack-platform
    slack_configs:
      - api_url_file: /etc/alertmanager/secrets/slack_url
        channel: "#platform-alerts"
        send_resolved: true
  - name: pagerduty-oncall
    pagerduty_configs:
      - routing_key_file: /etc/alertmanager/secrets/pd_routing_key
```

*alertmanager.yml. Secrets are read from files, never written into the config.*

- **group_by and group_wait:** alerts with the same name, cluster and namespace that arrive within 30 seconds go out as one notification.
- **repeat_interval:** a still firing alert is sent again every 4 hours, not every minute.
- **routes:** anything labelled `severity="page"` goes to PagerDuty; everything else goes to Slack.
- **inhibit_rules:** when a node is down, its warning level alerts are muted, because they are just noise caused by the same problem.

---

## 6. High Availability and Watching the Watcher

A production setup removes single points of failure and assumes the monitoring system itself can break.

- **Two Prometheus replicas:** with identical scrape configs and a different `__replica__` label. If one dies, the other keeps scraping and alerting. Mimir or Thanos removes the duplicate data.
- **An Alertmanager cluster:** of three instances joined with `--cluster.peer`. They share state so a notification goes out once. Prometheus is pointed at every instance directly, not at a load balancer.
- **A separate failure domain:** monitoring runs on its own nodes or account, so the outage you are investigating cannot take it down too.
- **A dead man's switch:** an alert that always fires, sent to an outside service that pages you when it stops arriving.

```yaml
groups:
  - name: meta
    rules:
      - alert: Watchdog
        expr: vector(1)
        labels:
          severity: none
        annotations:
          summary: "Always firing. If this stops, the alert pipeline is broken."
```

*The Watchdog rule proves the whole path, from rule evaluation through Alertmanager to the receiver, is alive.*

```bash
alertmanager --config.file=/etc/alertmanager/alertmanager.yml \
  --cluster.listen-address=0.0.0.0:9094 \
  --cluster.peer=am-1.monitoring:9094 \
  --cluster.peer=am-2.monitoring:9094
```

*Start one Alertmanager member that gossips with two peers on port 9094.*

> **Note**
> 
> If Prisha had a Watchdog alert going to an outside heartbeat service, the team would have been paged within minutes of Prometheus dying, even though every internal alert was silent.

---

## 7. Prisha's Results Day, Replayed Properly

Over the next quarter Prisha's team rebuilt the stack. At the next results day, the same mistake happened: a new service shipped with a `roll_number` label.

1. **Separate nodes:** two Prometheus replicas run on a dedicated EKS node group with 32 GB each, away from application pods.
2. **Limits hold:** the new service returns 210,000 samples per scrape, hits `sample_limit`, and only that one target is rejected.
3. **Alert fires:** a rule on `up == 0` for that job posts in Slack within 2 minutes, naming the exact service.
4. **Pages work:** a separate rule on results API error rate stays quiet because students are being served fine.
5. **Watchdog arrives:** the outside heartbeat keeps receiving the Watchdog alert, proving the pipeline is alive.
6. **Fix:** the developer removes the label and redeploys in 20 minutes; Mimir keeps 13 months of history for next year's planning.

> 💡 **What changed**
> 
> The tools were mostly the same: Prometheus, Alertmanager, Grafana. What changed was the architecture. Layers were separated, replicas removed the single point of failure, limits contained a bad target, and a dead man's switch watched the monitoring itself.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: one Prometheus server with no replica is a single point of failure for every alert you have.
- Reality: memory depends on active series, so one high cardinality label can crash a quiet server.
- Reality: Prometheus local storage is built for weeks; long term data belongs in Mimir, Thanos or a managed service.
- Reality: Alertmanager grouping and inhibition decide whether on call engineers trust their pages.

**❌ Cons**

- Myth: monitoring is just installing Prometheus and Grafana on one VM.
- Myth: Prometheus memory grows only with traffic.
- Myth: just raise retention to two years on the same server.
- Myth: Alertmanager is optional; Prometheus can send emails itself.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Monitoring on the same nodes it watches | One outage takes down both | Run monitoring in a separate node group or account |
| No sample_limit on scrapes | One bad deploy explodes series and crashes Prometheus | Set sample_limit and alert on scrape failures |
| Alertmanager behind a load balancer | Replicas cannot deduplicate properly | Point Prometheus at every Alertmanager instance |
| No Watchdog alert | Silence looks like health when the pipeline is dead | Send an always firing alert to an outside heartbeat |
| Secrets inside alertmanager.yml | Webhook URLs leak through Git | Use `api_url_file` and `routing_key_file` |

---

## 10. Interview Questions on This Topic

Design rounds for SRE and platform roles often start with "draw your monitoring stack".

| Question | What a strong answer includes |
|---|---|
| Walk me through a monitoring architecture. | Sources, collection, storage, dashboards, alerting, people, with tools at each layer |
| Pull or push? | Pull detects dead targets; push suits short jobs and firewalled sources |
| How do you make Prometheus highly available? | Two replicas, replica labels, dedupe in Mimir or Thanos, Alertmanager cluster |
| Who monitors the monitoring? | Watchdog alert to an outside dead man's switch, separate failure domain |
| How do you keep years of metrics? | remote_write to Mimir, Thanos, VictoriaMetrics or a managed service |

#### A weak answer and a strong one

> We use Prometheus to collect metrics and Grafana to show dashboards, and it sends alerts on Slack.

> Apps and exporters expose metrics; two Prometheus replicas on a dedicated node group scrape them with sample limits and remote_write to Mimir on S3 for 13 months. Logs go through Fluent Bit to Loki. Alerts go to a three node Alertmanager cluster that groups, inhibits and routes pages to PagerDuty and the rest to Slack. A Watchdog alert hits an outside heartbeat, because we once lost Prometheus to a label explosion and nothing paged us.

The strong answer covers every layer, explains failure handling and shows a lesson learned the hard way.

---

## 11. Try This Today

Build a small but complete stack with Docker Compose in about 30 minutes, for free. Create these files in an empty folder.

```yaml
services:
  prometheus:
    image: prom/prometheus:v3.5.0
    ports: ["9090:9090"]
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml:ro
      - ./rules.yml:/etc/prometheus/rules.yml:ro
  alertmanager:
    image: prom/alertmanager:v0.28.1
    ports: ["9093:9093"]
    volumes:
      - ./alertmanager.yml:/etc/alertmanager/alertmanager.yml:ro
  node:
    image: prom/node-exporter:v1.9.1
  grafana:
    image: grafana/grafana:12.1.0
    ports: ["3000:3000"]
```

*compose.yaml with all four layers: a source, collection and storage, alerting, and dashboards.*

```yaml
global:
  scrape_interval: 15s
rule_files:
  - /etc/prometheus/rules.yml
alerting:
  alertmanagers:
    - static_configs:
        - targets: ["alertmanager:9093"]
scrape_configs:
  - job_name: node
    static_configs:
      - targets: ["node:9100"]
```

*prometheus.yml*

```yaml
groups:
  - name: lab
    rules:
      - alert: Watchdog
        expr: vector(1)
      - alert: NodeDown
        expr: up{job="node"} == 0
        for: 1m
        labels:
          severity: page
```

*rules.yml*

```yaml
route:
  receiver: default
  group_wait: 10s
receivers:
  - name: default
```

*alertmanager.yml, with a receiver that sends nowhere, which is enough to watch alerts arrive.*

- **Start:** `docker compose up -d`, then open Prometheus on port 9090 and Alertmanager on port 9093. Watchdog should appear in Alertmanager.
- **Break something:** `docker compose stop node`, wait two minutes and watch NodeDown move from pending to firing to Alertmanager.
- **Visualise:** open Grafana on port 3000 (first login admin and admin), add Prometheus at `http://prometheus:9090` as a data source and graph `up`.
- **Clean up:** `docker compose down`

---

## 12. Key Takeaways

- Every monitoring stack has five layers: sources, collection, storage, dashboards and alerting.
- Pull scraping detects dead targets; push suits short jobs, logs, traces and firewalled sources.
- Prometheus memory depends on active series, so guard against high cardinality with limits.
- Alertmanager groups, deduplicates, inhibits and routes so people get a few useful notifications.
- Remove single points of failure and watch the watcher with a Watchdog alert and an outside heartbeat.
- Next up is **Metrics**, which starts the next module by looking closely at what a metric is, how it is named and labelled, and how it is stored.
