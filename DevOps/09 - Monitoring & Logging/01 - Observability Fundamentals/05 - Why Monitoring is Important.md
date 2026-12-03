# Why Monitoring is Important

*Monitoring & Logging › Observability Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-why-monitoring-is-important

Nitya was the only SRE at an online grocery startup in Pune. The company ran its checkout, cart and payment services on 14 EC2 instances and one PostgreSQL database. There was a Grafana dashboard with CPU and memory graphs that someone had set up a year earlier, and nobody really looked at it. Things mostly worked, so monitoring felt like a nice to have.

Then came the Saturday evening sale. At 7:42 PM the checkout API started returning 502 errors. The CPU graphs stayed calm at around 35%, so the dashboard looked green. Nobody knew anything was wrong until 8:29 PM, 47 minutes later, when the customer support lead forwarded a pile of angry tickets and a tweet with 600 retweets. The cause turned out to be a new release that pushed the database past its connection limit. About 3,100 checkouts failed, and with an average basket of ₹450 that was close to ₹14 lakh of orders gone in one evening.

The next Monday the founder asked Nitya one question: "How do we find out before our customers do?" This lesson answers that question.

![Map of this topic. A black header node says Why Monitoring is Important and points to a dashed box with six parts in two rows. Top row: cost of not knowing, rupees lost per minute, in yellow; three jobs, detect, diagnose and decide, in white; what users feel, symptoms before causes, in white. Bottom row: first alert rules, Prometheus basics, in yellow; trends and capacity, predict the full disk, in white; interview questions, what they really ask, in grey.](../images/monitoring-logging-why-monitoring-is-important/1796023578065-438972227.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Monitoring Is Really For

> 💡 **In one line**
> 
> Monitoring is continuously collecting measurements from your systems and acting on them automatically, so that problems are noticed, understood and fixed before users feel them, and so that decisions about capacity and releases are based on data instead of guesses.

Many teams treat monitoring as a wall of graphs. Graphs are only the visible part. The real value comes from three things that graphs alone cannot do: an **alert** that wakes the right person, **history** that shows what changed, and **numbers** that settle arguments about whether the system is healthy.

Nitya's team had graphs. What they did not have was a single rule that said "if checkout errors go above 2%, page someone". That one missing rule cost them 47 minutes.

> If your users are your monitoring system, you do not have a monitoring system.

---

## 2. The Cost of Not Knowing

Every incident has two clocks. The first runs from the moment something breaks until someone notices. The second runs from that moment until the service is back. Teams track them as averages over many incidents.

| Term | What it measures | Nitya's sale night | What good monitoring changes |
|---|---|---|---|
| MTTD (mean time to detect) | Problem start to first human awareness | 47 minutes, via support tickets | Drops to 2 to 5 minutes with a symptom alert |
| MTTA (mean time to acknowledge) | Alert sent to engineer saying "I am on it" | Not measured, there was no alert | Paging tools record it for every alert |
| MTTR (mean time to restore) | Problem start to service working again | About 70 minutes in total | Shorter, because dashboards point at the cause |
| Blast radius | How many users or rupees were affected | 3,100 checkouts, about ₹14 lakh | Smaller, because the clock is shorter |

You can put a rough price on every minute. At the sale peak the shop took about 66 checkouts a minute. At ₹450 each that is close to ₹30,000 a minute. Cutting detection from 47 minutes to 3 minutes would have saved well over ₹12 lakh on that one night, far more than a year of running a Prometheus server costs.

Money is only part of it. Customers who see a failed payment often do not come back, support teams burn hours on tickets, and engineers lose trust in every release. Monitoring is how a team protects all of that.

---

## 3. The Three Jobs of Monitoring

Good monitoring does three jobs, and each one needs different data.

- **Detect:** tell a human, quickly and reliably, that users are being hurt. This needs alert rules on symptoms such as error rate and latency.
- **Diagnose:** help that human find the cause. This needs dashboards, logs and history that show what changed and when.
- **Decide:** guide planning. Is the database running out of disk next month? Did the last release make checkout slower? This needs weeks or months of stored data.

These jobs form a loop. Signals are collected, rules check them, a person is paged, the cause is found, and after the fix the team improves the rules so the next problem is caught sooner.

![The monitoring feedback loop, top to bottom. Collect signals, meaning metrics, logs and health checks. Alert rules evaluate, every 15 seconds, highlighted in yellow. On call engineer paged with a clear summary. Diagnose with dashboards to find the cause fast. Fix and review, service back for users, in black. A dashed arrow labelled better alerts goes from fix and review back to alert rules.](../images/monitoring-logging-why-monitoring-is-important/1796023579306-259478739.png)

*Monitoring is a loop. Every incident should leave the alert rules a little better than before.*

---

## 4. Watch What Users Feel First

Nitya's dashboard watched CPU and memory. Those are **causes**. Users do not feel CPU. They feel **symptoms**: pages that fail, pages that are slow, payments that hang. On sale night the CPU was fine while checkout was broken, so cause based graphs gave false comfort.

| Symptom (alert on these) | Cause (use these to diagnose) |
|---|---|
| Checkout requests failing with 5xx | Database connections at the limit |
| p95 latency above 800 ms | CPU saturated on two app servers |
| Health check from outside failing | Disk full on one node |
| Orders per minute dropping to zero | Payment gateway timing out |

The simplest symptom check is to call your service from outside, exactly like a user. `curl` can print the status code and how long the request took.

```bash
curl -s -o /dev/null -w '%{http_code} %{time_total}\n' https://shop.example.com/healthz
```

*`-o /dev/null` throws away the body, and `-w` prints the HTTP status and total time in seconds.*

```plaintext
200 0.184321
```

Run from a laptop in Pune, the output looks like this; your numbers will differ. A `502` or a time above a second is exactly what users would feel. Real monitoring tools such as the Prometheus `blackbox_exporter` or Amazon CloudWatch Synthetics canaries do this every few seconds from outside your network.

---

## 5. Your First Real Alert Rules

Prometheus is the most common open source starting point. It **scrapes** (pulls) metrics over HTTP from targets every few seconds and stores them as time series. On each Linux server you run `node_exporter`, which exposes host metrics on port 9100.

```bash
curl -s http://localhost:9100/metrics | grep -E '^node_(load1|memory_MemAvailable_bytes) '
```

*Look at two raw metrics that node_exporter exposes: the one minute load average and available memory in bytes.*

```plaintext
node_load1 0.42
node_memory_MemAvailable_bytes 1.723400192e+09
```

On a small Ubuntu 24.04 server the output looks like this; your numbers will differ. Prometheus is told where to scrape in `prometheus.yml`.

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
  - job_name: node
    static_configs:
      - targets: ["10.0.1.11:9100", "10.0.1.12:9100"]
  - job_name: checkout
    static_configs:
      - targets: ["10.0.1.21:8080"]
```

*Scrape every 15 seconds, load alert rules from a folder, and send firing alerts to Alertmanager on port 9093.*

Now the rule Nitya was missing. It fires when more than 2% of checkout requests fail for three minutes in a row.

```yaml
groups:
  - name: checkout
    rules:
      - alert: CheckoutHighErrorRate
        expr: |
          sum(rate(http_requests_total{job="checkout", status=~"5.."}[5m]))
            / sum(rate(http_requests_total{job="checkout"}[5m])) > 0.02
        for: 3m
        labels:
          severity: page
        annotations:
          summary: "Checkout 5xx above 2% for 3 minutes"
          runbook: "https://wiki.example.com/runbooks/checkout-errors"
```

*Saved as /etc/prometheus/rules/checkout.yml.*

- **expr:** a PromQL query. `rate(...[5m])` turns an ever growing request counter into requests per second, and dividing 5xx by all requests gives the error ratio.
- **for: 3m:** the condition must stay true for three minutes, which filters out one bad scrape.
- **labels.severity:** Alertmanager uses this to decide whether to page someone or just post in Slack.
- **annotations:** the text the on call engineer reads, including a link to the runbook.

---

## 6. Trends, Capacity and Better Decisions

The third job, decide, is where stored history pays off. A disk that grows 2 GB a day is not an incident today, but it will be one in two weeks. PromQL can project a trend forward.

```yaml
groups:
  - name: capacity
    rules:
      - alert: DiskWillFillIn4Hours
        expr: |
          predict_linear(node_filesystem_avail_bytes{mountpoint="/"}[6h], 4 * 3600) < 0
        for: 30m
        labels:
          severity: warning
        annotations:
          summary: "Root disk on {{ $labels.instance }} will fill within 4 hours"
```

*`predict_linear` fits a straight line to the last 6 hours and asks where it will be in 4 hours.*

The same history helps outside incidents. After every release you can compare latency before and after. Before a sale you can check how close the database came to its limits at the last peak. When finance asks why the AWS bill went up, you can show which service grew.

| Question people ask | Monitoring data that answers it |
|---|---|
| Did the 6 PM release slow anything down? | p95 latency per endpoint, one day before and after |
| Can we handle twice the traffic at the next sale? | Peak CPU, connections and queue depth from the last sale |
| Why did the bill jump this month? | Instance hours and request counts per service |
| Are we meeting our 99.9% availability promise? | Successful requests divided by total requests over 30 days |

---

## 7. Nitya's Sale Night, Replayed Properly

Two weeks after the incident Nitya set up Prometheus, node_exporter, `postgres_exporter` and Alertmanager with PagerDuty. At the next sale the same kind of bug slipped into a release. This time the timeline looked very different.

![Incident timeline in two rows. First row left to right: 7:42 PM errors start. 7:45 PM alert fires, highlighted in yellow. 7:46 PM Nitya acknowledges. An arrow leads down to the second row: 7:52 PM cause found on dashboard, then 7:58 PM checkout restored, in black.](../images/monitoring-logging-why-monitoring-is-important/1796023580801-686721517.png)

*With a symptom alert, detection took 3 minutes instead of 47, and the whole incident was over in 16 minutes.*

1. **7:39 PM:** a warning posts in Slack that PostgreSQL connections are above 85% of `max_connections`.
2. **7:42 PM:** connections hit the limit and checkout starts returning 502.
3. **7:45 PM:** `CheckoutHighErrorRate` has been true for 3 minutes and PagerDuty calls Nitya.
4. **7:46 PM:** Nitya acknowledges, opens the runbook link and the checkout dashboard.
5. **7:52 PM:** the connections graph jumped right when the 7:30 PM release went out, which added more pods with bigger connection pools.
6. **7:58 PM:** the release is rolled back and the error rate drops to zero.

> 💡 **What changed**
> 
> The bug was the same kind of bug and the team was the same team. The difference was that a rule watched what users feel and paged a person in 3 minutes, and a dashboard pointed straight at the cause. About 400 checkouts failed instead of 3,100.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: green CPU graphs can sit next to a broken checkout. Alert on errors and latency that users feel.
- Reality: Prometheus, Grafana and node_exporter are free, and a single small VM can watch dozens of servers.
- Reality: even a three server startup loses money when nobody notices an outage for an hour.
- Reality: a few well chosen alerts beat hundreds of noisy ones that everyone learns to ignore.

**❌ Cons**

- Myth: if CPU and memory look fine, the service is fine.
- Myth: monitoring is expensive and only big companies can afford it.
- Myth: we are too small to need monitoring yet.
- Myth: more alerts always means better coverage.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Only watching CPU and memory | Users suffer while every graph looks green | Alert on error rate, latency and outside health checks |
| Alerting on every small spike | People get tired and start ignoring pages | Use a `for:` duration and page only for user impact |
| Dashboards with no alerts | Nobody is looking at 2 AM | Every dashboard that matters needs at least one alert rule |
| Alerts with no runbook | The on call engineer wastes time guessing | Add a runbook link and first steps to every paging alert |
| Keeping only two days of data | You cannot compare with last month's sale | Keep at least 15 to 30 days, longer for capacity planning |

---

## 10. Interview Questions on This Topic

Interviewers ask this early to see whether you think about users or only about servers.

| Question | What a strong answer includes |
|---|---|
| Why is monitoring important? | Detect, diagnose, decide, with a cost per minute example |
| What are MTTD and MTTR? | Time to detect and time to restore, and how alerts and dashboards shrink each |
| Should you alert on CPU? | Usually no for paging; alert on symptoms, use CPU to diagnose |
| How do you avoid alert fatigue? | Few symptom alerts, `for` durations, severity routing, runbooks |
| How does monitoring help capacity planning? | Stored history and trend queries like `predict_linear` |

#### A weak answer and a strong one

> Monitoring is important because we need to see graphs of the servers and know if something is down.

> Monitoring does three jobs: detect user impact fast, help diagnose the cause, and guide capacity decisions with history. In one incident our checkout failed for 47 minutes while CPU looked fine, which cost about ₹14 lakh. We added a Prometheus rule on checkout 5xx above 2% for 3 minutes, and at the next sale detection took 3 minutes and the incident was over in 16.

The strong answer names the jobs, separates symptoms from causes and backs it up with numbers from real work.

---

## 11. Try This Today

Run node_exporter and Prometheus on your own machine with Docker in about 15 minutes. Everything here is free.

```bash
docker network create mon
docker run -d --name node --network mon prom/node-exporter:v1.9.1
cat > prometheus.yml <<'EOF'
global:
  scrape_interval: 15s
scrape_configs:
  - job_name: node
    static_configs:
      - targets: ["node:9100"]
EOF
docker run -d --name prom --network mon -p 9090:9090 \
  -v "$PWD/prometheus.yml:/etc/prometheus/prometheus.yml" prom/prometheus:v3.5.0
```

*Create a network, start node_exporter, write a tiny config and start Prometheus on port 9090.*

- **Check targets:** open `http://localhost:9090/targets` and confirm the node job shows *UP*.
- **Query:** in the Prometheus UI run `node_load1` and `node_memory_MemAvailable_bytes` and switch to the Graph tab.
- **Predict:** run `predict_linear(node_filesystem_avail_bytes[1h], 86400)` and read what it says about tomorrow.
- **Clean up:** `docker rm -f node prom` and `docker network rm mon`.

> **Note**
> 
> Inside Docker Desktop on a Mac, node_exporter reports the small Linux VM that runs your containers, not macOS itself. That is fine for practice.

---

## 12. Key Takeaways

- Monitoring exists so that your team, not your customers, finds problems first.
- Every minute of detection has a real price; MTTD and MTTR make that price visible.
- Monitoring has three jobs: detect, diagnose and decide.
- Alert on symptoms users feel, such as error rate and latency, and use causes like CPU to diagnose.
- Stored history turns monitoring into a planning tool with trends and before and after comparisons.
- Next up is **The Three Pillars of Observability**, which shows how metrics, logs and traces work together to answer why something broke.
