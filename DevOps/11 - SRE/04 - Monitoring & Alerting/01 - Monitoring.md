# Monitoring

*SRE › Monitoring & Alerting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-monitoring

Nitya joined an edtech company in Chennai as its second SRE. The platform ran live classes and mock tests for about 60,000 students, mostly preparing for JEE and NEET. On paper the monitoring was impressive: 180 alert rules, a Slack channel called #alerts and Grafana dashboards on a TV in the office. In practice the channel received about 1,400 alerts a week, mostly "CPU above 70%" and "memory above 80%", and the team had quietly muted it.

Then came a Sunday mock test with 22,000 students logged in. At 10:04 AM the login service started returning 503 errors because its database connection pool was exhausted. CPU was normal. Memory was normal. No alert fired that anyone looked at. The team found out 47 minutes later from a parent's message forwarded by the sales head, and the company refunded test fees to about 3,000 students.

Nitya's conclusion in the review was blunt: "We had a lot of monitoring. We did not have monitoring that told us users were hurting." This lesson opens the monitoring module with what Nitya rebuilt over the next month.

![Map of this topic. A black header node labelled Monitoring points to six parts arranged in two columns. What monitoring is: watch, then act. White box, black box: inside and outside. The monitoring stack: collect, store, show. Symptoms vs causes: what deserves a page. Alert rules: page, ticket or nothing. Interview questions: what they really ask.](../images/sre-monitoring/1796026751045-844734690.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Monitoring Is

> 💡 **In one line**
> 
> Monitoring is collecting numbers about your systems continuously, showing them on dashboards for people who are looking, and raising alerts for people who are not, so that problems users would feel get noticed and fixed quickly.

There are four main reasons to monitor: alerting on things that need a human now, investigating problems after the fact, spotting long term trends for capacity, and comparing behaviour before and after a change. A good setup serves all four. Most broken setups only serve the dashboard on the TV.

Monitoring is related to **observability**, but not the same. Monitoring answers questions you knew to ask in advance: is the error rate high, is the disk filling. Observability is the ability to answer new questions from logs, metrics and traces when something unexpected breaks. You need both, and monitoring is where you start.

> Every alert should make someone do something. If nobody does anything, it is noise with a timestamp.

---

## 2. White Box and Black Box Monitoring

There are two ways to watch a service, and a healthy setup uses both.

|  | White box | Black box |
|---|---|---|
| How it works | Reads metrics the system exposes about itself | Tests the system from outside, like a user would |
| Examples | Request counters, queue depth, connection pool usage, JVM heap | HTTP probe of the login page, DNS lookup, TLS expiry check |
| Strength | Shows causes and early warnings | Shows what users actually see |
| Weakness | Can look healthy while users fail | Tells you something is broken, not why |
| Common tools | Prometheus client libraries, node_exporter, OpenTelemetry | Blackbox Exporter, CloudWatch Synthetics, uptime checkers |

Nitya's old setup was almost entirely white box, and only for machine resources. The connection pool, which actually broke, had no metric at all. A single black box probe that logged in with a test account every minute would have failed at 10:05 AM.

---

## 3. The Monitoring Stack

Whatever tools you pick, the same pipeline appears. The open source default in 2026 is Prometheus for collecting and storing, Grafana for dashboards and Alertmanager for routing alerts. On managed clouds the equivalents are Amazon CloudWatch, Azure Monitor and Google Cloud Monitoring, and vendors such as Datadog and New Relic bundle everything.

![Pipeline in two rows. Top row: instrument apps and exporters, then collect by scraping every 15 seconds, then store in a time series database, shown in yellow. Bottom row: dashboards for humans who are looking, then alert rules for humans who are not looking, in yellow, then respond, the on call engineer with a runbook, in black.](../images/sre-monitoring/1796026751739-548867049.png)

*Dashboards and alerts read the same stored data. Only alerts reach someone who is asleep.*

Here is the minimum Prometheus configuration that scrapes itself, a Linux host through node_exporter and an application. Prometheus listens on port 9090 and node_exporter on 9100 by default.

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
      - targets: ["10.0.2.14:9100", "10.0.2.15:9100"]
  - job_name: login-service
    metrics_path: /metrics
    static_configs:
      - targets: ["10.0.3.21:8080"]
```

*prometheus.yml: what to scrape, how often, where the rules live and where alerts go.*

You can check that an exporter is working before Prometheus ever sees it. On an Ubuntu 24.04 host running node_exporter the output looks like this; your numbers will differ.

```bash
curl -s http://localhost:9100/metrics | grep 'node_filesystem_avail_bytes{.*mountpoint="/"'
```

```plaintext
node_filesystem_avail_bytes{device="/dev/root",device_error="",fstype="ext4",mountpoint="/"} 1.4214348e+10
```

That is about 14.2 GB free on the root disk, exposed as plain text that any scraper can read.

---

## 4. Symptoms Versus Causes

This is the most important idea in the lesson. A **symptom** is something users feel: failed logins, slow pages, errors on submit. A **cause** is something inside the system that might lead to a symptom: high CPU, a full disk, a pool running out of connections.

- **Page on symptoms:** they are few, they always matter and they catch causes you never predicted. The connection pool problem showed up as a 503 symptom even though nobody had a rule for it.
- **Watch causes on dashboards:** they help explain a symptom once you are investigating it.
- **Ticket a few causes:** only those that reliably become symptoms soon, such as a disk that will be full within a day or a TLS certificate expiring in 14 days.

High CPU on its own is usually not a problem. A service at 85% CPU that answers every request in 120 ms is doing its job well. Paging on it teaches the team to ignore pages.

---

## 5. Deciding What Becomes an Alert

Nitya put every one of the 180 rules through the same three questions.

![Decision flow. Start: are users hurting now, such as errors, latency or failed logins? If yes, ask: does it need action in minutes, a human must step in? If yes, page and wake someone up, shown in black. If no, raise a ticket to fix in working hours, shown in yellow. If users are not hurting now, ask: will users hurt soon, such as a disk full in 24 hours? If yes, raise a ticket. If no, keep it on a dashboard only with no alert at all, shown in grey.](../images/sre-monitoring/1796026752470-839802802.png)

*Only one path ends in a page. Most signals belong on a dashboard.*

A symptom based page for the login service looks like this. It fires when more than 2% of login requests fail for 2 minutes, and it links to a runbook.

```yaml
groups:
  - name: login-service
    rules:
      - alert: LoginErrorRateHigh
        expr: |
          sum(rate(http_requests_total{job="login-service", code=~"5.."}[5m]))
          /
          sum(rate(http_requests_total{job="login-service"}[5m])) > 0.02
        for: 2m
        labels:
          severity: page
          team: platform
        annotations:
          summary: "Login errors above 2% for 2 minutes"
          runbook_url: "https://wiki.example.com/runbooks/login-errors"
      - alert: RootDiskFullIn24h
        expr: predict_linear(node_filesystem_avail_bytes{mountpoint="/"}[6h], 24 * 3600) < 0
        for: 30m
        labels:
          severity: ticket
        annotations:
          summary: "Root disk on {{ $labels.instance }} will fill within 24 hours"
```

*rules/login.yml: one page on a symptom, one ticket on a cause that will soon become a symptom.*

- **expr:** the PromQL condition. When it returns a value, the alert is pending.
- **for:** how long the condition must hold before the alert fires. It filters out one scrape blips.
- **labels.severity:** Alertmanager uses it to route pages to the on call phone and tickets to a queue. Routing is covered in the Alertmanager topic.
- **runbook_url:** the first thing the on call engineer clicks. An alert without a runbook is a puzzle at 3 AM.

Run `promtool check rules rules/login.yml` before deploying. It validates both the YAML and the PromQL.

---

## 6. Nitya's Monitoring, Rebuilt

Over four weeks Nitya worked through a fixed plan, one step at a time, without adding a single new tool.

1. **List user journeys:** login, join a live class, start a test, submit a test. Four journeys, not 60 services.
2. **Add a black box probe for each:** a test account logs in and starts a dummy test every minute from two regions.
3. **Add white box metrics that were missing:** connection pool usage, queue depth for test submissions.
4. **Write symptom pages:** error ratio and p99 latency per journey, each with a runbook.
5. **Demote cause alerts:** CPU and memory rules moved to dashboards; disk and certificate expiry became tickets.
6. **Review weekly:** any page that did not need action was fixed or deleted the same week.

The result was 9 pages in the first month instead of about 1,400 noisy alerts a week, and every one of them was real. Six weeks later the connection pool ran out again during a NEET mock test. The login probe failed at 9:31 AM, the page fired at 9:33 AM, the on call engineer followed the runbook and raised the pool limit, and service was back by 9:41 AM. Students saw about eight minutes of slow logins, not 47 minutes of errors.

> 💡 **What changed**
> 
> Nitya did not add more monitoring. The team monitored fewer things, chosen from the user's side, and made every alert either actionable or gone. Trust came back because the pager stopped crying wolf.

---

## 7. Common Myths

**✅ Pros**

- Reality: a few symptom alerts per journey catch more real incidents than hundreds of resource alerts.
- Reality: high CPU with good latency is a healthy, well used server.
- Reality: a dashboard only helps if someone is looking; alerts cover the rest of the day.
- Reality: monitoring is a product the team keeps improving after every incident.

**❌ Cons**

- Myth: more alert rules mean better monitoring.
- Myth: CPU above 80% is always an emergency.
- Myth: a big dashboard on the office TV counts as monitoring.
- Myth: once monitoring is set up, it is done.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Paging on CPU and memory | Hundreds of alerts, team mutes the channel | Page on user symptoms, keep resources on dashboards |
| No for duration on alerts | One bad scrape wakes someone up | Add for: 2m or more to every rule |
| Alerts without runbooks | On call wastes the first 15 minutes guessing | Add a runbook_url to every paging alert |
| Only white box metrics | Users fail while every graph looks green | Add black box probes for key journeys |
| Monitoring hosted on the same cluster | The outage takes the monitoring down with it | Run monitoring separately, or add an outside check |

---

## 9. Interview Questions on This Topic

Monitoring questions test judgement more than tools. Interviewers want to hear how you decide what to alert on.

| Question | What a strong answer includes |
|---|---|
| What is the difference between monitoring and observability? | Known questions versus new questions; metrics, logs and traces |
| White box vs black box monitoring? | Inside metrics versus outside probes, and why you need both |
| What should page an on call engineer? | User facing symptoms needing action in minutes, never raw CPU |
| How do you reduce alert noise? | Symptom based alerts, for durations, demote causes, weekly review of pages |
| Walk through a basic Prometheus setup | Exporters, scrape config, rules, Alertmanager, Grafana, default ports |

#### A weak answer and a strong one

> I would monitor CPU, memory and disk on every server and set alerts at 80% so we know when something is wrong.

> I start from user journeys. Each one gets a black box probe and white box SLIs for errors and latency, and those symptoms are what page, with a for duration and a runbook. CPU, memory and pool usage live on dashboards for diagnosis, and only predictable causes like a disk filling within 24 hours become tickets. At my last role this took us from about 1,400 noisy alerts a week to under ten real pages a month.

The strong answer starts from users, separates symptoms from causes, explains what pages versus what tickets, and backs it with a measurable result.

---

## 10. Try This Today

Run a real monitoring stack on your laptop in about 30 minutes, completely free.

```yaml
services:
  prometheus:
    image: prom/prometheus:v3.5.0
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml:ro
  node-exporter:
    image: prom/node-exporter:v1.9.1
    ports:
      - "9100:9100"
  grafana:
    image: grafana/grafana:12.1.0
    ports:
      - "3000:3000"
```

*compose.yaml: Prometheus, node_exporter and Grafana.*

- **Start it:** save a small `prometheus.yml` that scrapes `node-exporter:9100`, then run `docker compose up -d`.
- **Check targets:** open `http://localhost:9090/targets` and confirm both targets are UP.
- **Query:** run `100 * (1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)` to see memory use in percent.
- **Classify:** write down five alerts you would add for an app you know, and put each through the page, ticket or dashboard questions above.

---

## 11. Key Takeaways

- Monitoring collects numbers continuously, shows them on dashboards and alerts people who are not looking.
- Use white box metrics for causes and black box probes for what users actually see.
- Page on symptoms users feel; keep causes like CPU on dashboards; ticket only causes that will soon hurt.
- Every paging alert needs a for duration and a runbook.
- Fewer, trusted alerts beat hundreds of ignored ones.
- Next up is **Logging**, which covers the detailed event records you dig into once an alert tells you something is wrong.
