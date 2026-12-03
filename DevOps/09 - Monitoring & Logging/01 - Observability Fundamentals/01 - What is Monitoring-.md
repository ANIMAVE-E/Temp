# What is Monitoring?

*Monitoring & Logging › Observability Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-what-is-monitoring

Esha was a backend engineer at a D2C fashion brand in Jaipur that sold kurtas and sarees online. The whole shop ran on four Linux servers on AWS: two for the website, two for the checkout API. The only "monitoring" was an uptime checker that pinged the home page every five minutes and sent an email if it went down.

On the first night of the Diwali sale, traffic jumped from 300 to about 4,000 visitors a minute. The home page stayed up, so the uptime checker stayed green. But checkout requests were taking 25 seconds and one in five was failing with a 502. Nobody inside the company knew. The team found out 35 minutes later from angry customers on Instagram, and by then roughly ₹6 lakh of orders had been abandoned. In the post incident call the founder asked one question: "Why did customers know before we did?" This lesson is the answer Esha came back with.

![Map of this topic. A black header node reads What is Monitoring and points to six parts. The core idea, measure, compare and alert. Alerts, rules and Alertmanager. What to measure, golden signals and the USE method. Tools compared, Prometheus and CloudWatch. First metrics, node_exporter and scrapes. And interview questions, what they really ask.](../images/monitoring-logging-what-is-monitoring/1796023661179-652347833.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Monitoring Actually Is

> 💡 **In one line**
> 
> Monitoring is continuously collecting numbers about your systems, such as latency, error rate, CPU and disk use, storing them over time, and alerting a human when those numbers cross a line you decided in advance means trouble.

Every monitoring setup does the same four jobs: **collect** measurements, **store** them with timestamps, **show** them on dashboards, and **alert** when something looks wrong. The measurements are called **metrics**: a name, some labels and a number, recorded again and again, every 15 or 60 seconds.

Monitoring answers questions you already know to ask. Is the checkout API slow? Is the disk filling up? Are errors above normal? Later topics cover logging, which records individual events, and observability, which helps you ask new questions you did not plan for. Monitoring is the first layer, and the one that wakes you up.

> Good monitoring means your team finds the problem before your customers do.

---

## 2. What You Should Measure

Beginners often monitor CPU and stop. CPU tells you how busy a machine is, not whether users are happy. Two well known checklists help.

| Checklist | Signals | Best for | Esha's example |
|---|---|---|---|
| Four golden signals (Google SRE book) | Latency, traffic, errors, saturation | User facing services and APIs | Checkout p95 time, requests per second, 5xx rate, DB connections in use |
| USE method (Brendan Gregg) | Utilisation, saturation, errors | Resources such as CPU, disk, network | CPU %, load average, disk space left, network errors |
| Black box checks | Is it reachable from outside? | Uptime and SSL expiry | The old home page ping |

The uptime checker was a **black box** check: it saw the system only from outside. What Esha lacked was **white box** monitoring, metrics from inside the checkout service itself. A healthy home page said nothing about a failing checkout.

---

## 3. How a Monitoring System Works

Here is the shape of the most common open source stack, Prometheus with Grafana and Alertmanager. Cloud tools like Amazon CloudWatch follow the same flow with different names.

![Flow of a monitoring system from top to bottom. Targets, servers and apps that expose a metrics endpoint. Prometheus scrapes them every 15 seconds, highlighted in yellow. The data goes into time series storage as numbers with timestamps. From storage it branches two ways: Grafana dashboards that show trends to humans, and alert rules checked every 15 seconds, highlighted in yellow. Alert rules feed Alertmanager, which groups and routes alerts, and it notifies the on call engineer by Slack, phone or email, shown in black.](../images/monitoring-logging-what-is-monitoring/1796023662127-279547875.png)

*Dashboards are for looking. Alerts are for when nobody is looking.*

- **Pull model:** Prometheus visits each target over HTTP and reads `/metrics`. If a target cannot be reached, its `up` metric becomes 0, which is itself a useful alert.
- **Push model:** agents send data to a central service. The CloudWatch agent, Datadog Agent and Azure Monitor Agent work this way.
- **Exporters:** small programs that turn something into metrics. `node_exporter` exposes Linux CPU, memory, disk and network stats on port 9100.

---

## 4. Collecting Your First Metrics

Esha started with the servers. On each one, node_exporter runs as a container with read only access to the host:

```bash
docker run -d --name node-exporter --net host --pid host \
  -v /:/host:ro,rslave \
  quay.io/prometheus/node-exporter:v1.8.2 --path.rootfs=/host
```

*Host networking and the host PID namespace let it see real machine stats. The root file system is mounted read only.*

```bash
curl -s localhost:9100/metrics | grep -E '^node_(load1|memory_MemAvailable_bytes|filesystem_avail_bytes)'
```

*Read a few metrics straight from the endpoint, exactly as Prometheus will.*

On one of the Ubuntu 24.04 checkout servers the output looked like this; your numbers will differ:

```plaintext
node_filesystem_avail_bytes{device="/dev/root",fstype="ext4",mountpoint="/"} 1.2742852608e+10
node_filesystem_avail_bytes{device="/dev/nvme0n1p15",fstype="vfat",mountpoint="/boot/efi"} 1.00095488e+08
node_load1 3.87
node_memory_MemAvailable_bytes 6.21281536e+08
```

Each line is one metric: a name, labels in braces, and a value. About 12.7 GB of disk is free, the one minute load average is 3.87, and around 620 MB of memory is available. Then a `prometheus.yml` tells Prometheus where to scrape:

```yaml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

rule_files:
  - alerts.yml

alerting:
  alertmanagers:
    - static_configs:
        - targets: ["localhost:9093"]

scrape_configs:
  - job_name: node
    static_configs:
      - targets: ["10.0.1.11:9100", "10.0.1.12:9100"]
  - job_name: checkout-api
    metrics_path: /metrics
    static_configs:
      - targets: ["10.0.1.11:8080", "10.0.1.12:8080"]
```

*Scrape every 15 seconds, load alert rules from alerts.yml, and send firing alerts to Alertmanager on port 9093.*

The `checkout-api` job assumes the app exposes its own metrics, which the developers added with the Prometheus client library for their language. Prometheus listens on port 9090. Its HTTP API shows whether every target is being scraped:

```bash
curl -s 'http://localhost:9090/api/v1/query?query=up' \
  | jq -r '.data.result[] | "\(.metric.job) \(.metric.instance) \(.value[1])"'
```

```plaintext
node 10.0.1.11:9100 1
node 10.0.1.12:9100 1
checkout-api 10.0.1.11:8080 1
checkout-api 10.0.1.12:8080 0
```

A 0 means Prometheus could not scrape that target. Here the second checkout server is down or not exposing metrics, the kind of thing the old uptime check could never see.

---

## 5. Turning Numbers Into Alerts

Dashboards only help when someone is looking at them. Alert rules watch all the time. This `alerts.yml` covers the two problems Esha cared about most:

```yaml
groups:
  - name: checkout
    rules:
      - alert: CheckoutHighErrorRate
        expr: |
          sum(rate(http_requests_total{job="checkout-api", status=~"5.."}[5m]))
            / sum(rate(http_requests_total{job="checkout-api"}[5m])) > 0.02
        for: 5m
        labels:
          severity: page
        annotations:
          summary: "Checkout 5xx errors above 2% for 5 minutes"
      - alert: DiskAlmostFull
        expr: |
          node_filesystem_avail_bytes{mountpoint="/"}
            / node_filesystem_size_bytes{mountpoint="/"} < 0.10
        for: 10m
        labels:
          severity: ticket
        annotations:
          summary: "Less than 10% disk left on {{ $labels.instance }}"
```

*The first rule pages a human when over 2% of checkout requests fail. The second only raises a ticket, because a filling disk can wait until morning.*

- **expr:** a PromQL query. `rate(...[5m])` turns an ever growing counter into a per second rate over the last 5 minutes.
- **for:** how long the condition must stay true before the alert fires. It filters out one off spikes.
- **labels:** used by Alertmanager to decide routing, for example `severity: page` goes to the phone, `ticket` goes to a Slack channel.

![Life of an alert in two rows. Top row: the rule becomes true, errors above 2 percent. The alert goes pending and waits for 5 minutes, highlighted in yellow. Then it is firing and sent to Alertmanager, also yellow. Bottom row: Alertmanager groups and routes it by labels such as severity, then sends a notification as a page or a ticket, and finally the alert is resolved when the rule is false again, shown in black.](../images/monitoring-logging-what-is-monitoring/1796023662841-76404446.png)

*The for clause is why a two second blip does not wake anyone up.*

> **Note**
> 
> Alert on symptoms users feel, such as errors and latency, and page a human only for those. Causes such as high CPU are better shown on dashboards, since CPU at 90% with happy users is not an emergency.

---

## 6. Monitoring Tools Compared

| Tool | Type | Model | Typical use |
|---|---|---|---|
| Prometheus with Grafana | Open source, self hosted | Pull | Kubernetes and Linux servers, most cloud native teams |
| Amazon CloudWatch | Managed, AWS | Push and built in service metrics | EC2, RDS, Lambda and other AWS services |
| Azure Monitor | Managed, Azure | Push and built in | Azure VMs, AKS, App Service |
| Google Cloud Monitoring | Managed, GCP | Push and built in | GKE, Compute Engine, Cloud Run |
| Datadog, New Relic | Commercial SaaS | Agent push | Teams that want one paid platform for everything |
| Zabbix, Nagios | Open source, older style | Agent and checks | Traditional server and network monitoring |

The ideas carry across all of them: metrics, thresholds, a waiting period, routing and a human at the end.

---

## 7. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Only an uptime ping on the home page | Slow or failing checkout goes unnoticed | Monitor each critical user journey |
| Alerting on every CPU spike | Too many alerts, people start ignoring them | Page on user facing symptoms only |
| No for clause on alert rules | Two second blips wake people at 3 AM | Use for: 5m or similar |
| Using averages for latency | A few very slow requests hide in a good average | Watch p95 or p99 latency |
| Never testing alerts | The first real alert goes to a dead email list | Trigger a test alert and confirm who receives it |

---

## 8. Common Myths

**✅ Pros**

- Reality: an up server can still serve errors, so measure what users experience.
- Reality: fewer, well chosen alerts get acted on; noisy ones get muted.
- Reality: Prometheus, Grafana and cloud free tiers make a useful start free.
- Reality: monitoring is designed alongside the service, not added after the first outage.

**❌ Cons**

- Myth: if the server is up, the service is fine.
- Myth: more alerts mean safer systems.
- Myth: monitoring needs an expensive tool to be useful.
- Myth: monitoring is something you add once the app is finished.

---

## 9. Esha's Next Sale

Before the New Year sale, Esha put the pieces together in one week:

1. **Pick signals:** checkout latency p95, request rate, 5xx rate and database connections in use.
2. **Expose metrics:** node_exporter on every server and a `/metrics` endpoint in the checkout API.
3. **Collect:** one Prometheus server scraping every 15 seconds.
4. **Alert:** page on checkout errors above 2% for 5 minutes, ticket on disk below 10%.
5. **Route:** Alertmanager sends pages to the on call phone and tickets to Slack.
6. **Test:** stop one checkout instance on purpose and confirm the `up` alert reaches the right person.

On the first night of the sale, the database connection pool filled up again. This time the error rate alert fired three minutes after it crossed 2%. Esha raised the pool size and added a third checkout server, and customers saw a few slow pages instead of a broken checkout. No complaints arrived on Instagram.

> 💡 **What changed**
> 
> The servers and the code were almost the same. What changed was that the team now measured what customers actually felt, checkout errors and latency, and had a rule that told a human within minutes.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is monitoring? | Collect, store, visualise and alert on metrics against known thresholds |
| What would you monitor for a web API? | Golden signals: latency, traffic, errors, saturation |
| Pull versus push monitoring? | Prometheus scrapes targets; agents like CloudWatch push; up metric as a free health check |
| Why use the for clause in an alert? | Avoids paging on short spikes; condition must hold for a duration |
| How do you avoid alert fatigue? | Page on symptoms, send causes to dashboards or tickets, review noisy alerts |

#### A weak answer and a strong one

> Monitoring means checking CPU and memory of the servers and sending an email if they are high.

> Monitoring is collecting metrics over time and alerting when they cross agreed thresholds. For an API I start with the golden signals: latency, traffic, errors and saturation. With Prometheus, exporters expose metrics, alert rules use a for clause to skip spikes, and Alertmanager routes pages to on call. In my last project a checkout error rate alert caught a full connection pool within minutes.

---

## 11. Try This Today

This takes about 30 minutes on a laptop with Docker or any free tier Linux VM.

- **Run an exporter:** start node_exporter with the command above, then open `http://localhost:9100/metrics`.
- **Run Prometheus:** `docker run -d -p 9090:9090 prom/prometheus`, then add your exporter as a target in its `prometheus.yml`.
- **Query:** open `http://localhost:9090` and try `up`, `node_load1` and `rate(node_cpu_seconds_total{mode="idle"}[5m])`.
- **Break it:** stop the exporter container and watch `up` drop to 0 for that target.

---

## 12. Key Takeaways

- Monitoring collects metrics, stores them over time, shows them and alerts when they cross agreed lines.
- Measure what users feel first: latency, traffic, errors and saturation.
- Prometheus pulls metrics from exporters and apps; cloud agents usually push.
- Good alerts use a for clause, page only on symptoms and are tested before they are needed.
- Next up is **What is Logging?**, which shows how logs record each individual event and why you need them alongside metrics.
