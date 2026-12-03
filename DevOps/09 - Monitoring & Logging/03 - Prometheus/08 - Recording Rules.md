# Recording Rules

*Monitoring & Logging › Prometheus*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-recording-rules

Rohan worked as an SRE for a stock broking app in Mumbai. Every weekday at 9:15 AM, when the market opened, traffic jumped about eight times in under a minute. The trading API ran on 300 pods, and Prometheus held about 1.8 million active series. At the same moment, around 60 engineers and support staff opened the same Grafana dashboard, called Trading Overview, with 18 panels.

Each panel ran heavy PromQL over raw counters, and Grafana refreshed every 10 seconds. The dashboard took 41 seconds to load. On one Monday the Prometheus pod went over its 28 GB memory limit at 9:16 AM and was killed by Kubernetes. For six minutes, during the busiest part of the trading day, nobody had dashboards or alerts. The same few expensive queries were being calculated again and again, by everyone, at the worst possible time. Recording rules exist for exactly this.

![Map of this topic. A black header node reads Recording Rules and points to six parts. What they are, precomputed PromQL. Naming rules, level colon metric colon operations. Your first rule file with groups, record and expr. Check, test and reload with promtool and the API. On Kubernetes, the PrometheusRule resource. And Rohan's market open together with interview questions.](../images/monitoring-logging-recording-rules/1796024053887-463718755.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Recording Rules Are

> 💡 **In one line**
> 
> A recording rule is a PromQL expression that Prometheus evaluates on a fixed schedule and saves as a new time series, so dashboards and alerts can read a small precomputed result instead of recalculating an expensive query every time.

Think of it as a materialised view for metrics. You write the expensive query once, give the result a name, and Prometheus keeps it up to date every evaluation interval. Anyone who needs the answer reads the new series, which is cheap because it has far fewer series and samples.

Recording rules live in the same rule files as alerting rules. An alerting rule has an `alert` field and fires; a recording rule has a `record` field and stores. Both are loaded through `rule_files` in `prometheus.yml`.

---

## 2. Why Dashboards Get Slow

The cost of a PromQL query depends mostly on how many series and samples it touches. A `rate(...[5m])` over 1.8 million series at a 15 second scrape reads about 20 samples per series, so roughly 36 million samples, for one panel, for one viewer, for one refresh.

|  | Raw query in every panel | Recording rule |
|---|---|---|
| When it is calculated | On every panel load and refresh, by every viewer | Once per interval, in the background |
| Series read by a panel | Hundreds of thousands to millions | Tens to a few thousand |
| Dashboard load time | Seconds to minutes under load | Usually around a second |
| Consistency | Each panel may write the query slightly differently | One named definition everybody shares |
| History | Available for all stored raw data | Starts when the rule is created, unless you backfill |
| Extra storage | None | The new series, usually small |

Recording rules also help long range queries. A 30 day graph of a request rate over raw data is heavy. The same graph over a recorded series with a handful of labels is light. Alerts gain too: an alert that reads one recorded series is simple to read, quick to evaluate and uses the exact same definition as the dashboard panel next to it.

---

## 3. Your First Rule File

This is the file Rohan wrote for the trading API. Each group has a name and an optional interval; each rule has `record` and `expr`, and can add `labels`.

```yaml
groups:
  - name: trading-api-recording
    interval: 30s
    rules:
      - record: job_path_status:http_requests:rate5m
        expr: sum by (job, path, status) (rate(http_requests_total{job="trading-api"}[5m]))

      - record: job:http_requests:rate5m
        expr: sum by (job) (job_path_status:http_requests:rate5m)

      - record: job:http_request_errors:ratio_rate5m
        expr: |
          sum by (job) (job_path_status:http_requests:rate5m{status=~"5.."})
          /
          sum by (job) (job_path_status:http_requests:rate5m)

      - record: job_le:http_request_duration_seconds_bucket:rate5m
        expr: sum by (job, le) (rate(http_request_duration_seconds_bucket{job="trading-api"}[5m]))
```

*Saved as /etc/prometheus/rules/trading-rules.yml. Four rules, the later ones built on the first.*

```yaml
global:
  scrape_interval: 15s
  evaluation_interval: 30s

rule_files:
  - /etc/prometheus/rules/*.yml
```

*Part of prometheus.yml. A group without its own interval uses evaluation_interval, which defaults to 1m if you leave it out.*

Notice the last rule keeps the `le` label. Dashboards then compute the 99th percentile cheaply at query time:

```plaintext
histogram_quantile(0.99, job_le:http_request_duration_seconds_bucket:rate5m{job="trading-api"})
```

---

## 4. Naming: level:metric:operations

The Prometheus documentation recommends a naming pattern of three parts joined by colons. Colons are allowed in metric names but are meant only for recording rules, so anyone who sees one knows the series is precomputed.

| Part | Meaning | Example |
|---|---|---|
| level | The labels left after aggregation, joined by underscores | `job`, `job_path_status`, `instance` |
| metric | The original metric name; drop `_total` after rate | `http_requests` |
| operations | What was applied, newest first | `rate5m`, `ratio_rate5m` |

So `job:http_requests:rate5m` reads as "the per second rate of http_requests over 5 minutes, aggregated to the job level". Six months later, a new teammate can understand it without opening the rule file.

---

## 5. How Evaluation Works

![The evaluation loop from top to bottom. A white group timer fires every 30 seconds. A yellow step runs each expression in order, top to bottom. Another yellow step writes new series, for example job:http_requests:rate5m. A black final node shows dashboards and alerts reading a few small series.](../images/monitoring-logging-recording-rules/1796024054672-749205706.png)

*Prometheus does the heavy work once per interval. Everyone else reads the stored result.*

- **Groups run in parallel:** each on its own timer. Keep related rules in one group.
- **Rules inside a group run in order:** so a later rule can use the output an earlier rule wrote in the same evaluation. That is why Rohan's rule two can read rule one.
- **Results are normal series:** stored in the TSDB with the expression's labels plus any labels you add, and queryable like any scraped metric. A recorded value can be up to one interval old, which is fine for dashboards and most alerts.
- **No automatic history:** the new series starts when the rule is loaded. `promtool tsdb create-blocks-from rules` can backfill if you really need past data.

![Layering of rules from top to bottom. Raw counters with 1.8 million series feed a yellow rule 1 that takes the rate by job, path and status. That feeds a yellow rule 2 that computes the error ratio by job. Rule 2 feeds two black nodes side by side: Grafana panels that load in about a second, and alert rules that read one series each.](../images/monitoring-logging-recording-rules/1796024055415-448483792.png)

*Build rules in layers. Each layer shrinks the data the next one has to read.*

> **Note**
> 
> If a group takes longer to evaluate than its interval, Prometheus skips iterations and your recorded series get gaps. Watch `prometheus_rule_group_last_duration_seconds` and `prometheus_rule_group_iterations_missed_total`.

---

## 6. Check, Test and Reload

`promtool` ships with every Prometheus release. Use it locally and in CI before a rule file reaches production.

```bash
promtool check rules trading-rules.yml
promtool test rules trading-rules.test.yml
```

*Syntax and PromQL check first, then unit tests against fake input series.*

```yaml
rule_files:
  - trading-rules.yml

evaluation_interval: 30s

tests:
  - interval: 30s
    input_series:
      - series: 'http_requests_total{job="trading-api", path="/orders", status="200", instance="a"}'
        values: '0+600x20'
      - series: 'http_requests_total{job="trading-api", path="/orders", status="500", instance="a"}'
        values: '0+6x20'
    promql_expr_test:
      - expr: job:http_request_errors:ratio_rate5m
        eval_time: 10m
        exp_samples:
          - labels: 'job:http_request_errors:ratio_rate5m{job="trading-api"}'
            value: 0.0099009900990099
```

*trading-rules.test.yml. 600 good and 6 failed requests every 30 seconds, so the ratio must be 6 divided by 606.*

When both pass, the output looks like this:

```plaintext
Checking trading-rules.yml
  SUCCESS: 4 rules found

Unit Testing:  trading-rules.test.yml
  SUCCESS
```

To load new rules without a restart, send a reload. The HTTP endpoint only works when Prometheus was started with `--web.enable-lifecycle`; otherwise send the process a SIGHUP. Then confirm the group is healthy through the rules API.

```bash
curl -X POST http://localhost:9090/-/reload
curl -s http://localhost:9090/api/v1/rules | jq '.data.groups[] | {name, interval, evaluationTime, lastEvaluation}'
```

```plaintext
{
  "name": "trading-api-recording",
  "interval": 30,
  "evaluationTime": 0.412377,
  "lastEvaluation": "2026-11-30T03:45:12.018Z"
}
```

An evaluation time of 0.41 seconds against a 30 second interval leaves plenty of room. Your numbers will differ.

---

## 7. Recording Rules on Kubernetes

With the Prometheus Operator, usually installed through the kube prometheus stack Helm chart, you do not edit files on the Prometheus pod. You create a `PrometheusRule` resource and the operator loads it.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: trading-api-recording
  namespace: monitoring
  labels:
    release: kube-prometheus-stack
spec:
  groups:
    - name: trading-api-recording
      interval: 30s
      rules:
        - record: job:http_requests:rate5m
          expr: sum by (job) (rate(http_requests_total{job="trading-api"}[5m]))
```

*The release label must match the ruleSelector of your Prometheus resource, or the rule is silently ignored.*

```bash
kubectl apply -f trading-api-recording.yaml
kubectl get prometheusrules -n monitoring
```

```plaintext
NAME                    AGE
trading-api-recording   12s
```

---

## 8. Rohan's Market Open, Replayed Properly

1. **Find the heavy queries:** Grafana query inspector showed six panels each taking over 8 seconds.
2. **Turn them into rules:** one rule per repeated expression, layered as in the file above.
3. **Name them by convention** so the team could read `job:http_request_errors:ratio_rate5m` without asking.
4. **Test in CI:** `promtool check rules` and `promtool test rules` ran on every pull request.
5. **Switch the panels** to the recorded series and point the error ratio alert at the same series.
6. **Watch the rules themselves:** a panel for group duration and missed iterations.

The next Monday at 9:15 AM, Trading Overview loaded in about 1.2 seconds. Prometheus CPU at market open dropped from 95 percent to about 35 percent, and memory stayed under 14 GB. No restarts that month.

> 💡 **What changed**
> 
> The questions on the dashboard stayed exactly the same. Rohan simply moved the expensive work from 60 browsers refreshing every 10 seconds to one background job every 30 seconds.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: recording rules are for expensive or widely reused queries, not every query.
- Reality: a recorded series starts empty and only has data from the moment the rule loads.
- Reality: recorded values can be slightly older, up to one evaluation interval.
- Reality: rules that aggregate away labels usually reduce cardinality, not add to it.

**❌ Cons**

- Myth: every dashboard query should become a recording rule.
- Myth: a new rule instantly gives you months of history.
- Myth: recorded data is always identical to the live query at the same second.
- Myth: recording rules always blow up storage.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Recording without aggregating | As many new series as raw ones, more load | Aggregate with sum by to the labels you need |
| Dropping le from histogram rules | Percentiles impossible later | Keep le in the by clause |
| Random names like trading_rate | Nobody knows it is precomputed | Use level:metric:operations |
| Using a later rule before it is defined | One interval of lag or missing data | Order rules so inputs come first |
| Huge groups on a short interval | Missed iterations and gaps | Split groups and watch their duration |
| Skipping promtool | A typo stops the whole rule file loading | Check and test rules in CI |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a recording rule? | A scheduled PromQL expression saved as a new series for cheap reuse |
| When would you add one? | Slow dashboards, repeated expensive queries, long range graphs, alerts built on aggregates |
| Recording vs alerting rules? | record stores a series; alert fires to Alertmanager; same rule files |
| Explain level:metric:operations | Aggregation level, source metric without _total, applied operations |
| How are rules evaluated? | Groups in parallel on an interval, rules in a group in order |
| How do you test rules? | promtool check rules and promtool test rules with input series in CI |

#### A weak answer and a strong one

> Recording rules save query results so Grafana is faster.

> A recording rule evaluates a PromQL expression on the group interval and stores it as a new series named by level:metric:operations, like job:http_requests:rate5m. I use them for expensive aggregations that many panels and alerts share, keep le for histogram rules, and layer them so later rules read earlier ones. We test them with promtool in CI and watch rule group duration. On a trading dashboard this cut load time from 41 seconds to about one.

The strong answer covers what, when, how to name, how to test and a measurable result.

---

## 11. Try This Today

Free on a laptop with Docker, in about 30 minutes.

- **Write a rule:** create `rules.yml` recording `job:prometheus_http_requests:rate5m` as `sum by (job) (rate(prometheus_http_requests_total[5m]))`.
- **Wire it up:** write a small `prometheus.yml` that scrapes `localhost:9090` and lists `rules.yml` under `rule_files`.
- **Run Prometheus:** mount both files into the `prom/prometheus` image and open the Rules page in the UI.
- **Compare:** after five minutes, query the recorded series and the raw expression side by side on the Query page.
- **Test it:** run `promtool check rules rules.yml` inside the container with `docker exec`.

---

## 12. Key Takeaways

- Recording rules evaluate PromQL on a schedule and store the result as a new, cheaper series.
- Use them for slow dashboards, shared aggregations and long range graphs, not for every query.
- Name them level:metric:operations, aggregate away labels, and keep le for histograms.
- Groups run in parallel; rules within a group run in order, so you can layer them.
- Check and test rules with promtool, and watch rule group duration and missed iterations.
- Next up is **Grafana Architecture**, which shows how Grafana's server, data sources, dashboards and alerting fit together on top of the Prometheus data you just made fast.
