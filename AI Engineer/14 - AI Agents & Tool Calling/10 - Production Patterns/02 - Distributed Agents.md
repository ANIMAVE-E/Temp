# Distributed Agents

*AI Engineer › AI Agents & Tool Calling › Production Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/distributed-agents

The previous lesson closed the Reliability Patterns module with human approval. This lesson opens the Production Patterns module with distributed agents. Here the question changes from how one agent run behaves to how thousands of runs are served at once. Distributed agents spread agent work across many machines or worker processes so the system can handle more load and survive a machine failure.

![An agent workload too large for one machine spread by distributed agents across several machines resulting in the system handling far more load than a single machine could](../images/distributed-agents/1785918720337-279203934.png)

*This is exactly what distributed agents provide: spreading agent workload across several machines to handle load no single machine could manage alone.*

---

## 1. Introduction

### 1.1 What is it?

A distributed agent system runs agent work on several machines that share a task queue and a state store. Any worker can pick up any task. The agent's memory and progress live in the shared store and not inside one worker's RAM. If a worker dies another one carries on.

### 1.2 Why does it exist?

One machine has limits. It has a fixed number of CPU cores and a fixed amount of memory and one network link. It can also crash or be restarted for a deploy. An agent product serving thousands of users needs more capacity than one box and cannot go down every time one box does. Note that LLM agents spend most of their time waiting on model and tool APIs. So a single async process can already run many agents at once. Distribution is mainly about fault tolerance and about scaling beyond what one process can handle.

### 1.3 Why should you learn it?

Multi agent systems were covered in the Prompting and APIs category and in the Multi Agent Patterns module of this category. They are about several agents cooperating on one task. Distributed agents are about running agent work across machines. The two often meet in production. The ideas here such as queues and leases and idempotency also appear in every backend system design interview.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a Swiggy style delivery hub at dinner time. Orders go into one shared list. Any free rider takes the next order. If a rider's bike breaks down the order goes back on the list after a while and another rider takes it. No order belongs to one rider forever. Distributed agents work the same way: tasks sit in a shared queue and any healthy worker can take one.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support automation startup ran its agent on one large VM. During a sale the ticket backlog grew to several hours. A deploy restart also wiped every in progress conversation. The team moved conversation state into Postgres and tickets into a queue and ran ten small stateless workers behind it. Backlog dropped to minutes and deploys stopped losing work.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Human approval and the other reliability patterns make one run safe. They do not help when there are more runs than one machine can serve or when the machine itself fails. Distribution solves capacity and availability. It also brings new problems such as duplicate processing and shared rate limits which this lesson covers.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Worker | A process that pulls tasks from a queue and runs the agent for them |
| Stateless worker | A worker that keeps no task state in memory between tasks so any worker can take any task |
| Task queue | A shared list of pending tasks such as Redis or SQS or a Postgres table |
| Lease or visibility timeout | The time a worker holds a task before the queue hands it to someone else |
| At least once delivery | A guarantee that every task is delivered but some may be delivered twice |
| Idempotency | Processing the same task twice gives the same result as processing it once |
| Partitioning | Routing related work such as one conversation to the same worker using a key |

### 3.2 Fundamental principles

The central idea is to separate compute from state. Workers are interchangeable and hold nothing important in memory. State lives in a shared database and work lives in a shared queue. Because any worker can crash the queue gives each task a lease. If the worker does not finish in time the task becomes visible again. This gives at least once delivery so every task handler must be idempotent.

![Single-machine agent system having every agent run on one machine compared with distributed agents running across several machines working together](../images/distributed-agents/1785918725375-845365119.png)

*This comparison shows exactly what distributed agents provide: workload spread across several machines instead of concentrated on just one.*

### 3.3 Important components

- A shared task queue that hands out tasks with leases.
- Stateless workers that run the agent loop for one task at a time or many with async.
- A shared state store for conversation history and checkpoints and results.
- A shared rate limiter so all workers together stay under the model provider's limits.
- Autoscaling that adds or removes workers based on queue length.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - An API server puts a task such as a new ticket into the queue.
> - A free worker receives the task and the queue starts its lease timer.
> - The worker loads state from the shared store and runs the agent.
> - It writes the result and deletes the task from the queue.
> - If the worker crashes the lease expires and another worker gets the same task.

### 4.2 Internal processing

Two details matter in practice. First the lease must be longer than a normal task but not so long that a crashed task waits forever. Agent tasks can take minutes so workers often extend the lease while they run. Second the model provider's rate limit is shared. Ten workers each sending 20 requests per minute hit a 100 per minute limit even though each worker looks fine on its own. A shared limiter usually kept in Redis fixes this.

![Incoming work exceeding what one machine can handle alone work distributed across several machines running agents machines coordinating through shared state or messaging system handling the combined load reliably together](../images/distributed-agents/1785918729539-397913930.png)

*This flow is exactly the practical process behind scaling an agent system beyond what one machine could handle.*

### 4.3 Data flow

Work can be split in two ways. Competing consumers means every worker takes any next task which balances load well. Partitioning means tasks with the same key such as a conversation ID always go to the same worker which helps local caching and ordering. Most agent systems use competing consumers and keep state in the shared store so ordering is handled by the conversation lock rather than by routing.

![Distributed agent considerations including coordination keeping agents on different machines aligned load balancing spreading work evenly across machines and fault tolerance handling one machine failing without losing the whole system](../images/distributed-agents/1785918732528-364682541.png)

*Recognizing these considerations together is exactly what a developer needs to build a reliable distributed agent system.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A typical layout has an API layer that accepts requests and writes tasks to a queue. A pool of workers runs in containers on Kubernetes or a serverless platform. Postgres holds conversations and checkpoints. Redis holds the rate limiter and short lived locks. An autoscaler watches queue depth and adds workers when the backlog grows.

![An application with agent workload exceeding a single machine capacity work distributed across several coordinated machines shared state or messaging keeping distributed agents aligned system reliably handling load no single machine could manage alone](../images/distributed-agents/1785918734848-330759576.png)

*This end-to-end view is exactly how distributed agents fit into a real application whose agent workload exceeds a single machine's capacity.*

### 5.2 Component interaction

- The next lesson covers stateful agents which save progress so a run survives restarts. That is what lets a task move safely from one worker to another.
- This builds on load balancing from the API Production Concepts module of the Prompting and APIs category.
- It connects to shared memory in the Memory Patterns module because distributed workers share memory through an external store.

### 5.3 Scalability considerations

Scale workers on queue depth and age of the oldest task rather than CPU. Agent workers mostly wait on network calls so CPU stays low even when they are overloaded. Remember that the model provider's tokens per minute limit caps total throughput. Adding workers beyond that limit only adds waiting.

### 5.4 Where it fits in production

Use distributed workers once you need more than one process for capacity or need zero downtime deploys and survival of machine failure. Many teams reach this point early because even small products want deploys that do not drop in progress work.

---

## 6. Examples

### 6.1 Beginner example

Sometimes all messages of one conversation should go to the same worker. A stable hash of the conversation ID does this. The code uses hashlib because Python's built in hash for strings changes between processes and would route the same conversation to different workers on different machines.

```python
import hashlib

WORKERS = ["worker-0", "worker-1", "worker-2"]


def route(conversation_id):
    digest = hashlib.sha256(conversation_id.encode()).hexdigest()
    return WORKERS[int(digest, 16) % len(WORKERS)]


for conv in ["conv-ravi", "conv-meera", "conv-ravi", "conv-sana", "conv-meera"]:
    print(conv, "->", route(conv))
```

Running the file prints this output.

```text
conv-ravi -> worker-1
conv-meera -> worker-2
conv-ravi -> worker-1
conv-sana -> worker-2
conv-meera -> worker-2
```

### 6.2 Intermediate example

Each of three workers wants to send 40 model requests in the same minute. The provider allows 100 per minute for the whole account. A shared limiter counts requests for all workers together and defers the extra 20 instead of letting the provider reject them with 429 errors.

```python
class SharedLimiter:
    def __init__(self, limit_per_minute):
        self.limit = limit_per_minute
        self.used = {}

    def try_acquire(self, minute):
        count = self.used.get(minute, 0)
        if count >= self.limit:
            return False
        self.used[minute] = count + 1
        return True


limiter = SharedLimiter(limit_per_minute=100)
sent, deferred = {}, {}
for worker in ["machine-a", "machine-b", "machine-c"]:
    for _ in range(40):
        ok = limiter.try_acquire(minute=0)
        bucket = sent if ok else deferred
        bucket[worker] = bucket.get(worker, 0) + 1

print("Sent this minute:", sent, "total", sum(sent.values()))
print("Deferred to next minute:", deferred)
```

Running the file prints this output.

```text
Sent this minute: {'machine-a': 40, 'machine-b': 40, 'machine-c': 20} total 100
Deferred to next minute: {'machine-c': 20}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Anthropic described its multi agent research system in a public engineering post. A lead agent starts several subagents that search in parallel. Because these agents are long running and stateful the team used rainbow deployments. New versions are rolled out while old versions keep serving runs that are already in progress so no running agent is cut off.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below simulates three workers sharing one queue with a 30 second lease. Worker b crashes while holding ticket 2. Nobody deletes that message so it becomes visible again when the lease expires and worker a processes it. The simulation uses a fake clock so the output is the same on every run.

```python
from dataclasses import dataclass


@dataclass
class Message:
    task_id: str
    visible_at: int = 0
    attempts: int = 0


class LeaseQueue:
    def __init__(self, task_ids, lease_seconds):
        self.messages = [Message(t) for t in task_ids]
        self.lease = lease_seconds

    def receive(self, now):
        for msg in self.messages:
            if msg.visible_at <= now:
                msg.visible_at = now + self.lease
                msg.attempts += 1
                return msg
        return None

    def delete(self, msg):
        self.messages.remove(msg)


queue = LeaseQueue([f"ticket-{i}" for i in range(1, 6)], lease_seconds=30)
results = {}
workers = {"machine-a": None, "machine-b": None, "machine-c": None}
crash = {("machine-b", 10)}
alive = set(workers)

for now in range(0, 80, 10):
    for name in workers:
        if name not in alive:
            continue
        if (name, now) in crash:
            alive.discard(name)
            print(f"t={now:>2} {name} crashed while holding {workers[name].task_id}")
            continue
        held = workers[name]
        if held:
            if held.task_id not in results:
                results[held.task_id] = name
            queue.delete(held)
            print(f"t={now:>2} {name} finished {held.task_id} (attempt {held.attempts})")
            workers[name] = None
        msg = queue.receive(now)
        if msg:
            workers[name] = msg
            print(f"t={now:>2} {name} picked {msg.task_id}")

print("Processed by:", results)
print("Left in queue:", [m.task_id for m in queue.messages])
```

Running the file prints this output.

```text
t= 0 machine-a picked ticket-1
t= 0 machine-b picked ticket-2
t= 0 machine-c picked ticket-3
t=10 machine-a finished ticket-1 (attempt 1)
t=10 machine-a picked ticket-4
t=10 machine-b crashed while holding ticket-2
t=10 machine-c finished ticket-3 (attempt 1)
t=10 machine-c picked ticket-5
t=20 machine-a finished ticket-4 (attempt 1)
t=20 machine-c finished ticket-5 (attempt 1)
t=30 machine-a picked ticket-2
t=40 machine-a finished ticket-2 (attempt 2)
Processed by: {'ticket-1': 'machine-a', 'ticket-3': 'machine-c', 'ticket-4': 'machine-a', 'ticket-5': 'machine-c', 'ticket-2': 'machine-a'}
Left in queue: []
```

### 7.2 Code explanation

- LeaseQueue.receive hands out the first visible message and hides it for lease_seconds. This is how SQS visibility timeout and similar features work.
- A worker deletes the message only after finishing. A crash before delete means the message comes back.
- results is written only if the task ID is not already there. This keeps processing idempotent if a slow worker finishes after its lease expired.
- The output shows ticket 2 on attempt 2 handled by machine a after machine b crashed.

### 7.3 Best coding practices

- Keep workers stateless and store all task state in a shared database.
- Delete or acknowledge a task only after its result is saved.
- Make every task handler idempotent using the task ID as a key.
- Share one rate limiter across all workers for each model provider.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Celery and RQ for Python task queues backed by Redis or RabbitMQ.
- Ray for distributed Python where agents run as actors or tasks across a cluster.
- Managed queues such as Amazon SQS and Google Cloud Pub/Sub and streams such as Kafka.

### 8.2 Frameworks

Temporal runs workflows on workers that poll task queues and resumes a workflow on another worker if one dies. LangGraph graphs compiled with a Postgres checkpointer can also run on any worker because their state lives in the database.

### 8.3 Tools

Kubernetes runs the workers and restarts failed ones. KEDA can scale a Kubernetes deployment on queue length. Redis is the usual place for shared rate limiters and locks.

### 8.4 When to use each

Start with one async process if load is small. Move to a queue plus stateless workers once you need high availability or more throughput. Use Ray when work is compute heavy such as local model inference. Use Temporal when runs are long and need durable step history.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Capacity grows by adding workers without changing agent code.
- One machine failing does not lose tasks because leases hand them to other workers.
- Deploys can roll workers one by one without downtime.

### 9.2 Drawbacks

- At least once delivery means duplicate processing is possible and handlers must be idempotent.
- Shared state and rate limits add infrastructure such as Redis and Postgres.
- Debugging needs a trace ID that follows a task across workers.

### 9.3 Trade-offs

Distribution trades simplicity for capacity and resilience. A single process is easier to debug. A pool of workers survives failures and scales. Do not distribute early for raw speed because model API limits usually cap throughput first.

### 9.4 Common mistakes

- Keeping conversation state in worker memory so a restart loses it.
- Acknowledging the task before the work is saved so a crash loses the task.
- Each worker having its own rate limiter so the fleet overshoots the provider limit.
- Using Python's built in hash for routing across machines.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is stateless workers behind a queue with leases and dead letter queues for tasks that fail repeatedly. State goes in Postgres or a similar store. Rate limits are shared. Every log line carries the task ID and trace ID.

### 10.2 Optimization techniques

Use async workers so each process runs many agent tasks while waiting on APIs. Batch small tasks. Extend leases for long tasks instead of setting a huge default lease.

### 10.3 Performance recommendations

Load test with realistic agent tasks and kill workers during the test. Check that every task finishes exactly once in the results store and that the provider never returns 429 errors in bulk.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic's engineering post on its multi agent research system describes parallel subagents and rainbow deployments that keep long running agent sessions alive while new code rolls out.

### 11.2 OpenAI

OpenAI's Codex runs each coding task in its own isolated cloud sandbox. Many tasks run in parallel on separate machines and each task can be inspected on its own.

### 11.3 Amazon Web Services

Amazon SQS uses a visibility timeout. A received message is hidden from other consumers until it is deleted or the timeout ends. This is the lease mechanism used in this lesson's code.

### 11.4 LangChain

LangGraph's deployment platform runs agent graphs on a pool of workers. Its documentation describes Postgres for persisting threads and checkpoints and Redis for coordinating background runs.

### 11.5 Temporal

Temporal workers poll task queues. If a worker dies its workflows continue on another worker from their recorded history. Many companies use it for long running AI and backend workflows.

### 11.6 Kubernetes and KEDA

KEDA is a CNCF project that scales Kubernetes workloads on event sources such as queue length. Teams use it to add agent workers when the backlog grows and remove them when it shrinks.

### 11.7 Production architecture

A common production design is API servers that enqueue tasks and a pool of stateless async workers on Kubernetes. Postgres stores state and checkpoints. Redis holds rate limiters and locks. An autoscaler watches queue depth. A dead letter queue collects tasks that keep failing.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small simulated cluster of agent workers that share one queue with leases and a shared rate limiter.

### 12.2 Step-by-step implementation

1. Write a queue with receive and delete and a lease timer.
2. Run three workers in a loop with a fake clock and make one crash while holding a task.
3. Check that the crashed task is processed by another worker and appears once in the results.
4. Add a shared limiter and check that total requests per minute stay under the limit.
5. Add a dead letter list for tasks that fail three times.

### 12.3 Production-ready approach

Replace the fake queue with Redis or SQS and run workers as separate processes in Docker. Store results in Postgres with the task ID as a unique key. Add a Redis rate limiter and scale workers on queue depth.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is duplicate side effects. A slow worker finishes after its lease expired and another worker has already processed the same task. Without an idempotency check the customer gets two emails.

### 13.2 Debugging techniques

Search logs by task ID to see every worker that touched it and every attempt. Compare attempt counts with the lease length. Many retries usually mean the lease is shorter than the real task time.

### 13.3 Monitoring

Track queue depth and age of the oldest task and tasks per worker and 429 errors from model providers. Alert on a growing dead letter queue.

### 13.4 Logging

Log worker name and task ID and attempt number and trace ID on every line. Without these fields logs from many machines cannot be stitched together.

### 13.5 Security

Use TLS between workers and stores. Give workers only the credentials they need. Validate task payloads because a queue is another input that an attacker might reach.

### 13.6 Cost optimization

Scale to zero or a small minimum at night. Since workers mostly wait on APIs use async to run many tasks per worker before adding machines.

---

## 14. Summary

### 14.1 Key takeaways

- Distributed agents run on many stateless workers that share a queue and a state store.
- Leases give at least once delivery so handlers must be idempotent.
- Model provider limits are shared and need a shared rate limiter.
- Scale on queue depth and keep state outside the workers.

### 14.2 Important points to remember

- Separate compute from state.
- Acknowledge a task only after its result is saved.
- Use stable hashing such as hashlib for routing and never the built in hash.
- The next lesson covers stateful agents which save progress so a run survives restarts.

### 14.3 Quick revision

Distributed agents spread work across many workers that share a queue and a state store. Leases recover tasks from crashed workers and idempotent handlers make duplicates harmless. The next lesson covers stateful agents which save progress so a run survives restarts.

