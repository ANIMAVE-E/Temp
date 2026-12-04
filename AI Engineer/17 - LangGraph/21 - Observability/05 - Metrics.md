# Metrics

*AI Engineer › LangGraph › Observability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/metrics-2

Tracing gave visibility into one specific request. Metrics answer a different question. They aggregate many requests into numbers over time such as p95 latency total cost and error rate. These are the trends a team needs to judge a system's overall health and not just one run.

A single trace tells you what happened in one case. A metric tells you what typically happens and whether that is getting better or worse. That is the difference between debugging one incident and understanding overall system health.

![Many individual traces aggregated into numbers average latency cost and error rate over time](../images/metrics-2/1786091400939-317126806.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team relying only on individual trace inspection discovered that its agent's response time had crept up over several weeks only when a customer complained. A longer system prompt and an extra retrieval step had each added a little time. A p95 latency chart with an alert would have shown the trend weeks earlier.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Looking at individual traces cannot reveal a gradual trend such as slowly rising latency or cost across thousands of requests. Only aggregated metrics tracked over time surface it early.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Metrics turn many individual requests into trends over time. They raise the alarm before a real problem reaches customers and traces then explain the cause.

---

## 2. Core Concepts

### 2.1 Latency and why percentiles beat averages

Latency is how long a request takes. An average hides the slow tail. If 18 requests take about 0.8 seconds and 2 take 9 seconds the average is about 1.7 seconds which describes nobody. Percentiles are better. p50 is the median and p95 is the time that 95 percent of requests finish within. LLM apps have long tails because of retries long outputs and slow tool calls so p95 and p99 matter most.

### 2.2 Cost from token usage

Model providers charge per input and output token. LangChain chat models put the counts on each AIMessage in usage_metadata with input_tokens output_tokens and total_tokens. Multiply by your provider's current price per million tokens and sum per request. This connects to the provider choices in Module 7 and turns them into an ongoing operational number.

### 2.3 Error rate how often things fail

Error rate is failed requests divided by all requests. Track it alongside how often Module 20's recovery paths fire such as retries and fallbacks. A rising fallback rate with a flat error rate means the primary provider is struggling even though users are still served.

### 2.4 Counters histograms and gauges

Monitoring systems such as Prometheus store three main metric types. A counter only goes up such as total requests or total errors. A histogram records the distribution of values such as latency so percentiles can be computed. A gauge goes up and down such as requests in progress. Rates and trends come from comparing these values over time.

### 2.5 Trend over snapshot

The value of metrics comes from watching them change over time and not from a single number. Google's Site Reliability Engineering book names four golden signals to watch for any service: latency traffic errors and saturation. For an agent add tokens per request and the number of loop iterations or tool calls per run because a looping agent quietly multiplies both cost and latency.

| Metric | Type | What it reveals |
|---|---|---|
| Latency p50 and p95 | Histogram | How long requests typically and worst case take |
| Tokens and cost per request | Counter | What requests cost given Module 7's provider choices |
| Error rate | Counter | How often requests fail despite Module 20's error handling |
| Fallback and retry count | Counter | How often recovery paths fire |
| Requests in progress | Gauge | How loaded the service is right now |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow tracking metrics over time**
> 
> - Record latency token usage and outcome for every request and for each node if you need per-step detail.
> - Aggregate these over time windows such as per minute per hour and per day.
> - Plot trends on a dashboard and watch for gradual drift as well as sudden spikes.
> - Set alerts on meaningful thresholds such as p95 above 8 seconds for 10 minutes so an issue is caught before customers report it.

![One trace showing what happened in this specific request versus a metric showing a trend across thousands of requests](../images/metrics-2/1786091402976-992256009.png)

---

## 4. Architecture & System Design

### 4.1 Metrics as the proactive layer

Metrics are the proactive layer of observability. They catch a trend before it becomes a customer-reported incident and tracing then helps investigate it.

Keep metric labels low in cardinality. Labels such as node name model and environment are fine. Never use thread_id or user_id as a metric label because every new value creates a new time series and can overload the metrics store. Per-user detail belongs in logs and traces.

---

## 5. Examples

### 5.1 A simple example

Average versus percentiles on 20 latency samples where two requests hit a slow tool call.

```python
import math

def percentile(values, p):
    ordered = sorted(values)
    rank = math.ceil(p / 100 * len(ordered))
    return ordered[rank - 1]

latencies_ms = [820, 790, 910, 760, 880, 850, 800, 830, 9400, 870,
                810, 790, 905, 840, 860, 780, 825, 8800, 815, 845]

average = sum(latencies_ms) / len(latencies_ms)
print(f"average: {average:.0f} ms")
print(f"p50:     {percentile(latencies_ms, 50)} ms")
print(f"p95:     {percentile(latencies_ms, 95)} ms")
print(f"slow requests over 5 s: {sum(1 for x in latencies_ms if x > 5000)} of {len(latencies_ms)}")
```

```text
average: 1659 ms
p50:     830 ms
p95:     8800 ms
slow requests over 5 s: 2 of 20
```

The average of 1659 ms matches no real request. p50 shows the normal experience and p95 exposes the slow tail. The percentile function uses the nearest-rank method: sort the values and take the value at position ceil(p/100 x n).

### 5.2 A slightly bigger example

Cost per request from usage_metadata. A fake model returns an AIMessage with realistic token counts so the example runs without an API key. The prices are example values. Use your provider's current price list.

```python
from typing import TypedDict
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, START, END

PRICE_PER_MILLION = {"input": 0.15, "output": 0.60}
usage_log = []

def fake_model(question: str) -> AIMessage:
    words = len(question.split())
    return AIMessage(
        content="Here is your answer.",
        usage_metadata={"input_tokens": 400 + words * 2, "output_tokens": 120, "total_tokens": 520 + words * 2},
    )

class State(TypedDict):
    question: str
    answer: str

def answer(state: State) -> dict:
    message = fake_model(state["question"])
    usage_log.append(message.usage_metadata)
    return {"answer": message.content}

builder = StateGraph(State)
builder.add_node("answer", answer)
builder.add_edge(START, "answer")
builder.add_edge("answer", END)
graph = builder.compile()

for q in ["Where is my order?", "Can I change the delivery address for order 7781?", "Refund status please"]:
    graph.invoke({"question": q, "answer": ""})

input_tokens = sum(u["input_tokens"] for u in usage_log)
output_tokens = sum(u["output_tokens"] for u in usage_log)
cost = input_tokens / 1e6 * PRICE_PER_MILLION["input"] + output_tokens / 1e6 * PRICE_PER_MILLION["output"]
print(f"requests: {len(usage_log)}  input tokens: {input_tokens}  output tokens: {output_tokens}")
print(f"total cost: ${cost:.6f}  per request: ${cost / len(usage_log):.6f}")
```

```text
requests: 3  input tokens: 1232  output tokens: 360
total cost: $0.000401  per request: $0.000134
```

Input tokens dominate here because of the 400 token prompt sent with every question. That is typical and why the system prompt length shows up directly in the cost metric.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer support platform can track p95 latency average cost per conversation and error rate on a live dashboard. An alert that fires when the error rate crosses a threshold catches a provider degradation within minutes instead of waiting for complaints to pile up.

---

## 6. Code Implementation

A simple metrics collector tracking error rate and latency percentiles across ten graph invocations. time.perf_counter is used because it is the right clock for measuring durations.

```python
import math
import random
import time
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

random.seed(7)
metrics = {"latencies_ms": [], "successes": 0, "failures": 0}

class State(TypedDict):
    input_value: int
    output_value: int

def process(state: State) -> dict:
    time.sleep(random.choice([0.01, 0.01, 0.01, 0.05]))
    if state["input_value"] < 0:
        raise ValueError("Negative input not allowed")
    return {"output_value": state["input_value"] * 2}

builder = StateGraph(State)
builder.add_node("process", process)
builder.add_edge(START, "process")
builder.add_edge("process", END)
graph = builder.compile()

def percentile(values, p):
    ordered = sorted(values)
    return ordered[math.ceil(p / 100 * len(ordered)) - 1]

test_inputs = [5, 10, -3, 8, 15, 4, 9, 12, -1, 7]
for value in test_inputs:
    start = time.perf_counter()
    try:
        graph.invoke({"input_value": value, "output_value": 0})
        metrics["successes"] += 1
    except ValueError:
        metrics["failures"] += 1
    metrics["latencies_ms"].append((time.perf_counter() - start) * 1000)

total = metrics["successes"] + metrics["failures"]
print(f"Requests: {total}")
print(f"Error rate: {metrics['failures'] / total:.1%}")
print(f"p50 latency: {percentile(metrics['latencies_ms'], 50):.0f} ms")
print(f"p95 latency: {percentile(metrics['latencies_ms'], 95):.0f} ms")
```

The output starts with Requests: 10 and Error rate: 20.0% because two inputs are negative. The p50 and p95 lines show roughly 13 ms and 55 ms because one in four calls sleeps longer. Your exact milliseconds will differ slightly.

---

## 7. Libraries & Ecosystem

- LangSmith's monitoring charts which show latency error rate and token cost for traced projects.
- prometheus_client for exposing counters and histograms from a Python service with Grafana for dashboards.
- OpenTelemetry metrics for a vendor-neutral way to send the same numbers to Datadog New Relic or a cloud monitoring service.
- usage_metadata on LangChain AIMessage objects as the source of token counts.
- Module 20's error handling paths as the natural place to count retries and fallbacks.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Surfaces gradual trends early before they become customer-facing incidents.
- Gives an aggregate picture of system health and not just isolated requests.
- Enables alerting on thresholds so real issues are caught quickly.

### 8.2 Limitations

- Metrics alone do not explain why a trend is happening. Traces and logs are still needed for root-cause work.
- A full setup needs a metrics store dashboards and alert rules beyond LangSmith's built-in charts.
- In-process lists like the ones in these examples are lost on restart and are per worker. Production systems export to a shared metrics store.

### 8.3 Alternatives to consider

To investigate a specific problem once a metric reveals it the earlier Tracing and LangSmith Integration topics provide the per-request detail.

---

## 9. Best Practices

- Track p50 and p95 latency tokens and cost per request and error rate as a baseline for any production graph.
- Prefer percentiles over averages for latency.
- Watch trends over time and not just snapshots.
- Set alert thresholds that catch real issues without constant false alarms and keep labels low in cardinality.

---

## 10. Real Company Usage

Google's Site Reliability Engineering book popularised the four golden signals of latency traffic errors and saturation which most monitoring dashboards still follow.

Prometheus with Grafana is a widely used open source metrics stack and the prometheus_client Python library exposes counters gauges and histograms from any Python service including a FastAPI app serving a LangGraph agent.

LLM observability tools such as LangSmith and Langfuse show token usage and cost per trace and aggregate them over time because cost is a first-class metric for LLM applications.

---

## 11. Hands-on Project

Here is a working per-node metrics wrapper. It counts calls and failures and records durations for each node. One query triggers a failure in the retrieve node.

```python
import math
import time
from collections import defaultdict
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

node_metrics = defaultdict(lambda: {"durations_ms": [], "failures": 0, "calls": 0})

def track(node_name, func):
    def wrapped(state):
        start = time.perf_counter()
        node_metrics[node_name]["calls"] += 1
        try:
            return func(state)
        except Exception:
            node_metrics[node_name]["failures"] += 1
            raise
        finally:
            node_metrics[node_name]["durations_ms"].append((time.perf_counter() - start) * 1000)
    return wrapped

def percentile(values, p):
    ordered = sorted(values)
    return ordered[math.ceil(p / 100 * len(ordered)) - 1]

class State(TypedDict):
    query: str
    docs: list
    answer: str

def retrieve(state: State) -> dict:
    time.sleep(0.02)
    if "crash" in state["query"]:
        raise ConnectionError("Vector store unreachable")
    return {"docs": ["doc-1", "doc-2"]}

def generate(state: State) -> dict:
    time.sleep(0.06)
    return {"answer": f"Answer from {len(state['docs'])} docs"}

builder = StateGraph(State)
builder.add_node("retrieve", track("retrieve", retrieve))
builder.add_node("generate", track("generate", generate))
builder.add_edge(START, "retrieve")
builder.add_edge("retrieve", "generate")
builder.add_edge("generate", END)
graph = builder.compile()

queries = ["refund policy", "delivery time", "crash test", "gst invoice", "cancel order"]
for q in queries:
    try:
        graph.invoke({"query": q, "docs": [], "answer": ""})
    except ConnectionError:
        pass

for node_name, data in node_metrics.items():
    error_rate = data["failures"] / data["calls"]
    p95 = percentile(data["durations_ms"], 95)
    print(f"{node_name:9} calls={data['calls']} errors={error_rate:.0%} p95={p95:.0f}ms")
```

Running it prints something close to this:

```text
retrieve  calls=5 errors=20% p95=25ms
generate  calls=4 errors=0% p95=65ms
```

retrieve ran five times and failed once so the generate node only ran four times. generate is the slower step at about 65 ms because of its sleep. With real traffic this per-node view shows which step is the bottleneck and which step is failing. Note that the wrapper only accepts state. If a node also needs config: RunnableConfig the wrapper must accept and pass it too.

---

## 12. Production Tips & Debugging

- Track latency percentiles cost and error rate for every production graph and watch the trends.
- Set alerts on meaningful thresholds and avoid alerts that fire so often they get ignored.
- Use metrics to learn that a problem exists and then tracing to learn why.
- Count retries fallbacks and loop iterations because they drive both cost and latency.

> **Common mistake**
> 
> Relying only on individual trace inspection and missing a gradual trend such as slowly rising latency or a creeping error rate. A second mistake is alerting on average latency which stays calm while the slowest 5 percent of users wait ten times longer.

---

## 13. Summary

Metrics aggregate many requests into trends over time: latency percentiles cost and error rate. They surface gradual issues that individual trace inspection would miss.

- Prefer p95 over averages and compute cost from usage_metadata token counts.
- Combine metrics for early trend detection with tracing for root-cause investigation.
- The next topic Debugging covers practical techniques for diagnosing a problem once it has been found.

