# Deploying Background Workers

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-deploying-background-workers

Agents often do work that should not keep a user waiting. Monthly reports and invoices and long research tasks go to background workers through a queue. An earlier lesson covered how queues and workers behave. This lesson is about running them in the cloud. Workers should be their own service and not threads inside the API. Different job types need their own queues so a pile of slow jobs cannot block fast ones. Worker count should follow the queue length and not the API traffic. A deploy should let running jobs finish before old workers stop. **Deploying background workers** well keeps long work moving while the API stays quick.

![The agent API adds jobs. Separate queues hold each job type. A worker service runs the same image. It scales on queue depth. Workers drain before each deploy](../images/aad-deploying-background-workers/overview.png)

*Workers run as their own service.*

This lesson covers how to separate workers from the API and give each job type its own line. It also covers scaling and safe deploys for workers. A Python example then compares a shared worker pool inside the API with separate pools that drain on deploy.

---

## 1. Understanding Worker Deployment

These words describe workers in production.

- **Worker service:** A separate deployment that only runs jobs from queues.
- **Worker pool:** A group of workers that serve one queue.
- **Queue depth:** How many jobs are waiting.
- **Drain:** Stop taking new jobs and finish the running ones before shutting down.
- **Head of line blocking:** Slow jobs at the front holding up quick ones behind them.
- **Concurrency limit:** The most jobs a pool runs at once.

> 💡 **Think of It Like This**
> 
> Think of a jaggery market office in Gokak. Big monthly statements for wholesale buyers take hours. Price slips for small traders take a minute. When one clerk does both the slips wait behind the statements.
> 
> So the office gives statements to two clerks and slips to a third. At shift change each clerk finishes the paper in hand before leaving.
> 
> **The clerks for each kind of paper are worker pools. Finishing the paper in hand is draining. The office desk where customers ask is the API.**

---

## 2. A Real Story: Prices an Hour Late

Gokak is a town in Belagavi district of Karnataka known for its waterfall and its jaggery and sugar trade.

### 2.1 The Setup

A jaggery traders association in Gokak used an agent to send daily price SMS messages and build monthly statements for buyers. Secretary Mallikarjun Patil wanted prices on phones before the morning auction. Developer Savita Kulkarni ran the workers as threads in the API server with one shared queue.

### 2.2 What Went Wrong

At month end a batch of statements filled the queue. Price messages sat behind them. Each deploy restarted the API and killed statements halfway so they started again from the beginning. Workers grew only when API traffic grew and not when the queue grew.

On the first of the month traders got morning prices an hour late after the auction had started.

![Workers ran inside the API process. Big reports blocked quick SMS jobs. Every deploy killed running jobs. Traders waited an hour for prices](../images/aad-deploying-background-workers/inside.png)

*One process and one queue did everything.*

### 2.3 A Worker Service

Savita split the workers out.

> 💡 **Step by Step**
> 
> - Workers became their own service from the same image with a different start command.
> - Reports and SMS and invoices each got their own queue and pool.
> - Each pool scaled on its own queue depth.
> - On deploy old workers stopped taking jobs and finished the ones in hand.
> - Each pool had a concurrency limit to stay inside model rate limits.
> - Queue depth and job age were shown on a dashboard.

---

## 3. Split Queues by Job Type

Jobs with very different lengths should not share a line.

![A reports queue feeds three report workers for jobs of many minutes. An SMS queue feeds one SMS worker for jobs of seconds. An invoice queue feeds two invoice workers for jobs of a minute](../images/aad-deploying-background-workers/pools.png)

*One queue and pool per kind of job.*

| Job Type | Length | Pool Setup |
|---|---|---|
| Price SMS | Seconds | Small pool that must never wait long |
| Invoices | A minute | Medium pool |
| Monthly reports | Many minutes | Pool that may queue at month end |
| Research tasks | Up to an hour | Pool with long timeouts and checkpoints |

In practice every pool runs the same container image as the API. Only the start command and the settings change. This Docker Compose file shows the idea. The file names and the worker module are examples from the Gokak setup.

```yaml
services:
  api:
    image: gokak-agent:1.4.0
    command: uvicorn app.main:app --host 0.0.0.0 --port 8000

  worker-sms:
    image: gokak-agent:1.4.0
    command: python -m app.worker --queue sms --concurrency 4
    stop_grace_period: 30s

  worker-reports:
    image: gokak-agent:1.4.0
    command: python -m app.worker --queue reports --concurrency 1
    stop_grace_period: 15m
    deploy:
      replicas: 3
```

The SMS workers get a short `stop_grace_period` because their jobs finish in seconds. The report workers get fifteen minutes so a statement in progress can finish before the container is killed. On Kubernetes the same setting is `terminationGracePeriodSeconds` on each worker deployment.

> **Golden Rule**
> 
> Give urgent short jobs their own queue and workers. Then no burst of long jobs can delay them.

---

## 4. Scaling Workers

Workers should grow with the work waiting and not with web traffic.

- **Scale on depth:** Add workers when jobs waiting per worker cross a level.
- **Scale on age:** Add workers when the oldest job has waited past a set limit.
- **Set a ceiling:** Too many workers can break model rate limits or the database.
- **Scale to a floor:** Keep at least one worker for urgent queues.

Most platforms can do this for you. On Kubernetes the open source KEDA project scales a worker deployment on the length of a Redis list or an SQS queue or a RabbitMQ queue. On AWS ECS a common pattern is target tracking on backlog per task. That is the number of visible messages in the SQS queue divided by the running task count. Both let a pool scale to its floor at night and grow at month end without anyone touching it.

---

## 5. Deploying Without Losing Work

Workers hold jobs in progress so deploys need care.

- **Stop taking new jobs:** On the stop signal the worker leaves the queue alone.
- **Finish the current job:** Within a grace period.
- **Let jobs return:** If time runs out the queue gives the job to another worker.
- **Start new workers first:** So the queue never sits with nobody serving it.
- **Checkpoint long jobs:** So a cut job resumes instead of starting over.

---

## 6. Worker Pools in Python

This example simulates an hour of arriving jobs minute by minute. Between zero and two price SMS jobs arrive each minute and each takes one minute. Batches of six reports arrive three times and take ten minutes each. A deploy happens at minute 30. The first setup uses four workers on one shared queue and restarts hard. The second uses three report workers and one SMS worker and drains on deploy.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The seed is fixed so the arrivals are the same each time.

```python
import random
from collections import deque

TICKS = 60
DEPLOY_AT = 30
DURATION = {"sms": 1, "report": 10}


def arrivals(seed=5):
    rng = random.Random(seed)
    jobs = []
    for t in range(TICKS):
        if t in (10, 25, 40):
            jobs.extend([(t, "report")] * 6)
        for _ in range(rng.randint(0, 2)):
            jobs.append((t, "sms"))
    return jobs


class Pool:
    def __init__(self, name, size, kinds):
        self.name = name
        self.size = size
        self.kinds = kinds
        self.queue = deque()
        self.busy = []


def simulate(pools, drain):
    jobs = arrivals()
    waits = {"sms": [], "report": []}
    cut = 0
    wasted = 0
    paused_until = -1
    i = 0
    for t in range(TICKS + 60):
        while i < len(jobs) and jobs[i][0] == t:
            kind = jobs[i][1]
            next(p for p in pools if kind in p.kinds).queue.append(jobs[i])
            i += 1
        if t == DEPLOY_AT and not drain:
            paused_until = t + 3
            for p in pools:
                for end_t, job in [b for b in p.busy if b[0] > t]:
                    wasted += DURATION[job[1]] - (end_t - t)
                    p.queue.appendleft(job)
                    cut += 1
                p.busy = []
        for p in pools:
            p.busy = [b for b in p.busy if b[0] > t]
            while t >= paused_until and len(p.busy) < p.size and p.queue:
                arrived, kind = p.queue.popleft()
                waits[kind].append(t - arrived)
                p.busy.append((t + DURATION[kind], (arrived, kind)))
    return waits, cut, wasted


def p95(values):
    values = sorted(values)
    return values[int(0.95 * (len(values) - 1))]


def report(name, pools, drain):
    waits, cut, wasted = simulate(pools, drain)
    print(name)
    print(f"  SMS wait p95 {p95(waits['sms']):>2} min   report wait p95 {p95(waits['report']):>2} min")
    print(f"  jobs cut off by the deploy {cut}   work thrown away {wasted} min")


def main():
    report(
        "Workers inside the API with one shared queue and a hard restart",
        [Pool("shared", 4, {"sms", "report"})],
        drain=False,
    )
    print()
    report(
        "Separate worker pools per queue with drain on deploy",
        [Pool("reports", 3, {"report"}), Pool("sms", 1, {"sms"})],
        drain=True,
    )


main()
```

### 6.2 What You Will See

Save the file as worker_pools.py and run `python worker_pools.py`.

```text
Workers inside the API with one shared queue and a hard restart
  SMS wait p95 17 min   report wait p95 18 min
  jobs cut off by the deploy 2   work thrown away 9 min

Separate worker pools per queue with drain on deploy
  SMS wait p95  5 min   report wait p95 20 min
  jobs cut off by the deploy 0   work thrown away 0 min
```

### 6.3 How the Code Works

1. **arrivals.** Makes zero to two SMS jobs each minute and batches of six reports at minutes 10 and 25 and 40.
2. **Pool.** A queue with a size and the job types it serves.
3. **simulate.** Starts jobs when workers are free and handles the deploy.
4. **hard restart.** Puts running jobs back and pauses all pools for three minutes.
5. **p95.** The wait that 95 out of 100 jobs stay within.

Look at the SMS waits. With one shared queue the p95 SMS wait was 17 minutes because price messages sat behind report batches. With their own pool the p95 dropped to 5 minutes. Reports waited a little longer in the second setup because only three workers serve them instead of four. That is a fair trade since a report can be late by a few minutes but a price message cannot. The hard restart cut two jobs and threw away 9 minutes of work while draining lost nothing.

### 6.4 Try These Changes Yourself

1. Give the SMS pool two workers and see the wait.
2. Add a rule that adds a report worker when six reports are waiting.
3. Move the deploy to minute 12 in the middle of a batch.

---

## 7. Common Mistakes

These mistakes make background work slow or lossy.

### 7.1 Mistakes Teams Make

- Running workers as threads of the API.
- One queue for every kind of job.
- Scaling workers on API traffic.
- Hard restarts that kill running jobs.
- No ceiling on workers so rate limits are crossed.
- No view of queue depth or job age.

> **Golden Rule**
> 
> Watch the age of the oldest waiting job in each queue. It tells you about delays before users start to complain.

---

## 8. Interview Questions

These questions check whether you can deploy workers.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why run workers as a separate service? | So they scale and deploy apart from the API. |
| Why give each job type its own queue? | So long jobs cannot block short urgent ones. |
| What should workers scale on? | Queue depth or the age of waiting jobs. |
| What is draining? | Finishing running jobs before shutting down. |
| Why set a worker ceiling? | To stay inside model and database limits. |
| What helps long jobs survive deploys? | Checkpoints so they resume. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Run workers as their own service.
- One queue and pool per job type.
- Scale on depth and age with a ceiling.
- Drain before stopping.
- Watch the oldest waiting job.

### 9.2 What Comes Next

Workers and APIs both need a place to keep data. The next lesson **Managed Database Integration** covers connecting agents to cloud databases.

