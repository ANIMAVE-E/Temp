# Prometheus Architecture

*Monitoring & Logging › Prometheus*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-prometheus-architecture

Tvisha ran infrastructure for an online test prep company in Pune. On normal days about 60 EC2 instances served the platform. On mock test Sundays, when close to 2 lakh students logged in at 10 AM, the Auto Scaling group pushed that to around 100. Monitoring was a Nagios server with a hand edited list of hosts, each checked every five minutes.

One Sunday, a bad launch template gave new instances the wrong database password. Forty new servers came up, joined the load balancer and failed about 12% of answer submissions. Nagios knew nothing about them, because nobody had added them to its config. For 22 minutes the only alert was a flood of angry messages in the student WhatsApp groups. After the incident, the CTO asked Tvisha one question: "How do we monitor servers that did not exist five minutes ago?"

The answer the team picked was Prometheus. Before installing anything, Tvisha spent an afternoon understanding how its parts fit together, because every later decision about storage, alerting and scaling depends on that picture. This lesson is that afternoon.

![Map of this topic. A black header node reads Prometheus Architecture and points to six parts in two rows. First row: the server, which scrapes, stores and queries. The pull model, exporters and the /metrics endpoint. Service discovery, finding targets on its own. Second row: the alerting path, from rules to Alertmanager. Exam day, Tvisha's 40 missing servers. Interview questions, pull versus push and more.](../images/monitoring-logging-prometheus-architecture/1796023776803-620590600.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Prometheus Is

> 💡 **In one line**
> 
> Prometheus is an open source monitoring system that regularly pulls numeric metrics from your services over HTTP, stores them as time series in its own database, lets you query them with PromQL, and fires alerts when rules you write become true.

Prometheus was started at SoundCloud in 2012, inspired by Google's internal Borgmon. It joined the Cloud Native Computing Foundation in 2016 as its second project after Kubernetes and graduated in 2018. The current major line is Prometheus 3, which brought a new web UI, UTF-8 metric names and a built in receiver for OpenTelemetry metrics.

Prometheus stores **time series**: a metric name plus a set of labels, with a stream of timestamped values. For example `node_load1{instance="10.0.12.41:9100", job="node"}` is one series, and a new value is added to it every scrape. Prometheus is built for numbers over time. It is not a log store and not a tracing system; those come later in this course.

---

## 2. The Big Picture: Every Component

A full Prometheus setup is a small group of programs, each doing one job. The server sits in the middle.

![Prometheus architecture in three layers. Top row: service discovery from EC2, Kubernetes or files sends a target list to the server. Targets and exporters expose /metrics and are scraped by the server. The Pushgateway, shown in grey, holds metrics from short lived jobs and is also scraped. In the middle is the Prometheus server, in black, which scrapes, stores in its TSDB and answers PromQL. Bottom row: the server sends alerts to Alertmanager, in yellow, which groups, routes and notifies. It answers PromQL queries from Grafana and the web UI. It sends data to remote storage such as Thanos or Mimir through remote write.](../images/monitoring-logging-prometheus-architecture/1796023777960-986781264.png)

*Everything flows through the Prometheus server. Data comes in by scraping and goes out as alerts, query answers and remote writes.*

| Component | Job | Default port |
|---|---|---|
| Prometheus server | Discovers targets, scrapes them, stores data, evaluates rules, serves PromQL | 9090 |
| Exporters (node_exporter, blackbox_exporter and others) | Translate a system's stats into the Prometheus format | 9100 for node_exporter, 9115 for blackbox |
| Client libraries | Let your own Go, Java, Python or Node.js app expose /metrics | Your app's port |
| Pushgateway | Holds metrics pushed by batch jobs until Prometheus scrapes them | 9091 |
| Alertmanager | Deduplicates, groups, silences and routes alerts to people | 9093 |
| Grafana | Dashboards that query Prometheus with PromQL | 3000 |

Inside the server there are three main parts: the **retrieval** loop that scrapes targets, the **TSDB** that writes samples to local disk, and the **HTTP server** that answers PromQL queries and serves the web UI. The rule engine sits alongside them and runs queries on a timer. The next topic opens up the server itself.

---

## 3. The Pull Model and Exporters

Most monitoring tools wait for agents to push data in. Prometheus does the opposite: it **pulls**. Every target exposes a plain text page, usually at `/metrics`, and Prometheus fetches it on a fixed interval, often every 15 seconds. Here is part of that page from node_exporter on an Ubuntu 24.04 server; your numbers will differ.

```bash
curl -s http://10.0.12.41:9100/metrics | grep -E '^(# (HELP|TYPE) )?node_load1 '
```

```plaintext
# HELP node_load1 1m load average.
# TYPE node_load1 gauge
node_load1 0.42
```

Each metric has a HELP line, a TYPE line and one or more sample lines. Pulling has real benefits:

- **Health for free:** if a scrape fails, Prometheus records `up` as 0 for that target, so a dead server is itself a metric you can alert on.
- **Control stays central:** the scrape interval and target list live in one config, not on a hundred agents.
- **Easy debugging:** you can open any target's /metrics page in a browser and see exactly what Prometheus sees.

#### When pulling does not fit

A nightly backup job may run for 40 seconds and exit long before the next scrape. For jobs like this, the **Pushgateway** exists: the job pushes its final metrics to it, and Prometheus scrapes the Pushgateway. The Prometheus docs recommend it only for service level batch jobs. Using it for normal services breaks the `up` health signal and keeps stale metrics around forever.

---

## 4. Service Discovery: Finding Targets on Its Own

Tvisha's real problem was servers that appeared and vanished. Prometheus solves this with **service discovery**. Instead of listing IPs, you tell it where to ask. It supports Kubernetes, AWS EC2, Azure VMs, Google Compute Engine, Consul, DNS, plain files and more. Here is the `prometheus.yml` Tvisha wrote for the EC2 fleet in the Mumbai region:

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
    ec2_sd_configs:
      - region: ap-south-1
        port: 9100
        refresh_interval: 60s
        filters:
          - name: tag:Monitoring
            values: ["enabled"]
    relabel_configs:
      - source_labels: [__meta_ec2_tag_Name]
        target_label: instance_name
      - source_labels: [__meta_ec2_availability_zone]
        target_label: az

remote_write:
  - url: https://mimir.internal.example.com/api/v1/push
```

*One file wires up every part of the architecture: scrape timing, rule files, the Alertmanager address, the targets to find and where to send a long term copy.*

- **global:** the default scrape and rule evaluation interval. If you leave it out, both default to 1 minute.
- **ec2_sd_configs:** asks the EC2 API every 60 seconds for running instances tagged `Monitoring=enabled` and scrapes each one on port 9100. Prometheus needs an IAM role that allows `ec2:DescribeInstances`.
- **relabel_configs:** turns discovery metadata such as the Name tag into normal labels you can filter on.
- **alerting:** where to send alerts. Prometheus does not send Slack messages itself.
- **remote_write:** streams every sample to a long term store as it is scraped.

---

## 5. Storage: Local TSDB and Remote Write

Prometheus writes samples to a local time series database on disk. It is fast and needs no external database, but it is deliberately simple: one server, one disk, and a default retention of 15 days. Prometheus itself does not replicate data or cluster. For high availability, teams run two identical Prometheus servers scraping the same targets.

For months or years of history, or a single view across many clusters, teams add a long term store through `remote_write` or a sidecar.

| Option | How it connects | Good fit |
|---|---|---|
| Local TSDB only | Built in | One team, a few weeks of history |
| Thanos | Sidecar uploads blocks to object storage such as S3, plus a global query layer | Many clusters, cheap long retention on S3 |
| Grafana Mimir | Receives remote_write, stores in object storage | Large multi tenant setups |
| Amazon Managed Service for Prometheus | Receives remote_write, AWS runs it | Teams that do not want to run storage |

> **Note**
> 
> There is also an agent mode, started with the --agent flag, that only scrapes and remote writes. It has no local querying or rules, which makes it light enough to run in every small cluster and ship data to one central store.

---

## 6. The Alerting Path

Alerting is split across two programs on purpose. Prometheus decides *whether* something is wrong. Alertmanager decides *who hears about it and how*.

![Alert lifecycle in two rows. Top row from left to right: a rule is evaluated every 15 seconds. When true, the alert is pending while it waits out the for time. Then it is firing, highlighted in yellow, and sent to Alertmanager. Second row: Alertmanager groups and dedupes alerts, highlighted in yellow, so people get one message, not fifty. It routes by labels such as team and severity. Finally it notifies, in black, through Slack, PagerDuty or email.](../images/monitoring-logging-prometheus-architecture/1796023779167-528540717.png)

*Prometheus evaluates rules and fires alerts. Alertmanager turns them into a few useful notifications.*

```yaml
groups:
  - name: node
    rules:
      - alert: InstanceDown
        expr: up{job="node"} == 0
        for: 2m
        labels:
          severity: page
        annotations:
          summary: "{{ $labels.instance_name }} has stopped answering scrapes"
```

*A rule file loaded through rule_files. The up metric is created by Prometheus itself for every target, which is the pull model paying off.*

If 40 servers fail together, Alertmanager can group them into one notification for the group, instead of 40 pages. It also handles **silences** for planned maintenance and **inhibition**, which hides lower level alerts when a bigger one, such as a whole zone being down, is already firing.

---

## 7. Tvisha's Next Mock Test

Tvisha ran the full stack locally first with Docker Compose, then moved it to an EC2 instance. This is the lab version:

```yaml
services:
  prometheus:
    image: prom/prometheus:v3.5.0
    command:
      - --config.file=/etc/prometheus/prometheus.yml
      - --storage.tsdb.retention.time=15d
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml:ro
      - ./rules:/etc/prometheus/rules:ro
  alertmanager:
    image: prom/alertmanager:v0.28.1
    ports:
      - "9093:9093"
  node-exporter:
    image: prom/node-exporter:v1.9.1
    ports:
      - "9100:9100"
  grafana:
    image: grafana/grafana:12.0.0
    ports:
      - "3000:3000"
```

*compose.yaml. Pin image versions so an upgrade never surprises you on a test day.*

To confirm discovery was working, Tvisha listed every active target through the HTTP API:

```bash
curl -s http://localhost:9090/api/v1/targets \
  | jq -r '.data.activeTargets[] | "\(.labels.job) \(.labels.instance) \(.health)"'
```

```plaintext
prometheus localhost:9090 up
node 10.0.12.41:9100 up
node 10.0.13.7:9100 up
node 10.0.14.88:9100 down
```

This sample is from the EC2 setup a few minutes after the Auto Scaling group added instances; your list will differ. The next mock test went like this:

1. **9:50 AM:** the Auto Scaling group starts launching 40 instances, all tagged `Monitoring=enabled` by the launch template.
2. **Within about a minute of each launch:** EC2 discovery finds the new instance and Prometheus starts scraping it.
3. **10:04 AM:** one instance fails its health checks. `up` goes to 0 and the `InstanceDown` rule enters pending.
4. **10:06 AM:** the alert fires, Alertmanager routes it to the platform team's Slack channel with the instance name.
5. **10:09 AM:** Tvisha terminates the bad instance and the group replaces it. Students never notice.

> 💡 **Why this worked**
> 
> Nothing in the config listed a single server. Prometheus asked AWS what existed, pulled from whatever it found, and treated a failed scrape as a signal. The architecture itself handled the servers that did not exist five minutes earlier.

---

## 8. Common Myths

**✅ Pros**

- Reality: Prometheus is a metrics system; logs and traces need tools like Loki and Tempo.
- Reality: pull works at large scale, and service discovery keeps target lists current.
- Reality: Prometheus fires alerts, but Alertmanager sends them to people.
- Reality: local storage is a single node; long term and global views need Thanos, Mimir or a managed service.

**❌ Cons**

- Myth: Prometheus can store and search your application logs.
- Myth: a pull model cannot handle autoscaling fleets.
- Myth: Prometheus sends Slack and PagerDuty messages by itself.
- Myth: one Prometheus server is a highly available, clustered database.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hardcoding IPs in static_configs for cloud servers | New instances are never scraped | Use ec2_sd_configs or kubernetes_sd_configs |
| Using the Pushgateway for long running services | Stale metrics stay forever and up no longer means anything | Expose /metrics and let Prometheus scrape |
| Expecting years of data on local disk | Disk fills up or data ages out after 15 days | Plan retention and add remote storage |
| Running Prometheus without Alertmanager | Alerts fire but reach nobody | Configure the alerting block and routes |
| Using :latest image tags | A major version upgrade lands without warning | Pin exact versions and upgrade on purpose |

---

## 10. Interview Questions on This Topic

Expect at least one Prometheus architecture question in any DevOps or SRE interview that mentions Kubernetes.

| Question | What a strong answer includes |
|---|---|
| Explain Prometheus architecture | Server with retrieval, TSDB and HTTP API; exporters; service discovery; Alertmanager; Grafana; remote storage |
| Pull or push, and why? | Pull gives the up metric, central control and easy debugging; Pushgateway only for batch jobs |
| How does Prometheus find Kubernetes pods? | kubernetes_sd_configs plus relabeling on pod annotations or labels |
| Why is Alertmanager separate? | Deduplication, grouping, routing, silences and inhibition across many Prometheus servers |
| How do you keep a year of metrics? | Remote write or sidecar to Thanos, Mimir or a managed Prometheus service |

#### A weak answer and a strong one

> Prometheus is a monitoring tool. You install agents on servers and they send metrics to Prometheus, and then you see graphs in Grafana.

> Prometheus pulls metrics over HTTP from /metrics endpoints, which exporters like node_exporter or client libraries provide. Service discovery tells it what to scrape, so in our EC2 fleet new instances were scraped within a minute of launch. It stores samples in a local TSDB with 15 days of retention, evaluates alert rules and sends firing alerts to Alertmanager, which groups and routes them. For long term data we remote write to Mimir.

The weak answer describes a push model, which is the opposite of how Prometheus works. The strong one gets the direction right, names each component and shows a real use.

---

## 11. Try This Today

Build the whole architecture on your laptop in about 30 minutes, free.

- **Create files:** save the compose.yaml from section 7 and a prometheus.yml with only the `prometheus` job plus a `node` job using `static_configs` pointing at `node-exporter:9100`.
- **Start it:** `docker compose up -d`, then open `http://localhost:9090/targets` and check both targets show UP.
- **Read raw metrics:** open `http://localhost:9100/metrics` and find a HELP, TYPE and sample line.
- **Break something:** run `docker compose stop node-exporter` and query `up` in the Prometheus UI. Watch it change to 0.
- **Draw it:** sketch the architecture from memory and label every default port.

---

## 12. Key Takeaways

- Prometheus pulls metrics over HTTP from /metrics endpoints and stores them as labelled time series.
- Exporters and client libraries expose metrics; the Pushgateway is only for short lived batch jobs.
- Service discovery lets Prometheus find cloud and Kubernetes targets without hand edited lists.
- Local storage is a single node TSDB; Thanos, Mimir or a managed service handle long term data.
- Prometheus evaluates alert rules, and Alertmanager groups, silences and routes the notifications.
- Next up is **Prometheus Server**, which opens up the server itself: its flags, storage, scrape loop and how to run it safely.
