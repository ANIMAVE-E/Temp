# Stress Testing

*AI Engineer › AI Safety & Evaluation › Production Monitoring* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/stress-testing

Adversarial Testing in the previous lesson attacked the system on purpose to find security holes. This lesson covers Stress Testing. Here you push an AI service far past its normal traffic on purpose and watch where it breaks and how it breaks. For an LLM product that usually means latency that climbs through the roof and rate limit errors from the model provider and GPU servers that run out of memory long before the CPU looks busy.

![A system deliberately pushed far beyond its normal everyday traffic level stress testing revealing exactly where and how it breaks under that extreme load real confidence about the system's true limits before an actual traffic spike hits](../images/stress-testing/1785975373779-148958696.png)

*This is exactly what stress testing reveals: exactly where and how a system breaks when pushed far beyond its normal traffic level.*

---

## 1. Introduction

### 1.1 What is it?

Stress Testing is a planned experiment where generated traffic is raised step by step beyond the expected peak until the system stops meeting its service level objective. The result is a number such as "p95 latency stays under 2 seconds up to 40 requests per second and breaks at 46" plus a clear picture of what failed first.

It sits in a family of performance tests. A load test checks the system at the expected peak. A stress test goes beyond that peak to find the breaking point. A spike test jumps from low to very high traffic in seconds. A soak test holds normal traffic for many hours to catch memory leaks and slow drifts.

### 1.2 Why does it exist?

Average traffic tells you almost nothing about the worst hour. An Indian edtech app sees a rush the night before an exam. A shopping assistant sees ten times normal traffic when a sale opens at midnight. A cricket app sees millions join in one over. Capacity problems stay hidden until such a moment and then they hit every user at once.

LLM systems add their own limits. The model provider allows only so many requests and tokens per minute. A self hosted model on vLLM is limited by GPU memory for the KV cache. Long prompts from RAG make each request heavier. Stress testing exists to find these limits in a controlled test instead of in production.

### 1.3 Why should you learn it?

Before any launch someone will ask "how many users can this handle?" A stress test is the only honest answer. It also tells you whether the system degrades gracefully with queuing and friendly errors or collapses with timeouts and retries that make the overload worse. AI engineers who can plan and read a stress test are trusted with production launches.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Before a new metro line opens the operator runs trains full of sandbags and simulates crowds at stations. They want to know how many people the platforms and escalators can take before queues spill onto the road. They find the weak point on a test day and not on the first Monday morning.
> 
> Stress testing does the same for an AI service. You create the crowd yourself and watch which part chokes first.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Imagine a team that launches an AI doubt solver for board exam students. It works well for months at about 5 requests per second. On the night before the maths exam traffic jumps to 25 requests per second.
> 
> The provider starts returning 429 rate limit errors. The client library retries each failure three times so real traffic to the provider quadruples. The queue grows and every answer takes 40 seconds. Students give up and post angry reviews. A stress test at 30 requests per second a week earlier would have shown the 429 wall and the retry storm.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Adversarial testing checks whether the system can be tricked. Monitoring and alerting tell you when it is already struggling. Neither tells you in advance how much traffic it can take. Stress testing answers that question and lets you plan capacity and fallbacks before the busy day.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Load ramp | Raising traffic in steps and holding each step long enough to measure |
| Throughput | Requests or tokens the system completes per second |
| p95 latency | The time within which 95 percent of requests finish |
| TTFT | Time to first token which is how long a streaming user waits before text starts to appear |
| Breaking point | The lowest load at which the service level objective is breached |
| Graceful degradation | Shedding load or serving a cheaper fallback instead of failing completely |
| Retry storm | Clients retrying failed calls and multiplying the load on an overloaded system |

### 3.2 Fundamental principles

Four principles make a stress test useful.

- Define pass and fail before you start. Write the objective such as p95 under 2 seconds and errors under 1 percent so the breaking point is a fact and not an opinion.
- Ramp in steps. Hold each level for a few minutes so queues settle and you can see which step crossed the line.
- Use realistic traffic. Real prompt lengths and real output lengths and the real mix of cached and uncached requests matter more than raw request count for LLMs.
- Watch every layer. Record gateway and app and vector database and model server and provider metrics together so you can see which one saturated first.

![Adversarial Testing covered in the previous lesson deliberately probing for security weaknesses compared with Stress Testing deliberately probing for capacity and load limits instead](../images/stress-testing/1785975375698-934201078.png)

*This comparison shows exactly how stress testing applies proactive probing to a different capacity-focused dimension.*

### 3.3 Important components

- A load generator such as Locust or k6 that sends requests at a controlled rate.
- A traffic profile with realistic prompts and conversation lengths taken from logs with personal data removed.
- Dashboards for latency percentiles and error rates and token throughput and GPU memory.
- A test environment that matches production in instance types and model version and provider tier.
- A written report with the breaking point and the first failing component and the fix.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write the objective and the expected peak such as 20 requests per second at p95 under 2 seconds.
> - Build a traffic profile from real logs and pick load steps that go well past the peak such as 50 percent and 100 percent and 200 percent and beyond.
> - Warm up the system and then run each step for a fixed time while recording metrics from every layer.
> - Find the first step that breaches the objective and identify the component that saturated first.
> - Fix the bottleneck or add load shedding and fallbacks and then run the test again to confirm the new limit.

### 4.2 Internal processing

Why does latency explode suddenly instead of growing slowly? Queueing. When a server is 50 percent busy a new request rarely waits. As utilisation moves toward 100 percent the waiting time grows sharply because every small burst piles up behind the last one. That is why the code example below breaches its objective at 18 requests per second even though raw capacity is 20.

LLM servers add a twist. vLLM and similar servers batch many requests together on the GPU. More concurrency raises total tokens per second but slows each individual stream. At some point the KV cache fills and new requests must wait or earlier ones get pre-empted. TTFT then rises first while tokens per second per user falls.

![Traffic gets deliberately ramped up far beyond normal everyday levels system behavior getting observed closely as load climbs toward and past its limits checking if the system degrades gracefully or fails suddenly under extreme load the system's true capacity limits now being clearly known if graceful degradation a real capacity weakness getting found and fixed before a real spike hits if sudden failure](../images/stress-testing/1785975377326-704027473.png)

*This flow is exactly the practical process behind deliberately discovering a system's true capacity limits before a real spike arrives.*

### 4.3 Data flow

The load generator reads prompts from the traffic profile and sends them to the public endpoint through the same gateway users hit. The app retrieves context and calls the model server or provider. Each layer exports metrics to the monitoring stack from the Metrics Collection lesson. After each step the test records throughput and latency percentiles and error codes and the saturation signals such as CPU and GPU memory and queue depth and provider 429 counts.

![Why stress testing matters for knowing true system limits including a real traffic spike arriving suddenly and unpredictably revealing the difference between graceful degradation and a sudden damaging failure and complementing Adversarial Testing covered in the previous lesson along a capacity rather than security dimension](../images/stress-testing/1785975378884-245200681.png)

*Recognizing these benefits together is exactly why stress testing matters as much as adversarial testing just for a different dimension.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Load generators run on separate machines so they never become the bottleneck. They call the staging API gateway which forwards to the app and then to the vector store and the model. Metrics from every layer flow into one dashboard. A stress report records the breaking point and the first failing component and feeds capacity planning and autoscaling rules.

![Simulated traffic getting ramped up systematically beyond normal capacity every system layer getting monitored closely as load increases toward its limits the exact breaking point and failure behavior getting identified clearly capacity improvements or graceful fallback handling addressing the discovered limits](../images/stress-testing/1785975380434-487201686.png)

*This end-to-end view is exactly how stress testing deliberately discovers and addresses a system's true capacity limits.*

### 5.2 Component interaction

- Performance Monitoring and Metrics Collection earlier in this module supply the numbers you read during the test.
- Alerting from this module should fire during the test. If it stays silent while p95 latency triples then the alert thresholds need work.
- Autoscaling and Scaling and Load Balancing in the Deployment & LLMOps course are the usual fixes for a low breaking point.
- Rate Limiting from the Security & Governance module of Deployment & LLMOps is the tool that turns overload into clean 429 replies instead of a collapse.
- The next lesson Failure Analysis takes every failure found here and in earlier tests and looks for shared root causes.

### 5.3 Scalability considerations

The load generator must be bigger than the test. One laptop cannot simulate thousands of streaming users so use distributed workers. For hosted LLM APIs the test can cost real money because every request uses tokens. Use a cheaper model or a mock server for most steps and run only the final confirmation against the real model. Agree with the provider before sending very high traffic to a shared tier.

### 5.4 Where it fits in production

Run a full stress test before launches and big events such as a sale or exam season. Run a smaller load test in CI or weekly so capacity regressions from a new prompt or a bigger model are caught early. Test in a staging copy of production. If you must test production use low traffic hours and a kill switch and label the test traffic so it is excluded from user metrics.

---

## 6. Examples

### 6.1 Beginner example

A student runs Locust against a FastAPI chatbot on their laptop with 10 and then 20 and then 50 simulated users. Response time stays near 1 second until about 20 users and then jumps to 8 seconds. The log shows the single worker process was the limit. Adding more workers moves the breaking point up.

### 6.2 Intermediate example

A team serves an 8B model on one GPU with vLLM. They ramp concurrency from 8 to 128 streams with prompts of realistic length. Total tokens per second keeps rising until about 64 streams but TTFT crosses their 1 second objective at 48. They set the autoscaler to add a replica at 40 concurrent streams and add a queue limit so extra requests get a polite "busy" message.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Disney+ Hotstar has written publicly about preparing for record cricket audiences of tens of millions of concurrent viewers. Its engineers described building their own large load generation setup and running game day style tests before big matches because normal tools could not create that much traffic. The same thinking applies to an AI feature launched during a big match or sale. You need to know the breaking point before the crowd arrives.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below simulates a service with 4 workers where each request takes about 0.2 seconds. Raw capacity is therefore about 20 requests per second. Requests that wait more than 2 seconds in the queue time out. The test ramps load in steps and reports p95 latency and error rate against an objective of p95 under 1 second and errors under 1 percent. It uses a fixed random seed so the output is the same every run and needs only the standard library.

```python
import heapq
import random

WORKERS = 4
SERVICE_TIME = 0.2
QUEUE_TIMEOUT = 2.0
SLO_P95 = 1.0
STAGE_SECONDS = 60


def run_stage(rate, seed):
    rng = random.Random(seed)
    free_at = [0.0] * WORKERS
    heapq.heapify(free_at)
    latencies = []
    errors = 0
    t = 0.0
    while True:
        t += rng.expovariate(rate)
        if t > STAGE_SECONDS:
            break
        earliest = heapq.heappop(free_at)
        start = max(t, earliest)
        if start - t > QUEUE_TIMEOUT:
            heapq.heappush(free_at, earliest)
            errors += 1
            continue
        service = SERVICE_TIME * rng.uniform(0.5, 1.5)
        heapq.heappush(free_at, start + service)
        latencies.append(start + service - t)
    latencies.sort()
    total = len(latencies) + errors
    p95 = latencies[int(0.95 * (len(latencies) - 1))]
    return total, p95, errors / total


def main():
    print(f"capacity is about {WORKERS / SERVICE_TIME:.0f} requests per second")
    print("rps  requests  p95_s  error_rate  verdict")
    breaking_point = None
    for rate in [5, 10, 15, 18, 20, 22, 25, 30]:
        total, p95, error_rate = run_stage(rate, seed=rate)
        ok = p95 <= SLO_P95 and error_rate <= 0.01
        if not ok and breaking_point is None:
            breaking_point = rate
        verdict = "ok" if ok else "BREACH"
        print(f"{rate:>3}  {total:>8}  {p95:>5.2f}  {error_rate:>10.1%}  {verdict}")
    print(f"first SLO breach at {breaking_point} requests per second")


if __name__ == "__main__":
    main()
```

Output:

```text
capacity is about 20 requests per second
rps  requests  p95_s  error_rate  verdict
  5       316   0.29        0.0%  ok
 10       604   0.30        0.0%  ok
 15       858   0.50        0.0%  ok
 18      1125   1.36        0.0%  BREACH
 20      1250   2.17        2.3%  BREACH
 22      1335   2.19        8.0%  BREACH
 25      1526   2.25       19.6%  BREACH
 30      1792   2.26       31.4%  BREACH
first SLO breach at 18 requests per second
```

### 7.2 Code explanation

- run_stage generates arrivals with exponential gaps which is a standard model of independent users.
- free_at is a heap holding the time each worker becomes free. A request starts when the earliest worker is free and fails if it waited longer than QUEUE_TIMEOUT.
- The p95 value is read from the sorted latencies and the error rate counts timeouts.
- The objective breaks at 18 requests per second which is only 90 percent of raw capacity. This is queueing in action and the reason teams keep production utilisation well below 100 percent.
- Past capacity the latency stops growing because the timeout caps it while the error rate keeps rising. That is a cleaner failure than unbounded waiting.

### 7.3 Best coding practices

- Report percentiles such as p50 and p95 and p99 and never only the average.
- Use an open model where new requests keep arriving at the set rate even when the server is slow. A closed loop of users who wait for each reply hides overload.
- Keep prompt and output length distributions realistic and record them in the report.
- Tag every test request with a header so logs and dashboards and cost reports can filter it out.
- Set client timeouts and capped retries with backoff and jitter in the app so a test does not trigger a retry storm.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Locust is a Python load testing tool where user behaviour is written as Python classes. It runs distributed across many workers.
- k6 from Grafana Labs uses JavaScript test scripts and integrates well with Grafana dashboards.
- Apache JMeter and Gatling are older and widely used general purpose load testing tools.
- LLM specific benchmarks such as the vLLM serving benchmark and GuideLLM and LLMPerf measure TTFT and tokens per second under rising concurrency.

### 8.2 Frameworks

Chaos engineering tools such as Chaos Monkey and AWS Fault Injection Service and Chaos Mesh for Kubernetes complement stress tests. They kill servers or add network delay while load is running so you see how the system behaves when overload and failure arrive together.

### 8.3 Tools

Prometheus and Grafana or a cloud monitoring service show metrics during the test. NVIDIA DCGM exporter exposes GPU memory and utilisation. Provider dashboards show your rate limit usage. Tracing tools from the Tracing lesson help find which span grew slower under load.

### 8.4 When to use each

Use Locust when your team writes Python and wants custom user flows such as multi turn chats. Use k6 when you already use Grafana. Use an LLM serving benchmark to size GPUs and choose batch settings. Use chaos tools once the basic breaking point is known and you want to test resilience during failures.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives a real number for capacity before launches and big events.
- Shows which component fails first so money goes to the right fix.
- Checks that load shedding and fallbacks and alerts actually work under pressure.
- Produces data for autoscaling thresholds and provider rate limit requests.

### 9.2 Drawbacks

- Tests against hosted LLM APIs cost real money and can hit shared rate limits.
- A staging environment that differs from production gives misleading results.
- Synthetic traffic rarely captures every real pattern such as very long conversations or bursts from one big customer.
- Testing production carries real risk to users if not controlled carefully.

### 9.3 Trade-offs

A test that matches production closely gives trustworthy numbers but costs more. A mock model is cheap and good for finding app and database limits but hides model server behaviour. Most teams run frequent cheap tests with mocks and one realistic test before each big event.

### 9.4 Common mistakes

- Reporting average latency which hides the slow tail that users actually feel.
- Using one short prompt for every request so the test underestimates token load.
- Letting the load generator itself become the bottleneck.
- Testing without client timeouts and retry limits and then being surprised by a retry storm in production.
- Running the test once and never again after model or prompt changes.

---

## 10. Best Practices

### 10.1 Industry standards

The Google SRE book chapters on handling overload and cascading failures describe the standard ideas. Know your capacity from load tests. Shed load early with clear errors. Limit retries. Keep spare headroom. The AWS Well Architected Framework also recommends load testing to find the breaking point as part of its reliability guidance.

### 10.2 Optimization techniques

Fixes found through stress tests for AI services usually include response caching for repeated questions and semantic caching and smaller models for simple queries and request queues with a limit and streaming so users see the first tokens sooner and autoscaling on queue depth or concurrent streams instead of CPU.

### 10.3 Performance recommendations

Plan for a peak of at least two to three times the expected busiest hour and keep normal utilisation well below the breaking point. Re-run the test after every change of model or prompt length or retrieval depth because each can move the breaking point a lot.

---

## 11. Real Company Usage

### 11.1 Disney+ Hotstar

Hotstar engineers have spoken and written about load testing for IPL and World Cup streams with tens of millions of concurrent users. They built custom tooling to generate that scale and rehearsed traffic spikes before key matches.

### 11.2 Google

The Google SRE book has chapters on handling overload and addressing cascading failures. It recommends load testing to find where services break and designing them to degrade gracefully by rejecting excess load early.

### 11.3 Netflix

Netflix popularised chaos engineering with Chaos Monkey and later tools. It deliberately injects failures in production to prove services keep working which pairs naturally with load and stress testing.

### 11.4 Amazon Web Services

AWS offers Fault Injection Service for controlled chaos experiments and its Well Architected reliability guidance tells teams to load test to find breaking points before peak events.

### 11.5 vLLM project

The open source vLLM project ships a serving benchmark that measures TTFT and inter token latency and throughput at increasing request rates. Teams use it to size GPU fleets before launching self hosted models.

### 11.6 Production architecture

A typical setup keeps a traffic profile built from anonymised logs. Distributed Locust or k6 workers ramp load against a staging copy of production. Dashboards show every layer. The report records the breaking point and the first failing component and becomes input for autoscaling rules and rate limits and the next capacity plan.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Stress test a small RAG chatbot built with FastAPI. Replace the real LLM with a mock endpoint that sleeps for a time proportional to output length so the test is free. Find the breaking point and then improve it.

### 12.2 Step-by-step implementation

1. Write the objective. For example p95 under 2 seconds and errors under 1 percent.
2. Create a traffic profile of 200 questions with realistic lengths.
3. Write a Locust user that sends a random question and records latency.
4. Ramp from 5 to 100 users in steps of two minutes and export p95 and error rate per step.
5. Find the breaking point and check CPU and worker count and vector store latency to see what saturated.
6. Add a fix such as more workers or a response cache or a queue limit with a friendly error and run the test again.

### 12.3 Production-ready approach

In production keep the traffic profile and test scripts in version control. Run a small load test weekly or in CI. Run a full stress test before big events with the real model on a limited budget. Track the breaking point over time on a dashboard so a drop after a release is noticed.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a test that never really reaches the target rate because the generator ran out of CPU or connections. Check the achieved rate and not just the configured one. Another is a cache that makes repeated test prompts look very fast. Use varied prompts or disable the cache for capacity numbers.

### 13.2 Debugging techniques

When latency jumps look at the layer whose saturation signal rose first. Queue depth growing at the app means too few workers. Rising 429 counts mean provider limits. Rising GPU memory and pre-emptions in vLLM mean the KV cache is full. Use traces of the slowest requests to confirm.

### 13.3 Monitoring

Use the same dashboards and alerts you rely on in production. A stress test is also a test of your monitoring. If an alert did not fire at the breaking point fix the alert as part of the same work.

### 13.4 Logging

Log the load level and test run id with every request so logs can be grouped by step. Keep a short summary per step and avoid logging full prompts at high volume because it can become its own bottleneck.

### 13.5 Security

Never use real customer data as test prompts without removing personal details. Run tests from known IP addresses and with test credentials so security monitoring and rate limits treat them correctly. Get permission before load testing any third party API because heavy unplanned traffic can breach their terms of service.

### 13.6 Cost optimization

Use mock model servers for most runs and cap the budget for runs against paid APIs. The results also save money in production because you can size GPU fleets and provider tiers from data instead of guessing too high.

---

## 14. Summary

### 14.1 Key takeaways

- Stress testing ramps traffic past the expected peak to find the breaking point and the first failing component.
- Define the objective such as p95 latency and error rate before testing.
- Latency rises sharply as utilisation nears 100 percent because of queueing.
- For LLM services watch TTFT and tokens per second and provider 429s and GPU memory.

### 14.2 Important points to remember

- Use realistic prompt lengths and an open arrival model.
- Cap retries and shed load early so overload fails cleanly.
- Re-run after model or prompt changes.
- The next lesson covers Failure Analysis which studies every failure found by incidents and tests together to find shared root causes.

### 14.3 Quick revision

Stress testing raises traffic in steps until the service level objective breaks and records what failed first. Queueing makes latency jump before raw capacity is reached. Realistic traffic and percentiles and every layer of metrics make the result trustworthy. The next lesson covers Failure Analysis which turns all these findings into lasting fixes.

