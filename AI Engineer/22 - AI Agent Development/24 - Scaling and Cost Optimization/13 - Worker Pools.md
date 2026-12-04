# Worker Pools

*AI Engineer › AI Agent Development › Scaling and Cost Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-worker-pools

Agent jobs sit in a queue until something runs them. One worker that handles jobs one by one is simple but falls behind as soon as jobs arrive faster than it finishes them. Starting a fresh worker as each job lands keeps waits at zero at first. Then memory runs out on a busy day and the whole server crashes. **A worker pool** is a fixed number of workers that each pull one job at a time from the queue. When a job finishes its worker takes the next one. The pool size is chosen from how many jobs arrive and how long they take. It is also bounded by outside limits and the memory of the machine. A well sized pool keeps waits short and memory steady.

![Jobs enter the queue. A fixed pool of workers each take one job at a time. Finished jobs free the worker. The result is steady memory and short waits](../images/aad-worker-pools/overview.png)

*A fixed team pulling from one queue.*

This lesson covers how worker pools work and how to size them. It also covers how to run them safely. A Python example then runs half an hour of temple receipt jobs with four pool sizes.

---

## 1. Understanding Worker Pools

These words describe workers that share a queue.

- **Worker:** A process or thread that runs one job at a time.
- **Worker pool:** A fixed group of workers that share one queue.
- **Pool size:** How many workers are in the pool.
- **Utilisation:** The share of time workers are busy.
- **Queue wait:** Time a job spends waiting before a worker takes it.
- **Graceful shutdown:** Finishing current jobs before a worker stops.

> 💡 **Think of It Like This**
> 
> Think of the prasad counters at the temple in Shegaon on a festival day. One counter cannot serve the crowd. Opening a counter for every pilgrim would need thousands of volunteers and no room to stand.
> 
> The trust opens a fixed number of counters. Each volunteer serves one pilgrim and then calls the next from the single queue.
> 
> **The counters are the worker pool. How many counters open is the pool size. A single queue keeps the line fair.**

---

## 2. A Real Story: Two Bad Extremes

Shegaon is a town in Buldhana district of Maharashtra. Its temple of Sant Gajanan Maharaj draws large crowds and is known for its orderly volunteer service.

### 2.1 The Setup

A temple trust office in Shegaon used an agent to write donation receipts and send them by SMS and email. Each receipt job called a model and a payment record service and took a few seconds. Accounts head Rajendra Patil wanted receipts out within a minute. Developer Kavita Wankhede first ran one worker.

### 2.2 What Went Wrong

On festival days donations came three per second. One worker fell hopelessly behind and receipts came out the next morning. Kavita changed the code so each job got its own worker. On the next festival day hundreds of workers ran at once. Memory ran out and the server crashed with jobs half done.

Donors called the office asking where their receipts were.

![One worker let the queue grow all day and receipts came hours late. One worker per job ran out of memory and the server crashed](../images/aad-worker-pools/extremes.png)

*Both extremes failed.*

### 2.3 A Sized Pool

Kavita built a fixed pool.

> 💡 **Step by Step**
> 
> - She measured jobs per second and seconds per job on a festival day.
> - Multiplying them gave the workers needed at full load.
> - She checked the model limit on calls at once.
> - Memory per worker was compared with the server memory.
> - She set the pool to twenty four workers.
> - Each worker finished its current job before shutting down.

---

## 3. Sizing the Pool

Four numbers decide the pool size. The first two come from a queueing rule called Little's law. The average number of busy workers equals jobs per second multiplied by seconds per job. If the pool is smaller than that number the queue grows without end. Even a pool exactly that size runs every worker at full utilisation and waits shoot up on any burst. So you add headroom and keep utilisation near 70 to 80 percent.

![Pool size depends on jobs per second times job time and outside call limits and memory per worker and CPU cores](../images/aad-worker-pools/sizing.png)

*Size from load and stay within limits.*

| Number | Example | Effect |
|---|---|---|
| Jobs per second | 3 | More jobs need more workers |
| Seconds per job | 6 | Longer jobs need more workers |
| Workers needed | 3 x 6 = 18 plus headroom | The lowest sensible size |
| Model limit | 24 calls at once | More workers just wait |
| Memory | 120 MB each on 4 GB | Sets the upper bound |

> **Golden Rule**
> 
> Multiply jobs per second by seconds per job to find the busy workers you need. Add some headroom and stay below the memory and outside limits.

---

## 4. Threads or Processes

Workers can be threads or processes or async tasks. Agent jobs spend most of their time waiting on model and tool calls so async tasks or threads usually fit best. In CPython the global interpreter lock lets only one thread run Python code at a time. That is why heavy CPU work goes to processes instead.

| Kind | Good For | Watch Out For |
|---|---|---|
| Async tasks | Many waiting calls to models and APIs | Blocking code stalls all tasks |
| Threads | Waiting calls with simple code | Shared data needs locks |
| Processes | Heavy CPU work like parsing files | More memory per worker |
| Separate machines | Growth beyond one server | Needs a shared queue |

Here is a small real pool with `asyncio`. Twenty jobs go into one `asyncio.Queue`. Four workers pull from it until it is empty. Each job has a timeout so a stuck call cannot hold a worker forever. `queue.join()` waits until every job is marked done and then the workers are cancelled cleanly.

```python
import asyncio


async def make_receipt(job_id):
    await asyncio.sleep(0.1)
    return f"receipt {job_id} sent"


async def worker(queue, done):
    while True:
        job_id = await queue.get()
        try:
            result = await asyncio.wait_for(make_receipt(job_id), timeout=5)
            done.append(result)
        finally:
            queue.task_done()


async def main():
    queue = asyncio.Queue()
    done = []
    for job_id in range(1, 21):
        queue.put_nowait(job_id)
    workers = [asyncio.create_task(worker(queue, done)) for i in range(4)]
    await queue.join()
    for w in workers:
        w.cancel()
    await asyncio.gather(*workers, return_exceptions=True)
    print(f"{len(done)} jobs finished by 4 workers")


asyncio.run(main())
```

```text
20 jobs finished by 4 workers
```

---

## 5. Running Pools Safely

A pool needs care while it runs.

- **Timeouts per job:** A stuck job must not hold a worker forever.
- **Restart crashed workers:** Keep the pool at its size.
- **Graceful shutdown:** Finish or return current jobs on deploy.
- **Watch queue length:** Steady growth means the pool is too small.
- **Watch utilisation:** Workers idle most of the time means it is too big.

---

## 6. Worker Pools in Python

This example makes half an hour of receipt jobs at about three per second with each taking three to nine seconds. It runs them through pools of 1 and 12 and 24 workers using a heap of times when each worker becomes free. It also tries a separate worker for each job where calls slow down once more than 24 hit the model at once. For each pool it prints the slow job wait and the peak workers and memory.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time is simulated so the output is the same on every run.

```python
import heapq
import random

MEM_PER_WORKER_MB = 120
MACHINE_MB = 4096
MODEL_LIMIT = 24


def make_jobs(rng, minutes=30):
    jobs = []
    t = 0.0
    while t < minutes * 60:
        t += rng.expovariate(3.0)
        jobs.append((t, rng.uniform(3.0, 9.0)))
    return jobs


def run(jobs, workers):
    if workers is None:
        peak = 0
        live = []
        waits = []
        for start, dur in jobs:
            live = [e for e in live if e > start]
            slow = 1 + max(0, len(live) - MODEL_LIMIT) * 0.15
            live.append(start + dur * slow)
            peak = max(peak, len(live))
            waits.append(0.0)
        return waits, peak
    free = [0.0] * workers
    heapq.heapify(free)
    waits = []
    for start, dur in jobs:
        ready = heapq.heappop(free)
        begin = max(start, ready)
        waits.append(begin - start)
        heapq.heappush(free, begin + dur)
    return waits, workers


def p95(xs):
    xs = sorted(xs)
    return xs[int(0.95 * (len(xs) - 1))]


def main():
    rng = random.Random(12)
    jobs = make_jobs(rng)
    avg = sum(d for _, d in jobs) / len(jobs)
    print(f"{len(jobs)} receipt jobs in 30 minutes  about 3 per second  average job {avg:.1f} s")
    print(f"Machine memory {MACHINE_MB} MB  each worker {MEM_PER_WORKER_MB} MB  model allows {MODEL_LIMIT} calls at once")
    print()
    print("pool              p95 wait s   peak workers   memory MB   fits")
    for label, n in (("1 worker", 1), ("12 workers", 12), ("24 workers", 24), ("one per job", None)):
        waits, peak = run(jobs, n)
        mem = peak * MEM_PER_WORKER_MB
        fits = "yes" if mem <= MACHINE_MB else "no  crash"
        shown = f"{p95(waits):.1f}" if p95(waits) < 10000 else "huge"
        print(f"{label:<17} {shown:>10}   {peak:>12}   {mem:>9}   {fits}")


main()
```

### 6.2 What You Will See

Save the file as worker_pools.py and run `python worker_pools.py`.

```text
5316 receipt jobs in 30 minutes  about 3 per second  average job 6.0 s
Machine memory 4096 MB  each worker 120 MB  model allows 24 calls at once

pool              p95 wait s   peak workers   memory MB   fits
1 worker                huge              1         120   yes
12 workers             804.1             12        1440   yes
24 workers               0.4             24        2880   yes
one per job              0.0            501       60120   no  crash
```

### 6.3 How the Code Works

1. **make_jobs.** Creates arrival times and job lengths for thirty minutes.
2. **run.** For a pool keeps a heap of free times and gives each job the first free worker.
3. **one per job.** Starts every job at once and slows jobs when the model is crowded.
4. **p95.** The wait that 95 out of 100 jobs stay within.
5. **main.** Prints wait and workers and memory for every pool size.

Look at the table. One worker gave waits too large to show. Twelve workers still left slow jobs waiting over 800 seconds because about eighteen were needed. Twenty four workers kept the slow wait under half a second and used under 3 GB of memory. One worker per job reached 501 workers and needed about 60 GB which would crash the server.

### 6.4 Try These Changes Yourself

1. Raise arrivals to four per second and find the smallest pool that works.
2. Make jobs take twice as long and see the waits.
3. Print the share of time workers were busy.

---

## 7. Common Mistakes

These mistakes make pools too small or too large.

### 7.1 Mistakes Teams Make

- One worker for all jobs.
- Unlimited workers that grow with the load.
- Pool size guessed instead of measured.
- More workers than the outside limits allow.
- No timeout on jobs.
- Killing workers mid job on deploy.

> **Golden Rule**
> 
> Never start a worker per job without a cap. A busy day turns that into a memory crash that loses every job in flight.

---

## 8. Interview Questions

These questions check whether you understand worker pools.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a worker pool? | A fixed group of workers sharing one queue. |
| How do you estimate pool size? | Jobs per second times seconds per job plus headroom. |
| What bounds the pool from above? | Memory and outside call limits. |
| Why not a worker per job? | Memory runs out under load. |
| When are async tasks a good fit? | When work is mostly waiting on calls. |
| What does a growing queue mean? | The pool is too small. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Use a fixed pool and one queue.
- Size from load with headroom.
- Stay under memory and call limits.
- Time out stuck jobs.
- Shut down gracefully.

### 9.2 What Comes Next

One machine has limits on memory and CPU. The next lesson **Horizontal Scaling** covers adding more machines.

