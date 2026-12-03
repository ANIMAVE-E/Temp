# Metrics

*OpenShift › Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-metrics

Dhruv was a backend developer who had just moved into the DevOps team at a logistics company in Chennai. The order API ran on OpenShift with 6 pods in the `shipping` namespace. On the first day of the Diwali sale, checkout felt slow and the business head asked two simple questions on a call: how many orders per minute are we taking, and how slow is checkout for most customers right now?

Dhruv had only logs. The team grepped through 18 GB of JSON logs from all six pods, and the first rough answer came back 25 minutes later, by which time the peak had passed. Two weeks later Dhruv added metrics to the app, but put a `user_id` label on the checkout timer. With 1.8 million customers, the user workload Prometheus went from about 2 GiB of memory to over 11 GiB and was OOMKilled during the next sale. Metrics were clearly the answer. Dhruv just needed to understand them properly.

![Map of this topic. A black header node says Metrics and points to six parts. What a metric is, name, labels, value and time. Labels and cardinality, how series multiply. The four types, counter, gauge, histogram and summary. Into OpenShift, ServiceMonitor and scraping. Exposing metrics, a /metrics endpoint. Interview questions, what they really ask.](../images/openshift-metrics/1796023542350-200900328.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Metric Really Is

> 💡 **In one line**
> 
> A metric is a number measured over time and identified by a name and a set of labels, such as orders_total{channel="app"}, which Prometheus scrapes at regular intervals and stores as a time series of timestamped values.

Logs tell you *what happened* to one request. Metrics tell you *how much and how often* across all requests. A log line says order 88412 took 1.9 seconds. A metric says 812 orders per minute, and 95% of checkouts finished under 0.5 seconds. Metrics are small and cheap to keep: one number every 30 seconds, no matter whether you served ten requests or ten lakh.

- **Metric name:** what is measured, such as `orders_total`.
- **Labels:** key value pairs that split it, such as `channel="app"` or `namespace="shipping"`.
- **Sample:** one value at one timestamp.
- **Time series:** all samples for one exact combination of name and labels.

> Logs answer what happened to this request. Metrics answer how the system is doing.

---

## 2. The Four Metric Types

Prometheus clients offer four types. Picking the right one decides which questions you can answer later.

| Type | Behaviour | Example | How you usually query it |
|---|---|---|---|
| Counter | Only goes up; resets to 0 on restart | orders_total, http_requests_total | rate() or increase() over a window |
| Gauge | Goes up and down | dispatch_queue_length, memory in bytes | Use the value directly, or avg and max |
| Histogram | Counts observations into buckets, plus sum and count | checkout_duration_seconds | histogram_quantile() for p95, p99 |
| Summary | Client calculates quantiles itself | rpc_duration_seconds with quantile labels | Read quantiles; cannot be averaged across pods |

![Decision tree for picking a metric type, top to bottom. First yellow question: does it only go up, until a restart? If yes, use a counter, for example orders_total, shown in black. If no, a second yellow question: do you need a spread, like p95 latency? If no, use a gauge such as dispatch_queue_length. If yes, use a histogram such as checkout_duration_seconds.](../images/openshift-metrics/1796023544857-588668394.png)

*Two questions pick the right type for almost every metric you will write.*

Prefer histograms over summaries on OpenShift. You run several pods, and histogram buckets from all pods can be added together before calculating a percentile. Quantiles from a summary cannot be combined correctly.

---

## 3. Exposing Metrics From an App

An app exposes metrics as plain text on an HTTP endpoint, usually `/metrics`. Here is a small version of Dhruv's order API using the official `prometheus_client` Python library.

```python
import random
import time

from prometheus_client import Counter, Gauge, Histogram, start_http_server

ORDERS = Counter("orders", "Orders created since the process started", ["channel"])
CHECKOUT = Histogram(
    "checkout_duration_seconds",
    "Time taken to complete checkout",
    ["route"],
    buckets=[0.1, 0.25, 0.5, 1, 2.5, 5],
)
QUEUE = Gauge("dispatch_queue_length", "Orders waiting for a delivery partner")


def handle_checkout(channel):
    with CHECKOUT.labels(route="/checkout").time():
        time.sleep(random.uniform(0.05, 0.8))
    ORDERS.labels(channel=channel).inc()


if __name__ == "__main__":
    start_http_server(8000)
    while True:
        handle_checkout(random.choice(["app", "web"]))
        QUEUE.set(random.randint(0, 40))
```

*order_api.py: a counter, a histogram and a gauge, served on port 8000.*

```bash
pip install prometheus-client
python3 order_api.py &
curl -s localhost:8000/metrics | grep -E 'orders_total|checkout_duration_seconds_(bucket|count|sum)|dispatch_queue_length'
```

*Run it locally and read the endpoint.*

After about seven minutes the output looks like this. The library adds `_total` to counter names by itself. Your numbers will differ.

```plaintext
# HELP orders_total Orders created since the process started
# TYPE orders_total counter
orders_total{channel="app"} 412.0
orders_total{channel="web"} 389.0
checkout_duration_seconds_bucket{le="0.1",route="/checkout"} 53.0
checkout_duration_seconds_bucket{le="0.25",route="/checkout"} 214.0
checkout_duration_seconds_bucket{le="0.5",route="/checkout"} 481.0
checkout_duration_seconds_bucket{le="1.0",route="/checkout"} 801.0
checkout_duration_seconds_bucket{le="2.5",route="/checkout"} 801.0
checkout_duration_seconds_bucket{le="5.0",route="/checkout"} 801.0
checkout_duration_seconds_bucket{le="+Inf",route="/checkout"} 801.0
checkout_duration_seconds_count{route="/checkout"} 801.0
checkout_duration_seconds_sum{route="/checkout"} 340.6
# HELP dispatch_queue_length Orders waiting for a delivery partner
# TYPE dispatch_queue_length gauge
dispatch_queue_length 17.0
```

- **Buckets are cumulative:** `le="0.5"` counts every checkout that took 0.5 seconds or less, so 481 of 801 checkouts were under half a second.
- **_count and _sum:** total observations and total seconds. Divide them and you get the average, 0.43 seconds here.
- **Naming:** snake_case, base units such as `_seconds` and `_bytes`, and `_total` on counters.

---

## 4. Labels and Cardinality

Every unique combination of label values is a separate time series, and Prometheus keeps every active series in memory. This is called **cardinality**, and it is what took down Dhruv's Prometheus.

| Labels on checkout_duration_seconds | Distinct values | Series per pod |
|---|---|---|
| route | 4 routes | 4 x 9 = 36 |
| route, method, status | 4 x 2 x 5 | 40 x 9 = 360 |
| route, user_id | 4 x 1,800,000 | About 65 million |

The 9 comes from the 7 buckets plus `_sum` and `_count`. Bounded labels like route, method and status code are safe. Unbounded values like user ID, order ID, email or full URL belong in logs or traces, never in labels.

> **Note**
> 
> A useful rule: if you cannot list every possible value of a label on one sheet of paper, it should not be a label.

---

## 5. Getting Metrics Into OpenShift

OpenShift already collects platform metrics from nodes, pods and operators. For your own app, a cluster admin enables user workload monitoring once by setting `enableUserWorkload: true` in the `cluster-monitoring-config` ConfigMap. Then each team tells Prometheus what to scrape with a `ServiceMonitor`.

![Pipeline in two rows. Top row: the app pod serves /metrics on port 8000. A ServiceMonitor, highlighted yellow, says what to scrape. Prometheus, here the user workload Prometheus, scrapes every 30 seconds. Second row: the data becomes time series, one per label set, highlighted yellow. Thanos Querier provides one query endpoint. The console and Grafana, in black, show graphs and alerts.](../images/openshift-metrics/1796023543678-765221990.png)

*From a number in your code to a graph in the console.*

```yaml
apiVersion: v1
kind: Service
metadata:
  name: order-api
  namespace: shipping
  labels:
    app: order-api
spec:
  selector:
    app: order-api
  ports:
    - name: metrics
      port: 8000
      targetPort: 8000
---
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: order-api
  namespace: shipping
spec:
  selector:
    matchLabels:
      app: order-api
  endpoints:
    - port: metrics
      path: /metrics
      interval: 30s
```

*order-api-monitoring.yaml: the ServiceMonitor finds the Service by label and scrapes its port named metrics.*

```bash
oc apply -f order-api-monitoring.yaml
oc -n openshift-user-workload-monitoring get pods -l app.kubernetes.io/name=prometheus
```

*Apply it, then confirm the user workload Prometheus is running.*

```plaintext
service/order-api created
servicemonitor.monitoring.coreos.com/order-api created
NAME                       READY   STATUS    RESTARTS   AGE
prometheus-user-workload-0   6/6     Running   0          19d
prometheus-user-workload-1   6/6     Running   0          19d
```

Output from an OpenShift 4.16 lab cluster; ages will differ. Within a minute, the target shows up in the console under Observe, Targets.

Every scrape also creates a free metric called `up` for each target. It is 1 when the last scrape worked and 0 when it failed. If your app metrics vanish from graphs, check `up{namespace="shipping"}` first. A 0 usually means a wrong port name, a wrong label selector on the ServiceMonitor, or a NetworkPolicy that blocks Prometheus from reaching the pod.

The scrape interval is a trade off. Every 30 seconds is a sensible default for most apps. Every 5 seconds gives smoother graphs but six times the samples to store, and a spike shorter than the interval can still slip between two scrapes, which is one more reason to count events with counters instead of sampling them with gauges.

---

## 6. Reading Metrics

#### In the web console

Open Observe, Metrics, type `sum(rate(orders_total{namespace="shipping"}[5m])) * 60` and press Run queries. That is orders per minute across all pods. PromQL gets its own topic later in this module.

#### Quick resource numbers

```bash
oc adm top pods -n shipping
```

*Uses the Kubernetes resource metrics API, so it shows only CPU and memory.*

```plaintext
NAME                         CPU(cores)   MEMORY(bytes)
order-api-7c9d5b8f6d-2kq8p   212m         318Mi
order-api-7c9d5b8f6d-9xw4t   198m         305Mi
order-api-7c9d5b8f6d-hb7mz   205m         311Mi
```

#### From a script, through the API

```bash
TOKEN=$(oc whoami -t)
HOST=$(oc -n openshift-monitoring get route thanos-querier -o jsonpath='{.spec.host}')
curl -s -k -H "Authorization: Bearer $TOKEN" "https://$HOST/api/v1/query" --data-urlencode 'query=sum(rate(orders_total{namespace="shipping"}[5m])) * 60'
```

*Query Thanos Querier with your own login token. Your user needs permission to view metrics for the namespace.*

```plaintext
{"status":"success","data":{"resultType":"vector","result":[{"metric":{},"value":[1796112000.123,"812.4"]}]}}
```

The value is a pair: a Unix timestamp and the result as a string. 812.4 orders per minute, answered in under a second instead of 25 minutes of grep.

> 💡 **Why rate and not the raw counter**
> 
> A counter only tells you how many orders since the pod started. The rate over five minutes turns it into a speed, and it also handles the counter dropping to zero when a pod restarts.

---

## 7. Dhruv's Sale Day, Done Properly

1. **Pick the questions first:** orders per minute, checkout p95, dispatch queue length.
2. **Pick types:** a counter for orders, a histogram for checkout time, a gauge for the queue.
3. **Keep labels bounded:** route, method and status only. Remove `user_id`.
4. **Expose and scrape:** serve `/metrics` and add a ServiceMonitor with a 30s interval.
5. **Check the cost:** run `count({namespace="shipping"})` in Observe, Metrics to see total series.
6. **Build the view:** put the three numbers on a dashboard before the sale starts.

After the fix, the shipping namespace produced about 4,200 series instead of millions, and the user workload Prometheus settled back near 2 GiB.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| User ID or order ID as a label | Millions of series, Prometheus runs out of memory | Keep IDs in logs and traces |
| Graphing a raw counter | A line that only climbs tells you nothing | Use rate() or increase() |
| Using a gauge for request counts | Counts between scrapes are lost | Use a counter and let rate() do the maths |
| Averaging latency | One slow user group hides inside a good average | Use a histogram and look at p95 and p99 |
| Milliseconds in one metric, seconds in another | Wrong maths when combining | Always use base units: seconds and bytes |
| Summaries on many pods | Quantiles cannot be added across pods | Use histograms |

---

## 9. Common Myths

**✅ Pros**

- Reality: logs and metrics answer different questions, and you need both.
- Reality: more labels can mean less monitoring when Prometheus runs out of memory.
- Reality: platform metrics come built in; app metrics need your code and a ServiceMonitor.
- Reality: an average hides the slow tail that customers actually feel.

**❌ Cons**

- Myth: with good logs you do not need metrics.
- Myth: more labels always give better insight.
- Myth: OpenShift automatically knows your business numbers.
- Myth: average latency tells you how users feel.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Counter vs gauge? | Counter only rises and resets on restart; gauge goes both ways; rate() on counters |
| Histogram vs summary? | Histogram buckets aggregate across pods; summary quantiles do not |
| What is cardinality? | Number of unique label combinations; unbounded labels explode memory |
| How does OpenShift scrape app metrics? | User workload monitoring, a Service with a named port, a ServiceMonitor |
| Metrics vs logs? | Metrics are cheap aggregates over time; logs are detailed per event |

#### A weak answer and a strong one

> Metrics are numbers about the system like CPU and memory that we see in Grafana.

> A metric is a named, labelled number sampled over time, so each label set is its own time series. I use counters for things that only increase and query them with rate, gauges for current values, and histograms for latency so I can get p95 across all pods. I keep labels bounded, because a user ID label once took our Prometheus from 2 GiB to OOMKilled. On OpenShift I expose /metrics and add a ServiceMonitor.

The strong answer covers types, cardinality and the OpenShift wiring, and backs it with a real failure.

---

## 11. Try This Today

Everything here runs free on your laptop in about 20 minutes.

1. Save the Python app from section 3 as `order_api.py`, install `prometheus-client` and run it.
2. Run `curl -s localhost:8000/metrics` a few times and watch the counter and buckets grow.
3. Work out the average checkout time from `_sum` divided by `_count`.
4. Add a `status` label with two values to the histogram and count how many new series appear.
5. If you have the OpenShift Developer Sandbox or OpenShift Local with monitoring on, deploy the app with the Service and ServiceMonitor and find it under Observe, Targets.

---

## 12. Key Takeaways

At the next sale Dhruv answered the business head in seconds: 812 orders per minute, and 95% of checkouts under half a second. The answer came from three well chosen metrics, not 18 GB of logs.

- A metric is a name plus labels, sampled over time; each label set is one time series.
- Counters rise, gauges move both ways, histograms record spreads; prefer histograms to summaries.
- Cardinality is the real cost of metrics; never put IDs or emails in labels.
- On OpenShift, expose /metrics and add a ServiceMonitor once user workload monitoring is on.
- Query counters with rate() and read results in Observe, Metrics or through Thanos Querier.
- Next up is **Cluster metrics**, which shows the built in metrics OpenShift collects about nodes, pods and the control plane, and which ones to watch first.
