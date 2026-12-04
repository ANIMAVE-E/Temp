# Queue-Based Workflows

*AI Engineer › Orchestration Frameworks › Production Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/queue-based-workflows

Distributed Execution in the previous lesson spread work across many machines. This lesson covers Queue-Based Workflows: putting a durable queue between the code that creates work and the workers that do it, so bursts are absorbed, workers pull at their own pace and failed jobs are retried instead of lost.

![Work arriving faster than it can always be processed immediately queue-based workflows holding that work reliably until it can genuinely be handled no task ever lost even during a real temporary traffic spike](../images/queue-based-workflows/1785999252186-520550984.png)

*This is exactly what queue-based workflows provide: reliably holding work until it can genuinely be processed ensuring nothing gets lost during a spike.*

---

## 1. Introduction

### 1.1 What is it?

A queue based workflow splits a system into producers and consumers. Producers such as an API endpoint put a small message describing a job onto a message queue and return quickly. Consumers called workers pull messages, do the slow work (model calls, document parsing, embedding) and acknowledge each message only after it succeeds. The queue is a separate durable service such as Redis, RabbitMQ, Amazon SQS or Kafka so jobs survive restarts.

### 1.2 Why does it exist?

LLM work is slow and bursty. A summarising job can take 30 seconds and a marketing campaign can bring 5,000 requests in a minute. If every request is handled inside the web request, servers run out of connections, users hit timeouts and any crash loses the job. A queue decouples the rate at which work arrives from the rate at which it can be done, and its acknowledgement model gives at least once processing.

### 1.3 Why should you learn it?

Almost every production AI feature that takes more than a few seconds uses a queue: document ingestion for RAG, batch evaluations, report generation, email triage agents and long agent runs that notify the user when done. Knowing acknowledgements, visibility timeouts, retries and dead letter queues lets you build these features without lost or duplicated work.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> At a busy Aadhaar seva kendra you take a token at the entrance and sit down. Counters call the next token when they are free. If a counter closes in the middle of your work your token goes back to the front of the list. If your documents are invalid three times you are sent to the help desk instead of blocking the line. The token machine is the producer, the counters are workers, going back to the list is a retry and the help desk is a dead letter queue.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An HR startup let users upload resumes for an AI screening report. The API called the model directly inside the upload request. During a campus hiring week uploads jumped twentyfold, requests timed out after 60 seconds and users uploaded again, which doubled the load. Moving report generation to a queue with ten workers let the upload endpoint return in under a second with a job ID. Users saw a progress status, and failed jobs were retried automatically instead of disappearing.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Distributed Execution needs a way to hand work to workers that survives crashes and absorbs bursts. A queue is that channel. Without it a producer must know which worker is free, must wait for it, and loses the job if the worker dies halfway.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Message queue | A durable service that stores messages until a consumer processes them |
| Producer | Code that puts job messages on the queue |
| Consumer (worker) | A process that pulls messages and does the work |
| Acknowledgement (ack) | The worker telling the queue a message is done so it can be deleted |
| Visibility timeout | How long a received message stays hidden from other workers before it reappears if not acked |
| Dead letter queue (DLQ) | A separate queue for messages that failed too many times |
| Queue depth and age | How many messages are waiting and how long the oldest one has waited |
| Backpressure | Slowing or rejecting producers when the queue grows too large |

### 3.2 Fundamental principles

The core contract is receive, process, then acknowledge. A worker that crashes before acknowledging never deletes the message so it becomes visible again and another worker retries it. This gives at least once delivery: a job is never silently lost, but it can run twice. Jobs must therefore be idempotent, for example by storing results under the job ID and checking whether the job is already done before sending an email.

Messages should be small. Put a job ID and a pointer such as an S3 key or database row ID in the message and keep the large document or prompt in storage. Many queues limit message size (Amazon SQS allows up to 1 MiB per message) and small messages are faster to move. Ordering is usually not guaranteed across workers so design jobs that do not depend on running in strict order unless you use a FIFO queue or a Kafka partition key.

![Distributed Execution covered in the previous lesson spreading work across many machines compared with Queue-Based Workflows reliably holding and distributing that work through a shared queue](../images/queue-based-workflows/1785999254749-946075680.png)

*This comparison shows exactly how queue-based workflows give distributed execution its reliable practical assignment mechanism.*

### 3.3 Important components

- Producer: validates the request, stores input data and enqueues a small job message with a job ID.
- Broker: the queue service (Redis, RabbitMQ, Amazon SQS, Kafka) that stores messages durably.
- Workers: pull messages, run the workflow and ack or fail each message.
- Retry policy: how many receives are allowed and how long to wait between them.
- Dead letter queue: holds poison messages for inspection.
- Job status store: a table the API reads so users can see queued, running, done or failed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The API receives a request, saves the input and creates a job row with status queued.
> - It enqueues a message with the job ID and returns the job ID to the user immediately.
> - A free worker receives the message. The queue hides it from other workers for the visibility timeout.
> - The worker runs the workflow, saves the result and marks the job done, then acknowledges the message.
> - If the worker fails or crashes the message reappears and is retried. After the maximum number of receives it moves to the dead letter queue and the job is marked failed.

### 4.2 Internal processing

Inside the broker each message is either ready, in flight or deleted. Receive moves a message from ready to in flight and starts its visibility timer. Ack deletes it. A failure or an expired timer moves it back to ready and increases its receive count. The visibility timeout must be longer than the slowest normal job, otherwise a second worker picks up a job that is still running.

![New work arrives sometimes faster than machines can immediately process the work entering a reliable shared queue rather than being processed immediately checking if available machines are ready to pull the next piece of work from the queue a machine pulling the work and processing it reliably at its own pace if yes the work waiting safely in the queue until a machine genuinely becomes available if no](../images/queue-based-workflows/1785999256485-952191653.png)

*This flow is exactly the practical process behind reliably holding and distributing work through a shared queue.*

### 4.3 Data flow

Data flows as small messages through the queue and large payloads through storage. The producer writes the input to object storage or a database, sends the job ID through the queue, the worker reads the input by ID, writes the output under the same ID and updates the job status row. The user's client polls a status endpoint, listens on a WebSocket, or receives a webhook or email when the job is done.

![Why queue-based workflows matter for reliable distributed work distribution including a shared queue preventing work from being lost during a real temporary traffic spike letting machines pull work at their own genuinely sustainable pace rather than being overwhelmed and giving Distributed Execution covered in the previous lesson a reliable mechanism for actually assigning work](../images/queue-based-workflows/1785999258577-624521925.png)

*Recognizing these benefits together is exactly why queue-based workflows serve as the reliable connective mechanism behind distributed execution.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Clients call an API service that writes inputs to storage and messages to a queue. An autoscaled pool of worker containers consumes the queue and calls models and tools. Results land in a database. A dead letter queue collects failing messages and raises an alert. Metrics on queue depth and oldest message age drive both alerts and worker autoscaling.

![New work entering a reliable shared queue as it arrives available machines pulling work from that queue whenever they are genuinely ready each machine processing its pulled work reliably and at its own pace no task ever getting lost even during unpredictable real traffic spikes](../images/queue-based-workflows/1785999260284-710828406.png)

*This end-to-end view is exactly how queue-based workflows keep work safe and reliably distributed even under unpredictable load.*

### 5.2 Component interaction

- The next lesson covers Scheduling deciding exactly when a coordinated task should actually run.
- It gives Distributed Execution covered in the previous lesson a reliable mechanism for actually assigning work.
- It connects to High Availability covered elsewhere in this module sharing related reliability goals.

### 5.3 Scalability considerations

Throughput scales by adding consumers until the broker, a shared database or the model provider's rate limit saturates. Many queue systems allow far more messages per second than LLM workers can process, so the model rate limit is usually the real cap. Using queue depth or oldest message age as the autoscaling signal (for example with KEDA on Kubernetes) adds workers only when they are needed.

### 5.4 Where it fits in production

Queues sit between the synchronous edge of your system (APIs, webhooks, chat UIs) and the slow asynchronous core (agents, ingestion, batch jobs). They also connect stages of a pipeline, for example parse, then chunk, then embed, each with its own queue and worker pool. The Event-Driven Workflow lesson in Module 2 used the same idea of reacting to messages.

---

## 6. Examples

### 6.1 Beginner example

Start with an in process queue to see producers and consumers work. Here a burst of 12 support tickets is enqueued at once and three async workers drain it.

```python
import asyncio


async def worker(name, jobs, done):
    while True:
        job = await jobs.get()
        try:
            await asyncio.sleep(0.05)
            done[name] = done.get(name, 0) + 1
        finally:
            jobs.task_done()


async def main():
    jobs = asyncio.Queue(maxsize=100)
    done = {}
    for i in range(12):
        await jobs.put(f"ticket-{i}")
    print("queue depth after burst:", jobs.qsize())

    workers = [asyncio.create_task(worker(f"w{i}", jobs, done)) for i in range(3)]
    await jobs.join()
    for w in workers:
        w.cancel()
    await asyncio.gather(*workers, return_exceptions=True)

    print("queue depth after workers:", jobs.qsize())
    print("jobs per worker:", dict(sorted(done.items())))


asyncio.run(main())
```

```text
queue depth after burst: 12
queue depth after workers: 0
jobs per worker: {'w0': 4, 'w1': 4, 'w2': 4}
```

queue.join() waits until every item has been marked with task_done(). The maxsize argument gives backpressure: when 100 items are waiting, put() waits until workers catch up. An in process queue disappears when the process stops, so production systems use an external broker.

### 6.2 Intermediate example

Move to a real broker. With Celery you define a task function and call it with .delay() or .apply_async() from your API; workers started with the celery worker command consume from Redis or RabbitMQ. Setting acks_late=True on the task makes the worker acknowledge only after the task finishes so a crash leads to redelivery, and autoretry_for with retry_backoff retries listed exceptions. On AWS the equivalent is an SQS queue with a redrive policy that sends a message to a dead letter queue after maxReceiveCount receives.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Consider an insurance claims assistant that reads uploaded claim documents and drafts a summary for an adjuster. Uploads go to S3, a job row is created and a message goes onto SQS. Fifty workers on Kubernetes scale on queue depth. Each job is idempotent because the summary is stored under the claim ID. Corrupt files fail three times and land in the dead letter queue, which pages the on call engineer only if more than ten arrive in an hour. On the day after a flood claims rose tenfold, the queue grew to thousands of messages, workers scaled up, and every claim was processed within the hour with none lost.

---

## 7. Code Implementation

### 7.1 Complete implementation

The class below simulates the behaviour of a real broker in plain Python: messages move from ready to in flight on receive, ack deletes them, nack puts them back, and a message that has been received too many times goes to a dead letter queue. One job fails once with a timeout and recovers. One job is corrupt and ends in the DLQ.

```python
from collections import deque


class ReliableQueue:
    def __init__(self, max_receives=3):
        self.ready = deque()
        self.in_flight = {}
        self.dead_letter = []
        self.receive_counts = {}
        self.max_receives = max_receives

    def send(self, job_id, payload):
        self.receive_counts[job_id] = 0
        self.ready.append((job_id, payload))

    def receive(self):
        if not self.ready:
            return None
        job_id, payload = self.ready.popleft()
        self.receive_counts[job_id] += 1
        self.in_flight[job_id] = payload
        return job_id, payload

    def ack(self, job_id):
        del self.in_flight[job_id]

    def nack(self, job_id):
        payload = self.in_flight.pop(job_id)
        if self.receive_counts[job_id] >= self.max_receives:
            self.dead_letter.append(job_id)
        else:
            self.ready.append((job_id, payload))


def summarise(payload, attempt):
    if payload == "corrupt.pdf":
        raise ValueError("cannot parse PDF")
    if payload == "big.pdf" and attempt == 1:
        raise TimeoutError("model call timed out")
    return f"summary of {payload}"


if __name__ == "__main__":
    q = ReliableQueue(max_receives=3)
    for i, name in enumerate(["a.pdf", "big.pdf", "corrupt.pdf", "b.pdf"]):
        q.send(f"job{i}", name)

    while (message := q.receive()) is not None:
        job_id, payload = message
        attempt = q.receive_counts[job_id]
        try:
            result = summarise(payload, attempt)
            q.ack(job_id)
            print(f"{job_id} attempt {attempt}: {result}")
        except (ValueError, TimeoutError) as err:
            q.nack(job_id)
            print(f"{job_id} attempt {attempt}: failed ({err})")

    print("dead letter queue:", q.dead_letter)
```

```text
job0 attempt 1: summary of a.pdf
job1 attempt 1: failed (model call timed out)
job2 attempt 1: failed (cannot parse PDF)
job3 attempt 1: summary of b.pdf
job1 attempt 2: summary of big.pdf
job2 attempt 2: failed (cannot parse PDF)
job2 attempt 3: failed (cannot parse PDF)
dead letter queue: ['job2']
```

### 7.2 Code explanation

- send stores a job and resets its receive count. receive moves it to in_flight and increments the count, just as SQS increments ApproximateReceiveCount.
- ack removes a finished job for good. Only acknowledged jobs are gone so a crash before ack would leave the job recoverable.
- nack returns a failed job to the back of the ready queue, or to dead_letter once it reaches max_receives.
- big.pdf fails once with a timeout and succeeds on its second receive. corrupt.pdf fails three times and lands in the dead letter queue instead of looping forever.
- A real system would send errors that can never succeed, such as a corrupt file, straight to the DLQ and only retry transient errors like timeouts.
- The earlier version of this lesson looped on queue.empty() and then called get(), which can block forever when several workers race for the last item and had no acknowledgement at all.

### 7.3 Best coding practices

- Acknowledge only after the work and its result are saved.
- Make every job idempotent and keyed by a job ID.
- Set the visibility timeout longer than the slowest normal job and extend it for very long jobs.
- Configure a dead letter queue with an alert.
- Keep messages small and store large payloads elsewhere.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Celery: the most common Python task queue, with Redis or RabbitMQ as broker, retries, rate limits and scheduled tasks.
- RQ (Redis Queue) and Dramatiq: simpler Python task queues on Redis.
- asyncio.Queue and queue.Queue: in process queues for one service, useful for prototypes and internal pipelines.
- boto3 for Amazon SQS and the Google Cloud Pub/Sub client: SDKs for managed cloud queues.

### 8.2 Frameworks

Brokers include RabbitMQ (AMQP with acknowledgements and dead letter exchanges), Redis (lists and Redis Streams with consumer groups), Apache Kafka (a partitioned log for high volume event streams), Amazon SQS (managed queue with visibility timeouts and redrive to a DLQ) and Google Cloud Pub/Sub. Durable workflow engines such as Temporal use task queues internally and add per step state on top.

### 8.3 Tools

Flower monitors Celery workers and tasks. Cloud consoles such as CloudWatch for SQS show queue depth and oldest message age. KEDA scales Kubernetes workers from queue metrics. The Event-Driven Workflow lesson in Module 2 covered reacting to events, which is often implemented with these same tools.

### 8.4 When to use each

Use an in process queue inside one service. Use Celery, RQ or Dramatiq with Redis for most Python background jobs. Use SQS or Pub/Sub when you want a fully managed queue on a cloud. Use RabbitMQ for flexible routing and Kafka when you need high volume event streams that several consumers replay. Use Temporal when a job is a long multi step workflow that needs durable state between steps.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Absorbs traffic spikes so producers stay fast and nothing is dropped.
- Lets workers pull at a sustainable pace that respects model rate limits.
- Gives automatic retries and dead letter handling through acknowledgements.
- Decouples producers and workers so each can be deployed and scaled separately.

### 9.2 Drawbacks

- Adds latency and makes the user experience asynchronous, so you need status polling or notifications.
- At least once delivery means jobs can run twice unless they are idempotent.
- The broker is another system to run, secure and monitor.
- Ordering is not guaranteed across workers without FIFO queues or partitioning.

### 9.3 Trade-offs

Queues trade immediacy and simplicity for reliability and smooth throughput. Use a direct call for fast interactive steps under a few seconds and a queue for slow, bursty or retry prone work.

### 9.4 Common mistakes

- Acknowledging a message as soon as it is received so a crash loses the job.
- Visibility timeout shorter than the job so two workers process the same job.
- No dead letter queue so a poison message is retried forever.
- Putting whole documents or prompts inside messages.
- Non idempotent jobs that send duplicate emails or charge twice on redelivery.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is durable queues, late acknowledgement, idempotent jobs, bounded retries with backoff, a dead letter queue with alerts, and job status stored where users and support staff can see it.

### 10.2 Optimization techniques

Scale workers on queue depth or oldest message age. Use separate queues for interactive and batch work so a large batch job does not delay urgent user requests. Batch several small messages per receive where the queue supports it to cut overhead.

### 10.3 Performance recommendations

Watch the age of the oldest message as well as queue depth. Depth tells you how much work is waiting while age tells you how long users are waiting. Set per queue concurrency so workers do not exceed model rate limits.

---

## 11. Real Company Usage

### 11.1 Amazon

Amazon SQS, launched in 2006, was one of the first AWS services. It provides visibility timeouts, long polling, FIFO queues and dead letter queues with a redrive policy based on maxReceiveCount.

### 11.2 LinkedIn

Apache Kafka was created at LinkedIn to move activity and log data between systems and was open sourced in 2011. It is now a common backbone for event driven and queue based pipelines.

### 11.3 Instagram

Instagram engineers have described in public talks using Celery with RabbitMQ to run background tasks such as fan out of new posts to followers, which is the producer and worker pattern from this lesson.

### 11.4 Google Cloud

Google Cloud Pub/Sub offers acknowledgement deadlines, retry policies and dead letter topics, and Cloud Tasks offers rate limited task queues that call HTTP workers.

### 11.5 OpenAI

OpenAI's Batch API is itself a queue based workflow: you upload a file of requests, the jobs are processed asynchronously within a 24 hour window at lower cost, and you fetch the results file when the batch completes.

### 11.6 Celery project

Celery is the most widely used open source Python task queue. Its acks_late, autoretry_for and rate_limit options map directly to the acknowledgement, retry and backpressure ideas in this lesson.

### 11.7 Production architecture

A typical production architecture has an API that stores input and enqueues a job ID, a managed or self hosted broker, an autoscaled worker pool, a job status table, a dead letter queue with alerting and dashboards for queue depth and oldest message age.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a background summarising service for uploaded text files using the ReliableQueue simulation first, then a real broker if you have Redis available.

### 12.2 Step-by-step implementation

1. Write a producer that saves each file, creates a job record with status queued and enqueues only the job ID.
2. Write a worker that loads the file by job ID, creates a fake summary and stores it under the job ID before acknowledging.
3. Make some jobs fail with a timeout once and some fail permanently, and confirm the permanent ones land in the dead letter queue.
4. Add a status function that returns queued, running, done or failed for any job ID.
5. Run the same job twice on purpose and confirm the stored result is not duplicated.

### 12.3 Production-ready approach

A production ready approach uses a durable broker, late acknowledgement, idempotent jobs keyed by ID, bounded retries with backoff, a monitored dead letter queue, a job status store and autoscaling on queue age.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are early acknowledgement that loses jobs, a visibility timeout shorter than the job that causes duplicate processing, poison messages without a DLQ that loop forever, and workers that silently stop because an exception escaped the consume loop.

### 13.2 Debugging techniques

When jobs go missing check whether they were acknowledged before finishing. When jobs run twice compare their duration with the visibility timeout. When the queue keeps growing compare the arrival rate with the processing rate per worker and look for a saturated downstream such as the model rate limit.

### 13.3 Monitoring

Track queue depth, age of the oldest message, messages received per minute, failures per minute, DLQ size and worker count. Alert when oldest message age passes your promised turnaround time or when the DLQ receives new messages.

### 13.4 Logging

Log job ID, attempt number, worker ID, start and end time, outcome and error class for each message. Include the job ID in every log line of the workflow so one job can be traced end to end.

### 13.5 Security

Restrict who can send to and read from each queue with least privilege credentials. Never put secrets or full personal data in messages since they are often logged and kept in DLQs. Validate every message in the worker because a queue is an input like any API. Encrypt queues at rest and in transit where the broker supports it.

### 13.6 Cost optimization

Queues let you run workers at a steady rate on cheaper instances instead of sizing for the peak, and scale to zero when idle. Non urgent LLM jobs can go through provider batch APIs, which OpenAI and Anthropic price at about half the normal rate.

---

## 14. Summary

### 14.1 Key takeaways

- A queue decouples producers from workers so bursts are absorbed and nothing is dropped.
- Receive, process, then acknowledge gives at least once delivery.
- Jobs must be idempotent because they can run more than once.
- Visibility timeouts, bounded retries and a dead letter queue handle failures.

### 14.2 Important points to remember

- Keep messages small and store payloads elsewhere.
- Monitor oldest message age and DLQ size, and scale workers on queue metrics.
- The next lesson covers Scheduling which decides when a coordinated task should run.

### 14.3 Quick revision

Queue-Based Workflows put a durable queue between producers and workers. Workers pull jobs, acknowledge only after success, and failed jobs are retried until they land in a dead letter queue. Idempotent jobs, small messages and queue age monitoring keep the system correct and responsive. The next lesson covers Scheduling which decides when a coordinated task should run.

