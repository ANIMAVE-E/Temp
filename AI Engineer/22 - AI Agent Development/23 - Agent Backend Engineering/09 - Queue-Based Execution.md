# Queue-Based Execution

*AI Engineer › AI Agent Development › Agent Backend Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-queue-based-execution

Once agent jobs run on workers the queue in the middle shapes the whole system. It decides who waits and how long and what happens when work arrives faster than it can be done. A plain first in first out queue treats every message the same. One customer who uploads three hundred documents makes every other customer wait behind them. An unbounded queue hides overload until jobs are hours old. Messages that carry whole files make the queue slow and costly. **Queue-based execution** means designing the queue on purpose. Messages are small and hold ids instead of data. Each customer gets a fair lane so no one can starve the rest. The queue has a cap and pushes back when it is full. Its depth and the age of its oldest job are watched like any other health number.

![Producers add small messages. The queue is capped and pushes back. Fair lanes serve each customer. Workers take jobs in turn. Depth and age are watched](../images/aad-queue-based-execution/overview.png)

*Design the queue and not only the workers.*

This lesson covers how to design messages and how to share workers fairly. It also covers backpressure and what to watch. A Python simulation then runs a large upload and several small ones through three queue designs.

---

## 1. Understanding Queue Design

These words describe how work flows through a queue.

- **Producer:** The part that adds jobs to the queue such as the web server.
- **Consumer:** The worker that takes jobs from the queue.
- **FIFO:** First in first out so jobs run in arrival order.
- **Fair queuing:** Taking jobs from each customer in turn.
- **Backpressure:** Telling producers to slow down when the queue is full.
- **Queue depth and age:** How many jobs wait and how old the oldest one is.

> 💡 **Think of It Like This**
> 
> Think of the testing lab at the cumin market in Unjha. If samples are tested strictly in arrival order a big trader who drops off three hundred bags blocks everyone for a day.
> 
> A fair lab keeps one tray per trader and takes one sample from each tray in turn. When the shelves are full the gate tells new arrivals to come back after lunch.
> 
> **One tray per trader is fair queuing. Come back after lunch is backpressure with a retry time.**

---

## 2. A Real Story: Stuck Behind One Upload

Unjha is a town in Mehsana district of north Gujarat. Its market yard is known as one of the largest cumin trading centres in the world.

### 2.1 The Setup

A spice exporters association in Unjha ran an agent that checked lab certificates before shipment. Members uploaded certificates and the agent read each one and flagged problems. Secretary Chirag Patel wanted every certificate checked within minutes. Developer Hiral Thakkar put all jobs in one FIFO queue and each message carried the whole PDF.

### 2.2 What Went Wrong

Before a big shipment one exporter uploaded three hundred certificates at once. Small exporters who uploaded five each a minute later waited behind all of them. Their checks finished just as their container cut off time passed. The queue held hundreds of megabytes of PDFs and grew without limit.

Two small exporters missed their vessel and paid storage charges at the port.

![One exporter uploaded 300 certificates. One FIFO queue served everyone. Small exporters waited behind it. Shipments missed their vessel](../images/aad-queue-based-execution/flood.png)

*A plain queue lets one customer block all.*

### 2.3 A Designed Queue

Hiral changed the queue in a few ways.

> 💡 **Step by Step**
> 
> - Messages carried a document id and a storage path instead of the PDF.
> - Each exporter got its own lane in the queue.
> - Workers took the next job from each lane in turn.
> - The queue was capped and full uploads got a retry time.
> - Queue depth and oldest job age went on the dashboard.
> - An alert fired when the oldest job passed ten minutes.

---

## 3. Fair Lanes

Fairness stops one heavy user from starving the rest.

![Workers take jobs from a lane for each exporter such as Patel Spices and Modi Agro and Shah Seeds and Joshi Exports](../images/aad-queue-based-execution/lanes.png)

*One lane per customer served in turn.*

| Design | Good For | Risk |
|---|---|---|
| Single FIFO | One user or similar loads | Big batches block everyone |
| Lane per tenant | Many customers sharing workers | More bookkeeping |
| Weighted lanes | Paid tiers or urgent work | Low weights can still wait long |
| Separate queues | Very different job types | Idle workers in quiet queues |

> **Golden Rule**
> 
> Give each customer a lane when many share the same workers. Fairness costs a little bookkeeping and saves your smaller customers.

---

## 4. Designing Messages

Small messages keep the queue fast and cheap.

- **Ids not data:** Put files in storage and send their path. Managed queues such as Amazon SQS also cap the size of one message so a large PDF may not even fit.
- **Include a job id:** So workers can skip duplicates. Most queues deliver at least once so the same message can arrive twice.
- **Include the tenant:** So lanes and limits work.
- **Add a version:** So old and new workers read messages the same way.
- **Keep secrets out:** Workers fetch credentials themselves.

The message format is only half of it. You also decide what happens when a worker takes a job and then crashes.

- **Acknowledge after the work:** The worker confirms a job only after the result is saved. If it crashes first the queue hands the job to another worker.
- **Visibility timeout:** In queues such as SQS a taken message is hidden for a set time. Set it longer than a normal job or a second worker will start the same job while the first is still running.
- **Retry with a limit:** Retry failed jobs a few times with growing gaps. A certificate that always fails should not loop forever.
- **Dead letter queue:** After the last retry move the job to a separate queue where a person can look at it.

---

## 5. Backpressure and Watching

A queue without limits hides trouble.

- **Cap the depth:** Refuse new jobs when the queue is full.
- **Tell clients when to return:** Send 503 with Retry-After when the whole queue is full and 429 with Retry-After when one customer has hit its own cap.
- **Per tenant caps:** Limit how many jobs one customer may have waiting.
- **Watch age not just depth:** Old jobs mean users are waiting.
- **Scale on age:** Add workers when the oldest job gets too old.

---

## 6. Queue Designs in Python

This simulation has four workers and six seconds per certificate. Patel Spices uploads 300 certificates at the start. Four small exporters upload five each 30 seconds later. The same load runs through a single FIFO queue and a fair queue with one lane per exporter. It then runs through a fair queue capped at 200 jobs. The last lines compare a message holding a whole PDF with one holding an id and a path.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time moves one second per loop so the numbers are exact.

```python
import json
from collections import deque

JOB_SECONDS = 6
WORKERS = 4
QUEUE_CAP = 200

ARRIVALS = [("Patel Spices", 0, 300)] + [(name, 30, 5) for name in ("Modi Agro", "Shah Seeds", "Joshi Exports", "Raval Traders")]


def make_jobs():
    jobs = []
    for tenant, at, count in ARRIVALS:
        for n in range(count):
            jobs.append({"tenant": tenant, "arrive": at, "id": f"{tenant[:2].upper()}-{n + 1:03d}"})
    return jobs


class FifoQueue:
    def __init__(self):
        self.items = deque()

    def put(self, job):
        self.items.append(job)

    def get(self):
        return self.items.popleft() if self.items else None

    def __len__(self):
        return len(self.items)


class FairQueue:
    def __init__(self):
        self.lanes = {}
        self.order = deque()

    def put(self, job):
        lane = self.lanes.setdefault(job["tenant"], deque())
        if not lane and job["tenant"] not in self.order:
            self.order.append(job["tenant"])
        lane.append(job)

    def get(self):
        while self.order:
            tenant = self.order.popleft()
            lane = self.lanes[tenant]
            if lane:
                job = lane.popleft()
                if lane:
                    self.order.append(tenant)
                return job
        return None

    def __len__(self):
        return sum(len(l) for l in self.lanes.values())


def run(queue, cap=None):
    pending = sorted(make_jobs(), key=lambda j: j["arrive"])
    free_at = [0] * WORKERS
    done, rejected, peak = [], 0, 0
    t = 0
    while pending or len(queue) or any(f > t for f in free_at):
        while pending and pending[0]["arrive"] <= t:
            job = pending.pop(0)
            if cap is not None and len(queue) >= cap:
                rejected += 1
                continue
            queue.put(job)
        peak = max(peak, len(queue))
        for w in range(WORKERS):
            if free_at[w] <= t:
                job = queue.get()
                if job:
                    free_at[w] = t + JOB_SECONDS
                    done.append((job, t + JOB_SECONDS))
        t += 1
    return done, rejected, peak


def report(title, done, rejected, peak):
    small = [end - j["arrive"] for j, end in done if j["tenant"] != "Patel Spices"]
    big = [end - j["arrive"] for j, end in done if j["tenant"] == "Patel Spices"]
    print(title)
    print(f"  small exporters wait  worst {max(small) / 60:.1f} min  average {sum(small) / len(small) / 60:.1f} min")
    print(f"  big exporter last job after {max(big) / 60:.1f} min  peak queue {peak}  rejected {rejected}")


def main():
    print("Patel Spices uploads 300 certificates at once and four small exporters upload 5 each 30 s later")
    print(f"{WORKERS} workers and {JOB_SECONDS} s per certificate")
    print()
    report("One FIFO queue", *run(FifoQueue()))
    print()
    report("Fair queue with a lane per exporter", *run(FairQueue()))
    print()
    report(f"Fair queue with a cap of {QUEUE_CAP} jobs", *run(FairQueue(), cap=QUEUE_CAP))
    print("  rejected uploads get 503 with Retry-After so the client sends them later")
    print()
    pdf = "%PDF-1.7 " + "x" * 480_000
    heavy = json.dumps({"tenant": "Patel Spices", "file": pdf})
    light = json.dumps({"tenant": "Patel Spices", "doc_id": "PA-001", "path": "s3://certs/PA-001.pdf"})
    print(f"Message with the whole PDF {len(heavy) // 1000} KB  message with an id and path {len(light)} bytes")


main()
```

### 6.2 What You Will See

Save the file as queue_design.py and run `python queue_design.py`.

```text
Patel Spices uploads 300 certificates at once and four small exporters upload 5 each 30 s later
4 workers and 6 s per certificate

One FIFO queue
  small exporters wait  worst 7.5 min  average 7.3 min
  big exporter last job after 7.5 min  peak queue 300  rejected 0

Fair queue with a lane per exporter
  small exporters wait  worst 0.7 min  average 0.4 min
  big exporter last job after 8.0 min  peak queue 300  rejected 0

Fair queue with a cap of 200 jobs
  small exporters wait  worst 0.7 min  average 0.4 min
  big exporter last job after 5.5 min  peak queue 200  rejected 100
  rejected uploads get 503 with Retry-After so the client sends them later

Message with the whole PDF 480 KB  message with an id and path 79 bytes
```

### 6.3 How the Code Works

1. **FifoQueue.** Serves jobs strictly in arrival order.
2. **FairQueue.** Keeps a lane per exporter and rotates between lanes.
3. **run.** Feeds arrivals into the queue and gives free workers the next job.
4. **cap.** Rejects arrivals once the queue holds that many jobs.
5. **report.** Prints waits for small exporters and the big exporter.

Look at the FIFO result. Small exporters waited over seven minutes because 300 jobs were ahead of them. With fair lanes their worst wait fell under a minute. The big exporter finished only half a minute later. With the cap the queue never passed 200 and the extra 100 uploads were told to come back. The id message was 79 bytes against 480 KB for the PDF.

### 6.4 Try These Changes Yourself

1. Give Patel Spices a weight of two in the fair queue.
2. Add a per exporter cap of 50 waiting jobs.
3. Print the age of the oldest job every minute.

---

## 7. Common Mistakes

These mistakes let the queue hurt users quietly.

### 7.1 Mistakes Teams Make

- One FIFO queue for many customers.
- Whole files inside messages.
- No cap so overload hides in the queue.
- Watching depth and never age.
- No retry time when rejecting work.
- Messages without job ids or tenant names.
- Acknowledging a job before the work is done so a crash loses it.
- No dead letter queue so one bad document is retried forever.

> **Golden Rule**
> 
> Alert on the age of the oldest job. A short queue of very old jobs means something is stuck.

---

## 8. Interview Questions

These questions check whether you can design agent queues.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why is one FIFO queue risky? | A big batch blocks every other customer. |
| What is fair queuing? | Taking jobs from each customer in turn. |
| What is backpressure? | Telling producers to slow down when full. |
| Why keep messages small? | Queues are fast and cheap with ids and slow with files. |
| Which queue number matters most to users? | The age of the oldest job. |
| What should a rejected upload receive? | 503 or 429 with Retry-After. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Send ids and not files.
- Give each customer a lane.
- Cap the queue and push back.
- Watch depth and age.
- Scale workers on age.

### 9.2 What Comes Next

Workers often share fast data. The next lesson **Redis for Caching and Coordination** covers using an in memory store for caches and locks.

