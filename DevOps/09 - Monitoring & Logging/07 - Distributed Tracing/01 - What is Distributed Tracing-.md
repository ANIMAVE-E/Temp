# What is Distributed Tracing?

*Monitoring & Logging › Distributed Tracing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-what-is-distributed-tracing

Reyansh was a DevOps engineer at a food delivery startup in Hyderabad. The app ran as 14 microservices on an EKS cluster: cart, menu, coupons, pricing, payments, rider dispatch and more. One Saturday at 8:15 PM, during the dinner rush, the checkout API slowed down badly. The Grafana board showed p99 latency jump from 800 ms to 4.6 seconds. CPU and memory on every pod looked normal. About 18 percent of carts were abandoned at the payment screen that hour, roughly ₹6 lakh of orders.

Reyansh had metrics that said checkout was slow and logs that said nothing useful. So began the painful part: copying one order ID and searching it in the logs of each service, one by one, lining up timestamps by hand in a spreadsheet. It took three engineers almost three hours to find the culprit. The coupon service was calling the menu service six times in a row for every order, and each call had become slow after a menu cache change. A tool that shows one request's full journey would have shown it in minutes. That tool is distributed tracing.

![Map of this topic. A black header node labelled What is Distributed Tracing points to a dashed box with six parts. Yellow: one request end to end, with trace, span and trace ID. Yellow: OpenTelemetry, your first trace in Jaeger. White: why logs fall short, comparing metrics, logs and traces. White: sampling, head and tail decisions. White: how it works, four moving parts. Grey: interview questions, what they really ask.](../images/monitoring-logging-what-is-distributed-tracing/1796023746890-502157896.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Distributed Tracing Actually Is

> 💡 **In one line**
> 
> Distributed tracing records the full journey of a single request as it moves through many services, with the timing of every step, so you can see exactly where time was spent and where an error started.

Picture a courier parcel from Delhi to Kochi. Every hub scans it with a time, so you can see it sat in Nagpur for two days. Distributed tracing does the same for a request. Every service the request touches records a timed step, and all steps carry the same tracking number.

- **Trace:** the complete journey of one request, from the moment it enters your system to the final response.
- **Span:** one timed unit of work inside that journey, such as an HTTP call, a database query or a function.
- **Trace ID:** a random 128 bit identifier, written as 32 hex characters, shared by every span of the same trace.
- **Context propagation:** passing the trace ID from one service to the next, usually in an HTTP header called `traceparent`.

The next two topics go deep into the trace and the span. For now, hold on to the big picture: a trace is a tree of spans that all share one trace ID.

---

## 2. Why Metrics and Logs Were Not Enough

Reyansh already had two of the three pillars of observability. They are both useful, but each answers a different question.

|  | Metrics | Logs | Traces |
|---|---|---|---|
| Question it answers | Is something wrong, and how bad? | What exactly happened inside one service? | Where in the request path is the problem? |
| Shape of the data | Numbers over time | Text or JSON lines per event | A tree of timed spans per request |
| Cost per request | Almost nothing, it is aggregated | Grows with log lines written | Grows with spans, so usually sampled |
| Typical tools | Prometheus, CloudWatch metrics | Loki, Elasticsearch, CloudWatch Logs | Jaeger, Grafana Tempo, AWS X-Ray |
| Weak spot | Cannot follow a single request | Hard to join across 14 services | Needs every service instrumented |

In a monolith, a slow request lives in one process and one log file. With microservices, one click can touch ten services, two queues and three databases. Metrics told Reyansh *that* checkout was slow. Only a trace could say *which hop* was slow and *why*.

> Metrics tell you something is wrong. Traces tell you where. Logs tell you why.

---

## 3. How It Works: Four Moving Parts

Every tracing setup, from a free laptop lab to a paid vendor, has the same pieces.

![Pipeline of distributed tracing in two rows. First row, left to right: instrumentation, an SDK or agent. Propagation, highlighted in yellow, the traceparent header. Exporter, sending OTLP on port 4317 or 4318. Second row, left to right: the collector, which batches, samples and enriches spans. The backend, highlighted in yellow, such as Jaeger, Tempo or X-Ray. Finally the waterfall view in black, where the slow span stands out.](../images/monitoring-logging-what-is-distributed-tracing/1796023747630-595415300.png)

*Spans are created inside services, sent through a collector and assembled into traces in the backend.*

- **Instrumentation:** code inside each service that starts and ends spans. Auto instrumentation agents cover web frameworks, HTTP clients and database drivers without code changes.
- **Context propagation:** when service A calls service B, it adds the trace ID and its own span ID to the request, so B's spans join the same trace.
- **Exporter and collector:** spans are sent using OTLP, the OpenTelemetry protocol, usually to an OpenTelemetry Collector that batches, filters and forwards them.
- **Backend:** stores spans, joins them by trace ID and shows a waterfall chart where each bar is a span.

This is what the propagation header looks like on the wire. It follows the W3C Trace Context standard, which every major tracing tool supports today.

```plaintext
traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01
```

*Version 00, then the 32 character trace ID, then the 16 character ID of the calling span, then flags. 01 means this trace is sampled.*

---

## 4. OpenTelemetry and Your First Trace

**OpenTelemetry**, often shortened to OTel, is the CNCF project that gives you vendor neutral SDKs, agents, the OTLP protocol and the Collector. You instrument once, and you can send the data to Jaeger today and to a paid vendor tomorrow without touching application code.

Let us build a real two service trace on a laptop. First, start Jaeger, an open source tracing backend from the CNCF, in Docker.

```bash
docker run -d --name jaeger \
  -p 16686:16686 \
  -p 4317:4317 \
  -p 4318:4318 \
  jaegertracing/jaeger:latest
```

*16686 is the Jaeger web UI, 4317 receives OTLP over gRPC and 4318 receives OTLP over HTTP. Pin a version tag outside a lab.*

Next, two tiny Flask services. Checkout calls pricing over HTTP, just like Reyansh's coupon service called menu.

```python
import requests
from flask import Flask, jsonify

app = Flask(__name__)


@app.route("/checkout")
def checkout():
    price = requests.get("http://localhost:8081/price", timeout=2).json()
    return jsonify(order="ORD-1042", total=price["amount"])
```

*checkout.py*

```python
import time
from flask import Flask, jsonify

app = Flask(__name__)


@app.route("/price")
def price():
    time.sleep(0.3)
    return jsonify(amount=499)
```

*pricing.py, with a 300 ms sleep so the slow hop is easy to spot.*

Now install the OpenTelemetry distro and let it add instrumentation for Flask and requests automatically. No tracing code goes into the apps.

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install flask requests opentelemetry-distro opentelemetry-exporter-otlp
opentelemetry-bootstrap -a install

export OTEL_TRACES_EXPORTER=otlp
export OTEL_METRICS_EXPORTER=none
export OTEL_LOGS_EXPORTER=none
export OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4317

OTEL_SERVICE_NAME=pricing opentelemetry-instrument flask --app pricing run -p 8081 &
OTEL_SERVICE_NAME=checkout opentelemetry-instrument flask --app checkout run -p 8080 &

curl -s http://localhost:8080/checkout
```

*opentelemetry-bootstrap reads your installed packages and installs the matching instrumentation libraries.*

```plaintext
{"order":"ORD-1042","total":499}
```

Open `http://localhost:16686`, pick the *checkout* service and click Find Traces. You will see one trace with three spans across two services. On a MacBook the trace view looks roughly like this; your timings will differ.

```plaintext
Trace 4bf92f35...  checkout: GET /checkout   312.4ms   3 spans   2 services

GET /checkout        checkout  |=============================|  312.4ms
  GET                checkout   |============================|  309.8ms
    GET /price       pricing     |===========================|  303.1ms
```

Even in this toy, the story is clear: almost all of the 312 ms is spent inside pricing. That is the whole point of tracing.

---

## 5. Where Traces Go: Backends Compared

OpenTelemetry handles collection. The backend is where you store and search traces. All of these accept OTLP today, directly or through the Collector.

| Backend | Type | Good fit when |
|---|---|---|
| Jaeger | Open source, CNCF graduated | You want a free, self hosted tracing UI |
| Grafana Tempo | Open source, object storage based | You already run Grafana, Prometheus and Loki |
| Zipkin | Open source, older and simpler | Legacy apps already send Zipkin format |
| AWS X-Ray | Managed AWS service | Workloads on Lambda, ECS, EKS and API Gateway |
| Azure Monitor Application Insights | Managed Azure service | Apps on App Service, AKS and Functions |
| Google Cloud Trace | Managed GCP service | Apps on GKE, Cloud Run and Compute Engine |
| Datadog, New Relic, Honeycomb and others | Paid SaaS | You want one hosted place for all signals |

> **Note**
> 
> Pick the backend last. If your services speak OpenTelemetry, changing backends later is a Collector config change, not a code change.

---

## 6. Sampling: You Do Not Keep Every Trace

A busy service can handle thousands of requests per second. Storing every span would cost more than the service itself. So tracing systems **sample**: they keep a share of traces and drop the rest.

![Decision diagram from top to bottom. A request arrives and a new trace ID is created. A yellow box asks keep or drop, and where that decision happens. If at the start, head sampling keeps 10 percent of traces upfront, which is cheap and simple but may drop the rare slow trace, shown in grey. If after the trace ends, tail sampling lets the collector wait for all spans, and it keeps what matters, errors and slow traces, shown in black.](../images/monitoring-logging-what-is-distributed-tracing/1796023748396-825218414.png)

*Head sampling decides early and cheaply. Tail sampling decides later and smartly.*

Head sampling is set in the SDK. This keeps about 10 percent of new traces and follows the parent's decision for the rest, so a trace is never half kept.

```bash
export OTEL_TRACES_SAMPLER=parentbased_traceidratio
export OTEL_TRACES_SAMPLER_ARG=0.1
```

Tail sampling runs in the OpenTelemetry Collector contrib build. It waits for a trace to finish, then decides. This config keeps every error, every trace slower than 2 seconds and 10 percent of everything else.

```yaml
receivers:
  otlp:
    protocols:
      grpc:
        endpoint: 0.0.0.0:4317
      http:
        endpoint: 0.0.0.0:4318

processors:
  tail_sampling:
    decision_wait: 10s
    policies:
      - name: keep-errors
        type: status_code
        status_code:
          status_codes: [ERROR]
      - name: keep-slow
        type: latency
        latency:
          threshold_ms: 2000
      - name: sample-the-rest
        type: probabilistic
        probabilistic:
          sampling_percentage: 10
  batch: {}

exporters:
  otlp/jaeger:
    endpoint: jaeger:4317
    tls:
      insecure: true

service:
  pipelines:
    traces:
      receivers: [otlp]
      processors: [tail_sampling, batch]
      exporters: [otlp/jaeger]
```

*otel-collector.yaml. With more than one Collector replica, all spans of a trace must reach the same replica, which is what the loadbalancing exporter is for.*

---

## 7. Reyansh's Dinner Rush, Replayed Properly

After that Saturday, Reyansh rolled out OpenTelemetry across all 14 services over two sprints. The next time checkout slowed down, this is how it went.

1. **The alert fires:** checkout p99 crosses 2 seconds for 5 minutes.
2. **Jump to traces:** in Grafana, Reyansh clicks an exemplar dot on the latency graph, which opens a real slow trace in Tempo.
3. **Read the waterfall:** the coupon service span takes 3.9 seconds, and under it sit six menu service spans, one after another, each about 620 ms.
4. **Confirm the pattern:** searching for slow checkout traces shows the same six step staircase in all of them.
5. **Fix the cause:** the coupon team replaces six calls with one batch call and restores the menu cache TTL.
6. **Verify:** new traces show one menu span of 90 ms and checkout p99 back near 800 ms.

> 💡 **What changed**
> 
> The services were the same and the bug was the same kind of bug. What changed was the time to find it: four minutes instead of three hours, because the trace showed the full path of one real slow request instead of fourteen separate log files.

---

## 8. Common Myths

**✅ Pros**

- Reality: auto instrumentation agents trace most web and database calls with no code change.
- Reality: tracing adds small overhead, and sampling keeps both overhead and cost under control.
- Reality: Jaeger and Tempo are free; you can start without any paid vendor.
- Reality: traces complement metrics and logs, they do not replace them.

**❌ Cons**

- Myth: you must rewrite every service to add tracing.
- Myth: tracing every request will slow production to a crawl.
- Myth: distributed tracing is only for big companies with big budgets.
- Myth: once you have tracing you can switch off logs and metrics.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Instrumenting only some services | Traces break into pieces at the gaps | Cover every hop, starting with the gateway |
| A proxy strips unknown headers | traceparent is lost and each service starts a new trace | Allow traceparent and tracestate through gateways and meshes |
| Leaving OTEL_SERVICE_NAME unset | Spans show up as unknown_service | Set a clear service name in every deployment |
| Keeping 100 percent of traces in production | Storage and vendor bills explode | Use head sampling or tail sampling |
| Sampling each service independently | Half kept traces with missing spans | Use a parent based sampler so one decision applies to the whole trace |

---

## 10. Interview Questions on This Topic

Tracing questions are common in SRE and senior DevOps interviews, often right after a question about observability.

| Question | What a strong answer includes |
|---|---|
| What is distributed tracing? | Following one request across services, trace and span, trace ID shared by all spans |
| Metrics vs logs vs traces? | What each answers, cost, and how they link through trace IDs and exemplars |
| How does a trace cross services? | Context propagation with the W3C traceparent header |
| What is OpenTelemetry? | Vendor neutral SDKs, agents, OTLP and the Collector, backend can change freely |
| Head vs tail sampling? | Where the decision is made, cost, and why tail sampling keeps errors |

#### A weak answer and a strong one

> Distributed tracing is a way to monitor microservices and see their logs in one place.

> Distributed tracing follows one request across every service it touches. Each step is a span, and all spans share a trace ID that travels in the traceparent header. We instrumented our services with OpenTelemetry, sent OTLP to a Collector that tail samples errors and slow traces, and stored them in Tempo. That is how we found a coupon service making six sequential menu calls per checkout.

The second answer separates traces from logs, names the real mechanism and finishes with a real incident, which gives the interviewer something to dig into.

---

## 11. Try This Today

You need Docker and Python 3, and about 30 minutes. Everything here is free.

- **Start Jaeger:** run the `docker run` command from section 4 and open `http://localhost:16686`.
- **Run both services:** create `checkout.py` and `pricing.py`, then start them with `opentelemetry-instrument` as shown.
- **Send traffic:** call `curl -s http://localhost:8080/checkout` ten times and find the traces in Jaeger.
- **Break it on purpose:** change the sleep in pricing to 2 seconds and watch which span grows.
- **See a broken trace:** start checkout without `opentelemetry-instrument` and notice pricing spans now start their own traces.

---

## 12. Key Takeaways

- Distributed tracing records one request's journey across services as a tree of timed spans.
- All spans in a trace share a trace ID, carried between services in the W3C traceparent header.
- Metrics show that something is wrong, traces show where, and logs show why.
- OpenTelemetry is the standard way to instrument, and OTLP lets you switch backends without code changes.
- Sampling keeps cost in check; tail sampling keeps every error and slow trace.
- Next up is **Trace**, which opens up a single trace, its trace ID, root span and waterfall view, and shows how to read one like a pro.
