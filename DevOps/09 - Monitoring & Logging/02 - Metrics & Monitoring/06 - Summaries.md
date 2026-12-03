# Summaries

*Monitoring & Logging › Metrics & Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-summaries

Aanya was an SRE at an online test prep company in Bengaluru that ran live mock exams for engineering entrance aspirants. On big Sunday mornings, around 40,000 students hit the `/exam/join` API in the same five minutes before 10 AM. The join service ran as 12 Go pods on Kubernetes, and each pod exposed a p99 latency metric. The team's SLO was simple: p99 join time under 1 second.

One Sunday, the dashboard panel said p99 was 0.73 s. Comfortable. Meanwhile 3,100 students were stuck on a spinning "Joining exam" screen, and the academic team had to extend the exam window by 20 minutes for everyone. Two of the 12 pods had landed on a node with a failing disk, and on those pods about 40% of joins took around 2.6 seconds. The panel was showing `avg()` of the twelve per pod p99 values. That number was not the fleet p99 and never had been. The metric was a **summary**, and summaries cannot be combined that way.

![Map of this topic. A black header node labelled Summaries points to a dashed box with six parts. Yellow: what a summary is, quantiles worked out in the app. Yellow: the averaging trap, why p99s cannot be combined. White: inside the series, quantile, _sum and _count. White: Aanya's exam morning, a p99 that looked fine. White: summary or histogram, how to choose. Grey: interview questions, what they really ask.](../images/monitoring-logging-summaries/1796023921011-432199515.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Summary Actually Is

> 💡 **In one line**
> 
> A summary is a metric type where the application itself calculates chosen quantiles, such as p50, p90 and p99, over a recent time window and exposes them as finished numbers alongside a running total count and sum.

In the last topic, a histogram sent raw bucket counts to Prometheus and the percentile was calculated at query time. A summary does the opposite. The client library inside your app watches every observation, runs a streaming algorithm, and publishes ready made answers like "p99 over the last 10 minutes is 0.348 s".

That sounds convenient, and for a single process it can be. The trouble starts the moment you run more than one copy of the service, which in Kubernetes is almost always. A finished percentile from one pod cannot be mathematically merged with a finished percentile from another pod.

> A histogram sends Prometheus the ingredients. A summary sends a cooked dish, and you cannot un-cook twelve dishes into one.

---

## 2. Inside the Series: quantile, _sum and _count

This is what Aanya's join service exposed. The output is from the Go client library on one pod; your numbers will differ.

```bash
curl -s http://10.42.3.17:8080/metrics | grep exam_join_duration_seconds
```

```plaintext
# HELP exam_join_duration_seconds Time to join a live exam
# TYPE exam_join_duration_seconds summary
exam_join_duration_seconds{route="/exam/join",quantile="0.5"} 0.142
exam_join_duration_seconds{route="/exam/join",quantile="0.9"} 0.231
exam_join_duration_seconds{route="/exam/join",quantile="0.99"} 0.348
exam_join_duration_seconds_sum{route="/exam/join"} 1873.4
exam_join_duration_seconds_count{route="/exam/join"} 11240
```

| Series | What it holds | Can you aggregate it? |
|---|---|---|
| name{quantile="0.99"} | p99 over the recent window, calculated in the app | No, only read or compare it |
| name_sum | Total seconds of all observations since start | Yes, it is a counter |
| name_count | Number of observations since start | Yes, it is a counter |

- **Objectives:** in the Go client you choose quantiles and their allowed error up front, for example `Objectives: map[float64]float64{0.5: 0.05, 0.9: 0.01, 0.99: 0.001}`. 0.99 with 0.001 means the reported value is somewhere between the true p98.9 and p99.1.
- **MaxAge:** the sliding window, 10 minutes by default in the Go client. Older observations drop out.
- **No observations:** when nothing happened in the window, the Go client reports `NaN` for each quantile.

---

## 3. How a Summary Works Inside the App

![Flow of a summary in two rows. First row: white node request finishes and calls Observe(0.31). Yellow node estimator, the quantile algorithm running inside the app. White node sliding window that keeps the last 10 minutes. Second row: white node /metrics with a quantile 0.99 line. White node scrape, where Prometheus stores the final number. Black node PromQL reads it but cannot combine it.](../images/monitoring-logging-summaries/1796023923756-257202387.png)

*All the percentile maths happens inside each pod. Prometheus only ever sees the final numbers.*

Two consequences follow from this design.

- **Quantiles are fixed:** if you configured p50, p90 and p99, you cannot ask for p95 next week. The data to calculate it was never sent.
- **Quantiles lag:** because they cover the last 10 minutes, a spike that ended 8 minutes ago still colours the current p99, and a brand new problem takes a while to show fully.

The `_sum` and `_count` parts behave like any counter, so you can still get an accurate average across every pod with `rate()`.

---

## 4. The Averaging Trap, With Real Numbers

Here is exactly what went wrong on Aanya's exam morning, using numbers from the incident review.

| Pods | Share of traffic | p99 per pod | What really happened |
|---|---|---|---|
| 10 healthy pods | About 83% | 0.35 s each | Joins were fast |
| 2 pods on the sick node | About 17% | 2.6 s each | About 40% of their joins took 2.6 s |
| avg() of the 12 p99 values |  | 0.73 s | Looked inside the SLO |
| True p99 for all joins |  | About 2.6 s | Roughly 7% of all joins were slow |

About 17% of traffic went to the sick pods, and 40% of that was slow, so close to 7% of all joins took around 2.6 s. Once more than 1% of requests are slow, the true p99 is the slow value. Averaging the per pod p99 numbers dragged it down to 0.73 s and hid the whole incident.

> 💡 **The one safe trick**
> 
> If every pod's p99 is at most M, then at most 1% of each pod's requests are slower than M, so at most 1% of all requests are. That means max() of per pod p99 values is a safe upper bound for the fleet p99. avg() is never safe.

So if you are stuck with summaries for now, these are the queries that tell the truth.

```plaintext
max by (route) (exam_join_duration_seconds{quantile="0.99"})
exam_join_duration_seconds{quantile="0.99"} > 1
sum by (route) (rate(exam_join_duration_seconds_sum[5m])) / sum by (route) (rate(exam_join_duration_seconds_count[5m]))
sum by (route) (rate(exam_join_duration_seconds_count[5m]))
```

*Worst pod p99, every pod above 1 s, fleet average latency, and requests per second.*

---

## 5. Alerting on Summaries

Aanya's first fix, deployed the same afternoon, replaced the averaged panel and alert with these two rules.

```yaml
groups:
  - name: exam-join
    rules:
      - alert: ExamJoinWorstPodSlow
        expr: max by (route) (exam_join_duration_seconds{quantile="0.99"}) > 1
        for: 5m
        labels:
          severity: page
      - alert: ExamJoinAverageSlow
        expr: |
          sum by (route) (rate(exam_join_duration_seconds_sum[5m]))
            /
          sum by (route) (rate(exam_join_duration_seconds_count[5m])) > 0.5
        for: 10m
        labels:
          severity: warning
```

*exam-join-rules.yml, loaded through rule_files in prometheus.yml.*

- **ExamJoinWorstPodSlow:** pages when the slowest pod's p99 stays above 1 s for 5 minutes. It can fire when the fleet p99 is still fine, but it never stays quiet when the fleet p99 is bad.
- **ExamJoinAverageSlow:** uses the aggregatable `_sum` and `_count` counters to catch a slowdown that hits every pod evenly.

Check the rules before reloading Prometheus. The output below is from `promtool`, which ships with every Prometheus release.

```bash
promtool check rules exam-join-rules.yml
```

```plaintext
Checking exam-join-rules.yml
  SUCCESS: 2 rules found
```

---

## 6. Summary or Histogram: How to Choose

|  | Summary | Histogram |
|---|---|---|
| Where quantiles are calculated | In the app, per instance | In Prometheus, at query time |
| Combine across pods | No, only max() as an upper bound | Yes, sum the buckets first |
| Choose a new quantile later | No, fixed in code | Yes, any quantile |
| Accuracy | Set by the allowed error per quantile | Set by bucket boundaries |
| Share of requests under 300 ms | Not possible | Exact if 0.3 is a boundary |
| Cost in the app | Higher, a streaming estimator per series | Low, a few counter increments |
| Series per label set | One per quantile plus sum and count | One per bucket plus sum and count |

![Decision diagram for choosing between a summary and a histogram. A yellow question at the top asks: do you need to combine across pods, as with any service that has replicas? If yes, a black node says use a histogram, sum the buckets then take the quantile. If no, only one instance, a white question asks: do you know the value range, for example 10 ms to 5 s? If yes, a white node says the histogram still wins, any quantile at any time. If no and you need an exact quantile, a white node says a summary is fine, with fixed quantiles that are local only.](../images/monitoring-logging-summaries/1796023926695-943965419.png)

*The Prometheus documentation gives the same rule: if you need to aggregate, use a histogram.*

In practice, summaries fit a narrow set of cases: a single long running process, such as one batch worker, where you need precise quantiles and do not know the range of values in advance. You will also meet them in older services and exporters, and in OpenTelemetry, which keeps a summary data type mainly for compatibility with existing Prometheus and StatsD data while its own instruments record histograms.

---

## 7. Seeing It Yourself in Python

There is a surprise waiting if you try summaries with the official Python client. Its `Summary` type tracks only the count and the sum. It does not calculate quantiles at all.

```python
import random
import time

from prometheus_client import Summary, start_http_server

JOIN = Summary("exam_join_duration_seconds", "Time to join a live exam", ["route"])

if __name__ == "__main__":
    start_http_server(8000)
    while True:
        with JOIN.labels(route="/exam/join").time():
            time.sleep(random.uniform(0.05, 0.4))
```

*join_summary.py: a minimal summary in Python.*

```bash
python3 join_summary.py &
curl -s localhost:8000/metrics | grep -E 'exam_join_duration_seconds_(count|sum)'
```

After about two minutes on a laptop with Python 3.12, the output looks like this; your numbers will differ.

```plaintext
exam_join_duration_seconds_count{route="/exam/join"} 533.0
exam_join_duration_seconds_sum{route="/exam/join"} 120.41
```

No quantile lines at all. You still get an honest average, 120.41 / 533, about 0.23 s, which is what the uniform 0.05 to 0.4 s sleep should give. For percentiles in Python, use a `Histogram`.

> **Note**
> 
> Client libraries differ. The Go and Java clients support summary quantiles; the Python client does not. Always check what your library really exposes with a quick `curl` of `/metrics` before building dashboards on it.

---

## 8. Aanya's Exam Morning, Fixed Properly

1. **Stopped the bleeding:** deleted the `avg()` panel and deployed the max based alert from section 5 the same day.
2. **Moved to a histogram:** in the next release the join service exposed `exam_join_duration_seconds` as a histogram with buckets at 0.1, 0.25, 0.5, 1, 2 and 5 seconds.
3. **Rebuilt the SLO panel:** fleet p99 from `histogram_quantile(0.99, sum by (le) (rate(...[5m])))`, plus the share of joins under 1 s from the `le="1"` bucket.
4. **Added a per pod view:** the same quantile with `sum by (le, pod)`, so a sick pod stands out at once.
5. **Tested it:** in staging they added 2 s of delay to two pods and confirmed the fleet p99 and the alert reacted within 5 minutes.

Three Sundays later, a node went bad again at 9:54 AM. The fleet p99 panel jumped to 2.4 s, the alert paged Aanya, and the two pods were drained to healthy nodes by 9:58 AM. About 600 students waited an extra few seconds. Nobody needed an extended exam window.

---

## 9. Common Myths and Mistakes

#### Myth vs reality

**✅ Pros**

- Reality: summary quantiles from different pods cannot be averaged or summed into a fleet quantile.
- Reality: summaries are accurate for one instance, within the error you configured.
- Reality: _sum and _count of a summary aggregate perfectly, so fleet averages still work.
- Reality: not every client library supports summary quantiles; Python does not.

**❌ Cons**

- Myth: avg() of per pod p99 is close enough to the real p99.
- Myth: summaries are always less accurate than histograms.
- Myth: nothing in a summary can be aggregated.
- Myth: every Prometheus client gives you quantiles in a summary.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| avg() of quantile="0.99" across pods | A healthy looking number hides slow pods | Use max() as an upper bound, or switch to a histogram |
| Using a summary for a replicated service | No true fleet percentile is possible | Use a histogram for anything with replicas |
| Expecting p95 when only p50, p90, p99 were set | The series simply does not exist | Pick quantiles carefully, or use a histogram |
| Forgetting the 10 minute window | Old spikes linger and new ones show late | Read quantiles alongside a rate based average |
| Assuming Python summaries have quantiles | Dashboards show nothing | Use a Histogram in Python |

---

## 10. Interview Questions on This Topic

Summaries usually come up as "summary versus histogram", which is one of the most common Prometheus interview questions.

| Question | What a strong answer includes |
|---|---|
| What is a Prometheus summary? | Client side quantiles over a sliding window, plus _sum and _count counters |
| Summary versus histogram? | Where quantiles are computed, aggregation, fixed versus any quantile, accuracy source |
| Can you average p99 across pods? | No; max is an upper bound; use histogram buckets for a true fleet p99 |
| What from a summary can you aggregate? | _sum and _count, for fleet average and request rate |
| When would you still pick a summary? | Single instance, precise quantiles, unknown value range |

#### A weak answer and a strong one

> A summary is like a histogram but it calculates the percentiles for you, so it is easier to use.

> A summary calculates fixed quantiles inside each process over a sliding window, so Prometheus only receives finished numbers like p99. Those cannot be combined across pods, so for any replicated service I use a histogram and run histogram_quantile over summed buckets. With summaries, the only safe fleet view is max() of the pod p99 values as an upper bound, plus the average from _sum and _count. I learned this when an averaged p99 showed 0.73 s while the real p99 during an exam rush was about 2.6 s.

The strong answer explains where the maths happens, why that blocks aggregation, gives the safe workaround and backs it with a real case.

---

## 11. Try This Today

About 20 minutes on any laptop with Python, completely free.

- **Run the summary:** save the script from section 7, install `prometheus-client`, run it and `curl localhost:8000/metrics`. Confirm there are no quantile lines.
- **Switch the type:** change `Summary` to `Histogram`, restart, and look at the new `_bucket` lines.
- **Do the maths by hand:** take four made up pods with p99 values of 0.3, 0.3, 0.3 and 3.0 seconds and equal traffic, where the slow pod has 10% slow requests. Work out the avg() of p99s and the real p99, and write one line on why they differ.

---

## 12. Key Takeaways

- A summary calculates fixed quantiles inside the app over a sliding window and exposes them with _sum and _count.
- Quantiles from different pods cannot be averaged or summed into a true fleet quantile.
- max() of per pod quantiles is a safe upper bound; _sum and _count still give an accurate fleet average.
- For anything with replicas, prefer histograms; summaries suit single instances that need precise quantiles.
- Always check what your client library exposes, because the Python client's Summary has no quantiles.
- Next up is **SLI**, which turns metrics like latency histograms and error counters into the service level indicators that SLOs and error budgets are built on.
