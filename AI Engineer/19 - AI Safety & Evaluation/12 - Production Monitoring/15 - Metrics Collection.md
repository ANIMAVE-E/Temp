# Metrics Collection

*AI Engineer › AI Safety & Evaluation › Production Monitoring* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/metrics-collection

User Reporting in the previous lesson was one more source of production signals. By now this module has many: quality scores and latency and safety triggers and feedback and reports. This lesson covers Metrics Collection. It is the shared pipeline that records all those signals in one consistent way so dashboards and alerts can trust them.

![Every number from every monitoring topic needing a reliable way to actually get collected metrics collection being that shared underlying infrastructure gathering every signal reliable consistent data feeding every dashboard and alert in this module](../images/metrics-collection/1785975096104-674334882.png)

*This is exactly what metrics collection provides: the shared reliable infrastructure gathering data from every monitoring source covered in this module.*

---

## 1. Introduction

### 1.1 What is it?

Metrics Collection is the instrumentation and pipeline that turns events in your AI system into numeric time series. Code records measurements such as request counts and token usage and latency and guardrail triggers and evaluation scores. Each measurement carries a few labels such as release version or route. A collector or agent ships them to a metrics store where they can be queried and charted and alerted on.

### 1.2 Why does it exist?

Without a shared pipeline every monitor invents its own format. One team logs latency in milliseconds to a CSV file. Another writes seconds to a database. Labels have different names. Nothing joins and nothing can be compared across releases.

Metrics collection exists so that every signal uses the same names and units and labels and lands in the same store. Alerting and Incident Detection depend on this. A broken pipeline makes every chart wrong at the same time.

### 1.3 Why should you learn it?

Instrumenting code well is a daily skill for AI engineers. Choosing the right metric type and naming and labels decides whether a 2 AM question can be answered in one query or not at all. It also controls cost because metrics stores charge by the number of distinct series.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of an electricity smart meter in an Indian home. It records units used every fifteen minutes in a fixed format and sends them to the power company. Because every meter uses the same units and the same format the company can compare homes and spot a faulty meter or a theft pattern.
> 
> Metrics collection gives an AI system the same thing. Every component reports in a standard way so the whole system can be compared and watched.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Imagine an AI team at a Chennai SaaS company that wants to know whether last week's prompt change raised cost. Token counts sit in provider invoices. Latency sits in a load balancer. Groundedness scores sit in a notebook. Release versions are not recorded anywhere.
> 
> It takes three engineers two days to answer one question. After they add OpenTelemetry metrics with a release label to the LLM client the same question takes one query and thirty seconds.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every earlier lesson in this module assumed the numbers already exist. Metrics collection is how they come to exist in a reliable and comparable form. It is the foundation under monitoring and alerting.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Counter | A value that only goes up such as total requests or total guardrail triggers |
| Gauge | A value that can go up or down such as queue length or GPU memory in use |
| Histogram | Counts measurements in buckets so you can compute percentiles such as p95 latency |
| Label or attribute | A key and value attached to a measurement such as release=v13 |
| Cardinality | The number of distinct label combinations which decides storage cost |
| Scrape or push | Pull model where the store fetches metrics or push model where the app sends them |
| Semantic conventions | Agreed names and units for common metrics so tools understand them |

### 3.2 Fundamental principles

Four principles make metrics useful.

- Pick the right type. Count events with counters. Measure distributions such as latency and tokens with histograms. Use gauges for current levels.
- Use standard names and units. OpenTelemetry has semantic conventions for generative AI such as gen_ai.client.token.usage and gen_ai.client.operation.duration.
- Keep labels low in cardinality. Release and model and route and guardrail are good labels. User ID and prompt text are not and belong in logs or traces.
- Record once and use everywhere. Dashboards and alerts and reports should all read the same series.

![User Reporting covered in the previous lesson being one specific source of monitoring data compared with Metrics Collection being the shared infrastructure gathering data from every source together](../images/metrics-collection/1785975098328-949915393.png)

*This comparison shows exactly how metrics collection unifies every individual data source covered in this module.*

### 3.3 Important components

- Instrumentation in code through an SDK such as OpenTelemetry or a Prometheus client.
- A collector or agent that batches and forwards metrics such as the OpenTelemetry Collector.
- A time series store such as Prometheus or a managed cloud service.
- Query and dashboard layer such as Grafana.
- Recording rules that pre compute rates and percentiles used often.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Code records a measurement each time something happens such as an LLM call or a guardrail decision.
> - The SDK aggregates measurements in memory by metric and label set.
> - Every few seconds the aggregates are exported to a collector or scraped by the store.
> - The store saves them as time series.
> - Recording rules compute rates and percentiles on a schedule.
> - Dashboards and alert rules query the stored series.

### 4.2 Internal processing

The SDK does not send every single measurement. It keeps running sums and counts and histogram buckets per label set and exports them on an interval. That makes recording a metric very cheap. It also means you cannot get back an individual request from a metric. For that you need traces and logs which carry the full detail.

![Data gets generated across every monitoring topic covered in this module a shared collection pipeline gathering that data reliably and consistently checking if the pipeline collects data reliably enough to support every downstream dashboard every monitoring system getting fed consistent trustworthy data if yes gaps or failures in collection undermining every downstream monitoring system if no](../images/metrics-collection/1785975099914-529543739.png)

*This flow is exactly the practical process behind reliably gathering data from every monitoring source into one shared foundation.*

### 4.3 Data flow

The LLM client and guardrails and evaluators record metrics in process. The SDK exports them over OTLP to an OpenTelemetry Collector or exposes them on a metrics endpoint for Prometheus to scrape. The store keeps the series. Grafana and alert rules read them. Feedback and report counts from the product backend join the same store with the same release label.

![Why metrics collection matters as the shared foundation behind this whole module including every monitoring topic covered so far ultimately depending on reliable underlying data preventing duplicated inconsistent collection efforts across different teams and feeding directly into Alerting covered next which depends on consistently collected metrics](../images/metrics-collection/1785975101547-672192198.png)

*Recognizing these benefits together is exactly why metrics collection serves as the shared foundational infrastructure for this entire module.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Every monitoring source in this module records metrics through one shared SDK. A collector forwards them to one store. Dashboards and Alerting and Incident Detection read from that store using consistent names and labels.

![Every monitoring source across this module emitting raw data continuously a shared collection pipeline ingesting validating and storing that data reliably consistent trustworthy data becoming available to every downstream system dashboards alerts and reports all drawing from this same shared reliable foundation](../images/metrics-collection/1785975103060-625507062.png)

*This end-to-end view is exactly how metrics collection unifies every monitoring source into one shared reliable foundation.*

### 5.2 Component interaction

- Metrics and OpenTelemetry in Deployment & LLMOps introduced the basics. This lesson applies them to every evaluation and safety signal.
- Evaluation Monitoring and Performance Monitoring and Safety Monitoring earlier in this module are the main producers.
- Human Feedback and User Reporting add product side counts with the same labels.
- The next lesson covers Alerting which turns these stored series into notifications.

### 5.3 Scalability considerations

Cost and performance depend mostly on cardinality. Five releases times three routes times ten guardrails is 150 series which is tiny. Adding a user ID label for a million users creates millions of series and can bring a Prometheus server down. Put high cardinality detail in traces and logs and keep metrics coarse.

### 5.4 Where it fits in production

Instrumentation sits inside every service that touches the model. The collector runs as a sidecar or agent. The store and dashboards are shared platform services usually owned by an SRE or platform team. The AI team owns the metric names and labels for AI specific signals.

---

## 6. Examples

### 6.1 Beginner example

A developer wraps every OpenAI or Anthropic API call in a small function. It adds one to a request counter and records latency and tokens from the response usage field. Grafana Cloud's free tier stores the metrics and draws a chart of tokens per day.

### 6.2 Intermediate example

A team instruments its RAG service with OpenTelemetry. Every call records token usage and duration with the release label. Guardrails record triggers with a guardrail label. A sampled LLM judge records groundedness scores. Prometheus stores everything and one Grafana board shows all of it side by side per release.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> vLLM which many teams use to serve open models exposes a Prometheus metrics endpoint. It reports request counts and time to first token and token throughput and cache usage. Teams scrape that endpoint and combine it with application metrics from OpenTelemetry. They get serving health and AI quality signals in one store without writing a custom exporter.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below uses the OpenTelemetry Python SDK to record five kinds of AI metrics for 200 simulated calls across two releases. An in memory reader collects the result so it runs without any server. In production you would swap the reader for an OTLP exporter or a Prometheus exporter.

```python
import random
from opentelemetry.sdk.metrics import MeterProvider
from opentelemetry.sdk.metrics.export import InMemoryMetricReader

reader = InMemoryMetricReader()
provider = MeterProvider(metric_readers=[reader])
meter = provider.get_meter("support-bot")

requests = meter.create_counter("app.llm.requests", unit="{request}")
tokens = meter.create_histogram("gen_ai.client.token.usage", unit="{token}")
duration = meter.create_histogram("gen_ai.client.operation.duration", unit="s")
guardrail_hits = meter.create_counter("app.guardrail.triggers", unit="{trigger}")
groundedness = meter.create_histogram("app.eval.groundedness", unit="1")

random.seed(3)
for i in range(200):
    release = "v12" if i < 150 else "v13"
    attrs = {"app.release": release}
    requests.add(1, attrs)
    tokens.record(random.randint(300, 900), {**attrs, "gen_ai.token.type": "input"})
    tokens.record(random.randint(80, 250), {**attrs, "gen_ai.token.type": "output"})
    duration.record(random.gauss(0.9 if release == "v12" else 1.4, 0.12), attrs)
    if random.random() < 0.02:
        guardrail_hits.add(1, {**attrs, "guardrail": "pii_output"})
    if i % 10 == 0:
        groundedness.record(random.uniform(0.8, 1.0), attrs)

data = reader.get_metrics_data()
for metric in data.resource_metrics[0].scope_metrics[0].metrics:
    for point in metric.data.data_points:
        labels = ", ".join(f"{k}={v}" for k, v in sorted(point.attributes.items()))
        if hasattr(point, "bucket_counts"):
            print(f"{metric.name:33} {labels:42} count={point.count} mean={point.sum / point.count:.2f}")
        else:
            print(f"{metric.name:33} {labels:42} total={point.value}")

```

Output:

```text
app.llm.requests                  app.release=v12                            total=150
app.llm.requests                  app.release=v13                            total=50
gen_ai.client.token.usage         app.release=v12, gen_ai.token.type=input   count=150 mean=604.85
gen_ai.client.token.usage         app.release=v12, gen_ai.token.type=output  count=150 mean=162.88
gen_ai.client.token.usage         app.release=v13, gen_ai.token.type=input   count=50 mean=583.84
gen_ai.client.token.usage         app.release=v13, gen_ai.token.type=output  count=50 mean=156.00
gen_ai.client.operation.duration  app.release=v12                            count=150 mean=0.89
gen_ai.client.operation.duration  app.release=v13                            count=50 mean=1.40
app.eval.groundedness             app.release=v12                            count=15 mean=0.92
app.eval.groundedness             app.release=v13                            count=5 mean=0.93
app.guardrail.triggers            app.release=v12, guardrail=pii_output      total=3
app.guardrail.triggers            app.release=v13, guardrail=pii_output      total=2
```

### 7.2 Code explanation

- MeterProvider with InMemoryMetricReader sets up the SDK. get_meter returns a meter that creates instruments.
- Counters hold totals such as requests and guardrail triggers. Histograms hold distributions such as tokens and duration and judge scores.
- gen_ai.client.token.usage and gen_ai.client.operation.duration follow the OpenTelemetry semantic conventions for generative AI. Duration is in seconds as the convention says.
- Every measurement carries the app.release label so the output splits cleanly into v12 and v13.
- The output shows that v13 is about half a second slower per call while groundedness and token usage look similar. One query per release surfaces that.

### 7.3 Best coding practices

- Record metrics in one shared wrapper around the model client so no call is missed.
- Follow semantic conventions for names and units where they exist.
- Add the release and model labels to every AI metric.
- Never put user IDs or prompt text in metric labels.
- Use histograms for latency and tokens so you can get percentiles and not just averages.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- OpenTelemetry SDKs for Python and other languages provide counters and histograms and gauges plus exporters.
- prometheus_client is the official Prometheus library for Python.
- OpenLLMetry from Traceloop and OpenInference from Arize add automatic instrumentation for popular LLM SDKs and frameworks.

### 8.2 Frameworks

Prometheus is the most common open source metrics store and query engine. Grafana Mimir and VictoriaMetrics and Thanos scale it further. Managed options include Amazon Managed Service for Prometheus and Google Cloud Managed Service for Prometheus and Azure Monitor.

### 8.3 Tools

Grafana is the usual dashboard tool. LLM observability tools such as Langfuse and LangSmith and Arize Phoenix also compute token and cost and score metrics from traces. They complement a general metrics store rather than replace it.

### 8.4 When to use each

Use OpenTelemetry when you want one standard for metrics and traces and logs with freedom to change vendors. Use prometheus_client for a quick start in a Prometheus only setup. Use an LLM observability tool on top when you need per trace detail and evaluation scores alongside metrics.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One consistent source of truth for every monitoring signal.
- Cheap to record and fast to query.
- Release labels make before and after comparisons trivial.

### 9.2 Drawbacks

- Metrics lose per request detail so you still need traces and logs.
- High cardinality labels can explode storage cost.
- A broken pipeline silently breaks every dashboard at once.

### 9.3 Trade-offs

More labels give more ways to slice the data but cost more and slow queries. Shorter export intervals give fresher data but more load. Most teams export every 15 to 60 seconds and keep labels to a short agreed list.

### 9.4 Common mistakes

- Recording latency as an average gauge so p95 and p99 are impossible to compute.
- Using user ID or full prompt as a label.
- Mixing units such as milliseconds in one service and seconds in another.
- Forgetting the release label so changes cannot be tied to deploys.
- No alert on the pipeline itself.

---

## 10. Best Practices

### 10.1 Industry standards

OpenTelemetry is the vendor neutral standard for telemetry and is a CNCF project. Its semantic conventions for generative AI define names such as gen_ai.client.token.usage and gen_ai.client.operation.duration and attributes such as gen_ai.token.type. These conventions are still marked as in development so check the current spec when you adopt them.

### 10.2 Optimization techniques

Use recording rules to pre compute expensive queries such as p95 latency per release. Drop unused metrics at the collector. Review the top series by cardinality every month.

### 10.3 Performance recommendations

Recording a metric is an in memory update and costs microseconds. Export in the background in batches. Avoid creating new instruments inside the request path. Create them once at startup and reuse them.

---

## 11. Real Company Usage

### 11.1 vLLM

vLLM exposes Prometheus metrics for serving such as request counts and time to first token and token throughput. It ships example Grafana dashboards for them.

### 11.2 Hugging Face

Text Generation Inference from Hugging Face exposes a Prometheus metrics endpoint with queue and batch and token metrics.

### 11.3 NVIDIA

NVIDIA Triton Inference Server publishes Prometheus metrics for inference counts and latency and GPU use.

### 11.4 OpenTelemetry

The OpenTelemetry project publishes semantic conventions for generative AI covering metrics and spans for model calls. Many vendors build on them.

### 11.5 Amazon

Amazon Bedrock publishes runtime metrics to CloudWatch including invocation counts and latency and input and output token counts.

### 11.6 Grafana Labs

Grafana Labs offers Grafana and the Mimir metrics store and provides integrations for monitoring LLM applications.

### 11.7 Production architecture

A typical production setup instruments the model client and guardrails and evaluators with OpenTelemetry. A collector forwards metrics to Prometheus or a managed store. Serving engines such as vLLM are scraped directly. Grafana dashboards and alert rules read every series with shared release and model labels.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Instrument a small FastAPI chatbot with OpenTelemetry. Record request count and token usage and duration and guardrail triggers with a release label. Export to a local Prometheus and build one Grafana dashboard.

### 12.2 Step-by-step implementation

1. Create a MeterProvider at startup and define instruments once.
2. Wrap the model call to record duration and tokens from the response usage.
3. Record a guardrail trigger counter with the guardrail name as a label.
4. Export using the Prometheus exporter or OTLP to an OpenTelemetry Collector.
5. Run Prometheus and Grafana with Docker Compose and build panels for p95 duration and tokens per release.
6. Change the release label and compare the two releases on the dashboard.

### 12.3 Production-ready approach

In production use a shared instrumentation wrapper and a collector per host or cluster and a managed or scaled metrics store. Agree on names and labels across teams. Alert on the pipeline itself and review cardinality regularly.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a service that creates a new MeterProvider per request so metrics never export or memory grows without limit. Another is a worker process model such as Gunicorn with several workers where each process keeps separate counters. Use the exporter setup that your process model needs.

### 13.2 Debugging techniques

If a chart is empty check each hop. Does the service record? Does the collector receive? Does the store have the series? The OpenTelemetry Collector debug exporter and the Prometheus targets page answer these quickly.

### 13.3 Monitoring

Monitor the monitoring. Alert if a key metric such as request count stops arriving for a few minutes while the service is up. Missing data should never look like a quiet healthy system.

### 13.4 Logging

Metrics tell you what changed. Logs and traces tell you why. Include the trace ID in logs and use exemplars where supported so a point on a latency chart links to a real trace.

### 13.5 Security

Metrics endpoints can leak information such as model names and traffic levels. Do not expose them publicly. Never put personal data in labels because labels are copied into many systems and are hard to delete.

### 13.6 Cost optimization

Most metrics bills come from cardinality and retention. Drop unused series at the collector. Keep high resolution data for a few weeks and downsampled data for longer. Move per request detail to traces with sampling.

---

## 14. Summary

### 14.1 Key takeaways

- Metrics Collection is the shared pipeline for every monitoring signal.
- Use counters and histograms and gauges for the right jobs.
- Keep labels few and low in cardinality with a release label everywhere.
- OpenTelemetry provides standard names for generative AI metrics.

### 14.2 Important points to remember

- Metrics show what changed and traces and logs show why.
- Never put user IDs or prompts in labels.
- Alert when metrics stop arriving.
- The next lesson covers Alerting which turns collected metrics into notifications for the right people.

### 14.3 Quick revision

Metrics Collection records AI system events as labelled time series through a shared SDK and pipeline. Choose the right metric types and follow naming conventions and keep cardinality low. Every dashboard and alert depends on it. The next lesson covers Alerting which turns collected metrics into notifications for the right people.

