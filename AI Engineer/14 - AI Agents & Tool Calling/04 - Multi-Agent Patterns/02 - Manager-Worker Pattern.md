# Manager-Worker Pattern

*AI Engineer › AI Agents & Tool Calling › Multi-Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/manager-worker-pattern

The previous lesson covered the supervisor pattern where a coordinating agent routes each incoming request to whichever worker fits best. The manager-worker pattern takes that idea further: instead of picking one worker per request a manager owns a fixed team of workers and a running queue of work units tracking progress until the whole job is done.

![A manager agent assigning fixed jobs to a team of workers and tracking a task queue](../images/manager-worker-pattern/1785915181990-655264114.png)

*A manager agent owns a fixed team of workers and a task queue assigning units of work and tracking status.*

---

## 1. Introduction

### 1.1 What is it?

The manager-worker pattern is a multi-agent design where a manager agent owns a pool of worker agents and a queue of work units. The manager breaks a job into units assigns them to workers as those workers become free tracks which units are done and reports back once the whole job is complete.

### 1.2 Why does it exist?

Some jobs are not a handful of routing decisions they are dozens or hundreds of similar small units of work: process every file in a folder review every row in a spreadsheet translate every page in a document. Routing each unit individually the way a supervisor does gets repetitive and does not track overall progress well. The manager-worker pattern exists to handle exactly this kind of bulk repeatable workload.

### 1.3 Why should you learn it?

Any time you need agents to churn through a large batch of similar items this is the pattern you reach for. It also introduces the idea of a task queue and worker pool concepts that show up constantly in distributed systems and that carry directly into how you would scale a multi-agent system in production.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **A warehouse shift manager**
> 
> A warehouse shift manager does not personally pack every box. They look at the list of orders to fulfill hand out orders to whichever packer is currently free and keep a running tally of what is packed and what is left. When a packer finishes one order the manager hands them the next one from the queue. That is the manager-worker pattern acted out by people instead of agents.

### 2.2 Business problem

> 💡 **A backlog of documents to process**
> 
> A legal team has ten thousand contracts that need a specific clause extracted from each one. A single agent working through them one at a time would take far too long and a supervisor picking a worker per contract adds no value since every contract needs the exact same kind of work. What is needed is a manager that keeps a queue of the ten thousand contracts and a pool of identical extraction workers churning through it in parallel.

### 2.3 Why this concept is needed

> 💡 **Progress tracking at scale**
> 
> When there are many units of similar work someone has to know how many are done how many are left and whether any failed and need a retry. The manager-worker pattern gives that bookkeeping role an explicit owner the manager instead of leaving each worker to somehow coordinate with the others directly.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Manager | The agent that owns the task queue and tracks overall job progress |
| Worker pool | A fixed set of worker agents usually running the same kind of task |
| Task queue | The ordered list of work units waiting to be picked up by a free worker |
| Unit of work | One small self-contained piece of the larger job |
| Progress state | The manager's record of which units are done pending or failed |
| Retry | Reassigning a failed unit of work back into the queue |

### 3.2 Fundamental principles

The supervisor pattern from the previous lesson makes one routing decision per incoming request picking a different worker depending on what that request needs. The manager-worker pattern instead owns a fixed team and pushes many similar units of work through them tracking a queue rather than making a fresh routing decision each time. The manager's core loop is closer to a job scheduler than a decision maker. Anthropic's public guide Building Effective Agents calls a close cousin of this the orchestrator-workers workflow where an LLM decides how to split the job at run time instead of following a fixed rule.

![Supervisor picking a worker per request compared with a manager running a fixed team against a task queue](../images/manager-worker-pattern/1785915183945-909834045.png)

*A supervisor routes individual requests to varied workers while a manager runs a fixed worker pool against a shared task queue.*

### 3.3 Important components

- The job decomposition step that splits the incoming job into independent units of work
- The task queue holding units that are waiting to be picked up
- The worker pool a fixed or elastic set of workers pulling from the queue
- The progress tracker recording status per unit
- The retry policy deciding what happens when a unit fails

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **From job to completion report**
> 
> - The manager receives the overall job and splits it into independent units of work.
> - All units are pushed onto a task queue.
> - A free worker pulls the next unit off the queue.
> - The worker processes that unit and reports success or failure back to the manager.
> - The manager updates its progress record for that unit.
> - If the unit failed the manager decides whether to retry it or mark it as a permanent failure.
> - Once the queue is empty and all units are resolved the manager reports the job complete.

### 4.2 Internal processing

Internally the manager's loop is mostly bookkeeping rather than reasoning. It watches the queue assigns the next unit to any free worker and updates a status table as results come in. The only real decision points are how to split the job into units in the first place and what to do when a unit fails everything in between is mechanical queue management.

![Flow from job arrival through queueing worker assignment progress update and completion check](../images/manager-worker-pattern/1785915185715-118227281.png)

*The manager splits the job into units queues them assigns each to a free worker and loops until every unit is done.*

### 4.3 Data flow

Data flows through the manager-worker pattern in three stages. The job first becomes a set of independent units of work. Those units move through the queue to whichever worker is free in no particular fixed order. Finally per-unit results roll up into one progress record that the manager reports once the whole job finishes.

![Job broken into units of work then assigned via a queue then tracked as progress](../images/manager-worker-pattern/1785915187286-229636764.png)

*A job splits into units of work those units get queued and assigned and results roll up into tracked progress.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In production the manager sits above a task queue and a pool of workers similar in shape to the supervisor pattern from the previous lesson but built around a queue instead of a single routing decision. Workers pull work independently and may call their own tools and the manager persists progress state so a crash mid-job does not lose track of what was already completed an idea the Memory Patterns module later in this category covers in depth.

![End-to-end architecture with a manager task queue worker pools tool calls and progress state compared against the supervisor pattern](../images/manager-worker-pattern/1785915188795-239345205.png)

*The manager owns a task queue feeding worker pools persists progress state and reports a completed job building on the previous lesson's supervisor pattern.*

### 5.2 Component interaction

- Next lesson Planner-Executor Pattern separates planning from execution more explicitly than the manager's simpler queue-based split
- The Workflow Patterns module's Parallel Workflow lesson covers the simpler case of running fixed known steps in parallel that the manager-worker pattern generalizes to a dynamic variable-sized queue
- The Memory Patterns module explains how the manager's progress state can survive restarts without losing track of completed units

### 5.3 Scalability considerations

The manager-worker pattern scales naturally by adding more workers to the pool since units of work are independent by design. The bottleneck usually shifts to the manager's bookkeeping and the queue itself under very high throughput that is why production systems often back the queue with a real message queue system rather than an in-memory list.

### 5.4 Where it fits in production

This pattern fits any batch or bulk processing job: document pipelines data extraction over many records bulk translation or large-scale evaluation runs. It typically runs as a background job system rather than sitting directly in the request path of a live user-facing call.

---

## 6. Examples

### 6.1 Beginner example

A manager with three summarizer workers processes a folder of twenty short articles. Each article is one unit of work. The manager queues all twenty workers pull articles as they finish the previous one and the manager reports back once all twenty summaries are done.

### 6.2 Intermediate example

A manager processing a batch of five hundred support tickets splits them into individual units assigns them to a pool of ten classification workers retries any ticket that a worker fails to classify and produces a final report of how many tickets were auto-resolved versus escalated.

### 6.3 Real-world production example

> 💡 **Bulk document extraction pipeline**
> 
> A financial services company runs a manager-worker system to extract structured data from thousands of incoming invoices each day. The manager queues each invoice as a unit of work a pool of extraction workers pulls from the queue and any invoice that fails extraction gets retried up to three times before being flagged for a human to review. The manager tracks daily throughput and failure rate as its core operational metrics.

---

## 7. Code Implementation

### 7.1 Complete implementation

```python
# A minimal manager-worker pattern implementation using a plain queue.
# The manager splits a job into units, a fixed pool of workers processes
# them, and the manager tracks progress including retries.

from collections import deque
from dataclasses import dataclass, field
from typing import Callable


@dataclass
class UnitResult:
    unit: str
    success: bool
    output: str = ""


class Worker:
    """A worker that processes one unit of work at a time."""

    def __init__(self, name: str, process: Callable[[str], UnitResult]):
        self.name = name
        self.process = process

    def run(self, unit: str) -> UnitResult:
        return self.process(unit)


class Manager:
    """Owns the task queue, the worker pool, and progress tracking."""

    def __init__(self, workers: list[Worker], max_retries: int = 2):
        self.workers = workers
        self.max_retries = max_retries
        self.queue: deque[str] = deque()
        self.retries: dict[str, int] = {}
        self.completed: list[UnitResult] = []
        self.failed: list[str] = []

    def submit_job(self, units: list[str]) -> None:
        self.queue.extend(units)
        for u in units:
            self.retries[u] = 0

    def run_job(self) -> None:
        worker_index = 0
        while self.queue:
            unit = self.queue.popleft()
            worker = self.workers[worker_index % len(self.workers)]
            worker_index += 1

            result = worker.run(unit)
            if result.success:
                self.completed.append(result)
            else:
                self.retries[unit] += 1
                if self.retries[unit] <= self.max_retries:
                    self.queue.append(unit)  # retry later
                else:
                    self.failed.append(unit)

    def report(self) -> str:
        return (
            f"Completed: {len(self.completed)}, "
            f"Failed permanently: {len(self.failed)}"
        )


def flaky_extract(unit: str) -> UnitResult:
    # Simulates a worker that fails on units containing "bad" once,
    # then succeeds on retry, to demonstrate the retry path.
    if "bad" in unit and unit not in flaky_extract.seen:
        flaky_extract.seen.add(unit)
        return UnitResult(unit=unit, success=False)
    return UnitResult(unit=unit, success=True, output=f"extracted:{unit}")


flaky_extract.seen = set()


if __name__ == "__main__":
    workers = [Worker(f"worker-{i}", flaky_extract) for i in range(3)]
    manager = Manager(workers, max_retries=2)

    manager.submit_job(["invoice-1", "invoice-2-bad", "invoice-3", "invoice-4"])
    manager.run_job()

    print(manager.report())
    for r in manager.completed:
        print(" ", r.unit, "->", r.output)

```

Expected output. The bad invoice fails once goes to the back of the queue and succeeds on retry so it is printed last:

```text
Completed: 4, Failed permanently: 0
  invoice-1 -> extracted:invoice-1
  invoice-3 -> extracted:invoice-3
  invoice-4 -> extracted:invoice-4
  invoice-2-bad -> extracted:invoice-2-bad
```

### 7.2 Code explanation

- Manager.submit_job pushes every unit of the job onto the queue and initialises retry counters
- Manager.run_job is the core loop pulling units off the queue and handing them round robin to workers
- A failed unit is re-queued up to max_retries times before being recorded as a permanent failure
- The flaky_extract function simulates a real-world worker that fails once on a bad unit to exercise the retry path
- This version runs one unit at a time so it shows the bookkeeping clearly but gives no speed up. Section 7.4 runs the workers concurrently

### 7.3 Best coding practices

- Keep units of work fully independent so any worker can process any unit in any order
- Always cap retries an unbounded retry loop can hide a genuinely broken unit forever
- Persist queue and progress state outside the process for any job that might outlive a single run
- Track failed units separately so they can be inspected instead of silently dropped

### 7.4 Running workers concurrently

LLM calls spend most of their time waiting on the network so real worker pools run them concurrently. The version below uses asyncio.Queue. Four workers pull from the same queue and a stub function stands in for the model call. Invoice INV-7 always times out so it is retried twice and then recorded as failed.

```python
import asyncio
import time


CALLS = {"count": 0}


async def fake_llm_extract(invoice: str) -> str:
    CALLS["count"] += 1
    await asyncio.sleep(0.5)
    if invoice.endswith("7"):
        raise TimeoutError("model timed out")
    return f"total for {invoice}"


async def worker(queue: asyncio.Queue, results: dict, failed: list, max_retries: int):
    while True:
        invoice, attempt = await queue.get()
        try:
            results[invoice] = await fake_llm_extract(invoice)
        except TimeoutError:
            if attempt < max_retries:
                queue.put_nowait((invoice, attempt + 1))
            else:
                failed.append(invoice)
        finally:
            queue.task_done()


async def manager(invoices: list[str], pool_size: int = 4, max_retries: int = 2):
    queue: asyncio.Queue = asyncio.Queue()
    for invoice in invoices:
        queue.put_nowait((invoice, 0))
    results: dict[str, str] = {}
    failed: list[str] = []
    workers = [
        asyncio.create_task(worker(queue, results, failed, max_retries))
        for i in range(pool_size)
    ]
    await queue.join()
    for task in workers:
        task.cancel()
    return results, failed


start = time.perf_counter()
invoices = [f"INV-{n}" for n in range(1, 13)]
results, failed = asyncio.run(manager(invoices))
elapsed = time.perf_counter() - start
print(f"done: {len(results)} failed: {failed}")
print(f"model calls: {CALLS['count']}")
print(f"finished in under 3 seconds: {elapsed < 3}")

```

Output:

```text
done: 11 failed: ['INV-7']
model calls: 14
finished in under 3 seconds: True
```

Fourteen calls of half a second each would take 7 seconds one after another. With four workers the job finishes in about 2.5 seconds. queue.join() waits until every unit including retries has been marked done which is how the manager knows the job is finished.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Celery a mature Python task queue often used to implement the worker pool side of this pattern
- LangGraph whose Send API fans one node out into many parallel worker runs and gathers their results back into shared state
- Ray for distributing a large worker pool across multiple machines
- RQ (Redis Queue) a lightweight option for smaller manager-worker deployments
- Batch APIs from OpenAI and Anthropic which accept a whole file of requests and process them asynchronously at a lower price

### 8.2 Frameworks

- Celery or Ray when the worker pool needs to run across multiple processes or machines
- LangGraph when the manager's logic needs to stay tightly coupled with LLM reasoning steps
- A plain in-process queue like the example above for smaller batch jobs

### 8.3 Tools

- A message broker like Redis or RabbitMQ to back the task queue in production
- A dashboard showing queue depth completed count and failure rate in real time
- A dead-letter queue to collect units that exhausted their retries

### 8.4 When to use each

- Use Celery or Ray when the job is large enough to need distributed workers across machines
- Use an in-process asyncio queue when the whole job comfortably runs on a single machine
- Use LangGraph when the manager itself needs LLM-driven decisions about splitting or retrying units
- Use a provider Batch API when results are not needed within minutes since it cuts the per-token price and removes the need to manage rate limits yourself

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Scales naturally by adding more workers to the pool
- Gives clear built-in progress tracking for large batch jobs
- Handles failures gracefully through retries instead of failing the whole job

### 9.2 Drawbacks

- Only fits jobs that can actually be split into independent units
- The manager's queue and progress state become a new piece of infrastructure to maintain
- Poorly sized units too small or too large hurt throughput either way

### 9.3 Trade-offs

- More workers increase throughput but also increase coordination and cost
- Smaller units improve load balancing but increase per-unit overhead
- Aggressive retries improve reliability but can mask a systematically broken unit

### 9.4 Common mistakes

- Splitting a job into units that are not actually independent causing race conditions
- Not capping retries letting a broken unit consume resources forever
- Losing progress state on a crash because it was only kept in memory
- Sizing the worker pool without measuring where the actual bottleneck is

---

## 10. Best Practices

### 10.1 Industry standards

- Persist the task queue and progress state outside the manager's process
- Make unit processing idempotent so a retry after a partial failure is safe
- Expose queue depth and failure rate as first-class metrics

### 10.2 Optimization techniques

- Batch small units together when per-unit overhead dominates actual processing time
- Scale the worker pool up or down based on current queue depth
- Prioritize the queue so time-sensitive units get processed before lower-priority ones

### 10.3 Performance recommendations

- Measure per-unit processing time and watch for outliers that signal a stuck worker
- Set a per-unit timeout so one hanging worker cannot block the rest of the pool
- Size the pool to the LLM provider's rate limits on requests and tokens per minute. Too many workers just produce 429 errors
- Retry rate limit errors with exponential backoff and jitter instead of an immediate re-queue
- Report progress incrementally rather than only at full job completion for visibility on long jobs

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's Batch API is a public managed manager-worker system. You upload a JSONL file of requests and OpenAI works through them asynchronously within a 24 hour window at a discounted price then returns a results file with one line per request.

### 11.2 Anthropic

Anthropic's Message Batches API works the same way. A batch holds many independent requests and the API reports how many have succeeded errored or expired while the batch is processing.

### 11.3 Amazon Web Services

AWS Step Functions offers a Distributed Map state that reads a large list of items such as files in an S3 bucket and runs a child workflow for each item in parallel with limits on concurrency and on tolerated failures.

### 11.4 Shopify

Shopify's public GraphQL Admin API has bulk operations. You submit one large query or mutation and Shopify processes it in the background then gives you a JSONL file of results to download instead of making you send thousands of small calls.

### 11.5 Google Cloud

Vertex AI batch prediction lets teams run a model over a large input file stored in Cloud Storage or BigQuery. Google manages the workers and writes the predictions back once the job finishes.

### 11.6 Anyscale

Anyscale the company behind the open source Ray project documents Ray Data for batch LLM inference where a dataset is split into blocks and processed by a pool of model replicas across a cluster.

### 11.7 Production architecture

Across these systems the shared architecture is a durable queue in front of a worker pool with a manager or tracker layer responsible for splitting jobs assigning units retrying failures and reporting overall progress.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a manager-worker system that processes a list of customer reviews classifying each one as positive negative or neutral using a fixed pool of classifier workers and a queue.

### 12.2 Step-by-step implementation

1. Define a unit of work as one review and load a list of sample reviews into the queue
2. Create a small pool of worker instances that each classify one review at a time
3. Write the manager's run loop to assign queued reviews to free workers
4. Add a retry policy for reviews that a worker fails to classify capped at a fixed number of attempts
5. Track completed classifications and permanently failed reviews separately
6. Print a final report showing counts per sentiment class and any permanent failures

### 12.3 Production-ready approach

For production back the queue with a real message broker so progress survives a restart run workers as separate processes or containers so the pool can scale independently and persist per-unit results to a database instead of an in-memory list so the job's history can be audited later.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- Two workers picking up the same unit due to a race condition in queue access
- Retries silently exceeding their cap because the retry counter was reset incorrectly
- A unit that depends on another unit's output breaking the independence assumption

### 13.2 Debugging techniques

- Log every assignment of a unit to a worker along with a timestamp
- Replay a single failed unit in isolation to see exactly why it failed
- Check for duplicate processing by tracking a unique ID per unit through its full lifecycle

### 13.3 Monitoring

- Track queue depth over time to catch a worker pool that cannot keep up with incoming units
- Monitor failure rate per unit type a spike often points to a specific broken input pattern
- Alert when average time-in-queue exceeds an acceptable threshold

### 13.4 Logging

- Log unit ID assigned worker outcome and retry count together for each attempt
- Keep a separate log stream for permanently failed units so they are easy to review
- Include job-level summaries in logs not just per-unit entries

### 13.5 Security

- Make sure units of work from different customers or tenants cannot leak into each other's results
- Validate unit content before processing especially if units come from untrusted uploads
- Limit how much of a customer's data a single unit exposes to any one worker

### 13.6 Cost optimization

- Right-size the worker pool to actual queue depth instead of running an oversized pool at all times
- Batch cheap similar units together to reduce fixed per-call overhead
- Send non-urgent bulk jobs through a provider Batch API which is priced lower than normal requests
- Set a sensible retry cap since unlimited retries on a broken unit burn cost without benefit

---

## 14. Summary

### 14.1 Key takeaways

- The manager-worker pattern is built for jobs made of many independent similar units of work
- A task queue and a fixed worker pool replace the per-request routing decision used by a supervisor
- The manager's real job is bookkeeping: assignment progress tracking and retries

### 14.2 Important points to remember

- Only split a job into units if those units are genuinely independent of each other
- Always cap retries and persist progress state outside the process for real workloads
- Track queue depth and failure rate as core operational metrics
- The next lesson Planner-Executor Pattern separates planning from execution even more explicitly

### 14.3 Quick revision

The manager-worker pattern handles bulk repeatable work by splitting a job into independent units pushing them through a queue and assigning them to a fixed pool of workers while the manager tracks progress and retries failures. It scales cleanly by adding workers and fits background batch jobs better than live request handling. The next lesson looks at the planner-executor pattern that separates the job of deciding what to do from the job of actually doing it.

![This lesson Manager-Worker Pattern leads to the next lesson Planner-Executor Pattern](../images/manager-worker-pattern/1785915190524-406343393.png)

*Next lesson: Planner-Executor Pattern.*

