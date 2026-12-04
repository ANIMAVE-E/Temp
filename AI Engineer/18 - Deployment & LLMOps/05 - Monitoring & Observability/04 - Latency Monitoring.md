# Latency Monitoring

*AI Engineer › Deployment & LLMOps › Monitoring & Observability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/latency-monitoring

Tracing covered in the previous lesson showed where time goes inside one request. This lesson covers Latency Monitoring which tracks how long requests take across all users all the time. For LLM applications that means more than one number. You will measure time to first token and time per output token and end to end time and watch their percentiles rather than their averages.

![A real user waiting for a response after sending a request latency monitoring tracking exactly how long that wait actually is a clear continuous picture of how fast the system feels to real users](../images/latency-monitoring/1785947832565-959529336.png)

*This is exactly what latency monitoring provides: a continuous honest picture of how fast the system actually feels to real users.*

---

## 1. Introduction

### 1.1 What is it?

Latency is the time between a user sending a request and getting the response. Latency Monitoring records that time for every request and reports it as percentiles such as P50 and P95 and P99 broken down by model and route. It also alerts when those numbers move past agreed targets.

LLM apps usually stream their answers so users feel two kinds of waiting. The first is the wait before anything appears on screen. The second is how fast the text then flows. These are measured separately because they have different causes and different fixes.

### 1.2 Why does it exist?

An average hides the users who suffer most. If 95 requests take half a second and 5 take ten seconds the average is about one second and looks healthy while one user in twenty is waiting long enough to give up. LLM latency also varies with prompt length and answer length and server load so one overall number tells you very little. Latency Monitoring exists to show the full distribution and separate those causes.

### 1.3 Why should you learn it?

Speed is one of the first things users notice about an AI feature. Latency targets also drive big engineering choices such as which model to use and whether to stream and how many GPUs to run. Being able to say our P95 time to first token went from 0.8 to 2.1 seconds after the 4 PM deploy is how teams find and fix problems quickly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> At a busy restaurant two different waits annoy you. One is how long before the first dish arrives. The other is the gap between dishes once the meal starts. A restaurant that brings the starter in two minutes and then makes you wait forty minutes for the main course still feels slow. LLM apps work the same way. Time to first token is the starter and time per output token is the gap between dishes.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Kolkata edtech company tracked only average response time for its AI tutor and it stayed near 2 seconds. Complaints still came in every evening. When they switched to percentiles they found P99 time to first token reached 9 seconds between 7 PM and 10 PM because requests queued on their GPU server during peak study hours. Adding one more replica for those hours fixed the complaints. The average had never shown the problem.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Metrics covered earlier in this module give you histograms. Latency Monitoring is the discipline of choosing the right latency measures for an LLM app and reading them as percentiles and tying them to targets and alerts.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| P50 or median | Half of requests are faster than this value |
| P95 and P99 | 95 or 99 percent of requests are faster than this value. They describe the slow tail |
| Time to first token or TTFT | Time from sending the request to receiving the first output token. Includes network and queueing and reading the prompt |
| Time per output token or TPOT | Average gap between output tokens once streaming starts. Also called inter token latency |
| End to end latency | Time until the full response is complete. Roughly TTFT plus TPOT times the number of output tokens |
| Tail latency | The slow end of the distribution usually P95 and above |
| Latency SLO | A target such as P95 TTFT under 1.5 seconds over 28 days |

### 3.2 Fundamental principles

Always look at a distribution. Track at least P50 for the typical user and P95 or P99 for the unlucky ones. A rising P99 with a flat P50 usually means something affects a subset of requests such as long prompts or one slow replica or retries.

For LLMs split the request into parts. TTFT grows with queueing and with prompt length because the model must read the whole prompt first. TPOT depends on the model size and GPU and how many requests share the GPU. End to end latency grows with answer length so a long answer is not necessarily a slow system. Comparing TTFT and TPOT tells you which part got worse.

![Watching only the average latency hiding how slow the worst requests actually are compared with latency monitoring with percentiles revealing the full range including the worst cases](../images/latency-monitoring/1785947834609-973670805.png)

*This comparison shows exactly why percentiles matter more than a single average when monitoring real user-facing latency.*

### 3.3 Important components

- Timing code at the point where the user waits such as the API server or the client SDK wrapper.
- Histograms for TTFT and TPOT and end to end time labelled by model and route.
- Percentile queries and dashboards that show P50 and P95 and P99 over time.
- Latency SLOs and alerts on sustained breaches rather than single slow requests.
- Traces from the previous lesson to explain individual slow requests.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Record the start time when the request reaches your server.
> - Record when the first token arrives from the model and observe TTFT.
> - Count tokens as they stream and record the end time.
> - Observe end to end time and TPOT into histograms with model and route labels.
> - Compute percentiles over a time window on a dashboard.
> - Alert when a percentile stays above its target for several minutes.

### 4.2 Internal processing

Exact percentiles need every value sorted which is too costly at scale. Monitoring systems estimate them instead. Prometheus histograms count requests per bucket and histogram_quantile estimates a percentile by interpolating inside the bucket where it falls. The estimate is only as good as the buckets so put bucket boundaries near your targets. Other tools use sketches such as t-digest or DDSketch which keep a small summary with a known error.

![Every request's start and end time recorded the duration between them calculated as that request's latency latencies aggregated into percentiles not just a single average dashboards and alerts reflecting the real range of user experience](../images/latency-monitoring/1785947836274-377148917.png)

*This flow is exactly the practical process behind honestly measuring and reporting real user-facing latency.*

### 4.3 Data flow

Timing starts at the edge of your system and ends when the last byte is sent. Each request contributes one observation per histogram. Every scrape ships the bucket counts to the time series database. Dashboards query rates of bucket counts over a window such as 5 minutes to draw percentile lines. Slow requests also carry a trace ID in logs so you can open the exact trace behind a spike.

![Why latency monitoring matters for real user experience including directly reflecting how fast or slow the system feels to real users percentiles revealing the worst cases an average alone would hide and supporting alerting before slow responses become a widespread problem](../images/latency-monitoring/1785947838059-343496895.png)

*Recognizing these benefits together is exactly why percentile-based latency monitoring became standard for user-facing systems.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Users call the API gateway which forwards to the application server. The server streams from the model provider or your own model server and records TTFT and TPOT and end to end time. Model servers such as vLLM report their own queue time and TTFT. Prometheus collects both sides and Grafana shows them together so you can tell whether slowness comes from your code or the model or the queue in front of it.

![Many real user requests hitting a production deployment each request's latency measured and recorded continuously latencies aggregated into percentiles like P50 P95 and P99 a dashboard showing both typical and worst-case latency at a glance](../images/latency-monitoring/1785947839914-170912160.png)

*This end-to-end view is exactly how latency monitoring turns individual request timings into an honest picture of real user experience.*

### 5.2 Component interaction

- This builds on Metrics which gave you histograms and Tracing from the previous lesson which explains individual slow requests.
- GPU Deployment and Serverless Deployment from the Deployment module are common sources of latency through queueing and cold starts.
- Batching and Caching from the earlier Inference Optimization module are the usual fixes for TTFT and throughput problems.
- The next lesson covers Cost Monitoring which tracks what all these tokens and GPUs cost.

### 5.3 Scalability considerations

Never store every raw latency value in memory to compute percentiles. Use histograms or sketches which use fixed memory. When you combine data from many pods sum the bucket counts first and then compute the percentile. Averaging each pod's P99 gives a wrong answer.

### 5.4 Where it fits in production

Every user facing LLM endpoint should have TTFT and end to end percentiles on its main dashboard with an SLO and an alert. Batch jobs care about throughput and total completion time instead. Agents that make several model and tool calls per request need per step timings in traces as well as the overall number.

---

## 6. Examples

### 6.1 Beginner example

Start by computing percentiles correctly. The nearest rank method takes the value at position ceil of p times n in the sorted list. NumPy interpolates between neighbouring values by default so the two can differ when there are few samples.

```python
import math

import numpy as np


def percentile(values, p):
    ordered = sorted(values)
    rank = math.ceil(p / 100 * len(ordered))
    return ordered[max(rank, 1) - 1]


latencies = [0.10, 0.12, 0.11, 0.15, 0.13, 0.90, 0.14, 0.12, 0.11, 0.13]
for p in (50, 95, 99):
    print(f"p{p}: nearest rank {percentile(latencies, p):.2f} s, numpy {np.percentile(latencies, p):.2f} s")
print(f"mean: {np.mean(latencies):.2f} s")
```

Output:

```text
p50: nearest rank 0.12 s, numpy 0.12 s
p95: nearest rank 0.90 s, numpy 0.56 s
p99: nearest rank 0.90 s, numpy 0.83 s
mean: 0.20 s

```

With only ten samples one slow request decides P95 and P99. Small samples give unstable tail percentiles so look at windows with hundreds of requests or more before trusting P99.

### 6.2 Intermediate example

Now separate TTFT from TPOT. The stream below uses a simulated clock so the output is the same on every run. In real code measure passes time.perf_counter by default.

```python
import time


class SimulatedClock:
    def __init__(self):
        self.now = 0.0

    def __call__(self):
        return self.now


def simulated_stream(clock, wait_before_first=0.6, tokens=10, per_token=0.04):
    clock.now += wait_before_first
    for i in range(tokens):
        if i:
            clock.now += per_token
        yield f"tok{i} "


def measure(stream, clock=time.perf_counter):
    start = clock()
    first = None
    count = 0
    for _ in stream:
        count += 1
        if first is None:
            first = clock()
    end = clock()
    return {
        "ttft_s": round(first - start, 2),
        "tpot_ms": round((end - first) / max(count - 1, 1) * 1000, 1),
        "e2e_s": round(end - start, 2),
        "tokens": count,
    }


clock = SimulatedClock()
print("short answer:", measure(simulated_stream(clock, tokens=20), clock))
print("long answer: ", measure(simulated_stream(clock, tokens=400), clock))
print("busy server: ", measure(simulated_stream(clock, wait_before_first=3.0, tokens=20), clock))
```

Output:

```text
short answer: {'ttft_s': 0.6, 'tpot_ms': 40.0, 'e2e_s': 1.36, 'tokens': 20}
long answer:  {'ttft_s': 0.6, 'tpot_ms': 40.0, 'e2e_s': 16.56, 'tokens': 400}
busy server:  {'ttft_s': 3.0, 'tpot_ms': 40.0, 'e2e_s': 3.76, 'tokens': 20}

```

The long answer has a big end to end time but the same TTFT and TPOT so the system is healthy and the answer is just long. The busy server case has a normal TPOT but TTFT jumped to 3 seconds which points to queueing or a long prompt. End to end time alone could not tell these apart.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A customer support copilot sets two SLOs. P95 TTFT under 1.5 seconds and P95 TPOT under 60 ms. A dashboard shows both by model next to the model server queue length. One Monday P95 TTFT rose to 4 seconds while TPOT stayed flat. The queue panel showed a backlog after a marketing email doubled traffic. The autoscaler limit was raised and TTFT recovered within 15 minutes.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a reusable wrapper that records TTFT and TPOT and end to end time for any stream of chunks into Prometheus histograms. The demo at the bottom feeds it three simulated streams and prints selected buckets.

```python
import time

from prometheus_client import CollectorRegistry, Histogram, disable_created_metrics, generate_latest

disable_created_metrics()
registry = CollectorRegistry()
TTFT = Histogram("llm_time_to_first_token_seconds", "Time to first token", ["model"],
                 buckets=(0.25, 0.5, 1, 2, 4, 8), registry=registry)
TPOT = Histogram("llm_time_per_output_token_seconds", "Average gap between output tokens", ["model"],
                 buckets=(0.01, 0.025, 0.05, 0.1, 0.2), registry=registry)
E2E = Histogram("llm_request_seconds", "End to end request time", ["model"],
                buckets=(1, 2, 4, 8, 16, 32), registry=registry)


def stream_with_latency(chunks, model, clock=time.perf_counter):
    start = clock()
    first = None
    count = 0
    try:
        for chunk in chunks:
            if first is None:
                first = clock()
                TTFT.labels(model=model).observe(first - start)
            count += 1
            yield chunk
    finally:
        end = clock()
        E2E.labels(model=model).observe(end - start)
        if first is not None and count > 1:
            TPOT.labels(model=model).observe((end - first) / (count - 1))


if __name__ == "__main__":
    class Clock:
        now = 0.0

        def __call__(self):
            return self.now

    clock = Clock()

    def provider_stream(wait, tokens, gap):
        clock.now += wait
        for i in range(tokens):
            if i:
                clock.now += gap
            yield "x"

    for wait, tokens in [(0.4, 50), (0.7, 120), (5.0, 60)]:
        "".join(stream_with_latency(provider_stream(wait, tokens, 0.03), "chat-small", clock))

    for line in generate_latest(registry).decode().splitlines():
        if "_bucket" in line and ('le="1.0"' in line or 'le="0.05"' in line or 'le="4.0"' in line):
            print(line)
```

Output:

```text
llm_time_to_first_token_seconds_bucket{le="1.0",model="chat-small"} 2.0
llm_time_to_first_token_seconds_bucket{le="4.0",model="chat-small"} 2.0
llm_time_per_output_token_seconds_bucket{le="0.05",model="chat-small"} 3.0
llm_request_seconds_bucket{le="1.0",model="chat-small"} 0.0
llm_request_seconds_bucket{le="4.0",model="chat-small"} 1.0

```

Two of three requests had TTFT under 1 second and the third waited 5 seconds. All three streamed at 30 ms per chunk. To use the wrapper with a real provider save it as llm_latency.py and wrap the text chunks of a streaming call. The model name comes from an environment variable.

```python
import os

from openai import OpenAI

from llm_latency import stream_with_latency

MODEL = os.environ["CHAT_MODEL"]
client = OpenAI()

stream = client.chat.completions.create(
    model=MODEL,
    messages=[{"role": "user", "content": "Give me three tips for a system design interview."}],
    stream=True,
)


def text_chunks(events):
    for event in events:
        if event.choices and event.choices[0].delta.content:
            yield event.choices[0].delta.content


for piece in stream_with_latency(text_chunks(stream), MODEL):
    print(piece, end="", flush=True)
```

A useful PromQL query for the dashboard is the P95 TTFT per model.

```text
histogram_quantile(0.95, sum by (le, model) (rate(llm_time_to_first_token_seconds_bucket[5m])))

```

### 7.2 Code explanation

- TTFT is observed the moment the first chunk arrives so it captures queueing and prompt processing.
- The finally block records end to end time even when the client disconnects or the stream raises an error.
- TPOT is the time after the first chunk divided by the remaining chunks. Providers may send several tokens per chunk so treat it as time per chunk unless you count tokens exactly.
- Buckets are chosen around realistic targets. TTFT buckets stop at 8 seconds and end to end buckets reach 32 seconds for long answers.
- The clock parameter makes the function testable with a simulated clock while production uses time.perf_counter.
- histogram_quantile sums buckets across all pods before estimating the percentile which is the correct way to combine them.

### 7.3 Best coding practices

- Measure with a monotonic clock such as time.perf_counter and not time.time.
- Record latency for failed and cancelled requests too.
- Label by model and route but never by user or prompt.
- Place bucket boundaries close to your SLO targets so percentile estimates are accurate where it matters.
- Log the trace ID with slow requests so you can jump from a dashboard spike to an example.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- prometheus_client and the OpenTelemetry SDK for recording latency histograms in Python.
- vLLM and other serving engines which export TTFT and inter token latency and queue time metrics.
- Load testing tools such as Locust and k6 and the benchmark scripts that ship with serving engines for measuring latency under load.

### 8.2 Frameworks

Prometheus and Grafana are the common open source stack for latency dashboards and SLO alerts. Application performance monitoring platforms such as Datadog and New Relic and Grafana Cloud add percentiles and SLO tracking out of the box. LLM observability tools such as Langfuse and LangSmith show per call latency inside traces.

### 8.3 Tools

Alertmanager or Grafana alerting fire on SLO breaches. Sloth and Pyrra generate Prometheus SLO rules and error budget dashboards. Synthetic checks send a fixed prompt every minute from outside your network to measure what users see.

### 8.4 When to use each

| Measure | What it tells you |
|---|---|
| TTFT P95 | How long users stare at an empty screen. Sensitive to queueing and long prompts |
| TPOT P95 | How smoothly text streams. Sensitive to GPU load and model size |
| End to end P95 | Total wait for non streaming APIs and agent steps |
| P50 | Typical experience and a baseline for spotting regressions |
| P99 | Worst regular experience. Needs enough traffic to be stable |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Shows the slow tail that averages hide.
- Separates queueing and prompt processing problems from generation speed problems.
- Gives clear targets for capacity and model choices.
- Catches regressions after deploys within minutes.

### 9.2 Drawbacks

- Percentiles from histograms are estimates that depend on bucket choice.
- Tail percentiles are noisy at low traffic.
- Answer length strongly affects end to end time which can mislead without TTFT and TPOT.
- Poorly tuned alerts cause alert fatigue.

### 9.3 Trade-offs

More buckets give more accurate percentiles but more time series. Tighter latency targets need more GPUs or smaller models and so cost more. Streaming lowers perceived latency without changing total time. Every latency target should be weighed against its infrastructure cost.

### 9.4 Common mistakes

- Alerting on average latency.
- Averaging P99 values from different pods instead of merging histograms.
- Treating long answers as slow responses because only end to end time is tracked.
- Measuring only inside the model server and missing time spent in your own retrieval or gateway.
- Using time.time which can jump when the system clock is adjusted.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice tracks P50 and P95 and P99 for every user facing endpoint and sets SLOs over a rolling window such as 28 days. LLM serving benchmarks report TTFT and TPOT or inter token latency alongside throughput.

### 10.2 Optimization techniques

To cut TTFT reduce queueing with more replicas and shorten prompts and use prefix caching for shared system prompts. To cut TPOT use a smaller or quantized model or a faster GPU or lower batch sizes. To cut end to end time limit maximum output tokens and ask for concise answers.

### 10.3 Performance recommendations

Set targets from user research rather than guesses. Many chat products aim for first text in about a second. Review targets when you change models because a larger model may need different numbers.

---

## 11. Real Company Usage

### 11.1 vLLM

vLLM exports time to first token and inter token latency and queue time as Prometheus metrics and its benchmark scripts report the same measures which is why they appear in most LLM serving comparisons.

### 11.2 NVIDIA

NVIDIA's documentation for LLM inference benchmarking defines time to first token and inter token latency and end to end latency as the core measures this lesson uses.

### 11.3 Google SRE

Google's Site Reliability Engineering books explain why latency should be tracked as a distribution and tied to SLOs and error budgets rather than averages.

### 11.4 Prometheus

Prometheus documents how histogram_quantile estimates percentiles from buckets and why buckets should sit near the values you care about.

### 11.5 Datadog

Datadog published the DDSketch algorithm which computes percentiles with a guaranteed relative error using fixed memory and is used for latency distributions at scale.

### 11.6 OpenTelemetry

The OpenTelemetry GenAI semantic conventions include metrics for time to first token and time per output token so different tools report LLM latency the same way.

### 11.7 Production architecture

A typical setup records TTFT and TPOT and end to end histograms in the application and pulls model server queue metrics alongside. Grafana shows P50 and P95 and P99 per model with the SLO line drawn in. Alerts fire on sustained breaches and link to traces of the slowest requests.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Add latency monitoring to a streaming LLM endpoint and use it to explain one slowdown that you create on purpose.

### 12.2 Step-by-step implementation

1. Wrap your streaming endpoint with the stream_with_latency function from section 7.1.
2. Expose /metrics and scrape it with Prometheus.
3. Build Grafana panels for P50 and P95 and P99 of TTFT and TPOT and end to end time.
4. Send steady traffic and then send a burst large enough to queue requests.
5. Watch which measure moves and explain why using the panels.
6. Set an alert on P95 TTFT and confirm it fires during the burst and resolves after.

### 12.3 Production-ready approach

A production ready setup has written SLOs for TTFT and end to end latency and alert rules on sustained breaches. It keeps dashboards that show latency next to traffic and queue length and attaches trace IDs to slow request logs.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include starting the timer after the request was already queued and forgetting to observe latency when a stream errors out. Another is buckets that stop at 10 seconds so every long LLM answer falls into +Inf and P99 becomes meaningless.

### 13.2 Debugging techniques

When P95 rises first check whether TTFT or TPOT moved. TTFT up with TPOT flat points to queueing or longer prompts. TPOT up points to GPU load or a model change. Then open traces for a few of the slowest requests from that window.

### 13.3 Monitoring

Watch P50 and P95 and P99 together with traffic and error rate. Add per model and per route panels so one slow model does not hide in a combined line.

### 13.4 Logging

Log latency fields and token counts and trace IDs for every request. Keep full detail for slow requests so you can compare them with fast ones.

### 13.5 Security

A sudden latency rise together with a traffic spike from a few clients can be abuse or a denial of service attempt. Rate limiting covered later in this course protects latency for everyone else.

### 13.6 Cost optimization

Each step down in latency usually costs more GPUs or a pricier model. Agree on targets that users actually need and avoid over provisioning for a P99 that nobody notices.

---

## 14. Summary

### 14.1 Key takeaways

- Track latency as percentiles not averages.
- For LLMs measure TTFT and TPOT and end to end time separately.
- TTFT reflects queueing and prompt length and TPOT reflects generation speed.
- Use histograms with sensible buckets and merge them before computing percentiles.

### 14.2 Important points to remember

- Tail percentiles need enough samples to be trustworthy.
- Record latency for failed requests too.
- Tie alerts to SLOs and sustained breaches.
- The next lesson covers Cost Monitoring which tracks what every token and GPU hour costs.

### 14.3 Quick revision

Latency Monitoring tracks TTFT and TPOT and end to end time as P50 and P95 and P99 percentiles with SLOs and alerts. Splitting the measures shows whether slowness comes from queueing or prompts or generation speed. The next lesson covers Cost Monitoring which tracks what every token and GPU hour costs.

