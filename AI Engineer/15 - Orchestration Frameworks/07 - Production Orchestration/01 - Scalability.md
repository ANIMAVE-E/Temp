# Scalability

*AI Engineer › Orchestration Frameworks › Production Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/scalability

Module 6 Reliability & Observability made a coordinated system trustworthy and visible. This module Production Orchestration is about running that system for real users at real volume. It starts with Scalability: how an orchestrated LLM system keeps working as the number of simultaneous requests grows from ten to ten thousand.

![An orchestrated system facing real growing production traffic scalability letting that system handle increasing load without breaking down a system that grows smoothly alongside real increasing demand](../images/scalability/1785999004320-566287459.png)

*This is exactly what scalability provides: letting an orchestrated system handle growing real production load without breaking down.*

---

## 1. Introduction

### 1.1 What is it?

Scalability is the ability of a system to handle more load by adding resources without a redesign and without answers getting slower or wrong. For an orchestrated AI system load means concurrent workflow runs, model calls per minute and tokens per minute. A scalable design lets you double capacity mostly by adding workers or raising limits rather than rewriting the workflow.

### 1.2 Why does it exist?

Execution Flow in Module 1 made sure the steps of one workflow run in the right order. In production hundreds of runs happen at once and they compete for the same things: CPU and memory on your servers, database connections, and above all the rate limits of the model provider. Scalability exists because these shared resources run out long before your code has a logic bug.

### 1.3 Why should you learn it?

LLM workflows scale differently from normal web apps. A typical API request takes milliseconds while one agent run can take 10 to 60 seconds and make several model calls. That means many more requests are in flight at once and the provider's tokens per minute limit is often the real ceiling. Knowing this lets you size workers, set concurrency limits and plan for graceful degradation. It also sets up the next lessons: Distributed Execution, Queue-Based Workflows and Scheduling.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A small dhaba kitchen with one cook serves ten orders an hour well. On a festival evening a hundred orders arrive. Adding cooks helps only if there are enough stoves and the cooks do not fight over one shared tawa. The owner also needs a rule for the moment the kitchen is full: take the order with a longer wait time instead of accepting everything and burning half of it. Scaling an orchestrated system is the same: add workers, find the shared bottleneck and decide what happens when demand exceeds capacity.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team built a document summarising agent that worked well with five testers. On launch day 400 users uploaded files within an hour. Each run made four model calls of about 3,000 tokens each. The provider's tokens per minute limit was hit within minutes, every run began retrying rate limit errors, and the retries made the overload worse. Average time went from 20 seconds to over 4 minutes. The fix was a concurrency limit per model, a queue in front of the workers and a cheaper model for the first summarising step.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Execution Flow in Module 1 handles ordering for one task. Scalability is needed because many tasks share limited resources. Without explicit limits and a plan for overload a system does not slow down gently. It collapses because of timeouts, retries and exhausted connections all at once.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Throughput | Completed workflow runs or requests per second |
| Latency | Time one run takes from start to finish |
| Concurrency | Number of runs in progress at the same moment |
| Horizontal scaling | Adding more workers or machines that run the same code |
| Vertical scaling | Giving one machine more CPU memory or a bigger GPU |
| Stateless worker | A worker that keeps no run state in memory so any worker can pick up any step |
| Backpressure | Slowing or refusing new work when the system is already full |
| Graceful degradation | Giving a reduced but useful answer under heavy load instead of failing |

### 3.2 Fundamental principles

A useful rule is Little's law: concurrency = throughput x latency. If your agent must serve 50 requests per second and each run takes 4 seconds then about 50 x 4 = 200 runs are in flight at any moment. Every one of them holds memory, a connection and a share of your model rate limit. LLM workflows have high latency so they need far more concurrency than a normal web API with the same traffic.

The second rule is that a system scales only as far as its tightest shared resource. For most LLM orchestration that resource is the model provider's requests per minute and tokens per minute limit. Rate limiting was covered in Prompting & APIs. Here it becomes a capacity planning number. The third rule is to keep workers stateless by storing workflow state in a checkpoint store or database (as in the State & Memory module) so you can add or remove workers freely.

![Execution Flow covered earlier in Module 1 correctly ordering steps for one single coordinated task compared with Scalability handling many such coordinated tasks running simultaneously at real scale](../images/scalability/1785999006383-263648823.png)

*This comparison shows exactly how scalability extends the reliability of execution flow to many simultaneous real-world tasks.*

### 3.3 Important components

- Workers: processes that execute workflow steps. Usually async Python so one process can wait on many model calls at once.
- Concurrency limits: semaphores or pool sizes that cap in flight calls per model or per tool.
- Shared state store: a database or checkpointer such as Postgres or Redis so any worker can continue any run.
- Queues: buffers that absorb bursts and let workers pull work at their own pace (Queue-Based Workflows lesson).
- Load balancer or API gateway: spreads incoming requests across worker replicas.
- Admission control: a rule that rejects or delays new work when the system is full.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Measure the current load: requests per second, average run latency, model calls and tokens per run.
> - Use Little's law and token counts to estimate concurrency and tokens per minute at the expected peak.
> - Find the tightest limit such as provider TPM, database connections or worker memory.
> - Add concurrency limits and admission control so load beyond that limit waits or is refused politely.
> - Scale out stateless workers and raise provider limits where needed. Load test again and repeat.

### 4.2 Internal processing

Inside one worker most time is spent waiting on network calls to models and tools. Async code with asyncio lets one process keep dozens or hundreds of these waits open at once. A semaphore caps how many calls run at the same time so the worker does not exceed the provider's rate limit or open too many sockets. Across workers the shared state store and the queue make sure no run is tied to one machine.

![Real production traffic grows beyond a system's original modest capacity scalability practices letting the orchestration system handle more concurrent coordinated tasks checking if the system continues performing reliably as real load continues growing the system scaling smoothly serving growing demand without degradation if yes the system degrading or failing under real growing production load if no](../images/scalability/1785999007863-475430091.png)

*This flow is exactly the practical process behind letting a system grow smoothly alongside real increasing demand.*

### 4.3 Data flow

A request enters through a load balancer and is placed on a queue or sent to a worker. The worker loads the run state from the shared store, executes the next steps with model and tool calls under a concurrency limit, writes the new state back and returns or streams the answer. Because state lives outside the worker a crash or a scale down only loses the step in progress, which can be retried by another worker.

![Why scalability matters as this module's foundational opening concern including a system working well with a handful of tasks still failing badly under real scale setting up Distributed Execution and Queue-Based Workflows both covered next as concrete scaling techniques and extending Execution Flow covered earlier in Module 1 to many simultaneous coordinated tasks](../images/scalability/1785999009418-520417422.png)

*Recognizing these benefits together is exactly why scalability opens this module as the foundational concern every later production technique addresses.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Clients send requests to an API gateway. The gateway applies admission control and spreads requests over several identical worker replicas. Workers run the orchestration graph asynchronously and call model providers through a shared rate limiter. Run state and checkpoints live in Postgres or Redis. An autoscaler adds worker replicas when queue length or CPU rises and removes them when traffic drops.

![Many coordinated tasks arriving simultaneously as real production traffic grows scalable orchestration infrastructure distributing and managing that growing concurrent load each individual task still completing correctly despite the system handling many at once overall system performance staying reliable even as real demand continues growing](../images/scalability/1785999011088-144274097.png)

*This end-to-end view is exactly how scalable orchestration infrastructure handles growing real production demand reliably.*

### 5.2 Component interaction

- The next lesson covers Distributed Execution spreading coordinated work across many separate machines.
- It sets up Queue-Based Workflows and Scheduling both covered later in this module.
- It extends Execution Flow covered earlier in Module 1 to many simultaneous coordinated tasks.

### 5.3 Scalability considerations

Watch for hidden shared bottlenecks: one database with a small connection pool, a vector store on a single small instance, a single API key with a low rate limit, or a global Python lock in sync code. Scaling workers does not help when every worker waits on the same limit. Request a higher tier from the provider, spread load across model deployments or regions, cache repeated prompts and route easy requests to smaller models.

### 5.4 Where it fits in production

Scalability shapes every production decision in this module. Distributed Execution spreads steps across machines. Queue-Based Workflows smooth bursts. Scheduling moves non urgent work to quiet hours. High Availability and Cost Optimization later in the module build on the same capacity numbers.

---

## 6. Examples

### 6.1 Beginner example

Run the same 20 fake model calls with concurrency 1, 5 and 20 and compare total time. This shows why async concurrency matters for I/O bound LLM work. The full code is in section 7.

Before writing any scaling code do the arithmetic. The script below applies Little's law and checks the peak token rate against a provider limit.

```python
def littles_law(requests_per_second, seconds_per_request):
    return requests_per_second * seconds_per_request


def tokens_per_minute(requests_per_second, tokens_per_request):
    return requests_per_second * 60 * tokens_per_request


peak_rps = 50
latency_s = 4
tokens = 3000

in_flight = littles_law(peak_rps, latency_s)
tpm = tokens_per_minute(peak_rps, tokens)
print(f"Requests in flight at peak: {in_flight}")
print(f"Tokens per minute at peak: {tpm:,}")

provider_tpm_limit = 2_000_000
print(f"Fits provider limit: {tpm <= provider_tpm_limit}")
print(f"Max sustainable requests per second: {provider_tpm_limit / 60 / tokens:.1f}")
```

```text
Requests in flight at peak: 200
Tokens per minute at peak: 9,000,000
Fits provider limit: False
Max sustainable requests per second: 11.1
```

The numbers show that this design cannot serve 50 requests per second on a 2 million TPM limit. The options are fewer tokens per request, a higher limit, more model deployments or a queue that accepts bursts and drains them at about 11 requests per second.

### 6.2 Intermediate example

Add admission control so the system degrades gracefully. When the number of in flight runs reaches a limit new requests get a quick busy reply instead of joining a pile of slow runs that will all time out.

```python
import asyncio


class AdmissionGate:
    def __init__(self, max_in_flight):
        self.max_in_flight = max_in_flight
        self.in_flight = 0

    async def handle(self, request_id, work):
        if self.in_flight >= self.max_in_flight:
            return f"{request_id}: busy, try again shortly"
        self.in_flight += 1
        try:
            return await work(request_id)
        finally:
            self.in_flight -= 1


async def answer(request_id):
    await asyncio.sleep(0.05)
    return f"{request_id}: full answer"


async def main():
    gate = AdmissionGate(max_in_flight=3)
    results = await asyncio.gather(*(gate.handle(f"req{i}", answer) for i in range(5)))
    for line in results:
        print(line)


asyncio.run(main())
```

```text
req0: full answer
req1: full answer
req2: full answer
req3: busy, try again shortly
req4: busy, try again shortly
```

In a real service the busy reply would be an HTTP 429 or 503 response with a Retry-After header, or the request would go to a queue. A softer form of degradation is to answer with a smaller faster model or skip optional steps such as a second reflection pass.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Consider a customer support agent built as a LangGraph workflow. At launch it ran as one process with synchronous model calls and in memory state. When traffic grew the team moved state to a Postgres checkpointer, rewrote nodes as async functions, added a per model semaphore matching the provider TPM limit and ran six identical worker containers behind a load balancer. A queue absorbed the Monday morning spike. Easy questions went to a smaller model which cut tokens per run by about half. The same code base then handled several times the original traffic with stable latency.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example simulates 20 model calls that each take 0.1 seconds and runs them with different concurrency limits using asyncio and a semaphore.

```python
import asyncio
import time


async def fake_llm_call(task_id):
    await asyncio.sleep(0.1)
    return f"answer {task_id}"


async def run_batch(task_ids, max_concurrency):
    limit = asyncio.Semaphore(max_concurrency)

    async def guarded(task_id):
        async with limit:
            return await fake_llm_call(task_id)

    return await asyncio.gather(*(guarded(t) for t in task_ids))


async def main():
    tasks = list(range(20))
    for concurrency in (1, 5, 20):
        start = time.perf_counter()
        results = await run_batch(tasks, concurrency)
        elapsed = time.perf_counter() - start
        print(f"concurrency={concurrency:<3} tasks={len(results)} time={elapsed:.1f}s")


if __name__ == "__main__":
    asyncio.run(main())
```

```text
concurrency=1   tasks=20 time=2.0s
concurrency=5   tasks=20 time=0.4s
concurrency=20  tasks=20 time=0.1s
```

### 7.2 Code explanation

- fake_llm_call stands in for a real model call. asyncio.sleep releases the event loop just like waiting on a network response does.
- asyncio.Semaphore(max_concurrency) caps how many calls run at once. In production this number comes from the provider rate limit and your memory budget.
- With concurrency 1 the 20 calls run one after another and take 2.0 seconds. With 5 they take 0.4 seconds. With 20 they all overlap and finish in about 0.1 seconds.
- Real speedups stop growing once you hit the provider's rate limit so the semaphore is also what keeps you under that limit.

### 7.3 Best coding practices

- Use async clients (AsyncOpenAI, AsyncAnthropic and async LangGraph nodes) for I/O bound model and tool calls.
- Put an explicit concurrency limit per model and per external tool.
- Keep run state in a shared store not in worker memory.
- Load test with realistic prompts and token sizes, not tiny fake requests.
- Decide in advance what the system does when it is full: queue, reject quickly or degrade.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- asyncio: the Python standard library for running many I/O bound calls concurrently in one process.
- LangGraph: async graph execution with checkpointers (for example the Postgres checkpointer) so runs can continue on any worker.
- FastAPI with Uvicorn or Gunicorn workers: a common way to serve orchestration endpoints with several processes.
- Ray: a framework for spreading Python work across many machines, covered with other options in Distributed Execution.

### 8.2 Frameworks

Message queues and task frameworks such as Celery, RabbitMQ, Redis Streams and Amazon SQS absorb bursts and let workers scale independently of incoming traffic. Durable workflow engines such as Temporal add retries and state persistence for long running runs. These are covered in Distributed Execution and Queue-Based Workflows.

### 8.3 Tools

Load testing tools such as Locust and k6 generate realistic concurrent traffic. Kubernetes with the Horizontal Pod Autoscaler or KEDA scales worker replicas based on CPU or queue length. Autoscaling gets its own lesson later in the Deployment & LLMOps track.

### 8.4 When to use each

Use asyncio and semaphores first because they give the biggest gain for little effort. Add more worker processes and a load balancer when one machine is not enough. Add a queue when traffic is bursty or runs are long. Move to a distributed framework or workflow engine when runs must survive crashes or spread over many machines.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Serves growing traffic by adding workers instead of rewriting the workflow.
- Keeps latency stable during spikes through limits queues and graceful degradation.
- Makes cost predictable because capacity is planned from tokens per minute and concurrency.
- Survives worker crashes when state lives in a shared store.

### 9.2 Drawbacks

- Async code, shared state stores and queues add complexity that a small prototype does not need.
- Provider rate limits often cap scale no matter how many workers you add.
- Realistic load testing of LLM systems costs real tokens unless you use mock models.

### 9.3 Trade-offs

Scalability trades some design complexity and infrastructure cost for stable latency under growing load. Small internal tools may never need more than one async process. Public products with bursty traffic usually need queues limits and several workers from day one.

### 9.4 Common mistakes

- Load testing with tiny prompts that use far fewer tokens than real traffic.
- Using synchronous model calls in a web server so each worker handles only one request at a time.
- Keeping conversation or run state in worker memory so scaling out breaks sessions.
- Adding workers without checking the provider rate limit, which only creates more 429 errors.
- Retrying rate limit errors aggressively during overload and making it worse.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to plan capacity from expected peak traffic using concurrency and token estimates, to load test before launch, to keep workers stateless and to define service level objectives such as p95 latency under 10 seconds that the system must meet at peak.

### 10.2 Optimization techniques

Cut tokens per run with shorter prompts and caching, route simple requests to smaller models, run independent steps in parallel, stream responses so users see progress early, and shed or queue load before it causes timeouts.

### 10.3 Performance recommendations

Tune concurrency limits from measured numbers: observed latency per model, actual tokens per call and the provider's real limits. Track p50 and p95 latency rather than only averages because a few very slow runs often signal a saturated resource.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI enforces rate limits per organisation and model in requests per minute and tokens per minute and publishes them by usage tier. It also offers a Batch API with separate higher limits for work that can wait up to 24 hours. Any system built on these models must plan its scale around those limits.

### 11.2 Anthropic

Anthropic's API also uses requests per minute and input and output tokens per minute limits that rise with usage tier, returns 429 errors with a retry-after header when they are exceeded, and offers a Message Batches API for large asynchronous jobs.

### 11.3 LangChain (LangGraph Platform)

LangChain's deployment offering for LangGraph runs graphs on horizontally scaled servers backed by a Postgres database and a task queue so that long running agent runs survive restarts and can be picked up by any worker. It is a public example of the stateless worker plus shared state pattern in this lesson.

### 11.4 Kubernetes

Kubernetes, originally designed at Google, is the most common platform for running many identical worker replicas. Its Horizontal Pod Autoscaler adds or removes replicas based on metrics, and the CNCF project KEDA scales workers from queue length.

### 11.5 Temporal

Temporal is an open source durable workflow engine (derived from Uber's Cadence) that persists workflow state and lets stateless workers scale horizontally. Several AI agent teams use it to run long multi step agent workflows reliably.

### 11.6 Ray

Ray, built at UC Berkeley and maintained by Anyscale, distributes Python tasks and model serving across clusters. Ray Serve is used for scaling model inference and multi step pipelines across machines.

### 11.7 Production architecture

A typical production architecture has an API gateway with admission control, a queue for bursts, several stateless async workers running the orchestration graph, a shared Postgres or Redis store for state, a rate limiter in front of each model provider, and an autoscaler driven by queue length and latency.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small load test harness for a fake agent that makes three model calls per run. Use asyncio.sleep to simulate model latency so it costs nothing to run.

### 12.2 Step-by-step implementation

1. Write an async run_agent function that awaits three fake model calls of 0.2 to 0.5 seconds.
2. Run 100 agent runs with concurrency limits of 1, 10 and 50 and record total time and p95 latency.
3. Add a simulated provider limit of 20 calls in flight and show what happens to latency at concurrency 50.
4. Add the AdmissionGate from section 6 and measure how many requests are refused at each load level.
5. Write down the maximum throughput your design supports and the resource that limits it.

### 12.3 Production-ready approach

A production ready approach plans capacity from tokens and concurrency, uses async workers with per model limits, keeps state in a shared store, places a queue in front of long runs, autoscales on queue length and latency, and has a clear degradation plan for peak load.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A frequent bug is a synchronous call such as requests.get or a sync SDK client inside an async node. It blocks the whole event loop so one slow call stalls every other run in that worker. Another is a database connection pool smaller than the number of concurrent runs which makes runs wait silently for a free connection.

### 13.2 Debugging techniques

When latency rises under load check where time goes: queue wait, model call time, tool call time or database wait. Traces from the Tracing lesson make this visible step by step. Then raise the specific limit that is saturated or reduce the work per run.

### 13.3 Monitoring

Monitor requests per second, in flight runs, queue length, p95 latency, 429 rate limit responses, tokens per minute against the provider limit, and worker CPU and memory. Alert before tokens per minute reach about 80% of the limit.

### 13.4 Logging

Log run ID, worker ID, queue wait time, model name, tokens used and total latency for each run so you can rebuild what happened during a traffic spike.

### 13.5 Security

Scalability has security sides too. Per user rate limits stop one user or one leaked API key from consuming all capacity. Admission control also protects against denial of service attempts. Shared state stores must enforce tenant isolation so a scaled out worker never loads another customer's run.

### 13.6 Cost optimization

Model tokens usually cost far more than servers. Caching repeated prompts, routing simple requests to smaller models and using batch APIs for non urgent work cut cost as you scale. Scale workers down at night with autoscaling rather than paying for peak capacity all day.

---

## 14. Summary

### 14.1 Key takeaways

- Scalability means handling more load by adding resources without a redesign and without slower or wrong answers.
- Little's law: in flight runs = throughput x latency. LLM workflows have high latency so they need high concurrency.
- Provider rate limits in requests and tokens per minute are often the real ceiling.
- Async workers, concurrency limits, shared state and queues are the main tools.

### 14.2 Important points to remember

- Plan capacity from peak tokens per minute and concurrency before launch.
- Keep workers stateless and decide what happens when the system is full.
- The next lesson covers Distributed Execution which spreads coordinated work across many separate machines.

### 14.3 Quick revision

Scalability lets an orchestrated system serve growing traffic by adding resources rather than rewriting code. Estimate in flight runs with Little's law, find the tightest shared limit which is often the model provider, use async workers with concurrency limits and shared state, and plan graceful degradation for peaks. The next lesson covers Distributed Execution which spreads coordinated work across many separate machines.

