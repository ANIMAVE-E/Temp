# Metrics

*AI Engineer › Deployment & LLMOps › Monitoring & Observability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/metrics

Logging covered in the previous lesson records what happened in each individual request. This lesson covers Metrics which are numbers counted and measured continuously across all requests such as requests per second and error rate and latency and tokens used. Metrics power the dashboards and alerts that tell a team their LLM application is healthy or in trouble.

![A running model deployment doing work constantly every second metrics continuously recording numbers describing that behavior a dashboard showing exactly how the system is performing right now](../images/metrics/1785947655112-78581552.png)

*This is exactly what metrics provide: a continuous numeric picture of how a running system is actually performing.*

---

## 1. Introduction

### 1.1 What is it?

A metric is a named number measured over time. llm_requests_total might count every call to your chat endpoint and llm_request_seconds might record how long each one took. A monitoring system collects these numbers every few seconds and stores them as time series so you can ask questions like how many errors per minute did we have during the last hour.

Metrics are aggregated by design. They do not store the text of a prompt or the details of one failure. That is what logs and traces are for. In exchange they are cheap to store for months and fast to query and easy to alert on.

### 1.2 Why does it exist?

A busy LLM app can produce millions of log lines a day. Reading them to answer is the app slower than yesterday is not practical. Metrics compress that activity into a few numbers per minute. A single chart can then show that error rate jumped from 0.2 percent to 4 percent at 2:15 PM right after a deploy.

### 1.3 Why should you learn it?

Every alert that wakes an engineer up and every dashboard shown in an incident call is built on metrics. Latency Monitoring and Cost Monitoring and Error Monitoring later in this module are specific groups of metrics. Getting metric types and labels right here makes all of them easier.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A car dashboard does not show a log of every spark plug firing. It shows speed and fuel and engine temperature as a few numbers that update continuously. One glance tells you whether to keep driving or pull over. Metrics are that dashboard for a production system.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Gurugram travel startup ran an LLM trip planner. Users said it felt slow but the team could not prove it because they only had logs. They added a latency histogram and a token counter. Within a day the dashboard showed that a prompt change had doubled output tokens and that slow responses matched exactly. Trimming the prompt brought both numbers back down.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Logs answer what happened in this one request. Metrics answer how the whole system is behaving right now and how that compares with last week. You need both but alerts and trends need metrics.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Counter | A number that only goes up such as total requests or total tokens. You usually look at its rate per second |
| Gauge | A number that can go up and down such as requests in flight or GPU memory used |
| Histogram | Counts of observations in buckets such as how many requests took under 0.5 s or 1 s or 2 s. Percentiles are estimated from it |
| Label | A key value pair that splits a metric such as model or route or status |
| Cardinality | The number of distinct label combinations. High cardinality makes metrics slow and expensive |
| Scrape | The monitoring system pulling the current metric values from a /metrics endpoint every few seconds |
| SLI and SLO | A service level indicator is a measured number such as success rate. A service level objective is the target for it such as 99.5 percent |

### 3.2 Fundamental principles

Pick the type by what the number means. Things that happen are counters. Things that are levels are gauges. Things whose spread matters such as durations and token counts are histograms. Averages hide problems so durations should almost always be histograms.

A common starting set is the RED method for every service. Rate is requests per second. Errors is failed requests per second. Duration is the latency distribution. For LLM apps add tokens in and out and time to first token and cost because these drive both user experience and the bill.

![Logging covered in the previous lesson giving detailed records of individual events one at a time compared with metrics giving aggregated numbers summarizing behavior across many events at once](../images/metrics/1785947657080-860034275.png)

*This comparison shows exactly how metrics complement logging giving a summarized view logs alone cannot provide.*

### 3.3 Important components

- Instrumentation in the application that creates and updates metrics such as the prometheus_client library or the OpenTelemetry SDK.
- An endpoint or exporter that exposes current values usually at /metrics.
- A time series database such as Prometheus that scrapes and stores the values.
- A query language such as PromQL to compute rates and percentiles.
- Dashboards in Grafana and alert rules that notify the on call engineer.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The application increments counters and records histogram observations as it handles requests.
> - It exposes the current totals at /metrics.
> - Prometheus scrapes that endpoint every 15 to 30 seconds and stores each value with a timestamp.
> - Queries turn raw counters into rates and histograms into percentiles.
> - Dashboards show the results and alert rules fire when a value stays past a threshold.

### 4.2 Internal processing

Inside the process a counter is just a number in memory that only increases. A histogram keeps one counter per bucket plus a total count and a running sum. Nothing about individual requests is stored. When Prometheus scrapes it reads these totals. Rates come from comparing two scrapes. If a counter went from 1,000 to 1,600 in 60 seconds the rate is 10 requests per second.

![The deployed model handling requests continuously each request's outcome recorded as a numeric metric metrics aggregated over time into rates averages and counts a dashboard displaying these aggregated metrics updated continuously](../images/metrics/1785947658907-398652396.png)

*This flow is exactly the practical process behind turning individual request outcomes into a live useful dashboard.*

### 4.3 Data flow

Data flows one way. The app updates numbers in memory. The scraper pulls them on a schedule. The time series database keeps them for weeks or months. Dashboards and alert rules query the database. With OpenTelemetry the app can instead push metrics to a collector which forwards them to Prometheus or a hosted backend. Either way the app never blocks a user request to send metrics.

![Why metrics matter for understanding production system health including summarizing behavior across many requests not just one at a time making trends and anomalies visible at a glance and supporting alerting automatically when a number crosses a threshold](../images/metrics/1785947660699-896712109.png)

*Recognizing these benefits together is exactly why metrics are the backbone of production monitoring dashboards.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Each model server and API pod exposes /metrics. GPU nodes run a GPU exporter. Prometheus scrapes all of them and stores the series. Grafana reads from Prometheus for dashboards. Alertmanager receives fired alerts and routes them to Slack or PagerDuty or email based on severity.

![A production model deployment handling real traffic metrics emitted continuously as requests are processed a metrics system collecting and aggregating these numbers over time a dashboard and alerting system giving real-time visibility into system health](../images/metrics/1785947662298-111169651.png)

*This end-to-end view is exactly how metrics flow from individual requests into the dashboards a production team actually watches.*

### 5.2 Component interaction

- Logging from the previous lesson gives detail on individual events. Metrics tell you when and where to look in the logs.
- The next lesson covers Tracing which follows one request through every service and model call.
- Latency Monitoring and Cost Monitoring and Error Monitoring later in this module each build on the metric types from this lesson.
- Kubernetes and GPU Deployment from the Deployment module expose pod and GPU metrics that sit next to your application metrics.

### 5.3 Scalability considerations

The main scaling risk is cardinality. Each distinct label combination is a separate time series. A label with 10 models and 5 routes and 3 statuses gives 150 series which is fine. A label containing user ID or full prompt text creates millions of series and can bring down the metrics system. Keep labels to small fixed sets and put per user detail in logs or traces.

### 5.4 Where it fits in production

Every production service should expose RED metrics and every LLM service should add token and cost metrics. These feed a service dashboard and a small number of alerts tied to user impact such as error rate above 2 percent for 5 minutes or P95 latency above the target for 10 minutes.

---

## 6. Examples

### 6.1 Beginner example

Here are the three main metric types with the prometheus_client library. A private registry keeps the output short and disable_created_metrics hides timestamp lines.

```python
from prometheus_client import CollectorRegistry, Counter, Gauge, Histogram, disable_created_metrics, generate_latest

disable_created_metrics()
registry = CollectorRegistry()

requests_total = Counter("llm_requests_total", "LLM requests handled", ["route", "status"], registry=registry)
in_flight = Gauge("llm_requests_in_flight", "Requests being processed right now", registry=registry)
latency = Histogram("llm_request_seconds", "End to end request time", buckets=(0.5, 1, 2, 5), registry=registry)

for seconds, status in [(0.4, "ok"), (1.3, "ok"), (0.9, "ok"), (6.0, "error")]:
    in_flight.inc()
    latency.observe(seconds)
    requests_total.labels(route="/chat", status=status).inc()
    in_flight.dec()

for line in generate_latest(registry).decode().splitlines():
    if not line.startswith("#"):
        print(line)
```

Output:

```text
llm_requests_total{route="/chat",status="ok"} 3.0
llm_requests_total{route="/chat",status="error"} 1.0
llm_requests_in_flight 0.0
llm_request_seconds_bucket{le="0.5"} 1.0
llm_request_seconds_bucket{le="1.0"} 2.0
llm_request_seconds_bucket{le="2.0"} 3.0
llm_request_seconds_bucket{le="5.0"} 3.0
llm_request_seconds_bucket{le="+Inf"} 4.0
llm_request_seconds_count 4.0
llm_request_seconds_sum 8.6

```

Histogram buckets are cumulative. The 2.0 bucket counts every request that took 2 seconds or less. The 6 second error request only appears in +Inf which tells you your largest bucket is too small for real LLM latencies.

### 6.2 Intermediate example

Why histograms and not averages? Here 95 requests are fast and 5 take about 10 seconds which is typical when a few prompts produce very long answers.

```python
import random

random.seed(7)
fast = [round(random.uniform(0.3, 0.8), 2) for _ in range(95)]
slow = [round(random.uniform(8, 12), 2) for _ in range(5)]
latencies = sorted(fast + slow)

average = sum(latencies) / len(latencies)
p50 = latencies[49]
p95 = latencies[94]
p99 = latencies[98]

print(f"average {average:.2f} s")
print(f"p50 {p50:.2f} s  p95 {p95:.2f} s  p99 {p99:.2f} s")
print(f"requests slower than 5 s: {sum(x > 5 for x in latencies)} of {len(latencies)}")
```

Output:

```text
average 1.02 s
p50 0.54 s  p95 0.80 s  p99 11.54 s
requests slower than 5 s: 5 of 100

```

The average of about 1 second looks fine and even P95 looks fine. Only P99 shows that one user in twenty waits over 8 seconds. In Prometheus you would read the same thing with queries like these.

```text
sum(rate(llm_requests_total{status="error"}[5m])) / sum(rate(llm_requests_total[5m]))
histogram_quantile(0.99, sum by (le) (rate(llm_request_seconds_bucket[5m])))
sum by (model, kind) (rate(llm_tokens_total[1h])) * 3600

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team running a RAG assistant keeps one Grafana dashboard with six panels. Requests per second and error rate by model. P50 and P95 and P99 latency. Time to first token. Input and output tokens per hour. Estimated cost per hour. Two alerts are on. Error rate above 2 percent for 5 minutes and P95 latency above 6 seconds for 10 minutes. Everything else is for investigation not paging.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a FastAPI LLM endpoint instrumented with request and token counters and a latency histogram labelled by model. The /metrics route is mounted for Prometheus to scrape. call_llm is a stand in for a real provider call so the example runs offline.

```python
import time

from fastapi import FastAPI, HTTPException
from prometheus_client import CollectorRegistry, Counter, Histogram, disable_created_metrics, make_asgi_app
from pydantic import BaseModel

disable_created_metrics()
registry = CollectorRegistry()

REQUESTS = Counter("llm_requests_total", "LLM calls", ["model", "status"], registry=registry)
TOKENS = Counter("llm_tokens_total", "Tokens used", ["model", "kind"], registry=registry)
LATENCY = Histogram(
    "llm_request_seconds", "LLM call time", ["model"],
    buckets=(0.25, 0.5, 1, 2, 4, 8, 16), registry=registry,
)

app = FastAPI()
app.mount("/metrics", make_asgi_app(registry=registry))


class Question(BaseModel):
    text: str


def call_llm(model, prompt):
    if "crash" in prompt:
        raise TimeoutError("provider timed out")
    answer = "Refunds reach your account in 5 to 7 working days."
    return answer, {"input_tokens": len(prompt.split()) + 40, "output_tokens": len(answer.split())}


@app.post("/ask")
def ask(question: Question):
    model = "small-chat-v1"
    start = time.perf_counter()
    try:
        answer, usage = call_llm(model, question.text)
    except TimeoutError:
        REQUESTS.labels(model=model, status="error").inc()
        raise HTTPException(status_code=504, detail="upstream timeout")
    finally:
        LATENCY.labels(model=model).observe(time.perf_counter() - start)
    REQUESTS.labels(model=model, status="ok").inc()
    TOKENS.labels(model=model, kind="input").inc(usage["input_tokens"])
    TOKENS.labels(model=model, kind="output").inc(usage["output_tokens"])
    return {"answer": answer}


if __name__ == "__main__":
    from fastapi.testclient import TestClient

    client = TestClient(app)
    for text in ["When will my refund arrive", "Is UPI refund faster", "crash please"]:
        response = client.post("/ask", json={"text": text})
        print(response.status_code, response.json())
    body = client.get("/metrics/").text
    for line in body.splitlines():
        if line.startswith(("llm_requests_total", "llm_tokens_total", "llm_request_seconds_count")):
            print(line)
```

Output:

```text
200 {'answer': 'Refunds reach your account in 5 to 7 working days.'}
200 {'answer': 'Refunds reach your account in 5 to 7 working days.'}
504 {'detail': 'upstream timeout'}
llm_requests_total{model="small-chat-v1",status="ok"} 2.0
llm_requests_total{model="small-chat-v1",status="error"} 1.0
llm_tokens_total{kind="input",model="small-chat-v1"} 89.0
llm_tokens_total{kind="output",model="small-chat-v1"} 20.0
llm_request_seconds_count{model="small-chat-v1"} 3.0

```

### 7.2 Code explanation

- Counter with labels model and status lets you compute error rate per model. Both label sets are small and fixed.
- TOKENS counts input and output tokens separately because providers price them differently and output tokens drive latency.
- LATENCY uses buckets up to 16 seconds because LLM calls are much slower than normal API calls. Default buckets stop at 10 seconds.
- The finally block records latency for failed calls too. Leaving failures out would make latency look better than reality.
- make_asgi_app exposes the registry so Prometheus can scrape /metrics.
- With a real provider you read token counts from the usage field of the response instead of counting words.

### 7.3 Best coding practices

- Name metrics with a unit suffix such as _seconds or _total or _bytes.
- Keep labels to small fixed sets such as model and route and status. Never use user ID or prompt text as a label.
- Use histograms for durations and token counts and choose buckets that cover real LLM ranges.
- Record metrics for failures as well as successes.
- Create metric objects once at start-up and not inside the request handler.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- prometheus_client for Python which provides Counter and Gauge and Histogram and a /metrics endpoint.
- The OpenTelemetry SDK which records metrics and exports them to many backends. Its GenAI semantic conventions define names such as gen_ai.client.token.usage and gen_ai.client.operation.duration.
- Serving engines such as vLLM which expose their own Prometheus metrics for queue length and time to first token and tokens per second.

### 8.2 Frameworks

Prometheus with Grafana is the most common open source stack and Kubernetes clusters often run it through the kube-prometheus-stack Helm chart. Hosted options include Grafana Cloud and Datadog and New Relic and cloud provider services such as Amazon CloudWatch and Google Cloud Monitoring. LLM observability tools such as Langfuse and LangSmith also show token and cost metrics per trace.

### 8.3 Tools

Alertmanager routes Prometheus alerts. The NVIDIA DCGM exporter provides GPU metrics. The OpenTelemetry Collector receives and converts metrics between formats. Grafana provides dashboards and its own alerting.

### 8.4 When to use each

| Question | Use |
|---|---|
| How many requests or errors or tokens | Counter and its rate |
| How many requests are in progress or how much memory is used | Gauge |
| How long requests take or how many tokens a response uses | Histogram |
| Why did this particular request fail | Logs from the previous lesson |
| Which step of this request was slow | Traces from the next lesson |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Cheap to store and fast to query over long periods.
- Show trends and sudden changes at a glance.
- Ideal for alerting on user impact.
- Make before and after comparisons around deploys easy.

### 9.2 Drawbacks

- Do not explain why one request failed.
- Poor label choices can explode cardinality and cost.
- Averages and badly chosen buckets can hide real problems.
- Counters reset when a process restarts which queries must handle with functions such as rate.

### 9.3 Trade-offs

Metrics trade per request detail for scale and speed. More labels give finer breakdowns but multiply the number of series. More histogram buckets give more accurate percentiles but cost more storage. Start small and add detail when a real question needs it.

### 9.4 Common mistakes

- Tracking only average latency.
- Adding user ID or session ID or prompt text as a label.
- Using default histogram buckets that end before typical LLM response times.
- Alerting on every metric so the team learns to ignore alerts.
- Not recording metrics for failed requests.

---

## 10. Best Practices

### 10.1 Industry standards

The RED method for services and the USE method of utilisation and saturation and errors for resources such as GPUs are widely used. Google's Site Reliability Engineering book describes the four golden signals of latency and traffic and errors and saturation. Alerts are tied to SLOs that reflect what users feel.

### 10.2 Optimization techniques

Use recording rules in Prometheus to precompute expensive queries such as percentiles over many pods. Drop unused metrics at scrape time. Keep high resolution data for days and downsampled data for months.

### 10.3 Performance recommendations

Updating a counter takes well under a microsecond so instrumentation cost is tiny compared with an LLM call. The real cost is in storage and queries so control cardinality and scrape intervals rather than avoiding instrumentation.

---

## 11. Real Company Usage

### 11.1 Prometheus

Prometheus began at SoundCloud and is now a graduated CNCF project. Its pull based scraping and its counter and gauge and histogram types and PromQL are the standard this lesson follows.

### 11.2 Google SRE

Google's Site Reliability Engineering book made the four golden signals of latency and traffic and errors and saturation a common starting point for service metrics.

### 11.3 OpenTelemetry

OpenTelemetry is a CNCF project that standardises metrics and traces and logs. Its GenAI semantic conventions define shared metric names for LLM token usage and operation duration.

### 11.4 vLLM

vLLM exposes a Prometheus metrics endpoint with values such as running and waiting requests and time to first token so LLM serving can be monitored with the same stack as other services.

### 11.5 Grafana

Grafana is the most common open source dashboard tool for Prometheus metrics and is also offered as a hosted service.

### 11.6 Langfuse and LangSmith

LLM observability tools such as Langfuse and LangSmith record token usage and cost and latency for each LLM call and show them as metrics alongside traces.

### 11.7 Production architecture

A typical setup has every API pod and model server exposing /metrics. Prometheus or an OpenTelemetry Collector gathers them along with GPU and Kubernetes metrics. Grafana dashboards show RED and token and cost panels per model. A few SLO based alerts go to the on call engineer.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Instrument an LLM endpoint with RED and token metrics and build a dashboard that would let you spot a slow or failing model within five minutes.

### 12.2 Step-by-step implementation

1. Start from the code in section 7.1 and replace call_llm with a real or local model call that returns usage.
2. Run Prometheus locally with a scrape config pointing at your /metrics endpoint.
3. Send a mix of normal and failing requests with a small load script.
4. Write PromQL queries for error rate and P95 latency and output tokens per hour.
5. Build a Grafana dashboard with those panels.
6. Add one alert rule for error rate above 2 percent for 5 minutes and trigger it on purpose.

### 12.3 Production-ready approach

A production ready setup reviews label cardinality in code review and documents every metric with its unit and meaning. It keeps alerts few and tied to SLOs and links each alert to a dashboard and a runbook.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include a metric that stops updating because the scrape target moved and a counter that is incremented twice per request. Another is a histogram created inside the handler which raises a duplicate registration error or silently creates a new object each time.

### 13.2 Debugging techniques

Open the /metrics endpoint in a browser and check the raw numbers. In Prometheus check the targets page to confirm scrapes succeed. Query the raw counter before applying rate to see whether it is moving at all.

### 13.3 Monitoring

Monitor the monitoring. Alert when a scrape target is down since the up metric becomes 0. Watch the number of active series in Prometheus so a cardinality explosion is caught early.

### 13.4 Logging

Pair each metric spike with logs. Include the same model and route values in log fields that you use as metric labels so you can jump from a dashboard panel to the matching log lines.

### 13.5 Security

Do not expose /metrics publicly because metric names and labels reveal internal structure and traffic volume. Never put personal data or prompt text in labels. Restrict dashboard access to the team.

### 13.6 Cost optimization

Hosted metric services usually bill by active series or data points. Remove unused metrics and high cardinality labels. Increase the scrape interval for slow changing values.

---

## 14. Summary

### 14.1 Key takeaways

- Metrics are numbers measured over time and summarise all requests.
- Counters count events and gauges show levels and histograms capture distributions.
- Use RED metrics for every service and add tokens and cost for LLM apps.
- Keep labels low cardinality and use percentiles from histograms instead of averages.

### 14.2 Important points to remember

- Never use user ID or prompt text as a label.
- Choose histogram buckets that cover real LLM latencies.
- Alert on a few user facing signals tied to SLOs.
- The next lesson covers Tracing which follows one request through every step of the system.

### 14.3 Quick revision

Metrics turn every request into counters and gauges and histograms that Prometheus scrapes and Grafana charts. They show trends and drive alerts while logs and traces give detail. The next lesson covers Tracing which follows one request through every step of the system.

