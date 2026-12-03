# OpenTelemetry Basics

*Monitoring & Logging › Distributed Tracing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-opentelemetry-basics

Atharv was a platform engineer at an online learning company in Pune with 14 microservices and around 2 lakh daily learners. Tracing had grown in layers. The Go services used the old Jaeger client library, the Java billing service used Zipkin's Brave, and the Node.js video service ran a paid vendor's agent. Three formats, three dashboards, and no single trace that crossed all of them.

Then the vendor bill rose to ₹4.2 lakh a month, and the CTO asked Atharv to move traces to a self hosted backend. The first estimate was six sprints, because every service had vendor specific code inside it, and changing the backend meant changing and redeploying all 14 services. Atharv had been hearing about OpenTelemetry for a year. This was the week to learn it properly.

![Map of this topic. A black header node labelled OpenTelemetry Basics points to a dashed box with six parts. Yellow: what OTel is, one open standard. Yellow: the Collector, receive, process and export. White: building blocks, API, SDK and OTLP. White: where it runs, agent, gateway and operator. White: zero code setup, agents and environment variables. Grey: interviews, what they ask.](../images/monitoring-logging-opentelemetry-basics/1796026396365-176576553.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenTelemetry Actually Is

> 💡 **In one line**
> 
> OpenTelemetry, or OTel, is an open source CNCF project that gives you one vendor neutral set of APIs, SDKs, auto instrumentation, a wire protocol called OTLP and a Collector, so you can produce traces, metrics and logs once and send them to any backend you choose.

OpenTelemetry was formed in 2019 by merging two older projects, OpenTracing and OpenCensus. Today almost every observability vendor and open source backend accepts its data, including Jaeger, Grafana Tempo, Prometheus, Elastic, Datadog, New Relic, AWS X-Ray and Azure Monitor. The old Jaeger client libraries were retired in favour of it.

Two things OpenTelemetry is *not*. It is not a backend: it does not store data or draw dashboards. And it is not one tool you install once; it is a set of pieces that fit together. Understanding those pieces is most of this topic.

> Instrument once, send anywhere. That is the whole promise of OpenTelemetry.

---

## 2. The Building Blocks

![How telemetry flows through OpenTelemetry, in two rows. First row, left to right: instrumentation libraries for Flask, JDBC and Kafka. The OTel API, used to create spans and metrics. The OTel SDK, highlighted in yellow, which samples, batches and adds resource data. Second row, left to right: the OTLP exporter on port 4317 or 4318. The Collector, highlighted in yellow, one place to route data. In black, the backends such as Jaeger and Prometheus.](../images/monitoring-logging-opentelemetry-basics/1796026397142-908658970.png)

*Your code talks only to the API. Everything after the SDK can change without touching application code.*

| Piece | What it does | Example |
|---|---|---|
| API | Interfaces your code calls to create spans, metrics and logs | tracer.start_as_current_span() |
| SDK | The real implementation: sampling, processing, batching, exporting | TracerProvider, BatchSpanProcessor |
| Instrumentation libraries | Create telemetry for popular frameworks without your code | Flask, Spring, Express, JDBC, Kafka clients |
| Exporter | Sends data out of the process | OTLP exporter, console exporter |
| OTLP | The OpenTelemetry protocol over gRPC or HTTP | Port 4317 for gRPC, 4318 for HTTP |
| Collector | Separate service that receives, processes and exports telemetry | otelcol, otelcol-contrib |
| Semantic conventions | Standard attribute names everyone agrees on | service.name, http.response.status_code |
| Resource | Attributes describing who produced the data | service.name, service.version, k8s.pod.name |

The split between API and SDK matters. Library authors call only the API, which does nothing unless an SDK is installed. That is why a library can ship with OTel calls built in and cost nothing to users who never turn tracing on.

Traces, metrics and logs are all stable in the specification, and a fourth signal, profiles, is still in development. Maturity differs between languages, so check the status page for your language before relying on, say, logs in production.

---

## 3. Instrumenting a Service Without Changing Code

For most languages, OTel offers **zero code** instrumentation, often still called auto instrumentation. For Python, it looks like this on a service built with Flask.

```bash
pip install opentelemetry-distro opentelemetry-exporter-otlp
opentelemetry-bootstrap -a install
```

*The distro brings the SDK and sensible defaults. bootstrap looks at installed packages and adds matching instrumentation, such as Flask, requests and psycopg.*

Then you configure everything with standard environment variables and start the app through the `opentelemetry-instrument` wrapper.

```bash
export OTEL_SERVICE_NAME=courses-api
export OTEL_RESOURCE_ATTRIBUTES=deployment.environment.name=production,service.version=3.2.1
export OTEL_EXPORTER_OTLP_ENDPOINT=http://otel-collector:4317
export OTEL_EXPORTER_OTLP_PROTOCOL=grpc
export OTEL_TRACES_SAMPLER=parentbased_traceidratio
export OTEL_TRACES_SAMPLER_ARG=0.2
opentelemetry-instrument python app.py
```

*Keeps 20 percent of new traces and follows the caller's decision for the rest. Setting the protocol explicitly avoids surprises, because default protocols differ between language SDKs.*

| Language | Zero code option | How you turn it on |
|---|---|---|
| Java | OpenTelemetry Java agent | java -javaagent:opentelemetry-javaagent.jar -jar app.jar |
| Python | opentelemetry-instrument | Wrap the start command, as above |
| Node.js | auto-instrumentations-node | node --require @opentelemetry/auto-instrumentations-node/register app.js |
| .NET | OpenTelemetry .NET automatic instrumentation | Install script sets profiler environment variables |
| Go | Instrumentation packages such as otelhttp | Small code changes; an eBPF based option exists but is younger |

Because these variables are part of the specification, the same names work in every language. Moving a service to a new backend later means changing `OTEL_EXPORTER_OTLP_ENDPOINT`, not code.

---

## 4. The OpenTelemetry Collector

You can export straight from each app to a backend, but most teams put the **Collector** in between. It is a single Go binary that receives telemetry, processes it and exports it. Apps stay simple, and all routing, filtering and credentials live in one place.

![A Collector pipeline in two rows. First row, left to right: 14 services send OTLP. The receiver, highlighted in yellow, is otlp on ports 4317 and 4318. The memory_limiter processor protects the Collector. Second row, left to right: the batch processor makes fewer, bigger sends. Exporters, highlighted in yellow, one per backend. In black, Jaeger and Prometheus store and query the data.](../images/monitoring-logging-opentelemetry-basics/1796026397882-917472026.png)

*Every Collector pipeline is receivers, then processors in order, then exporters.*

This is the configuration Atharv ended up with. It receives OTLP, protects memory, tags every span with the environment and batches before exporting traces to Jaeger and metrics to Prometheus.

```yaml
receivers:
  otlp:
    protocols:
      grpc:
        endpoint: 0.0.0.0:4317
      http:
        endpoint: 0.0.0.0:4318

processors:
  memory_limiter:
    check_interval: 1s
    limit_percentage: 80
    spike_limit_percentage: 25
  resource:
    attributes:
      - key: deployment.environment.name
        value: production
        action: upsert
  batch:
    timeout: 5s
    send_batch_size: 1024

exporters:
  otlp/jaeger:
    endpoint: jaeger-collector.observability:4317
    tls:
      insecure: true
  prometheusremotewrite:
    endpoint: http://prometheus.observability:9090/api/v1/write

extensions:
  health_check:
    endpoint: 0.0.0.0:13133

service:
  extensions: [health_check]
  pipelines:
    traces:
      receivers: [otlp]
      processors: [memory_limiter, resource, batch]
      exporters: [otlp/jaeger]
    metrics:
      receivers: [otlp]
      processors: [memory_limiter, batch]
      exporters: [prometheusremotewrite]
```

*otel-collector.yaml. Jaeger accepts OTLP natively, so a plain OTLP exporter is enough.*

- **receivers:** how data gets in. Here OTLP on both ports; others include prometheus, filelog and kafka.
- **processors:** run in the listed order. Put `memory_limiter` first so the Collector refuses data instead of crashing.
- **exporters:** where data goes. `otlp/jaeger` is an OTLP exporter named jaeger, so you can have several of one type.
- **service.pipelines:** nothing runs unless it is listed in a pipeline. A defined but unused component is ignored.

> **Note**
> 
> prometheusremotewrite ships only in the contrib distribution, otelcol-contrib, not in the core otelcol binary. Prometheus must also run with the --web.enable-remote-write-receiver flag to accept it.

Run it locally with Docker and check that it is healthy. On a laptop the output looks like this; your times will differ.

```bash
docker run -d --name otelcol -p 4317:4317 -p 4318:4318 -p 13133:13133 \
  -v "$PWD/otel-collector.yaml:/etc/otelcol-contrib/config.yaml" \
  otel/opentelemetry-collector-contrib:0.115.0
curl -s http://localhost:13133/
```

```plaintext
{"status":"Server available","upSince":"2026-11-30T06:41:12.418923Z","uptime":"8.52214s"}
```

---

## 5. Where the Collector Runs: Agent or Gateway

| Pattern | How it runs | Good for |
|---|---|---|
| Agent | One Collector per node, as a Kubernetes DaemonSet, or a sidecar | Adding host and pod attributes, quick local handoff |
| Gateway | A central Deployment behind a Service, several replicas | Tail sampling, credentials, routing to many backends |
| Agent plus gateway | Agents forward to the gateway | Larger clusters; the common production shape |

On Kubernetes, the **OpenTelemetry Operator** can manage Collectors and inject zero code instrumentation into pods. You create an `Instrumentation` resource once and add an annotation such as `instrumentation.opentelemetry.io/inject-python: "true"` to a pod template.

```yaml
apiVersion: opentelemetry.io/v1alpha1
kind: Instrumentation
metadata:
  name: default
  namespace: courses
spec:
  exporter:
    endpoint: http://otel-collector.observability:4318
  propagators:
    - tracecontext
    - baggage
  sampler:
    type: parentbased_traceidratio
    argument: "0.2"
```

*The injected Python agent sends OTLP over HTTP, so the endpoint uses port 4318.*

---

## 6. Atharv's Migration, Done Properly

With the pieces clear, Atharv rebuilt the plan. It took three sprints instead of six, and most of the work was deleting code.

1. **Deploy the Collector first:** a gateway with two replicas, exporting to the paid vendor so nothing changed for users.
2. **Switch services one by one:** Java got the Java agent, Python and Node.js got zero code instrumentation, Go got otelhttp and the OTel SDK.
3. **Remove old clients:** the Jaeger client, Brave and vendor agent were deleted from all 14 services.
4. **Check traces connect:** every service now used W3C traceparent, so one trace crossed Go, Java and Node.js for the first time.
5. **Change the backend in one file:** the Collector exporter moved from the vendor to self hosted Jaeger, with no app redeploys.
6. **Watch the cost:** Jaeger on two small nodes plus storage came to about ₹38,000 a month against the old ₹4.2 lakh.

> 💡 **What changed**
> 
> Before, every backend decision was hard coded in 14 services. After, the apps only speak OTLP, and the backend is a line in the Collector config. That is the real value of OpenTelemetry: the decision moved out of the code.

---

## 7. Common Myths

**✅ Pros**

- Reality: OTel produces and ships data; you still need a backend such as Jaeger, Tempo or a vendor.
- Reality: zero code instrumentation covers most frameworks; you add manual spans only for business logic.
- Reality: OTel covers traces, metrics and logs, with profiles in development.
- Reality: the Collector is optional but strongly recommended once you have more than a few services.

**❌ Cons**

- Myth: OpenTelemetry is a monitoring tool with its own dashboards.
- Myth: adopting OTel means rewriting all your code.
- Myth: OpenTelemetry is only for tracing.
- Myth: apps must always send directly to the backend.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No OTEL_SERVICE_NAME | Spans show up as unknown_service | Always set a clear service name per service |
| Wrong port for the protocol | Exports fail with connection or 404 errors | 4317 for gRPC, 4318 for HTTP, and set the protocol explicitly |
| No memory_limiter | A traffic spike kills the Collector with out of memory | Put memory_limiter first in every pipeline |
| Defining a component but not adding it to a pipeline | It silently does nothing | Check service.pipelines lists every receiver and exporter |
| Using core otelcol with contrib components | The Collector fails to start with an unknown type error | Use otelcol-contrib or build your own distribution |

---

## 9. Interview Questions on This Topic

OpenTelemetry is now a standard question in DevOps and SRE interviews.

| Question | What a strong answer includes |
|---|---|
| What is OpenTelemetry? | Vendor neutral API, SDK, instrumentation, OTLP and Collector; not a backend |
| API vs SDK? | API for calls in code and libraries, SDK for sampling, processing and exporting |
| What does the Collector do? | Receivers, processors, exporters in pipelines; central routing and filtering |
| Agent vs gateway? | Per node for local enrichment, central for tail sampling and routing |
| How would you switch tracing vendors? | Apps speak OTLP to the Collector; change only the exporter |

#### A weak answer and a strong one

> OpenTelemetry is a tool for tracing that sends data to Jaeger.

> OpenTelemetry is the CNCF standard for producing traces, metrics and logs. Code and libraries call the API, the SDK handles sampling and batching, and exporters send OTLP to a Collector, which runs pipelines of receivers, processors and exporters. It is not a backend. We moved 14 services off three tracing libraries this way, and changing from a vendor to Jaeger became a one line Collector change.

The second answer explains the layers, says what OTel is not and shows a real migration the candidate can be questioned on.

---

## 10. Try This Today

This takes about 30 minutes with Python 3 and Docker. Everything is free.

- **Start Jaeger:** run `docker run --rm -p 16686:16686 -p 4317:4317 -p 4318:4318 jaegertracing/jaeger:2.4.0`.
- **Write a tiny app:** a Flask app with one route that calls `https://httpbin.org/delay/1` using requests.
- **Instrument it:** install the distro and run bootstrap as in section 3, then start it with `opentelemetry-instrument --traces_exporter console,otlp flask --app app run`.
- **Look at both:** read the span JSON in your terminal, then find the same trace in Jaeger at localhost:16686.
- **Add a Collector:** put the Collector from section 4 between the app and Jaeger on different ports, and confirm nothing in the app changes except the endpoint.

---

## 11. Key Takeaways

- OpenTelemetry is a vendor neutral standard for producing and shipping traces, metrics and logs; it is not a backend.
- Code calls the API, the SDK does the real work, and exporters send OTLP on 4317 (gRPC) or 4318 (HTTP).
- Zero code instrumentation and standard OTEL_ environment variables cover most services without code changes.
- The Collector runs pipelines of receivers, processors and exporters, with memory_limiter first and batch near the end.
- Moving backends becomes a Collector config change instead of a change in every service.
- Next up is **Jaeger (Concept)**, which looks at the open source backend that stores these traces and how its pieces and storage options work.
