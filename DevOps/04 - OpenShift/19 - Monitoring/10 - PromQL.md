# PromQL

*OpenShift › Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-promql

Sara was an SRE at a stock broking app in Mumbai. The order API ran as 12 pods on OpenShift, and every weekday at 9:15 AM, when the market opened, traffic jumped from about 40 requests per second to over 900. The developers had already added application metrics. Sara built a dashboard on top of them and felt good about it.

Then a Monday went badly. Users complained that orders were stuck for several seconds at market open. The head of engineering asked two simple questions: what was the error rate, and what was the 95th percentile latency between 9:15 and 9:20? Sara's main graph showed `http_requests_total` climbing steadily to 48 million, which said nothing. A second panel averaged per pod latency and claimed 180 ms. Customers were clearly seeing far worse. The metrics were fine. The queries were wrong. Sara spent the evening learning PromQL properly.

![Map of this topic. A black header node, PromQL, points to six parts in a dashed box. What PromQL is, questions over time series. Ratios and percentiles, error rate and p95. Series and selectors, labels and matchers. Queries on OpenShift, console and API. rate, sum and by, the core functions. Interview questions, what they really ask.](../images/openshift-promql/1796023376034-699980151.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What PromQL Is

> 💡 **In one line**
> 
> PromQL, the Prometheus Query Language, is the language you use to select time series by name and labels, turn raw counters into rates, aggregate across pods and calculate ratios and percentiles, in the OpenShift console, dashboards and alert rules.

Every graph under **Observe** in OpenShift, every Grafana panel and every alert rule is a PromQL expression. It is not SQL. There are no tables or joins in the usual sense. You work with *time series*, streams of timestamped numbers identified by a metric name and a set of labels.

PromQL is small. About a dozen functions and operators cover most real work. The hard part is knowing which one to use on which metric type, and in what order.

---

## 2. Series, Labels and Selectors

One time series is a metric name plus one unique set of labels. This is a single series from Sara's cluster:

```plaintext
http_requests_total{namespace="orders", pod="order-api-7d9f6b5c8-2xkqp", route="/orders", status="200"}
```

A **selector** picks series by name and label matchers. There are four matchers:

| Matcher | Meaning | Example |
|---|---|---|
| = | Exactly equal | {namespace="orders"} |
| != | Not equal | {status!="200"} |
| =~ | Matches a regular expression | {status=~"5.."} |
| !~ | Does not match a regular expression | {route!~"/health.*"} |

Selectors return two kinds of result. An **instant vector** has one value per series at a single moment. Add a duration in square brackets, like `[5m]`, and you get a **range vector**: every sample from the last 5 minutes for each series. Most functions that deal with counters need a range vector.

```plaintext
http_requests_total{namespace="orders", status=~"5.."}
http_requests_total{namespace="orders", status=~"5.."}[5m]
```

*The first line is an instant vector. The second is a range vector you cannot graph directly; you pass it to a function.*

> **Note**
> 
> Regex matches in PromQL are fully anchored. status=~"5.." matches 500 and 503, but not 1500. You do not need ^ and $.

---

## 3. rate, increase and irate

A counter's raw value is the total since the process started. That is why Sara's graph showed 48 million and a line that only went up. What you almost always want is how fast it is growing.

| Function | What it returns | Use it for |
|---|---|---|
| rate(x[5m]) | Average per second increase over the range | Graphs, alerts, almost everything |
| increase(x[1h]) | Total increase over the range | "How many orders in the last hour" |
| irate(x[5m]) | Per second rate from the last two samples only | Very spiky, zoomed in graphs |

All three handle counter resets. When a pod restarts and its counter drops to 0, PromQL notices the drop and does not count it as a huge negative change. The range must hold at least two samples. With OpenShift's common 30 second scrape interval, use at least `[2m]`; `[5m]` is a safe default because it smooths out a missed scrape.

---

## 4. Aggregation: sum, avg, topk and by

`rate()` gives one result per series, so 12 pods times 3 statuses gives 36 lines. Aggregation operators collapse them. `by (labels)` keeps the listed labels; `without (labels)` drops the listed ones and keeps the rest.

```plaintext
sum by (status) (rate(http_requests_total{namespace="orders"}[5m]))

topk(3, sum by (pod) (rate(container_cpu_usage_seconds_total{namespace="orders", container!=""}[5m])))
```

*Requests per second per status, across all pods. Then the three pods using the most CPU cores.*

![How one query is evaluated, in two rows. Top row: the selector http_requests_total picks series. The range  5m  collects the last 10 samples. rate(), in yellow, turns them into a per second value for each series. Bottom row: sum by (status), in yellow, adds up all 12 pods. The result, in black, is one line per status.](../images/openshift-promql/1796023376884-638307629.png)

*Read a PromQL query from the inside out: select, take a range, apply a function, then aggregate.*

> 💡 **The golden order**
> 
> Always rate first, then sum. sum(rate(x[5m])) is correct. rate(sum(x)[5m]) is wrong, because when one pod restarts the sum drops, and rate() treats that drop as a counter reset and produces a false spike.

Other aggregators you will use often are `avg`, `max`, `min`, `count` and `bottomk`. For gauges like memory, functions such as `max_over_time(x[1h])` answer "what was the peak in the last hour".

---

## 5. Ratios and Percentiles

#### Error ratio

Divide the rate of failed requests by the rate of all requests. Both sides are summed to a single number first, so the division matches cleanly.

```plaintext
sum(rate(http_requests_total{namespace="orders", status=~"5.."}[5m]))
/
sum(rate(http_requests_total{namespace="orders"}[5m]))
```

*Returns a fraction like 0.023, which means 2.3% of requests failed.*

When both sides keep labels, PromQL matches series with identical label sets. Use `sum by (route)` on both sides to get an error ratio per route, or `on()` and `ignoring()` when the label sets differ.

#### Latency percentiles from histograms

```plaintext
histogram_quantile(
  0.95,
  sum by (le) (rate(http_request_duration_seconds_bucket{namespace="orders"}[5m]))
)
```

*Rate each bucket, add buckets across all pods keeping the le label, then estimate the 95th percentile.*

This is what Sara got wrong. Averaging each pod's own percentile hides the slow pods, because a percentile is not something you can average. Summing buckets first gives the true cluster wide p95. Keep `le` in the `by` clause, or `histogram_quantile()` returns nothing useful. Add more labels, such as `sum by (le, route)`, for one percentile per route.

![Choosing functions by metric type. A black node asks which metric type. For a counter, in yellow, wrap it in rate() first, then aggregate with sum by the labels you need. For a gauge, use the value directly, then avg or max by, or max_over_time. For histogram buckets, in yellow, apply rate then sum by le, then histogram_quantile() for p95 or p99.](../images/openshift-promql/1796023377601-573101104.png)

*The metric type decides the first function. Getting this right fixes most wrong graphs.*

---

## 6. Running PromQL on OpenShift

The quickest place is the web console. In the Administrator view go to **Observe**, then **Metrics**, type a query and press Run queries. Developers see the same page scoped to their own project, which needs no cluster wide rights. Queries go to the **Thanos Querier**, which combines platform metrics and user workload metrics.

For scripts, call the Thanos Querier HTTP API with your token. This needs the `cluster-monitoring-view` cluster role to read across namespaces:

```bash
#!/usr/bin/env bash
set -euo pipefail

TOKEN="$(oc whoami -t)"
HOST="$(oc -n openshift-monitoring get route thanos-querier -o jsonpath='{.spec.host}')"
QUERY='sum by (status) (rate(http_requests_total{namespace="orders"}[5m]))'

curl -sk -G "https://${HOST}/api/v1/query" \
  -H "Authorization: Bearer ${TOKEN}" \
  --data-urlencode "query=${QUERY}" |
  jq -c '.data.result[] | {status: .metric.status, rps: .value[1]}'
```

*The -k flag skips TLS checks and is only for a lab cluster. In production, pass the cluster CA with --cacert.*

Run at 9:17 AM on the bad Monday, the output looked like this (values are strings in the API, and yours will differ):

```plaintext
{"status":"200","rps":"887.4"}
{"status":"503","rps":"20.9"}
{"status":"404","rps":"1.2"}
```

Use `/api/v1/query_range` with `start`, `end` and `step` parameters to get a whole time window instead of one moment. The `offset` modifier compares with the past, for example `rate(http_requests_total[5m] offset 1w)` for the same time last week.

---

## 7. Sara's Market Open, Answered Properly

The next morning Sara rebuilt the dashboard in this order:

1. **Traffic:** `sum(rate(http_requests_total{namespace="orders"}[2m]))` showed the jump from 40 to 910 requests per second at 9:15.
2. **Errors:** the error ratio query peaked at 0.023, so 2.3% of orders failed for about 4 minutes, all with status 503.
3. **Latency:** `histogram_quantile(0.95, ...)` showed a p95 of 1.9 seconds, not the 180 ms the old panel claimed.
4. **Saturation:** a gauge for database pool usage, `max by (pod) (db_pool_active_connections)`, sat at its limit of 20 on every pod.
5. **Fix:** the team raised the connection pool to 60 and added two replicas of the read database.
6. **Verify:** the next market open showed p95 at 240 ms and an error ratio of 0.0005.

The answer to the head of engineering went out as two numbers and one graph. Nobody argued with it.

---

## 8. Common Myths

**✅ Pros**

- Reality: about a dozen functions cover most daily queries.
- Reality: raw counter values are rarely useful; rate() is what you graph.
- Reality: percentiles must be calculated from summed histogram buckets.
- Reality: the same PromQL runs in the console, Grafana and alert rules.

**❌ Cons**

- Myth: PromQL is too complex for anyone outside the monitoring team.
- Myth: a counter graph that keeps rising means traffic keeps growing.
- Myth: the average of each pod's p95 is the service's p95.
- Myth: every tool on OpenShift needs its own query language.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Graphing a raw counter | A line that only climbs, resets on restart | Wrap counters in rate() or increase() |
| sum before rate | Pod restarts look like huge spikes | rate first, then sum |
| Range shorter than two scrapes | Gaps and empty results | Use at least 4x the scrape interval, like [2m] |
| Dropping le before histogram_quantile | Empty or meaningless percentile | Always keep le in the by clause |
| No namespace filter on big clusters | Slow queries over thousands of series | Filter by namespace and job early |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Instant vector vs range vector? | One value per series now, versus all samples in a window passed to functions |
| rate vs irate vs increase? | Average per second, last two samples, total over the window |
| How do you calculate an error ratio? | sum of 5xx rate divided by sum of total rate |
| How do you get p95 latency across pods? | histogram_quantile over sum by (le) of bucket rates |
| Why rate before sum? | Restarts reset counters; summing first hides resets and creates false spikes |

#### A weak answer and a strong one

> I would just plot http_requests_total and take the average latency from each pod.

> Counters need rate() over a window of a few scrape intervals, then sum by the labels I care about. For errors I divide the 5xx rate by the total rate. For latency I sum histogram bucket rates by le and use histogram_quantile, because pod level percentiles cannot be averaged. I once found a database pool limit this way when averaged latency said 180 ms and the real p95 was 1.9 seconds.

The strong answer names the right function for each metric type, explains why the order matters and ends with a real finding.

---

## 11. Try This Today

Practise PromQL in 20 minutes on your laptop, free:

- **Start Prometheus:** run `podman run --rm -p 9090:9090 docker.io/prom/prometheus` (Docker works the same) and open `localhost:9090`. It scrapes its own metrics out of the box.
- **Raw versus rate:** graph `prometheus_http_requests_total`, then `sum by (handler) (rate(prometheus_http_requests_total[2m]))`, and compare.
- **A ratio:** divide the rate for `code=~"5.."` by the total rate. Expect an empty result or 0, which is itself a lesson about missing series.
- **A percentile:** try `histogram_quantile(0.9, sum by (le) (rate(prometheus_http_request_duration_seconds_bucket[5m])))`.
- **On OpenShift:** if you have OpenShift Local with monitoring enabled, run the same queries under Observe, then Metrics.

---

## 12. Key Takeaways

- PromQL selects time series by name and labels and turns them into rates, ratios and percentiles.
- Counters need rate() or increase(); gauges can be used directly.
- Always rate first, then aggregate with sum by the labels you need.
- Error ratio is failed rate over total rate; p95 comes from histogram_quantile over summed buckets.
- On OpenShift, run queries under Observe, then Metrics, or through the Thanos Querier API.
- Next up is **Alerts**, which shows how these queries become alerts that fire, route and wake the right person when something breaks.
