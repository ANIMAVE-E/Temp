# Application Metrics

*Monitoring & Logging › Monitoring in Kubernetes & Docker*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-application-metrics

Aadhya was a backend engineer at an insurance tech company in Chennai. Customers bought two wheeler and health policies through a mobile app, and every purchase went through `policy-api`, a Python service running as 6 pods on a managed Kubernetes cluster. After two recent lessons in monitoring, the team watched node disks, pod memory against limits and restarts. Every panel was green.

On a Sunday at 11:02 AM, the payment partner the company used started timing out on about 18% of calls. `policy-api` caught the timeout and returned HTTP 502 to the app. Nothing crashed. Pods stayed Running with zero restarts, CPU sat at 30% and memory at 55% of the limit. For 2 hours and 10 minutes nobody inside the company knew. The first signal was an angry customer post on social media at 1:12 PM. By then about 3,400 purchases had failed, roughly ₹41 lakh in premiums.

Every layer below the code was healthy. What failed was the thing customers cared about: buying a policy. Only the application itself knew how many purchases succeeded, failed or ran slow, and it was not telling anyone. This lesson fixes that.

![Map of this topic. A black header node reads Application Metrics and points to six parts in a dashed box, in two rows. First row: What to measure, rate, errors and duration. Labels and cardinality, small fixed value sets. Instrumenting code, the Python client library. Second row: Scraping in Kubernetes, Service and ServiceMonitor. Queries and alerts, error ratio and p99. Interview questions, RED and histograms.](../images/monitoring-logging-application-metrics/1796026385205-744380289.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Application Metrics Are

> 💡 **In one line**
> 
> Application metrics are numbers your own code records about the work it does, such as requests handled, errors returned, time taken and business events like purchases, exposed in a format Prometheus can scrape, so you can see whether the service is doing its job and not just whether its container is alive.

Node and pod metrics come for free from the kernel and the kubelet. Application metrics do not. A developer has to add a few lines with a client library, which is called **instrumentation**. In return you get signals no infrastructure tool can give: how many payments failed, which route is slow, how many OTPs went unanswered.

This is the top of the four layers from the Kubernetes monitoring lesson. It is also the layer closest to your users, which makes it the best place for alerts that wake people up.

---

## 2. What to Measure and How to Label It

For any service that handles requests, start with the **RED method**: Rate, Errors and Duration. Add a few business and dependency metrics on top.

| What | Metric type | Example name | Why it matters |
|---|---|---|---|
| Rate | Counter | `policy_requests_total` | Traffic, and a sudden drop is also a symptom |
| Errors | Counter with a status label | `policy_requests_total{status="502"}` | Share of requests that failed |
| Duration | Histogram | `policy_request_duration_seconds` | p50, p95 and p99 latency per route |
| Dependencies | Counter and histogram | `payment_partner_errors_total` | Shows which downstream call is failing |
| Business events | Counter | `policies_issued_total` | Revenue level signal that matches what users feel |
| In flight work | Gauge | `policy_requests_in_progress` | Queue build up before latency explodes |

#### Labels and cardinality

Labels let one metric split by route, status or partner. Each unique combination of label values becomes its own time series in Prometheus, and the count of those is called **cardinality**. Keep label values to a small, fixed set.

- **Good labels:** `route="/purchase"`, `status="502"`, `partner="primary"`, `method="POST"`. A handful of values each.
- **Bad labels:** user ID, policy number, phone number, full URL with query string, error message text. Each new value creates a new series, and Prometheus memory grows until it falls over.

> **Note**
> 
> If you need to find one specific customer's failed request, that belongs in logs or traces. Metrics answer "how many and how fast"; logs and traces answer "which one and why".

---

## 3. Instrumenting the Code

Prometheus has official client libraries for Go, Java, Python and Ruby, plus community ones for most other languages. OpenTelemetry SDKs are the other common route, and Prometheus can scrape them or, in Prometheus 3, receive OTLP metrics when that receiver is turned on. Aadhya used the Python client, `prometheus_client`. Here is a small runnable version of what went into `policy-api`, with the partner call simulated.

```python
import random
import time

from prometheus_client import Counter, Histogram, start_http_server

REQUESTS = Counter(
    "policy_requests_total",
    "Policy purchase requests handled",
    ["route", "status"],
)
LATENCY = Histogram(
    "policy_request_duration_seconds",
    "Time spent handling a policy request",
    ["route"],
    buckets=(0.05, 0.1, 0.25, 0.5, 1, 2.5, 5),
)
PARTNER_ERRORS = Counter(
    "payment_partner_errors_total",
    "Failed calls to the payment partner",
    ["partner", "reason"],
)


def call_partner():
    if random.random() < 0.05:
        raise TimeoutError("partner timeout")
    time.sleep(random.uniform(0.05, 0.3))


def handle_purchase():
    start = time.perf_counter()
    status = "200"
    try:
        call_partner()
    except TimeoutError:
        PARTNER_ERRORS.labels(partner="primary", reason="timeout").inc()
        status = "502"
    REQUESTS.labels(route="/purchase", status=status).inc()
    LATENCY.labels(route="/purchase").observe(time.perf_counter() - start)


if __name__ == "__main__":
    start_http_server(8000)
    while True:
        handle_purchase()
```

*app.py. Install with `pip install prometheus-client` and run with `python3 app.py`.*

- **Counter:** only goes up. Prometheus works out rates from it. The status label splits successes from failures.
- **Histogram:** counts each request into latency buckets. Choose buckets around your targets; here 0.5 s and 1 s matter most.
- **start_http_server(8000):** serves every metric in text format at `/metrics` on port 8000.

![Life of one application metric, in two rows. A request arrives, POST /purchase. The code runs and calls the payment partner. Instrumentation, highlighted yellow, adds one to the counter and observes the time in the histogram. Second row: The in memory totals are shown at /metrics. Finally, in black, the Prometheus scrape stores a sample.](../images/monitoring-logging-application-metrics/1796026386735-582480303.png)

*The app only keeps running totals. Prometheus turns them into history by scraping them on a schedule.*

```bash
curl -s localhost:8000/metrics | grep -E '^(policy_requests_total|policy_request_duration_seconds_(bucket|count))'
```

```plaintext
policy_requests_total{route="/purchase",status="200"} 1873.0
policy_requests_total{route="/purchase",status="502"} 97.0
policy_request_duration_seconds_bucket{route="/purchase",le="0.05"} 97.0
policy_request_duration_seconds_bucket{route="/purchase",le="0.1"} 468.0
policy_request_duration_seconds_bucket{route="/purchase",le="0.25"} 1594.0
policy_request_duration_seconds_bucket{route="/purchase",le="0.5"} 1970.0
policy_request_duration_seconds_bucket{route="/purchase",le="1.0"} 1970.0
policy_request_duration_seconds_bucket{route="/purchase",le="2.5"} 1970.0
policy_request_duration_seconds_bucket{route="/purchase",le="5.0"} 1970.0
policy_request_duration_seconds_bucket{route="/purchase",le="+Inf"} 1970.0
policy_request_duration_seconds_count{route="/purchase"} 1970.0
```

*From the simulation after a few minutes on a laptop; your numbers will differ. Buckets are cumulative, so each one includes the ones before it. The 97 fast entries are the simulated timeouts, which fail instantly.*

---

## 4. Scraping the App in Kubernetes

With kube-prometheus-stack, you do not edit Prometheus config by hand. You describe what to scrape with a **ServiceMonitor**, and the Prometheus Operator turns it into scrape config.

![How an app gets scraped in Kubernetes, in two rows. First row: the app container, highlighted yellow, serves /metrics on port 8000. A Service exposes a port named metrics. A ServiceMonitor selects that Service. Second row: the Prometheus Operator writes the scrape config. Prometheus, in black, scrapes every 30 seconds. Rules and alerts, highlighted yellow, compute the error ratio and p99.](../images/monitoring-logging-application-metrics/1796026385973-857770708.png)

*The ServiceMonitor is the link between your app and Prometheus. The Operator does the rest.*

```yaml
apiVersion: v1
kind: Service
metadata:
  name: policy-api
  namespace: policy
  labels:
    app: policy-api
spec:
  selector:
    app: policy-api
  ports:
    - name: http
      port: 80
      targetPort: 8080
    - name: metrics
      port: 8000
      targetPort: 8000
---
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: policy-api
  namespace: policy
  labels:
    release: monitoring
spec:
  selector:
    matchLabels:
      app: policy-api
  endpoints:
    - port: metrics
      path: /metrics
      interval: 30s
```

*policy-api-monitoring.yaml. `port: metrics` refers to the Service port name, not a number.*

- **Separate metrics port:** keeps `/metrics` off the public ingress, so customers cannot read your internal numbers.
- **release: monitoring:** matches the default ServiceMonitor selector of a kube-prometheus-stack release named `monitoring`. Without it, Prometheus silently ignores the ServiceMonitor.
- **Check it worked:** open **Status, Target health** in the Prometheus UI and look for `serviceMonitor/policy/policy-api/0` with all pods up.

If a Service is not a good fit, a **PodMonitor** selects pods directly with the same idea.

---

## 5. Querying Rate, Errors and Duration

```plaintext
sum by (route) (rate(policy_requests_total[5m]))

sum(rate(policy_requests_total{status=~"5.."}[5m]))
/
sum(rate(policy_requests_total[5m]))

histogram_quantile(0.99, sum by (le) (rate(policy_request_duration_seconds_bucket[5m])))
```

*PromQL. Requests per second per route, the share of 5xx responses, and p99 latency from the histogram buckets.*

Aadhya replayed the Sunday incident in a test cluster against a fake partner that waited 5 seconds and then timed out on 18% of calls. These are the three results from the Prometheus UI.

```plaintext
{route="/purchase"}   27.4
0.178
4.62
```

*About 27 requests per second, nearly 18% failing, and p99 at 4.6 seconds because timed out calls wait for the full timeout before failing.*

| Question | Query pattern | Watch out for |
|---|---|---|
| How busy is it? | `sum(rate(x_total[5m]))` | Always rate a counter, never graph the raw total |
| How many fail? | 5xx rate divided by total rate | Decide whether 4xx counts as your fault |
| How slow is it? | `histogram_quantile` on `_bucket` | Keep `le` in the `sum by` |
| Which dependency? | `rate(payment_partner_errors_total[5m])` | Label by partner, not by URL |

---

## 6. Alerts on What Users Feel

Alerts on application metrics are the most valuable pages you can send, because they fire when users are hurting, whatever the cause.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: policy-api-alerts
  namespace: policy
  labels:
    release: monitoring
spec:
  groups:
    - name: policy-api
      rules:
        - alert: PolicyErrorRateHigh
          expr: |
            sum(rate(policy_requests_total{status=~"5.."}[5m]))
            / sum(rate(policy_requests_total[5m])) > 0.02
          for: 5m
          labels:
            severity: critical
          annotations:
            summary: "More than 2% of policy requests are failing"
        - alert: PolicyLatencyHigh
          expr: |
            histogram_quantile(0.99, sum by (le) (rate(policy_request_duration_seconds_bucket[5m]))) > 1
          for: 10m
          labels:
            severity: warning
          annotations:
            summary: "p99 latency for policy requests is above 1 second"
        - alert: PaymentPartnerErrors
          expr: sum by (partner) (rate(payment_partner_errors_total[5m])) > 0.5
          for: 5m
          labels:
            severity: warning
          annotations:
            summary: "Payment partner {{ $labels.partner }} is failing more than 0.5 calls per second"
```

*policy-api-alerts.yaml.*

- **Ratios, not counts:** 2% of traffic is a problem at 3 AM and at peak alike. A fixed count of errors would be noise at peak and silent at night.
- **for: 5m:** waits five minutes so one bad scrape does not page anyone.
- **Dependency alert:** tells the on call engineer where to look first.

---

## 7. Aadhya's Incident, Replayed Properly

Six weeks later, on a Saturday evening, the payment partner slowed down again.

1. **7:41 PM:** partner timeouts begin. The 502 share starts climbing.
2. **7:46 PM:** `PolicyErrorRateHigh` fires at 11% and `PaymentPartnerErrors` fires for `partner="primary"`.
3. **7:49 PM:** the on call engineer opens the RED dashboard. Rate is normal, errors are all 502 on `/purchase`, p99 is 4.5 seconds. Pods and nodes are fine.
4. **7:52 PM:** a feature flag moves payments to the backup partner.
5. **7:57 PM:** the error ratio drops below 1% and the alert resolves on its own.
6. **Next day:** the team lowers the partner timeout from 5 seconds to 2 seconds, so failures fail fast and p99 stays sane.

> 💡 **What changed**
> 
> Infrastructure monitoring was already good. What changed was that the code now reported its own success and failure, so the alert fired on the symptom customers felt, in 5 minutes instead of 2 hours and 10 minutes.

About 140 purchases failed that evening instead of 3,400, and most of those customers retried successfully within minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: a service can be Running with zero restarts and still fail every fifth request. Only the app knows.
- Reality: a few lines with a client library give you RED metrics for every route.
- Reality: averages hide the slow tail. Use histograms and look at p95 and p99.
- Reality: user IDs as labels explode cardinality. Put per user detail in logs and traces.

**❌ Cons**

- Myth: if pods and nodes are healthy, the application is healthy.
- Myth: application metrics need a big observability project.
- Myth: average latency tells you how users experience the service.
- Myth: more labels always mean better metrics.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No metrics in the code at all | Failures that do not crash go unseen for hours | Add RED metrics to every service |
| User or order IDs as labels | Millions of series, Prometheus runs out of memory | Keep labels to small fixed sets |
| Graphing raw counter totals | A line that only goes up says nothing | Wrap counters in rate() |
| Using a gauge for request counts | Restarts and scrapes lose increments | Use a counter and rate() |
| ServiceMonitor without the release label | Prometheus never scrapes the app | Match the selector of your Prometheus |
| Alerting on error count | Noisy at peak, silent at night | Alert on the error ratio |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the RED method? | Rate, Errors, Duration per service, usually counters plus a histogram |
| Counter, gauge or histogram for latency? | Histogram, so you can compute percentiles across pods with histogram_quantile |
| What is high cardinality and why is it bad? | Too many label combinations, each a series; memory and query cost blow up |
| How does Prometheus find app pods in Kubernetes? | Service plus ServiceMonitor or a PodMonitor, picked up by the Prometheus Operator |
| What would you alert on for an API? | Error ratio and p99 latency over a window, plus key dependency errors |

#### A weak answer and a strong one

> We monitor CPU and memory of the pods, and if they look fine the app is fine.

> Every service exposes RED metrics through a client library: a request counter with route and status labels and a latency histogram. A ServiceMonitor gets them scraped. We alert on the 5xx ratio and p99, not on CPU. Once a partner outage failed 18% of purchases while pods were perfectly healthy; after adding these metrics the same kind of outage paged us in 5 minutes.

The strong answer shows the exact metric types, how they reach Prometheus, what gets alerted on, and why infrastructure metrics alone were not enough.

---

## 11. Try This Today

This takes about 20 minutes on a laptop and costs nothing.

- **Run the app:** save `app.py` from section 3, `pip install prometheus-client`, then `python3 app.py`.
- **Look at it:** open `http://localhost:8000/metrics` and find the counter, the buckets and the count.
- **Scrape it:** run Prometheus in Docker with a `prometheus.yml` that scrapes `host.docker.internal:8000`, or deploy the app to kind with the ServiceMonitor from section 4.
- **Break it:** change the failure rate from 0.05 to 0.2, restart, and watch the error ratio and p99 queries from section 5 move.

---

## 12. Key Takeaways

- Application metrics come from your own code and show whether the service is doing its job, not just whether it is alive.
- Start with RED: a request counter with route and status labels and a latency histogram.
- Keep labels to small fixed sets; per user detail belongs in logs and traces.
- In Kubernetes, a Service with a named metrics port and a ServiceMonitor get your app scraped.
- Alert on the error ratio and p99 latency, which match what users feel.
- Next up is **Container Logs**, which shows how to find out which request failed and why once a metric tells you something is wrong.
