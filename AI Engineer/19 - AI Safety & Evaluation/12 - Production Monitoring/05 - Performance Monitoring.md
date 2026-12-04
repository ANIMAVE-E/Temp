# Performance Monitoring

*AI Engineer › AI Safety & Evaluation › Production Monitoring* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/performance-monitoring

Regression Detection covered in the previous lesson tracked answer quality against a baseline. This lesson covers Performance Monitoring a completely separate dimension tracking how fast and resource-efficient a deployed model actually runs under real load.

![A model running fast enough and using resources efficiently under real load performance monitoring tracking speed and resource usage not answer quality a fast efficient system real users never have to wait on](../images/performance-monitoring/1785974544516-295487312.png)

*This is exactly what performance monitoring tracks: speed and resource efficiency under real load a completely different dimension from answer quality.*

---

## 1. Introduction

### 1.1 What is it?

Performance Monitoring tracks how fast a deployed model responds how many requests it handles and how hard its resources are working under real live load. For LLM systems that means latency percentiles time to first token output speed in tokens per second error rates and GPU or API quota usage.

### 1.2 Why does it exist?

Regression Detection covered in the previous lesson tracked answer quality against a baseline. Performance Monitoring exists as a completely separate dimension since a perfectly accurate answer that arrives too slowly still fails a real user.

### 1.3 Why should you learn it?

A perfectly accurate answer that arrives too slowly still fails the real user. LLM workloads are also unusual: response time depends on prompt and output length and GPUs can saturate suddenly when long requests pile up. Performance monitoring catches these problems before they cause a real widespread outage.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant kitchen that produces perfectly correct orders but takes an hour to deliver each one will still lose customers even though nothing was actually wrong with the food. Performance monitoring watches for that same speed and efficiency problem in a deployed model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's model consistently passed every quality check yet users complained about slow response times during peak hours. Performance monitoring revealed resource bottlenecks that quality checks alone would never have caught.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Regression Detection covered in the previous lesson focuses entirely on answer quality. Performance Monitoring is needed because speed and resource efficiency are a completely separate equally important dimension of a system real users depend on.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Latency | How long a request takes from arrival to the complete response |
| Percentile (p50 p95 p99) | The value below which 50 95 or 99 percent of requests fall. p95 and p99 show the slow tail that averages hide |
| Time to first token (TTFT) | How long a streaming user waits before the first word appears |
| Output speed | Tokens generated per second after the first token. Also measured as time per output token |
| Throughput | How many requests or tokens a system handles per unit of time |
| Saturation | How close a resource such as GPU memory or a provider rate limit is to its maximum |
| SLO | Service level objective: a target such as p95 latency under 3 seconds for 99 percent of five minute windows |

### 3.2 Fundamental principles

Regression Detection covered in the previous lesson tracks answer quality against a baseline. Performance Monitoring tracks speed and resource usage which is a completely separate dimension. Google's SRE practice summarises what to watch as four golden signals: latency traffic errors and saturation. Always look at percentiles not averages because a few very slow requests can ruin the experience for real users while the average still looks fine.

![Regression Detection covered in the previous lesson tracking answer quality against a baseline compared with Performance Monitoring tracking speed and resource usage a completely separate dimension](../images/performance-monitoring/1785974546260-972438887.png)

*This comparison shows exactly how performance monitoring addresses a distinct separate dimension from answer quality.*

### 3.3 Important components

- Latency percentiles for the full request and for each step such as retrieval and generation.
- Time to first token and output tokens per second for streaming LLM responses.
- Traffic: requests and tokens per minute.
- Errors: timeouts 5xx responses and provider rate limit errors such as HTTP 429.
- Saturation: GPU utilisation GPU memory and KV cache usage queue length or remaining API quota.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Real requests flow through the deployed model under live load.
> - Response time throughput and resource usage get measured continuously.
> - These performance numbers are checked for whether they stay within acceptable expected limits.
> - Numbers within limits mean efficient operation a breach flags a performance problem for investigation.

### 4.2 Internal processing

Each service records a timing and status for every request usually as histogram metrics rather than raw values. A metrics system such as Prometheus scrapes these every few seconds and computes percentiles over short windows. Dashboards plot them and alert rules compare them with SLO targets. A breach that lasts several minutes pages the on call engineer or triggers autoscaling.

![Real requests flow through the deployed model under live load response time throughput and resource usage getting measured continuously checking if these performance numbers stay within acceptable expected limits the system running efficiently serving real users without delay if yes a performance problem getting flagged for investigation and optimization if no](../images/performance-monitoring/1785974547943-598788043.png)

*This flow is exactly the practical process behind tracking and acting on real-world speed and resource efficiency.*

### 4.3 Data flow

Performance Monitoring matters separately from quality monitoring because a perfectly accurate answer that arrives too slowly still fails the real user. It catches resource problems before they cause a real widespread outage and it complements Regression Detection covered in the previous lesson along a completely different dimension.

![Why performance monitoring matters separately from quality monitoring including a perfectly accurate answer that arrives too slowly still failing the real user catching resource problems before they cause a real widespread outage and complementing Regression Detection covered in the previous lesson along a completely different dimension](../images/performance-monitoring/1785974549616-262473957.png)

*Recognizing these benefits together is exactly why performance monitoring runs alongside not instead of quality-focused monitoring.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Live traffic flows through every layer of the production system and latency throughput and resource metrics get collected at every layer. Metrics get compared against defined performance targets continuously and a breach of those targets triggers alerts for immediate investigation.

![Live traffic flowing through every layer of the production system latency throughput and resource metrics getting collected at every layer metrics getting compared against defined performance targets continuously a breach of those targets triggering alerts for immediate investigation](../images/performance-monitoring/1785974551240-500488681.png)

*This end-to-end view is exactly how performance monitoring tracks system health across every layer of a production deployment.*

### 5.2 Component interaction

- The next lesson covers Safety Monitoring tracking safety-related metrics continuously in production.
- It complements Regression Detection covered in the previous lesson along a completely different dimension.
- It connects to Latency Monitoring and Cost Monitoring both covered earlier in Deployment & LLMOps.

### 5.3 Scalability considerations

Performance monitoring must itself scale efficiently. Use histogram metrics that are aggregated in the process instead of logging every raw latency to a database. Keep metric labels low cardinality such as model name and route and never user ID or prompt text or the metrics store will explode in size.

### 5.4 Where it fits in production

Performance monitoring runs continuously across every layer of a production system feeding into dashboards and automated alerts.

---

## 6. Examples

### 6.1 Beginner example

Averages hide slow requests. In the ten latencies below nine are around half a second and one took over four seconds. The average says 850 ms which matches no real request while p95 shows the tail clearly.

```python
import numpy as np

latencies_ms = [420, 450, 460, 470, 480, 490, 500, 510, 520, 4200]

if __name__ == "__main__":
    print("Average:", round(np.mean(latencies_ms)), "ms")
    print("p50:", round(np.percentile(latencies_ms, 50)), "ms")
    print("p95:", round(np.percentile(latencies_ms, 95)), "ms")

# Output:
# Average: 850 ms
# p50: 485 ms
# p95: 2544 ms
```

### 6.2 Intermediate example

For streaming chat the user cares about two numbers: how long until the first token appears and how fast the rest arrives. The example measures both on a simulated stream. The same measure_stream function works on a real streaming client.

```python
import time

def fake_llm_stream(n_tokens=40, first_token_delay=0.30, per_token=0.01):
    time.sleep(first_token_delay)
    for i in range(n_tokens):
        if i:
            time.sleep(per_token)
        yield f"tok{i} "

def measure_stream(stream):
    start = time.perf_counter()
    first_token_at = None
    count = 0
    for _ in stream:
        if first_token_at is None:
            first_token_at = time.perf_counter()
        count += 1
    end = time.perf_counter()
    ttft = first_token_at - start
    tokens_per_second = (count - 1) / (end - first_token_at)
    return ttft, end - start, tokens_per_second

if __name__ == "__main__":
    ttft, total, tps = measure_stream(fake_llm_stream())
    print(f"Time to first token: {ttft:.2f}s")
    print(f"Total time: {total:.2f}s")
    print(f"Output speed: about {tps:.0f} tokens per second")

# Example output (timings vary slightly by machine because sleep has overhead):
# Time to first token: 0.30s
# Total time: 0.79s
# Output speed: about 80 tokens per second
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An exam results day brought five times the normal traffic to an education chatbot. The performance dashboard showed p95 time to first token rising from 0.6 to 2 seconds while GPU memory hit 95 percent because many long prompts were queued. The autoscaler added replicas and the team also capped prompt length for that day. The service stayed up while quality metrics never changed which shows why speed needs its own monitoring.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that summarises a five minute window of requests and checks it against SLO targets for p95 latency p95 time to first token error rate and GPU saturation.

```python
import numpy as np
import pandas as pd

SLO = {"p95_latency_ms": 3000, "p95_ttft_ms": 800, "error_rate": 0.01, "gpu_util_max": 0.90}

rng = np.random.default_rng(1)

def simulate_window(n, ttft_mean, gen_mean, error_rate, gpu_util):
    ttft = rng.gamma(4, ttft_mean / 4, n)
    total = ttft + rng.gamma(4, gen_mean / 4, n)
    errors = rng.random(n) < error_rate
    return pd.DataFrame({"ttft_ms": ttft, "latency_ms": total, "error": errors, "gpu_util": gpu_util})

def check_window(name, df, minutes=5):
    report = {
        "requests_per_min": len(df) / minutes,
        "p50_latency_ms": df["latency_ms"].quantile(0.50),
        "p95_latency_ms": df["latency_ms"].quantile(0.95),
        "p95_ttft_ms": df["ttft_ms"].quantile(0.95),
        "error_rate": df["error"].mean(),
        "gpu_util": df["gpu_util"].iloc[0],
    }
    breaches = []
    if report["p95_latency_ms"] > SLO["p95_latency_ms"]:
        breaches.append("p95 latency")
    if report["p95_ttft_ms"] > SLO["p95_ttft_ms"]:
        breaches.append("p95 time to first token")
    if report["error_rate"] > SLO["error_rate"]:
        breaches.append("error rate")
    if report["gpu_util"] > SLO["gpu_util_max"]:
        breaches.append("GPU saturation")
    print(f"{name}: {report['requests_per_min']:.0f} req/min | p50 {report['p50_latency_ms']:.0f} ms | "
          f"p95 {report['p95_latency_ms']:.0f} ms | p95 TTFT {report['p95_ttft_ms']:.0f} ms | "
          f"errors {report['error_rate']:.1%} | GPU {report['gpu_util']:.0%}")
    print("  breaches:", breaches or "none")

if __name__ == "__main__":
    check_window("Normal 5 min", simulate_window(600, ttft_mean=350, gen_mean=1200, error_rate=0.002, gpu_util=0.65))
    check_window("Peak 5 min", simulate_window(1500, ttft_mean=900, gen_mean=1500, error_rate=0.02, gpu_util=0.97))

# Output:
# Normal 5 min: 120 req/min | p50 1474 ms | p95 2695 ms | p95 TTFT 627 ms | errors 0.2% | GPU 65%
#   breaches: none
# Peak 5 min: 300 req/min | p50 2283 ms | p95 3885 ms | p95 TTFT 1684 ms | errors 1.7% | GPU 97%
#   breaches: ['p95 latency', 'p95 time to first token', 'error rate', 'GPU saturation']
```

### 7.2 Code explanation

- SLO holds the targets. Real teams set them from user research and capacity tests.
- simulate_window creates request records with time to first token total latency errors and GPU utilisation.
- check_window computes traffic p50 and p95 latency p95 time to first token and error rate and lists every target that is breached.
- The normal window passes. The peak window breaches all four targets which shows that latency errors and saturation usually rise together under load.

### 7.3 Best coding practices

- Track multiple performance dimensions together: latency traffic errors and saturation.
- Report p95 and p99 rather than only averages.
- Measure time to first token separately for streaming endpoints.
- Set performance targets based on real user expectations and system capacity.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Prometheus with the prometheus_client Python library and Grafana for metrics and dashboards.
- OpenTelemetry for metrics and traces from the same instrumentation.
- LLM serving engines such as vLLM expose Prometheus metrics like time to first token and KV cache usage and NVIDIA's DCGM exporter provides GPU metrics.
- Load testing tools such as Locust and k6 to measure performance before real traffic arrives.

### 8.2 Frameworks

Latency Monitoring and Cost Monitoring both covered earlier in Deployment & LLMOps provide closely related foundational techniques.

### 8.3 Tools

Autoscaling covered earlier in Deployment & LLMOps often responds directly to signals from performance monitoring.

### 8.4 When to use each

Use Regression Detection covered in the previous lesson for answer quality. Use Performance Monitoring specifically for speed and resource efficiency.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A perfectly accurate answer that arrives too slowly still fails the real user.
- Catches resource problems before they cause a real widespread outage.

### 9.2 Drawbacks

- Performance monitoring itself adds some overhead to the system being monitored.
- Setting appropriate performance targets requires understanding real user expectations well.

### 9.3 Trade-offs

Performance monitoring trades some added monitoring overhead for essential visibility into speed and resource health.

### 9.4 Common mistakes

- Only tracking answer quality while ignoring speed and resource efficiency entirely.
- Setting performance targets without understanding real user expectations for response time.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice tracks latency throughput and resource usage continuously alongside quality metrics.

### 10.2 Optimization techniques

Combine performance monitoring with autoscaling to respond automatically to real-time resource pressure.

### 10.3 Performance recommendations

Set performance targets based on real user expectations adjusting them as the product and its usage evolve.

---

## 11. Real Company Usage

### 11.1 Google SRE

Google's Site Reliability Engineering book defines the four golden signals of latency traffic errors and saturation that many teams use as their performance monitoring checklist.

### 11.2 Google research

The 2013 paper The Tail at Scale by Jeffrey Dean and Luiz Andre Barroso showed why tail latency matters in large systems where one request fans out to many servers.

### 11.3 Netflix

Netflix open sourced Atlas its in-memory time series system for operational metrics. Netflix engineer Brendan Gregg also popularised the USE method of checking utilisation saturation and errors for every resource.

### 11.4 Uber

Uber open sourced M3 the metrics platform it built to store and query very large volumes of time series data for monitoring its services.

### 11.5 vLLM

The open source vLLM inference engine exposes serving metrics such as request latency time to first token and GPU KV cache usage so teams can monitor LLM performance with Prometheus and Grafana.

### 11.6 Production architecture

A typical production architecture records histogram metrics at the gateway retrieval service and model server scrapes them into Prometheus shows p50 p95 and p99 on Grafana dashboards and connects SLO alerts to on call paging and autoscaling.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a performance monitoring approach for a hypothetical deployed model.

### 12.2 Step-by-step implementation

1. Define SLO targets for p95 latency and p95 time to first token for a hypothetical chat assistant.
2. Simulate or record a few hundred streaming responses and measure time to first token total time and tokens per second.
3. Compute p50 p95 and p99 per five minute window and compare them with the targets.
4. Decide what should happen on a breach: page someone scale up or shed load.

### 12.3 Production-ready approach

A production-ready approach continuously tracks multiple performance dimensions connects to autoscaling and alerts the team automatically on a breach.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is monitoring only average performance which misses tail latency spikes that significantly affect some real users. Another is measuring only total time for streaming responses which hides a slow first token.

### 13.2 Debugging techniques

When a performance problem is flagged investigate specific slow requests to understand the real underlying bottleneck.

### 13.3 Monitoring

Track performance metrics continuously on a dashboard including both average and tail latency measurements.

### 13.4 Logging

Log detailed performance metrics for every request supporting later investigation of specific slow cases.

### 13.5 Security

Performance signals can reveal abuse. A sudden jump in tokens per request or requests from one API key often means a scraper or a denial of wallet attack. Pair performance alerts with rate limiting and per key quotas.

### 13.6 Cost optimization

Catching a resource inefficiency through performance monitoring often directly reduces real infrastructure cost.

---

## 14. Summary

### 14.1 Key takeaways

- Performance Monitoring tracks speed traffic errors and saturation separate from answer quality.
- Use percentiles and time to first token not just average latency.
- It complements Regression Detection covered in the previous lesson along a distinct dimension.

### 14.2 Important points to remember

- Track multiple performance dimensions together not just one metric.
- Set SLO targets based on real user expectations and alert on sustained breaches.
- The next lesson covers Safety Monitoring tracking safety-related metrics continuously in production.

### 14.3 Quick revision

Performance Monitoring tracks how fast and resource-efficient a deployed model runs using latency percentiles time to first token throughput errors and saturation. It is a completely separate dimension from answer quality. The next lesson covers Safety Monitoring tracking safety-related metrics continuously in production.

