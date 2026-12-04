# Latency

*AI Engineer › AI Safety & Evaluation › Agent Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/latency

Answer Correctness in the previous lesson closed out the quality side of RAG evaluation. This lesson covers Latency measuring how long a user actually waits for a full RAG pipeline's response from retrieval all the way through generation.

![A real user waiting for a RAG system's full response retrieval through generation latency measuring exactly how long that full end-to-end wait actually takes a clear number showing whether real users get fast usable answers](../images/latency/1785963855237-475556020.png)

*This is exactly what latency measures: the real full wait a user actually experiences from query submission to final answer.*

---

## 1. Introduction

### 1.1 What is it?

Latency measures how long a user waits for a RAG pipeline's response. For a chat interface that streams tokens two numbers matter. Time to first token (TTFT) is how long until the first word appears on screen. Total latency is how long until the full answer has arrived. Both are reported as percentiles such as p50 and p95 rather than as an average.

### 1.2 Why does it exist?

Answer Correctness covered earlier checks whether the final answer is actually right. Latency exists to check a different equally real concern: how long the user actually waited to receive that answer at all.

### 1.3 Why should you learn it?

This connects directly to Latency Monitoring covered earlier in Deployment and LLMOps applying that same concept specifically to a full multi-stage RAG pipeline.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A perfectly correct answer that takes five minutes to arrive still frustrates someone who needed it quickly even though the content itself was flawless. Latency measures a RAG system for that same real cost of making a user wait.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's RAG system produced excellent correct answers confirmed by Answer Correctness covered earlier but users complained about slow response times. Measuring latency across the full pipeline revealed exactly where the real delay was happening.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Answer Correctness covered earlier only checks the final content. Latency is needed to check the equally real user experience factor of how long they actually had to wait for that content.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| End to end latency | The total time from query submission to the last token of the answer |
| Time to first token (TTFT) | Time from submission until the first token is shown which is what a streaming user feels first |
| Per stage latency | The time each pipeline stage takes on its own: query embedding and vector search and reranking and generation |
| p50 and p95 | The latency that 50 percent and 95 percent of requests stay under |
| Bottleneck | The stage responsible for most of the overall delay |

### 3.2 Fundamental principles

Answer Correctness covered earlier checks whether the final answer is right. Latency measures how long the user waited for it. In a RAG pipeline the generation step usually dominates total latency because the LLM produces tokens one by one. Retrieval mostly affects TTFT because nothing can be generated until the context is ready. A slow vector search or a reranker over too many chunks shows up as a long blank wait before streaming even starts.

![Answer Correctness covered earlier checking whether the final answer is actually right compared with Latency measuring how long the user actually waited to receive that answer at all](../images/latency/1785963857260-325274811.png)

*This comparison shows exactly why latency matters as a distinct real user-experience factor separate from content correctness.*

### 3.3 Important components

- End-to-end latency the total time from query to final answer.
- Per-stage latency the time each individual pipeline step takes.
- The bottleneck the specific stage responsible for most of the delay.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A user submits a query into the full RAG pipeline.
> - Time is measured across retrieval context assembly and generation together.
> - The total elapsed time until the final answer returns is recorded.
> - A latency measurement reflects the real full wait a user actually experienced.

### 4.2 Internal processing

Each stage is wrapped in a timer that uses a monotonic clock such as time.perf_counter in Python. The timer records a start and an end for each step: embedding the query and searching the index and reranking and calling the LLM. For streaming responses the moment the first chunk arrives is recorded as TTFT. All timings for one request are attached to its trace id so they can be added up and compared.

![A user submitting a query into the full RAG pipeline time measured across retrieval context assembly and generation together the total elapsed time until the final answer returns recorded a latency measurement reflecting the real full wait a user actually experienced](../images/latency/1785963858901-136674766.png)

*This flow is exactly the practical process behind measuring the real end-to-end wait a user experiences with a RAG system.*

### 4.3 Data flow

A request enters the API and gets a trace id. Every stage writes a timing span to that trace. When the request finishes the spans are shipped to a tracing or metrics backend. The backend computes p50 and p95 and p99 per stage and end to end over a time window and alerts fire when a percentile crosses the agreed latency budget.

![Why latency matters even for a perfectly correct final answer including a correct answer that takes too long still frustrating a real waiting user revealing which specific pipeline stage is actually the real bottleneck overall and directly connecting to Latency Monitoring covered earlier in Deployment and LLMOps](../images/latency/1785963860650-952421488.png)

*Recognizing these benefits together is exactly why latency is tracked as its own distinct essential RAG quality dimension.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A real user query entering a full RAG pipeline retrieval through generation has time measured at each stage separately. The total end-to-end latency reveals the real full wait a user experiences and per-stage timing reveals exactly which part of the pipeline is the actual bottleneck.

![A real user query entering a full RAG pipeline retrieval through generation time measured at each stage retrieval context assembly and generation separately the total end-to-end latency revealing the real full wait a user experiences per-stage timing revealing exactly which part of the pipeline is the actual bottleneck](../images/latency/1785963862225-773853432.png)

*This end-to-end view is exactly how latency measurement pinpoints both the total wait and the specific stage responsible for it.*

### 5.2 Component interaction

- This connects directly to Cost Evaluation covered next since latency and cost are often traded against each other.
- It builds on Latency Monitoring covered earlier in Deployment and LLMOps applying that concept to a multi stage RAG pipeline.
- It also relates to GPU Deployment covered earlier which directly affects how fast the generation stage runs.

### 5.3 Scalability considerations

Per-stage latency breakdown becomes especially important at scale since a bottleneck in one stage can affect the entire system's ability to handle real production traffic.

### 5.4 Where it fits in production

Latency runs as a continuous real-time monitoring metric for any production RAG system alongside Answer Correctness covered earlier.

---

## 6. Examples

### 6.1 Beginner example

The simplest measurement wraps the whole pipeline call in a timer. Use time.perf_counter rather than time.time because it is a monotonic high resolution clock meant for measuring durations.

```python
import time


def answer_query(query):
    time.sleep(0.4)
    return "Returns are accepted within 30 days."


start = time.perf_counter()
answer = answer_query("What is the return window?")
elapsed = time.perf_counter() - start
print(answer)
print(f"End to end latency: {elapsed:.1f} s")

# Output:
# Returns are accepted within 30 days.
# End to end latency: 0.4 s
```

### 6.2 Intermediate example

Timing each stage separately shows where the time goes. Here generation takes about three quarters of the total so optimising the vector search would barely help.

```python
import time


def timed(stage_fn, *args):
    start = time.perf_counter()
    result = stage_fn(*args)
    return result, time.perf_counter() - start


def embed(query):
    time.sleep(0.05)
    return [0.1, 0.2]


def search(vector):
    time.sleep(0.15)
    return ["chunk 1", "chunk 2"]


def generate(query, chunks):
    time.sleep(0.6)
    return "answer"


query = "What is the return window?"
timings = {}
vector, timings["embed"] = timed(embed, query)
chunks, timings["search"] = timed(search, vector)
answer, timings["generate"] = timed(generate, query, chunks)
total = sum(timings.values())
for stage, seconds in timings.items():
    print(f"{stage:9} {seconds:.2f} s  {seconds / total:.0%}")
print(f"total     {total:.2f} s")

# Output (exact timings vary a little on each run):
# embed     0.06 s  7%
# search    0.16 s  19%
# generate  0.61 s  74%
# total     0.82 s
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company discovers through per-stage latency measurement that their retrieval step not generation was the real bottleneck and optimizes their vector index configuration to bring overall response time down significantly.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is how latency is actually reported. Twenty logged requests are summarised with mean and p50 and p95 for both TTFT and total latency. Two slow outliers barely move the median but they dominate p95.

```python
import statistics

requests = [
    {"ttft": 0.42, "total": 1.9}, {"ttft": 0.38, "total": 1.7}, {"ttft": 0.51, "total": 2.3},
    {"ttft": 0.40, "total": 1.8}, {"ttft": 0.45, "total": 2.0}, {"ttft": 0.39, "total": 1.6},
    {"ttft": 0.47, "total": 2.1}, {"ttft": 0.43, "total": 1.9}, {"ttft": 2.80, "total": 6.5},
    {"ttft": 0.41, "total": 1.8}, {"ttft": 0.44, "total": 2.2}, {"ttft": 0.40, "total": 1.7},
    {"ttft": 0.46, "total": 2.0}, {"ttft": 0.42, "total": 1.9}, {"ttft": 3.10, "total": 7.2},
    {"ttft": 0.39, "total": 1.8}, {"ttft": 0.48, "total": 2.1}, {"ttft": 0.41, "total": 1.9},
    {"ttft": 0.43, "total": 2.0}, {"ttft": 0.44, "total": 1.9},
]


def percentile(values, p):
    ordered = sorted(values)
    index = round(p / 100 * (len(ordered) - 1))
    return ordered[index]


for metric in ["ttft", "total"]:
    values = [r[metric] for r in requests]
    print(
        f"{metric:5} mean={statistics.mean(values):.2f}s "
        f"p50={percentile(values, 50):.2f}s "
        f"p95={percentile(values, 95):.2f}s "
        f"max={max(values):.2f}s"
    )

slow = sum(1 for r in requests if r["total"] > 3.0)
print(f"Requests slower than the 3 s budget: {slow} of {len(requests)}")

# Output:
# ttft  mean=0.68s p50=0.43s p95=2.80s max=3.10s
# total mean=2.42s p50=1.90s p95=6.50s max=7.20s
# Requests slower than the 3 s budget: 2 of 20
```

### 7.2 Code explanation

- requests holds the TTFT and total latency logged for each request.
- percentile uses the nearest rank method on the sorted values. Libraries such as numpy interpolate but give similar numbers on large samples.
- The mean TTFT of 0.68 s hides the truth. Most users wait about 0.43 s while one in ten waits close to 3 s.
- Counting requests over a budget such as 3 s turns the percentiles into a number product teams understand.

### 7.3 Best coding practices

- Measure with a monotonic clock such as time.perf_counter not wall clock time.
- Measure latency per stage not just end to end to identify the real bottleneck.
- Report TTFT and total latency separately for streaming interfaces.
- Track percentiles such as p95 and p99 not just an average.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Tracing platforms such as Langfuse and LangSmith record a timed span for every retrieval and LLM call in a RAG pipeline.
- OpenTelemetry provides the standard way to emit these spans and its GenAI conventions define metrics such as time to first token.
- Prometheus histograms are a common way to store request latency and compute percentiles over time.

### 8.2 Frameworks

Tracing frameworks covered earlier let a team break latency down across every stage of a RAG pipeline for each individual request.

### 8.3 Tools

Dashboards covered earlier commonly display end-to-end and per-stage latency as key production health indicators.

### 8.4 When to use each

Use end-to-end latency for a quick headline user-experience number and per-stage latency when debugging exactly where a bottleneck actually exists.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A correct answer that takes too long still frustrates a real waiting user.
- It reveals which specific pipeline stage is actually the real bottleneck overall.

### 9.2 Drawbacks

- Reducing latency can sometimes come at the cost of retrieval or generation quality requiring a real trade-off.
- Per-stage instrumentation adds some complexity to the pipeline implementation.

### 9.3 Trade-offs

Latency optimization sometimes trades against answer quality or cost requiring a genuine deliberate balance.

### 9.4 Common mistakes

- Tracking only end-to-end latency missing which specific stage is actually the real bottleneck.
- Optimizing latency aggressively without checking the impact on Answer Correctness covered earlier.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice tracks both end-to-end and per-stage latency continuously for any production RAG system.

### 10.2 Optimization techniques

Use per-stage latency breakdown to target optimization effort at the actual bottleneck rather than guessing.

### 10.3 Performance recommendations

Balance latency optimization against Answer Correctness covered earlier avoiding a fast but genuinely worse answer.

---

## 11. Real Company Usage

### 11.1 Artificial Analysis

Artificial Analysis publishes independent measurements of time to first token and output tokens per second for many LLM APIs. Teams use these numbers to estimate the generation share of their RAG latency before choosing a model or provider.

### 11.2 vLLM benchmarks

The vLLM serving benchmark reports TTFT and time per output token along with their percentiles. These are the same quantities this lesson measures and are the standard way self hosted LLM serving latency is compared.

### 11.3 Langfuse and LangSmith

Langfuse and LangSmith show each request as a trace with a timed span per step. That makes it easy to see when retrieval or a reranker rather than the LLM is the slow stage.

### 11.4 OpenTelemetry GenAI conventions

OpenTelemetry's semantic conventions for generative AI define standard span attributes and metrics for LLM calls including operation duration and time to first token. Using them keeps latency data portable across monitoring tools.

### 11.5 Production architecture

A typical production architecture tracks end-to-end and per-stage RAG latency continuously alongside answer correctness as core production health metrics.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out a latency measurement process for a full RAG pipeline.

### 12.2 Step-by-step implementation

1. Instrument your retrieval context assembly and generation stages to measure their individual times.
2. Run a sample of real queries through the pipeline and record per-stage latency.
3. Identify the specific stage contributing most to overall latency.
4. Describe an optimization you would apply to reduce that specific bottleneck.

### 12.3 Production-ready approach

A production-ready approach tracks both end-to-end and per-stage latency continuously targeting optimization effort at the actual real bottleneck.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an unoptimized vector index causing the retrieval stage to become an unexpected latency bottleneck.

### 13.2 Debugging techniques

When end-to-end latency is high use per-stage measurement to isolate exactly which part of the pipeline needs optimization.

### 13.3 Monitoring

Monitor latency percentiles similar to Latency Monitoring covered earlier not just an average to catch a real worst-case user experience.

### 13.4 Logging

Log per-stage timing for every real request supporting later bottleneck analysis and trend tracking.

### 13.5 Security

Watch for an unusual latency pattern that could indicate a denial-of-service style attack rather than a normal performance issue.

### 13.6 Cost optimization

Optimizing the actual bottleneck stage rather than guessing delivers the biggest latency improvement for the least engineering effort.

---

## 14. Summary

### 14.1 Key takeaways

- Latency measures how long a user waits for a RAG pipeline's response.
- For streaming interfaces report time to first token and total latency separately.
- Per stage breakdown and percentiles reveal the real bottleneck and the real worst case.

### 14.2 Important points to remember

- Track both end to end and per stage latency for real diagnostic value.
- Balance latency optimisation against Answer Correctness covered earlier.
- The next lesson covers Cost Evaluation which is often traded off directly against latency.

### 14.3 Quick revision

Latency measures the real full wait a user experiences for a RAG pipeline's response with per-stage breakdown revealing exactly which part of the pipeline is the actual bottleneck.

