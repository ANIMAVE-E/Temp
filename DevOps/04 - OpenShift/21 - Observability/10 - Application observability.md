# Application observability

*OpenShift › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-application-observability

Aadhya was the SRE at a bus ticketing platform in Chennai. The booking flow ran as 9 microservices in a project called `booking-prod` on OpenShift. Every Friday evening, when people booked weekend trips home, the booking page slowed down. The 95th percentile response time went from 600 milliseconds to about 4 seconds, and roughly 2,800 people gave up on a booking each Friday. At an average ticket of ₹500, that was about ₹14 lakh a week walking away.

The cluster dashboards showed CPU and memory for every pod, and everything looked fine. The logs were plain text, different in each service, with no way to tell which lines belonged to the same booking. Three teams spent two weeks blaming each other. Each Friday incident took three engineers about six hours of `oc logs` and `grep`, and still ended with "it went away on its own". The cluster was well monitored. The application was not observable.

![Map of this topic. A black header node says Application observability and points to six parts. What it means, questions your app answers. Traces, auto instrumentation. Metrics, RED for every service. Alert to root cause, one connected path. Logs, JSON with trace_id. And interview questions, what they really ask.](../images/openshift-application-observability/1796032882232-644476865.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Application Observability Means

> 💡 **In one line**
> 
> Application observability is the ability to answer new questions about how your own app behaves in production, using the metrics, logs and traces it emits, joined together by shared labels and trace IDs.

Monitoring tells you *that* something is wrong. Observability lets you find out *why*, including for problems nobody predicted. The difference is mostly in what the application itself emits. A pod's CPU graph cannot tell you that one booking made 40 database calls. The application can, if it is built to.

On OpenShift you get a lot for free at the platform level. The rest is your job as the team that owns the service, and it is less work than most people expect.

---

## 2. Platform Signals Versus App Signals

| Signal | What OpenShift gives you | What your app must add |
|---|---|---|
| Metrics | CPU, memory, network, restarts for every pod | Request rate, errors and latency per route |
| Logs | stdout and stderr captured from every container | Structured JSON with a trace_id field |
| Traces | Nothing until you install a tracing stack | Spans from instrumentation, auto or manual |
| Health | Readiness and liveness probe results | Probes that check real dependencies sensibly |
| Alerts | Hundreds of built in cluster alerts | PrometheusRule objects for your own symptoms |

Aadhya's cluster had the left column and none of the right. That is common, and it explains why everything looked green while customers left.

---

## 3. How the Three Signals Fit Together

![One application, three signals. At the top, the booking-api pod, shown in black, emits metrics, logs and traces. Metrics go to Prometheus through a ServiceMonitor. Logs go to a LokiStack through the log forwarder. Traces go to Tempo through the OpenTelemetry Collector. All three meet in the console under Observe, highlighted in yellow, joined by labels and trace_id.](../images/openshift-application-observability/1796032883074-942599006.png)

*Three separate pipelines, one place to look, and a shared ID that links them.*

- **Metrics:** user workload monitoring scrapes your `/metrics` endpoint. Cheap, numeric, good for alerts and trends.
- **Logs:** the Red Hat OpenShift Logging operator collects container output and forwards it to a LokiStack. Good for detail about one event.
- **Traces:** the Red Hat build of OpenTelemetry sends spans to Tempo. Good for seeing where time went inside one request across services.
- **The glue:** the same `service` and `namespace` labels everywhere, and the same `trace_id` in spans and log lines.

With the logging and distributed tracing console plugins installed, the Observe section of the web console shows logs and traces next to metrics, so engineers do not jump between three tools.

---

## 4. Metrics: RED for Every Service

For a request driven service, start with three numbers per route: **Rate**, **Errors** and **Duration**. Aadhya's team added a Prometheus client library to each service and told the user workload Prometheus where to scrape:

```yaml
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: booking-api
  namespace: booking-prod
spec:
  selector:
    matchLabels:
      app: booking-api
  endpoints:
    - port: http
      path: /metrics
      interval: 30s
```

*The selector matches the Service, not the pods, and `port` is the name of the Service port.*

| RED signal | PromQL in Observe, Metrics | What it answers |
|---|---|---|
| Rate | sum by (route) (rate(http_requests_total[5m])) | How busy is each route? |
| Errors | sum by (route) (rate(http_requests_total{code=~"5.."}[5m])) | Which route is failing? |
| Duration | histogram_quantile(0.95, sum by (le, route) (rate(http_request_duration_seconds_bucket[5m]))) | How slow is the slowest 5%? |

Use histograms, not averages, for latency. An average of 700 milliseconds can hide the 4 second requests that are actually costing bookings.

---

## 5. Logs That Can Be Joined

Plain text logs are fine for a human reading one service. They are useless when you need every line for one booking across 9 services. The fix is one JSON object per line, with the trace ID in it. This is the pattern the Python services used:

```python
import json
import logging
import time

from flask import Flask, jsonify
from opentelemetry import trace
from prometheus_client import Counter, Histogram, make_wsgi_app
from werkzeug.middleware.dispatcher import DispatcherMiddleware

app = Flask(__name__)
app.wsgi_app = DispatcherMiddleware(app.wsgi_app, {"/metrics": make_wsgi_app()})
REQUESTS = Counter("http_requests_total", "HTTP requests", ["route", "code"])
LATENCY = Histogram("http_request_duration_seconds", "Request latency", ["route"])
tracer = trace.get_tracer("booking-api")
log = logging.getLogger("booking-api")
logging.basicConfig(level=logging.INFO, format="%(message)s")


def log_event(message, **fields):
    ctx = trace.get_current_span().get_span_context()
    fields.update(
        message=message,
        trace_id=format(ctx.trace_id, "032x"),
        span_id=format(ctx.span_id, "016x"),
    )
    log.info(json.dumps(fields))


def reserve_seats(trip_id, count):
    return [f"{trip_id}-S{n}" for n in range(1, count + 1)]


@app.post("/bookings")
def create_booking():
    start = time.perf_counter()
    with tracer.start_as_current_span("reserve-seats"):
        seats = reserve_seats("CHN-BLR-2215", 2)
    log_event("booking created", route="/bookings", seats=len(seats))
    REQUESTS.labels(route="/bookings", code="201").inc()
    LATENCY.labels(route="/bookings").observe(time.perf_counter() - start)
    return jsonify({"seats": seats}), 201
```

*Metrics on /metrics, a custom span around the seat step, and a JSON log line that carries the current trace and span IDs.*

```bash
oc logs deploy/booking-api -n booking-prod --tail=2
```

On their cluster the output looked like this; your IDs will differ:

```plaintext
{"route": "/bookings", "seats": 2, "message": "booking created", "trace_id": "4bf92f3577b34da6a3ce929d0e0e4736", "span_id": "00f067aa0ba902b7"}
{"route": "/bookings", "seats": 2, "message": "booking created", "trace_id": "a1c3e5f7092b4d6f8e1a3c5e7f9b2d4c", "span_id": "5b8aa5a2d2c872e8"}
```

> **Note**
> 
> Log to stdout and let the platform collect it. Writing log files inside the container hides them from the log collector and fills the container's writable layer.

---

## 6. Traces Without Rewriting the App

Tracing sounds like a big code change, but the Red Hat build of OpenTelemetry can inject instrumentation for Java, Node.js, Python and .NET apps. Aadhya's team created a Collector that forwards spans to Tempo:

```yaml
apiVersion: opentelemetry.io/v1beta1
kind: OpenTelemetryCollector
metadata:
  name: otel
  namespace: booking-prod
spec:
  mode: deployment
  config:
    receivers:
      otlp:
        protocols:
          grpc:
            endpoint: 0.0.0.0:4317
          http:
            endpoint: 0.0.0.0:4318
    processors:
      batch: {}
    exporters:
      otlp:
        endpoint: tempo-booking-distributor.observability.svc.cluster.local:4317
        tls:
          insecure: true
    service:
      pipelines:
        traces:
          receivers: [otlp]
          processors: [batch]
          exporters: [otlp]
```

*The operator creates a Service called otel-collector. The exporter points at the distributor of a TempoStack named booking in the observability namespace.*

Then an Instrumentation object tells the operator what to inject and where to send spans:

```yaml
apiVersion: opentelemetry.io/v1alpha1
kind: Instrumentation
metadata:
  name: booking-instrumentation
  namespace: booking-prod
spec:
  exporter:
    endpoint: http://otel-collector.booking-prod.svc.cluster.local:4318
  propagators:
    - tracecontext
    - baggage
  sampler:
    type: parentbased_traceidratio
    argument: "0.2"
```

*tracecontext passes the trace ID between services in the traceparent header. The sampler keeps 20% of traces to control storage cost.*

```bash
oc patch deployment booking-api -n booking-prod --type=merge \
  -p '{"spec":{"template":{"metadata":{"annotations":{"instrumentation.opentelemetry.io/inject-python":"true"}}}}}'
oc get pods -n booking-prod -l app=booking-api \
  -o jsonpath='{.items[0].spec.initContainers[*].name}'
```

```plaintext
deployment.apps/booking-api patched
opentelemetry-auto-instrumentation-python
```

*The new pods carry an init container that copies the instrumentation libraries in. Flask requests, outgoing HTTP calls and database calls now create spans automatically.*

---

## 7. From Alert to Root Cause

![Investigation path in two rows. First row: an alert fires because p95 latency is above 1.5 seconds. RED metrics show which route is slow. Then you open one slow trace, highlighted in yellow. Second row: the span detail, also yellow, shows 40 database calls. Logs filtered by trace_id show the exact error or query. At the end, shown in black, is the root cause, fixed and verified.](../images/openshift-application-observability/1796032883853-132141167.png)

*Each signal narrows the search. The trace ID carries you from one to the next.*

1. An alert on p95 latency fires for `booking-prod`, with a runbook link in the annotation.
2. The RED query by route shows only `POST /bookings` is slow; other routes are normal.
3. In Observe, Traces, filter by service `booking-api` and duration above 2 seconds, and open one.
4. The span tree shows the time spent inside `seat-inventory`, which makes one database query per seat row.
5. Copy the trace ID and filter the logs with it to see the exact query and the trip that triggered it.
6. Fix the code, deploy, and watch the same RED latency query fall back to normal.

> 💡 **Why the order matters**
> 
> Metrics are cheap and tell you where to look. Traces show where time went in one request. Logs give the exact detail of that one event. Starting with logs is the slowest path, which is exactly what Aadhya's team had been doing for two weeks.

---

## 8. Myths and Mistakes

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Average latency only | Slow requests hide inside a good average | Use histograms and p95 or p99 |
| User ID or order ID as a metric label | Millions of series, Prometheus slows down | Put high cardinality IDs in logs and spans |
| Plain text logs in every service | No way to join lines across services | JSON logs with trace_id and service |
| Each service starts its own trace | Traces break at every hop | Propagate the traceparent header |
| Sampling 100% of traces in production | Tempo storage grows fast | Sample a fraction, keep errors |
| Logging to files inside the container | Collector never sees them | Write to stdout and stderr |

#### Common myths

**✅ Pros**

- Reality: pod CPU and memory say little about whether users are happy.
- Reality: auto instrumentation gives useful traces with no code change.
- Reality: three signals joined by one ID beat three tools used separately.
- Reality: the team that writes the service is best placed to instrument it.

**❌ Cons**

- Myth: if the cluster dashboards are green, the app is fine.
- Myth: tracing needs a big rewrite of every service.
- Myth: buying more tools makes an app more observable.
- Myth: observability is only the platform team's job.

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Monitoring vs observability? | Known failures versus new questions; what the app emits |
| What are RED metrics? | Rate, errors, duration per route, with latency as a histogram |
| How do you connect logs and traces? | trace_id in every log line, W3C traceparent propagation |
| How do you add tracing on OpenShift? | OpenTelemetry operator, Collector, Instrumentation CR, Tempo |
| Why not put user IDs in metric labels? | Cardinality explosion; use logs and spans for IDs |

#### A weak answer and a strong one

> Observability means having metrics, logs and traces for your application.

> Observability is being able to answer new questions about the app from what it emits. On OpenShift we expose RED metrics through a ServiceMonitor, log JSON with a trace_id to stdout for the logging stack, and send traces through the OpenTelemetry Collector to Tempo using auto instrumentation. Last year a Friday slowdown took three engineers six hours with grep. After this setup we went from alert to a slow trace to the exact log line in under ten minutes, and found a query running once per seat.

The strong answer defines the idea, names the real OpenShift pieces and proves the value with a before and after.

---

## 10. Try This Today

Use OpenShift Local, free with a Red Hat developer account, on a laptop with at least 16 GB of RAM. It takes about an hour.

- **Start:** run `crc config set enable-cluster-monitoring true`, then `crc start`, and enable user workload monitoring as shown in the Alertmanager topic.
- **Deploy:** a small Flask app like the one in section 5 with a Service whose port is named `http`.
- **Scrape:** apply the ServiceMonitor from section 4 and run the three RED queries in Observe, Metrics.
- **Log:** send 20 requests with `curl`, then read `oc logs` and pick one trace_id.
- **Stretch:** install the Red Hat build of OpenTelemetry operator, apply the Instrumentation object and confirm the init container appears.

---

## 11. Aadhya's Friday, Replayed Properly

Three weeks after the change, the next Friday slowdown started at 6:40 PM. The latency alert fired at 6:46 PM. The RED query pointed at `POST /bookings`, a slow trace showed 40 database calls inside `seat-inventory` for a single booking, and the logs for that trace ID showed one query per seat row on popular overnight buses. Total time from alert to cause: 9 minutes, with one engineer instead of three.

The team replaced the loop with one batched query that weekend. The next Friday p95 stayed under 700 milliseconds, abandoned bookings dropped from about 2,800 to under 300, and the three teams stopped arguing, because the trace showed exactly where the time went.

---

## 12. Key Takeaways

- Platform metrics show the health of pods; application observability shows the health of requests.
- Expose RED metrics per route and measure latency with histograms.
- Log JSON to stdout with trace_id and span_id in every line.
- The OpenTelemetry operator, an Instrumentation object and one annotation add traces without a rewrite.
- Investigate in order: metrics to find where, traces to find what, logs to find the exact detail.
- Next up is **Correlation IDs**, which shows how to carry one ID across every service, queue and log line so a single user action can be followed from end to end.
