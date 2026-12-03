# Gauges

*Monitoring & Logging › Metrics & Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-gauges

Inaya worked as an SRE at a quick commerce startup in Hyderabad that promised groceries in 15 minutes. Every order went into a dispatch queue, and a worker matched it to the nearest free rider. A developer had added a metric called `dispatch_queue_orders` to watch that queue. It was declared as a **counter**, so it went up on every new order and never came down. On the Grafana board it was a line that rose forever, and the team had long since stopped looking at it.

One Saturday at 8:40 PM, the dinner rush hit and a rider app bug slowed down assignments. The real backlog climbed from about 200 orders to 14,000 in 26 minutes. Nobody was paged because no alert could tell a growing backlog from a busy evening. Support tickets were the first signal. By the time the queue drained, 1,900 orders were late and the company had handed out about ₹2.8 lakh in apology coupons. In the review the next Monday, Inaya wrote one line on the whiteboard: *a queue size is a gauge, not a counter*.

![Map of this topic. A black header node labelled Gauges points to a dashed box with six parts. Yellow: what a gauge is, a value that moves both ways. Yellow: reading gauges with avg_over_time and predict_linear. White: gauge or counter, picking the right type. White: Inaya's dinner rush, a backlog nobody saw. White: gauges in code, set, inc, dec and timestamps. Grey: interview questions, what they really ask.](../images/monitoring-logging-gauges/1796023542535-646771977.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Gauge Actually Is

> 💡 **In one line**
> 
> A gauge is a metric that holds a single current value which can go up or down at any time, like the fuel needle in a car, so each sample tells you how much of something exists right now.

In the last topic you met counters, which only count events and only go up. A gauge answers a different question. Not "how many things happened" but "how many things are there at this moment". Free memory, disk space left, items waiting in a queue, open database connections, pods that are ready, the temperature of a CPU. All of these rise and fall, so all of them are gauges.

Prometheus, OpenTelemetry, Datadog and CloudWatch all have the same idea, even if the names differ. In the Prometheus text format you can spot a gauge by its `# TYPE name gauge` line. This lesson uses Prometheus and its Python client because that is what most Indian product teams run, but the thinking carries over to any tool.

> A counter tells you how fast water is flowing. A gauge tells you how full the tank is.

---

## 2. Gauge or Counter: Picking the Right Type

Choosing the wrong type is the most common metrics bug, and it is exactly what hurt Inaya's team. Here is how the two compare.

|  | Counter | Gauge |
|---|---|---|
| What it measures | Events that happened since the process started | The current amount of something |
| Direction | Only up, resets to 0 on restart | Up and down freely |
| Typical examples | http_requests_total, orders_created_total | dispatch_queue_pending_orders, node_memory_MemAvailable_bytes |
| Raw value useful? | Rarely, the total since restart means little | Yes, the raw value is the answer |
| Usual PromQL | rate(), increase() | avg_over_time(), max_over_time(), deriv(), predict_linear() |
| Name suffix | _total | No suffix, but a unit like _bytes or _seconds |
| After a restart | Starts again at 0, rate() handles it | Starts at whatever the app sets |

When you are unsure, walk through this short decision.

![Decision diagram for choosing a metric type. A yellow question at the top asks: is it a current level, for example queue size, memory or users online? If yes, a black node says use a gauge with set, inc and dec. If no, it is events, a white question asks: do you need each event's size, such as latency or payload size? If yes, a white node says use a histogram with buckets and quantiles. If no, a white node says use a counter, then rate or increase.](../images/monitoring-logging-gauges/1796023545804-590730398.png)

*A level that can rise and fall is a gauge. Events start as a counter or a histogram.*

> **Note**
> 
> A timestamp is also a gauge. A metric like `backup_last_success_timestamp_seconds` only ever moves forward in practice, but it stores "when", not "how many", so you read it raw and compare it with `time()`.

---

## 3. How a Gauge Travels From Your App to a Graph

A gauge lives inside your process as one number. Nothing keeps a history on the app side. History only appears because Prometheus scrapes the value again and again.

![Flow of a gauge in two rows. First row: white node app code calls PENDING.set(212), then a yellow node value in memory holding only the latest number, then a white node /metrics endpoint with a TYPE gauge line. Second row: white node Prometheus scrape takes one sample every 15 seconds, then a yellow node PromQL with avg, max and predict_linear, then a black node alert or graph, for example backlog high for 5 minutes.](../images/monitoring-logging-gauges/1796023543668-550702415.png)

*The app only remembers the latest value. Prometheus builds the history one scrape at a time.*

- **Set:** the app writes the current value whenever it changes or on a timer.
- **Expose:** the client library prints it on `/metrics` in the text format.
- **Scrape:** Prometheus reads `/metrics` every scrape interval, often 15 seconds, and stores one sample with a timestamp.
- **Query:** PromQL turns those samples into graphs and alerts.

There is a catch hidden in this flow. If the queue jumps to 9,000 and falls back to 300 between two scrapes, Prometheus never sees the spike. A gauge is a series of snapshots, not a recording. For short bursts that matter, scrape more often, have the app track the peak since the last scrape, or count the events with a counter as well.

---

## 4. Creating Gauges in Code

This is a cut down version of the dispatch service after Inaya's fix. It uses the official `prometheus_client` library for Python. Install it with `pip install prometheus-client`.

```python
import random
import time

from prometheus_client import Gauge, start_http_server

PENDING = Gauge("dispatch_queue_pending_orders", "Orders waiting for a rider", ["city"])
IN_PROGRESS = Gauge("dispatch_assignments_in_progress", "Rider assignments being computed right now")
LAST_SUCCESS = Gauge("dispatch_last_success_timestamp_seconds", "Unix time of the last successful assignment")

backlog = {"hyderabad": 200, "pune": 80}


@IN_PROGRESS.track_inprogress()
def assign_rider():
    time.sleep(0.2)
    LAST_SUCCESS.set_to_current_time()


if __name__ == "__main__":
    start_http_server(8000)
    while True:
        for city in backlog:
            backlog[city] = max(0, backlog[city] + random.randint(-30, 40))
            PENDING.labels(city=city).set(backlog[city])
        assign_rider()
        time.sleep(5)
```

*dispatch_metrics.py: three gauges, each used in a different way. The random walk stands in for reading the real queue length from the broker.*

- **`set(value)`:** replaces the value. Best when you can read the true number from somewhere, like the broker's queue length.
- **`inc()` and `dec()`:** move the value by 1 or by an amount you pass. Good for things you track yourself, like open connections.
- **`track_inprogress()`:** a decorator or context manager that does `inc()` on entry and `dec()` on exit, even if the function raises an error.
- **`set_to_current_time()`:** stores the current Unix time. This is the standard "last success" pattern for jobs and workers.
- **`set_function(fn)`:** calls your function at scrape time, for example `PENDING_LOCAL.set_function(lambda: len(local_queue))`, so the value is never stale.

Run the script and read the endpoint. On a laptop with Python 3.12 the output looks like this; your numbers will differ.

```bash
python3 dispatch_metrics.py &
curl -s localhost:8000/metrics | grep dispatch_
```

```plaintext
# HELP dispatch_queue_pending_orders Orders waiting for a rider
# TYPE dispatch_queue_pending_orders gauge
dispatch_queue_pending_orders{city="hyderabad"} 212.0
dispatch_queue_pending_orders{city="pune"} 87.0
# HELP dispatch_assignments_in_progress Rider assignments being computed right now
# TYPE dispatch_assignments_in_progress gauge
dispatch_assignments_in_progress 0.0
# HELP dispatch_last_success_timestamp_seconds Unix time of the last successful assignment
# TYPE dispatch_last_success_timestamp_seconds gauge
dispatch_last_success_timestamp_seconds 1.764508201345e+09
```

Every value is a float, and the `city` label splits the queue into one series per city. Keep labels to small, fixed sets like city or queue name. A label like `order_id` would create a new series for every order and slowly eat Prometheus memory.

---

## 5. Reading Gauges With PromQL

Because a gauge already holds the answer, the simplest query is just its name. The useful part is summarising it over time and across instances.

```plaintext
dispatch_queue_pending_orders
sum by (city) (dispatch_queue_pending_orders)
max_over_time(dispatch_queue_pending_orders[10m])
avg_over_time(dispatch_queue_pending_orders[5m])
deriv(dispatch_queue_pending_orders[15m]) * 60
100 * node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes
predict_linear(node_filesystem_avail_bytes{mountpoint="/"}[6h], 4 * 3600)
time() - dispatch_last_success_timestamp_seconds
```

*Queries to paste into the Prometheus Graph tab or a Grafana panel, one per line.*

| Function | What it gives you | When to use it |
|---|---|---|
| Raw name | Latest value per series | Stat panels, quick checks |
| sum by (label) | Total across pods or nodes | Bytes, counts, connections. Not percentages |
| avg_over_time(x[5m]) | Smoothed value | Alerts that should not flap on one noisy sample |
| max_over_time(x[10m]) | Worst point in the window | Peaks on a slow dashboard |
| deriv(x[15m]) | Slope per second | Is the queue growing or draining, and how fast |
| predict_linear(x[6h], secs) | Value expected in secs seconds | Disk or quota running out soon |
| delta(x[1h]) | Change over the window | How much the value moved in an hour |

Here is what the Table view showed during a replay of the Saturday incident in a staging environment. `deriv(...) * 60` turns the per second slope into orders per minute.

```plaintext
deriv(dispatch_queue_pending_orders[15m]) * 60
{city="hyderabad", instance="dispatch-7c9f:8000", job="dispatch"}   531.6
{city="pune", instance="dispatch-7c9f:8000", job="dispatch"}          -2.4
```

Hyderabad was gaining about 530 orders a minute while Pune was slowly draining. That one number would have told the on call engineer what was wrong within minutes.

> **Note**
> 
> Never wrap a gauge in `rate()` or `increase()`. Those functions treat every drop as a counter reset and add the missing amount back, so a queue that goes 500, 300, 450 looks like it grew by far more than it did. For gauges use `delta()` or `deriv()`.

---

## 6. Alerting on Gauges

Gauges drive most capacity and saturation alerts. These three rules cover a backlog, a stuck worker and a disk that is filling up.

```yaml
groups:
  - name: dispatch
    rules:
      - alert: DispatchBacklogHigh
        expr: avg_over_time(dispatch_queue_pending_orders[5m]) > 2000
        for: 5m
        labels:
          severity: page
        annotations:
          summary: "Backlog in {{ $labels.city }} is {{ $value | humanize }} orders"
      - alert: DispatchStalled
        expr: time() - dispatch_last_success_timestamp_seconds > 300
        for: 2m
        labels:
          severity: page
        annotations:
          summary: "No rider assigned for over 5 minutes"
      - alert: RootDiskFullIn4Hours
        expr: predict_linear(node_filesystem_avail_bytes{mountpoint="/"}[6h], 4 * 3600) < 0
        for: 30m
        labels:
          severity: warning
        annotations:
          summary: "Root disk on {{ $labels.instance }} will fill within 4 hours"
```

*dispatch-rules.yml, loaded through rule_files in prometheus.yml.*

- **DispatchBacklogHigh:** averages five minutes of samples and then waits five more minutes with `for`, so a single busy scrape does not page anyone.
- **DispatchStalled:** uses the timestamp gauge. If no assignment has succeeded for 300 seconds, something is stuck, even if the queue looks small.
- **RootDiskFullIn4Hours:** fits a straight line through six hours of `node_filesystem_avail_bytes` from node_exporter and fires if that line crosses zero within four hours.

Check the file before you reload Prometheus. The output below is from `promtool`, which ships with every Prometheus release.

```bash
promtool check rules dispatch-rules.yml
```

```plaintext
Checking dispatch-rules.yml
  SUCCESS: 3 rules found
```

> 💡 **Why predict beats a threshold**
> 
> A static rule like disk above 90% fires too late on a fast filling disk and too early on a big, slow one. predict_linear asks the question you actually care about: when will this run out? It turns a gauge into a countdown.

---

## 7. Inaya's Dinner Rush, Replayed Properly

Two weeks after the incident, Inaya and the dispatch team shipped the fix in one sprint. Here is what they did.

1. **Fixed the type:** replaced the counter with `dispatch_queue_pending_orders`, a gauge set from the broker's real queue length every 5 seconds.
2. **Added a heartbeat:** `dispatch_last_success_timestamp_seconds` is updated after every successful assignment.
3. **Added the right panels:** a backlog graph per city, a stat panel of `deriv(...) * 60` in orders per minute, and `max_over_time` for the peak.
4. **Wrote the alerts:** the backlog and stalled rules above, routed to the on call rotation through Alertmanager.
5. **Tested them:** in staging they paused the rider service for 6 minutes and confirmed both alerts reached the on call phone.
6. **Kept the counter too:** renamed it `dispatch_orders_enqueued_total`, because the rate of new orders is still useful next to the backlog.

The next Saturday rush had a smaller glitch with the rider app. `DispatchBacklogHigh` fired at 8:52 PM when the Hyderabad backlog passed 2,000, the on call engineer rolled back the rider app release by 9:01 PM, and the queue was back under 300 by 9:10 PM. About 140 orders were a few minutes late. No coupons went out.

---

## 8. Common Myths

**✅ Pros**

- Reality: a gauge is a snapshot taken at each scrape, so short spikes between scrapes are invisible.
- Reality: a value that only grows can still be a gauge if it is a level or a timestamp, not a count of events.
- Reality: summing gauges is fine for bytes or connections but wrong for percentages and temperatures.
- Reality: predict_linear on a gauge often catches a problem hours before any threshold.

**❌ Cons**

- Myth: a gauge records every change the app makes.
- Myth: anything that only goes up must be a counter.
- Myth: you can always sum a gauge across servers.
- Myth: a fixed 90% threshold is good enough for disks and queues.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using a counter for a queue or pool size | The line only goes up and hides the real backlog | Use a gauge and set it from the true source |
| Wrapping a gauge in rate() | Drops look like resets and the result is nonsense | Use deriv() or delta() for gauges |
| Alerting on one raw sample | Alerts flap on every brief spike | Use avg_over_time plus a for clause |
| Tracking open connections with inc() but no dec() on errors | The gauge drifts upward forever | Use track_inprogress or a try and finally |
| Averaging per pod percentages with sum | You get values above 100% | Sum the raw bytes, then divide |
| Putting user or order IDs in labels | Millions of series and a slow Prometheus | Keep labels to small fixed sets |

---

## 10. Interview Questions on This Topic

Gauges come up whenever an interviewer tests whether you understand metric types, usually right after counters.

| Question | What a strong answer includes |
|---|---|
| What is a gauge and how is it different from a counter? | Current value that moves both ways versus a count of events that only grows and resets on restart |
| Why not use rate() on a gauge? | rate treats drops as counter resets; use deriv or delta |
| How would you alert before a disk fills? | predict_linear on node_filesystem_avail_bytes with a for clause |
| What can a gauge miss? | Spikes between scrapes; scrape faster, track peaks or add a counter |
| How do you detect a stuck batch job? | A last success timestamp gauge compared with time() |

#### A weak answer and a strong one

> A gauge is a metric that goes up and down, like CPU usage. A counter only goes up.

> A gauge stores the current amount of something, like queue length or free memory, and Prometheus samples it at each scrape, so I read it raw or with avg_over_time and max_over_time, and use deriv or predict_linear for trends, never rate. Counters count events and need rate. At my last job a queue size was wrongly exposed as a counter, so we missed a backlog; we switched it to a gauge with a five minute averaged alert and a last success timestamp for stuck workers.

The strong answer explains how a gauge is sampled, names the right functions, warns against rate and ends with a real example. That is what separates someone who has run monitoring from someone who has only read about it.

---

## 11. Try This Today

This takes about 30 minutes on a laptop with Python and Docker Desktop, and costs nothing.

- **Run the app:** save the Python script from section 4 as `dispatch_metrics.py`, install `prometheus-client` and run it, then `curl localhost:8000/metrics`.
- **Start Prometheus:** create the config below and run `docker run --rm -p 9090:9090 -v "$PWD/prometheus.yml:/etc/prometheus/prometheus.yml" prom/prometheus`. On Linux add `--add-host=host.docker.internal:host-gateway`.
- **Query it:** open `localhost:9090`, graph `dispatch_queue_pending_orders`, then try `max_over_time` and `deriv` from section 5.
- **Break it:** stop the script for two minutes and watch `time() - dispatch_last_success_timestamp_seconds` climb.

```yaml
global:
  scrape_interval: 15s
scrape_configs:
  - job_name: dispatch
    static_configs:
      - targets: ["host.docker.internal:8000"]
```

*prometheus.yml for the exercise.*

---

## 12. Key Takeaways

- A gauge holds the current amount of something and can move up and down; a counter counts events and only grows.
- Gauges are sampled at each scrape, so short spikes between scrapes are lost.
- Read gauges raw or with avg_over_time, max_over_time, deriv and predict_linear, never with rate or increase.
- A last success timestamp gauge is the simplest way to catch stuck jobs and workers.
- Alert on smoothed gauge values with a for clause, and predict when a resource runs out instead of waiting for 90%.
- Next up is **Histograms**, which shows how to capture the full spread of values like request latency, so you can answer questions such as how slow the slowest 1% of requests are.
