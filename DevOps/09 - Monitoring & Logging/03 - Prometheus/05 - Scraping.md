# Scraping

*Monitoring & Logging › Prometheus*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-scraping

Vanya was an SRE at a stock broking app in Bengaluru with about 40 lakh active traders. Every weekday at 9:15 AM the market opened and order traffic jumped twenty times in a few seconds. That was exactly when the team most needed its graphs, and exactly when the graphs for the order service went blank.

For two weeks the `InstanceDown` alert fired 14 times, always between 9:15 and 9:40. Each time the order service was actually fine; traders were placing orders without trouble. But the on call engineer could not see order latency during the one window that mattered. One morning a real slowdown at the exchange gateway went unnoticed for 18 minutes because everyone assumed it was the usual false alarm.

Vanya opened the target page in Prometheus and found the answer in one line: `context deadline exceeded`. The service was healthy. The *scrape* was failing. This lesson is about that scrape: what Prometheus does every 15 seconds for every target, and how to tell when it is going wrong.

![Map of this topic. A black header node reads Scraping and points to six parts in two rows. First row: one scrape step by step with schedule, fetch and parse, in yellow. What a target returns in the text format. The scrape config with interval, timeout and auth. Second row: the scrape health metrics up, duration and samples, in yellow. Why scrapes fail through network, HTTP or limits. Interview questions on staleness and honor_labels, in grey.](../images/monitoring-logging-scraping/1796025968746-324569495.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Scraping Is

> 💡 **In one line**
> 
> Scraping is Prometheus sending an HTTP GET to each target's metrics endpoint on a fixed interval, parsing the plain text reply into samples, stamping them with the scrape time and storing them, along with a few health metrics about the scrape itself.

Prometheus uses a **pull model**. Targets do not send anything. They only answer when asked. Service discovery from the previous lesson decides *which* targets exist; scraping is what happens to each of them, again and again, forever.

Pull has a useful side effect: Prometheus always knows whether it reached a target. Every scrape produces an `up` sample, 1 or 0, so a silent target is never confused with a quiet one.

---

## 2. What a Target Sends Back

A scrape returns the Prometheus text exposition format, or OpenMetrics, which is almost the same. Every metric has a `HELP` line, a `TYPE` line and one line per series. A trimmed reply from Vanya's order service looked like this.

```plaintext
# HELP orders_placed_total Orders accepted by the order service.
# TYPE orders_placed_total counter
orders_placed_total{segment="equity"} 1284522
orders_placed_total{segment="fno"} 873210
# HELP order_latency_seconds Time from request to exchange acknowledgement.
# TYPE order_latency_seconds histogram
order_latency_seconds_bucket{le="0.05"} 1802211
order_latency_seconds_bucket{le="0.1"} 2103877
order_latency_seconds_bucket{le="+Inf"} 2157732
order_latency_seconds_sum 98114.6
order_latency_seconds_count 2157732
```

- **Content type:** Prometheus sends an `Accept` header listing the formats it understands, and the target picks one. Prometheus 3 is strict: a reply with a missing or invalid `Content-Type` fails the scrape unless you set `fallback_scrape_protocol` for that job.
- **Timestamps:** lines normally carry no timestamp. Prometheus stamps every sample with the time the scrape started.
- **One line, one series:** each unique combination of metric name and labels is a series. The number of lines is roughly the number of samples per scrape.

---

## 3. One Scrape, Step by Step

![One scrape in two rows. First row: the scheduler, in black, fires at a fixed offset for each target. An HTTP GET goes to /metrics with a 10 second timeout. The reply is parsed as text or OpenMetrics, in yellow. Second row: metric_relabel_configs drop or rename series. Limit checks, in yellow, enforce the sample and label limits. Samples are appended to storage together with up, in black.](../images/monitoring-logging-scraping/1796025969696-29308915.png)

*Every target goes through this loop on its own schedule, independent of every other target.*

Prometheus does not scrape all targets at the same instant. Each target gets a fixed offset inside the interval, calculated from a hash of its labels. With a 15 second interval and 600 targets, about 40 scrapes start every second instead of 600 at once. The same target is always scraped at the same point in the cycle, which keeps the gaps between its samples even.

If the reply does not arrive within `scrape_timeout`, the scrape is cancelled. If any limit is exceeded, the entire scrape is thrown away. In both cases nothing from that scrape is stored, `up` is set to 0 and the error is shown on the target page.

---

## 4. The Scrape Config, Field by Field

Defaults live in `global`; any job can override them. This is roughly what Vanya's config looked like after the fix.

```yaml
global:
  scrape_interval: 30s
  scrape_timeout: 10s
  evaluation_interval: 30s
  external_labels:
    cluster: prod-blr

scrape_configs:
  - job_name: orders-api
    scrape_interval: 15s
    scrape_timeout: 10s
    metrics_path: /metrics
    scheme: https
    authorization:
      type: Bearer
      credentials_file: /etc/prometheus/secrets/orders-token
    tls_config:
      ca_file: /etc/prometheus/certs/internal-ca.pem
    sample_limit: 20000
    label_limit: 30
    body_size_limit: 10MB
    static_configs:
      - targets: [orders-1.internal:8443, orders-2.internal:8443]
    metric_relabel_configs:
      - source_labels: [__name__]
        regex: go_gc_.*
        action: drop
```

*The token comes from a file, so it never appears in the config or in version control.*

| Field | Default | What it controls |
|---|---|---|
| scrape_interval | 1m | How often each target is scraped; the sample config in the release sets 15s |
| scrape_timeout | 10s | How long one scrape may take; it cannot be longer than the interval |
| metrics_path | /metrics | The URL path to request |
| scheme | http | http or https; pair https with tls_config |
| authorization / basic_auth | none | Credentials, ideally read from a file |
| honor_labels | false | Who wins when scraped labels clash with target labels |
| sample_limit | 0 (no limit) | Fail the scrape above this many samples after relabeling |
| label_limit, body_size_limit | 0 (no limit) | Fail the scrape on too many labels or too large a reply |

> **Note**
> 
> A shorter interval is not free. Halving the interval from 30s to 15s doubles the samples stored for that job, along with the disk and CPU they cost. Use 15s for services you page on and 30s to 60s for the rest.

---

## 5. The Scrape Health Metrics

Every scrape adds a few series of its own, labelled with the target's `job` and `instance`. They are the first place to look when something feels off.

| Metric | What it tells you |
|---|---|
| up | 1 if the scrape succeeded, 0 if it failed for any reason |
| scrape_duration_seconds | How long the scrape took; compare it with the timeout |
| scrape_samples_scraped | How many samples the target exposed |
| scrape_samples_post_metric_relabeling | How many were left after metric_relabel_configs |
| scrape_series_added | How many new series this scrape created; a steady high value means churn |

Vanya ran this query against the Prometheus API to find the heaviest targets over the last hour.

```bash
curl -s 'http://localhost:9090/api/v1/query' --data-urlencode 'query=topk(3, max_over_time(scrape_samples_scraped[1h]))' | jq -r '.data.result[] | [.metric.job, .metric.instance, .value[1]] | @tsv'
```

On the production server before the fix, the output looked like this.

```plaintext
orders-api	orders-1.internal:8443	181240
orders-api	orders-2.internal:8443	180977
node	10.30.1.14:9100	1312
```

Over 1.8 lakh samples from one service. A developer had added a `symbol` label to the latency histogram, and with about 5,000 traded symbols and a dozen buckets each, the reply had grown to around 38 MB.

---

## 6. Why Scrapes Fail

![Three ways a scrape fails. A black scrape attempt node branches into three: network fails because the connection was refused or timed out. HTTP fails with 401, 404 or 500. Body rejected, in yellow, because a limit was hit or the format was bad. All three lead to one black node: up equals 0, nothing is stored and the error appears on the target page.](../images/monitoring-logging-scraping/1796025970726-80025822.png)

*Every failure ends the same way, so the error text on the target page is what tells them apart.*

| Error on the target page | Likely cause | First check |
|---|---|---|
| context deadline exceeded | Reply slower than scrape_timeout | scrape_duration_seconds and reply size |
| connection refused | Nothing listening on that port | Is the exporter or app running? |
| server returned HTTP status 401 Unauthorized | Missing or wrong token | credentials_file path and contents |
| sample limit exceeded | Too many series after relabeling | scrape_samples_scraped, recent label changes |
| received unsupported Content-Type | Target sends a wrong or empty header | Fix the target or set fallback_scrape_protocol |

To see what Prometheus sees, repeat the scrape by hand from the Prometheus host, with the same credentials.

```bash
TOKEN="$(sudo cat /etc/prometheus/secrets/orders-token)"
curl -s -o /dev/null -H "Authorization: Bearer $TOKEN" --cacert /etc/prometheus/certs/internal-ca.pem \
  -w '%{http_code} %{content_type} %{size_download} bytes in %{time_total}s\n' \
  https://orders-1.internal:8443/metrics
```

*-w prints the status, content type, size and time without dumping 38 MB to your screen.*

At 9:20 AM on a trading day, Vanya's terminal showed this; your values will differ.

```plaintext
200 text/plain; version=0.0.4; charset=utf-8 39845120 bytes in 11.84s
```

A 200 status, a valid content type, and a body that simply took longer than the 10 second timeout. At quiet hours the same request finished in about 4 seconds, which is why the problem only appeared at market open, when the service had less CPU to spare for serialising 1.8 lakh lines.

---

## 7. Staleness and honor_labels

Two behaviours confuse almost everyone the first time.

#### Staleness

When a target disappears, or a series stops appearing in its reply, Prometheus writes a **stale marker** and the line on the graph ends right away. When no marker exists, for example for samples that carried their own timestamps, queries look back up to 5 minutes for the last sample, set by `--query.lookback-delta`. That is why a dead series can linger on a graph for a few minutes in some cases.

#### honor_labels

Prometheus attaches `job` and `instance` to every sample. If the scraped data already carries one of those labels, the default `honor_labels: false` keeps the target's value and renames the scraped one to `exported_job` or `exported_instance`. Set `honor_labels: true` only for the Pushgateway and for federation, where the scraped labels describe the original source and must be kept.

> 💡 **The scrape is a dependency too**
> 
> A target can be perfectly healthy while its scrape fails. up equal to 0 means "Prometheus could not collect", not "the service is down". Alert on real user impact, such as error rate and latency, for pages, and treat a failing scrape as its own problem with its own alert.

---

## 8. Vanya's Market Open, Replayed Properly

1. **Measure:** `topk` on `scrape_samples_scraped` and `scrape_duration_seconds` pointed straight at orders-api.
2. **Fix at the source:** the developers removed `symbol` from the histogram and kept it only on a small counter for the top 50 symbols.
3. **Guard the job:** `sample_limit: 20000`, `label_limit: 30` and `body_size_limit: 10MB`, so the next mistake fails one target loudly instead of slowly.
4. **Check and reload:** `promtool check config`, then a reload instead of a restart.
5. **Alert on scrape health:** the rules below, sent as tickets rather than pages.

```yaml
groups:
  - name: scrape-health
    rules:
      - alert: TargetDown
        expr: up == 0
        for: 3m
        labels:
          severity: page
        annotations:
          summary: "{{ $labels.job }} target {{ $labels.instance }} cannot be scraped"
      - alert: ScrapeNearTimeout
        expr: max_over_time(scrape_duration_seconds[10m]) > 8
        labels:
          severity: ticket
        annotations:
          summary: "Scrape of {{ $labels.instance }} takes over 8s of its 10s timeout"
      - alert: TargetNearSampleLimit
        expr: scrape_samples_post_metric_relabeling > 0.8 * 20000
        for: 15m
        labels:
          severity: ticket
        annotations:
          summary: "{{ $labels.instance }} is close to its sample_limit"
```

After the release, each scrape of orders-api returned about 9,000 samples in 0.4 seconds, even at 9:15 AM. The false `InstanceDown` pages stopped completely. Two weeks later the exchange gateway slowed again, and this time the latency panel showed it within 30 seconds and the on call engineer escalated to the broker's network team in under five minutes.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: up equal to 0 means the scrape failed; the service may be fine.
- Reality: a shorter interval multiplies storage and CPU cost for that job.
- Reality: Prometheus spreads targets across the interval to avoid bursts.
- Reality: hitting sample_limit drops the whole scrape, not just the extra series.

**❌ Cons**

- Myth: up equal to 0 always means the application has crashed.
- Myth: scraping every second gives better monitoring for free.
- Myth: Prometheus scrapes every target at the same moment.
- Myth: sample_limit keeps the first N series and ignores the rest.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Timeout equal to a slow scrape | Scrapes fail exactly under load | Keep scrape duration well under the timeout |
| Unbounded labels like user or symbol | Huge replies, slow scrapes, memory pressure | Keep label values to a small fixed set |
| Tokens written in prometheus.yml | Secrets leak through Git and the config page | Use credentials_file or a mounted secret |
| honor_labels: true everywhere | Targets can overwrite job and instance | Use it only for Pushgateway and federation |
| No alerts on scrape health | Gaps in data are noticed during an incident | Alert on up, duration and sample counts |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What happens in one scrape? | Offset scheduling, HTTP GET, parse, metric relabel, limits, append with up |
| A target flaps between up 1 and 0. How do you debug? | Target page error, scrape_duration_seconds against the timeout, reply size, a manual curl |
| scrape_interval versus scrape_timeout? | How often versus how long one attempt may take; timeout cannot exceed interval |
| What is honor_labels for? | Resolving label clashes; true only for Pushgateway and federation |
| Why does a dead series sometimes linger on a graph? | Stale markers end it at once, otherwise the 5 minute lookback applies |

#### A weak answer and a strong one

> Prometheus scrapes targets every 15 seconds. If a scrape fails, up becomes 0 and we get an alert that the service is down.

> Each target gets its own offset in the interval, Prometheus sends a GET with a timeout, parses the reply, applies metric relabeling and limits, and stores the samples with up and scrape_duration_seconds. up equal to 0 means collection failed, not that the service is down. I once traced daily false InstanceDown pages to a 38 MB reply that took 12 seconds at market open; we removed a high cardinality label and added sample_limit.

The strong answer walks through the loop, separates scrape health from service health, and backs it up with a measured incident.

---

## 11. Try This Today

Make a scrape fail on purpose and read the evidence. You need Docker and about 15 minutes.

```yaml
global:
  scrape_interval: 15s
scrape_configs:
  - job_name: node
    sample_limit: 100
    static_configs:
      - targets: [node1:9100]
```

*Save as prometheus.yml. node_exporter exposes far more than 100 samples, so this scrape will fail.*

```bash
docker network create mon
docker run -d --name node1 --network mon prom/node-exporter
docker run -d --name prom --network mon -p 9090:9090 -v "$PWD/prometheus.yml":/etc/prometheus/prometheus.yml prom/prometheus
```

- **Read the error:** open the target page at localhost:9090 and find `sample limit exceeded`.
- **Query the evidence:** run `up`, `scrape_samples_scraped` and `scrape_duration_seconds` in the query page.
- **Fix it:** remove `sample_limit`, restart the container and watch `up` return to 1.

---

## 12. Key Takeaways

- Scraping is a timed HTTP GET per target, parsed and stored with the scrape start time.
- Targets are spread across the interval with a fixed offset each.
- up, scrape_duration_seconds and scrape_samples_scraped tell you whether collection itself is healthy.
- Any timeout, HTTP error or exceeded limit throws away the whole scrape and sets up to 0.
- honor_labels is for Pushgateway and federation only; stale markers end series cleanly.
- Next up is **PromQL Basics**, which shows how to turn all these scraped samples into rates, sums and percentiles you can graph and alert on.
