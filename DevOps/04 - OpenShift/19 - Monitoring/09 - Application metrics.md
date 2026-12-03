# Application metrics

*OpenShift › Monitoring*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-application-metrics

Rudra was the platform engineer for a food delivery startup in Hyderabad. The checkout API ran as 6 pods on an OpenShift cluster, and the monitoring dashboards looked beautiful: CPU at 22%, memory steady at 410 MiB per pod, zero restarts. On a Saturday night, between 8:40 PM and 9:05 PM, those same dashboards stayed green while 1,814 customers saw "payment failed" at checkout. Nobody noticed until angry tweets reached the founders.

The cause turned out to be simple. The payment gateway was timing out after 3 seconds, and the checkout pods returned a quick 502 each time. A pod that returns errors uses very little CPU, so every platform metric said all was well. The business estimated about ₹9 lakh in lost orders. In the review meeting the CTO asked one question: "How many checkouts failed per minute, and why?" Rudra had no metric that could answer it. This lesson is about building exactly that.

![Map of this topic. A black header node, Application metrics, points to six parts in a dashed box. What they are, numbers from your code. Scraping on OpenShift, with a ServiceMonitor. Four metric types, counter, gauge and histogram. Labels and cardinality, and Rudra's fix. Instrumenting code, Python and Spring Boot. Interview questions, what they really ask.](../images/openshift-application-metrics/1796023206729-523967535.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Application Metrics Are

> 💡 **In one line**
> 
> Application metrics are numbers your own code records and exposes on an HTTP endpoint, usually /metrics, such as requests handled, errors, latency and orders placed, which Prometheus in OpenShift scrapes and stores as time series.

The previous topics covered metrics that OpenShift collects for you: cluster, node and pod metrics. Those come from the kubelet, cAdvisor and node exporter, and they describe *resources*. Application metrics describe *behaviour*. Only the application knows that a request was a checkout, that it failed because the gateway timed out, or that it took 2.8 seconds.

The pattern is always the same. You add a client library, create a few metric objects, update them in your code, and the library serves them in the Prometheus text format. OpenShift's **user workload monitoring** stack then pulls that page on a schedule. Your app never pushes anything.

---

## 2. Why Pod Metrics Were Not Enough

| Question | Pod metrics can answer? | Application metrics can answer? |
|---|---|---|
| Is the pod using too much CPU or memory? | Yes | Not their job |
| How many checkout requests per second? | No | Yes, from a request counter |
| What share of requests return 5xx? | No | Yes, with a status label |
| How slow is the 95th percentile request? | No | Yes, from a latency histogram |
| Why did payments fail: timeout or bad response? | No | Yes, from a reason label |
| How many orders were placed in the last hour? | No | Yes, a business counter |

Rudra's incident sits squarely in the right column. The pods were healthy in every resource sense. The application was failing its users. You need both views, and the second one only exists if someone writes it into the code.

---

## 3. The Four Metric Types

Prometheus client libraries give you four types. Picking the right one matters, because each type can be queried in different ways.

| Type | What it does | Good for | Example name |
|---|---|---|---|
| Counter | Only goes up, resets to 0 when the process restarts | Requests, errors, orders, bytes sent | checkout_requests_total |
| Gauge | Goes up and down freely | In flight requests, queue length, cache size | checkout_in_flight_requests |
| Histogram | Counts observations into buckets, plus a sum and count | Latency and payload size, across many pods | checkout_request_duration_seconds |
| Summary | Calculates quantiles inside each process | Single instance apps where quantiles are needed | job_duration_seconds |

For latency on OpenShift, prefer **histograms**. A summary calculates the 95th percentile inside each pod, and you cannot correctly average percentiles from 6 pods. Histogram buckets can be added up across pods first and the percentile calculated afterwards with `histogram_quantile()`.

> **Note**
> 
> Naming convention: use snake_case, put the unit in the name in base units (seconds, bytes), and end counters with _total. Most client libraries add _total to counters for you.

---

## 4. Instrumenting the Code

#### A Python service with prometheus_client

Here is the checkout handler Rudra rewrote. It uses Flask for the API on port 8080 and the official `prometheus_client` library, which serves metrics on a separate port 9000.

```python
import time

import requests
from flask import Flask, jsonify, request
from prometheus_client import Counter, Gauge, Histogram, start_http_server

GATEWAY_URL = "http://payment-gateway.payments.svc:8080/charge"

app = Flask(__name__)

REQUESTS = Counter(
    "checkout_requests",
    "Checkout requests handled",
    ["route", "status"],
)
LATENCY = Histogram(
    "checkout_request_duration_seconds",
    "Time spent handling a checkout request",
    ["route"],
    buckets=[0.05, 0.1, 0.25, 0.5, 1, 2.5],
)
GATEWAY_FAILURES = Counter(
    "payment_gateway_failures",
    "Failed calls to the payment gateway",
    ["reason"],
)
IN_FLIGHT = Gauge("checkout_in_flight_requests", "Checkout requests running right now")


def charge(order):
    try:
        r = requests.post(GATEWAY_URL, json=order, timeout=3)
    except requests.Timeout:
        return False, "timeout"
    if r.status_code != 200:
        return False, f"http_{r.status_code}"
    return True, ""


@app.post("/checkout")
def checkout():
    start = time.perf_counter()
    IN_FLIGHT.inc()
    status = "200"
    try:
        ok, reason = charge(request.get_json())
        if not ok:
            GATEWAY_FAILURES.labels(reason=reason).inc()
            status = "502"
            return jsonify(error="payment failed"), 502
        return jsonify(result="ok"), 200
    finally:
        IN_FLIGHT.dec()
        REQUESTS.labels(route="/checkout", status=status).inc()
        LATENCY.labels(route="/checkout").observe(time.perf_counter() - start)


if __name__ == "__main__":
    start_http_server(9000)
    app.run(host="0.0.0.0", port=8080)
```

*Three metric types in about 50 lines. The finally block records every request, success or failure.*

Notice the label values are a small fixed set: two statuses and a handful of failure reasons. Now check what the endpoint serves from inside a running pod.

```bash
oc -n checkout exec deploy/checkout-api -- curl -s localhost:9000/metrics | grep -E 'checkout_requests_total|duration_seconds_bucket'
```

*Read the raw metrics page from one pod. This is exactly what Prometheus will scrape.*

From one of Rudra's pods during the incident, the output looked like this (your numbers will differ):

```plaintext
# HELP checkout_requests_total Checkout requests handled
# TYPE checkout_requests_total counter
checkout_requests_total{route="/checkout",status="200"} 41872.0
checkout_requests_total{route="/checkout",status="502"} 1814.0
checkout_request_duration_seconds_bucket{route="/checkout",le="0.05"} 30211.0
checkout_request_duration_seconds_bucket{route="/checkout",le="0.1"} 36940.0
checkout_request_duration_seconds_bucket{route="/checkout",le="0.25"} 40102.0
checkout_request_duration_seconds_bucket{route="/checkout",le="0.5"} 41210.0
checkout_request_duration_seconds_bucket{route="/checkout",le="1.0"} 41655.0
checkout_request_duration_seconds_bucket{route="/checkout",le="2.5"} 41790.0
checkout_request_duration_seconds_bucket{route="/checkout",le="+Inf"} 43686.0
```

Buckets are cumulative. The `+Inf` bucket equals the total count, 41,872 plus 1,814. The 1,896 requests above 2.5 seconds are almost all the 3 second gateway timeouts.

#### A Spring Boot service with Micrometer

Java teams rarely write this by hand. Add the `micrometer-registry-prometheus` dependency next to Spring Boot Actuator, and expose the endpoint in `application.yml`:

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,prometheus
  server:
    port: 9000
  metrics:
    tags:
      application: orders-api
```

*Actuator then serves metrics at /actuator/prometheus on port 9000, with HTTP request timings recorded automatically.*

Other languages have official or widely used libraries too: `client_golang` for Go, `prom-client` for Node.js, and `prometheus-net` for .NET. OpenTelemetry SDKs can also export in Prometheus format.

---

## 5. Letting OpenShift Scrape It

OpenShift ships two Prometheus stacks. The platform stack in `openshift-monitoring` watches the cluster itself. Your apps are scraped by the **user workload monitoring** stack in `openshift-user-workload-monitoring`, which a cluster admin turns on once:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: cluster-monitoring-config
  namespace: openshift-monitoring
data:
  config.yaml: |
    enableUserWorkload: true
```

*Apply with oc apply -f as a cluster admin. If the ConfigMap already exists, add the key instead of replacing other settings.*

```bash
oc -n openshift-user-workload-monitoring get pods
```

```plaintext
NAME                                   READY   STATUS    RESTARTS   AGE
prometheus-operator-6c9f8d7b54-q7kzl   2/2     Running   0          3m12s
prometheus-user-workload-0             6/6     Running   0          2m58s
prometheus-user-workload-1             6/6     Running   0          2m58s
thanos-ruler-user-workload-0           4/4     Running   0          2m51s
thanos-ruler-user-workload-1           4/4     Running   0          2m51s
```

That output is from an OpenShift 4.x cluster a few minutes after enabling; container counts can vary by version. Next, the app team needs a Service with a *named* metrics port and a **ServiceMonitor** that points at it:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: checkout-api
  namespace: checkout
  labels:
    app: checkout-api
spec:
  selector:
    app: checkout-api
  ports:
    - name: http
      port: 8080
      targetPort: 8080
    - name: metrics
      port: 9000
      targetPort: 9000
---
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: checkout-api
  namespace: checkout
spec:
  selector:
    matchLabels:
      app: checkout-api
  endpoints:
    - port: metrics
      path: /metrics
      interval: 30s
      scheme: http
```

*The ServiceMonitor selects Services by label, and port: metrics refers to the Service port name, not the number.*

![How OpenShift scrapes an app, top to bottom. The ServiceMonitor in namespace checkout, in yellow, is read by the Prometheus Operator, which writes the scrape config. The prometheus-user-workload pods, in yellow, scrape every 30 seconds. They use the Service port named metrics, which lists the pod endpoints, and call GET /metrics on port 9000 of each checkout-api pod. Separately, Prometheus feeds the Thanos Querier, which joins platform and user data and serves the web console under Observe, then Metrics, shown in black.](../images/openshift-application-metrics/1796023207689-697119498.png)

*You never edit a Prometheus config file. You create a ServiceMonitor and the operator does the rest.*

Developers need permission to create ServiceMonitors. A project admin can grant it with `oc policy add-role-to-user monitoring-edit rudra -n checkout`. For pods without a Service, a **PodMonitor** works the same way but selects pods directly.

Prometheus adds `namespace`, `pod`, `service`, `job` and `instance` labels to every scraped series, so never add pod names as labels in your own code. Within a minute or two, the metric is queryable in the console under **Observe**, then **Metrics**, and the scrape target shows as up under **Observe**, then **Targets** in the Administrator view.

![Life of one measurement in two rows. Top row: a request arrives, POST /checkout. The counter goes up, held in app memory, in yellow. Prometheus scrapes and pulls the text page. Bottom row: the time series is stored as a value plus timestamp, in yellow, and finally it is queried and graphed as a rate over 5 minutes, in black.](../images/openshift-application-metrics/1796023208440-476084745.png)

*The app only keeps the current number. Prometheus keeps the history.*

---

## 6. Labels and Cardinality

Every unique combination of metric name and label values is a separate time series. `checkout_requests_total` with 1 route and 2 statuses, across 6 pods, is 12 series. That is nothing.

Now imagine a junior developer adds `user_id` as a label to track failures per customer. With 2 lakh customers a day, that one metric becomes over a million series. Prometheus memory climbs, queries slow down, and the user workload stack can be throttled or crash. This is called a **cardinality explosion**, and it is the most common way teams break monitoring.

> 💡 **Rule of thumb**
> 
> Labels are for values you want to group or filter by, with a small and known set of possible values: status code, route template, failure reason, region. Anything unbounded, like user IDs, order IDs, emails or full URLs with IDs in them, belongs in logs or traces, not in metric labels.

Admins can protect the cluster by setting limits in the `user-workload-monitoring-config` ConfigMap, such as `enforcedSampleLimit`, which makes Prometheus reject a scrape that returns too many samples.

---

## 7. Rudra's Checkout, Fixed Properly

Two weeks after the incident, here is what Rudra had shipped:

1. **Instrument:** added the request counter, latency histogram, gateway failure counter and in flight gauge to the checkout service.
2. **Expose:** served them on port 9000 and added a named `metrics` port to the Service.
3. **Scrape:** created the ServiceMonitor with a 30 second interval and confirmed all 6 targets were up.
4. **Check the numbers:** ran `sum by (status) (rate(checkout_requests_total[5m]))` in Observe, then Metrics, to see requests per second split by status.
5. **Watch the reason:** graphed `payment_gateway_failures_total` by reason, which made the timeout pattern obvious.
6. **Prepare alerts:** listed the queries that should page someone, ready for alert rules.

A week later the gateway had another bad evening. This time the graph showed the 502 rate jumping from 0.1 to 7 per second at 9:12 PM, with every failure labelled `timeout`. The team switched checkout to the backup gateway in 6 minutes, and the founders heard about it from Rudra, not from Twitter.

---

## 8. Common Myths

**✅ Pros**

- Reality: pod CPU and memory only show resources; user facing failures need metrics from the code.
- Reality: a few well chosen metrics added in an afternoon answer most production questions.
- Reality: Prometheus pulls from your app, so the app does not need to know where Prometheus lives.
- Reality: OpenShift includes Prometheus for user workloads; an admin only needs to switch it on.

**❌ Cons**

- Myth: if the pods are healthy, the application is healthy.
- Myth: instrumenting an app is a big project that needs a separate team.
- Myth: the app must push its metrics to a monitoring server.
- Myth: you have to install your own Prometheus to monitor apps on OpenShift.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting user IDs or order IDs in labels | Millions of series, Prometheus slows or crashes | Keep labels bounded; put IDs in logs |
| Using a gauge to count requests | Restarts and scrapes lose increments | Use a counter and query it with rate() |
| Using summaries for latency across pods | Percentiles from 6 pods cannot be averaged | Use a histogram and histogram_quantile() |
| ServiceMonitor port set to 9000 | No target appears, because port means the port name | Name the Service port and reference the name |
| Raw URLs as the route label | /orders/123 and /orders/124 become separate series | Use the route template like /orders/{id} |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you get custom app metrics into OpenShift monitoring? | Enable user workload monitoring, expose /metrics, Service with named port, ServiceMonitor or PodMonitor |
| Counter vs gauge? | Counter only increases and is used with rate(); gauge moves both ways for current values |
| Histogram or summary for latency? | Histogram, because buckets aggregate across pods; summaries do not |
| What is cardinality and why does it matter? | Each label combination is a series; unbounded labels explode memory |
| Why might a ServiceMonitor show no targets? | Label selector mismatch, wrong port name, missing role, namespace excluded |

#### A weak answer and a strong one

> We monitor CPU and memory of the pods, and if they look fine the app is fine.

> Pod metrics tell me about resources, not users. I instrument the code with RED metrics: a request counter with a status label, an error reason counter and a latency histogram. On OpenShift I expose them on a named port and add a ServiceMonitor so user workload monitoring scrapes them. In my last team a gateway timeout hid behind green CPU graphs until we added exactly these metrics.

The strong answer separates resource metrics from application metrics, names the OpenShift objects involved and closes with a real story.

---

## 11. Try This Today

Instrument a tiny app and read its metrics in about 30 minutes, free:

- **Run locally:** save the Python example, run `pip install flask requests prometheus-client` and start it. Send a few requests with `curl -X POST localhost:8080/checkout -H 'Content-Type: application/json' -d '{}'`.
- **Read the page:** open `localhost:9000/metrics` and find your counter and histogram buckets. Check that +Inf equals the total count.
- **Go further on OpenShift:** install OpenShift Local with a free Red Hat developer account, run `crc config set enable-cluster-monitoring true` before `crc start`, enable user workload monitoring, deploy the app and add the ServiceMonitor.
- **Break it on purpose:** add a label with a random value per request, scrape for a few minutes and watch the series count grow. Then remove it.

---

## 12. Key Takeaways

- Application metrics come from your code and describe behaviour: requests, errors, latency and business events.
- Use counters for things that happen, gauges for current values and histograms for latency.
- On OpenShift, enable user workload monitoring, expose /metrics on a named Service port and create a ServiceMonitor.
- Keep labels bounded; IDs and raw URLs belong in logs, not metrics.
- Green pod dashboards can hide a failing application, as Rudra learned the hard way.
- Next up is **PromQL**, which teaches the query language that turns these raw counters into rates, error ratios and percentiles.
