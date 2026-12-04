# Background Workers

*AI Engineer › AI Agent Development › Agent Backend Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-background-workers

Some agent work takes minutes. Reading a pile of documents and writing a weekly report is a good example. If that work runs inside the web server it holds a request slot the whole time. A few such jobs fill every slot and short chat messages wait behind them. A deploy restarts the web server and kills the jobs halfway. **Background workers** are separate processes whose only task is running long jobs. The web server saves a job to a queue and replies at once. Workers pick up jobs and save results. Each side scales on its own and workers shut down gracefully by finishing their current job before they exit.

![The web server takes the request. The job is saved to a queue. A worker process picks it up. The result is saved with the job. The user is told when it is done](../images/aad-background-workers/overview.png)

*Keep long work out of the web server.*

This lesson covers how to split web servers from workers and how many workers to run. It also covers graceful shutdown during deploys. A Python simulation then runs weekly reports and chat messages with and without workers and through a deploy.

---

## 1. Understanding Background Workers

These words describe moving long work out of the request path.

- **Background worker:** A process that runs jobs taken from a queue.
- **Web process:** The process that answers HTTP requests and should stay quick.
- **Worker pool:** A group of workers sharing one queue.
- **Concurrency per worker:** How many jobs one worker runs at once.
- **Graceful shutdown:** Stopping new jobs and finishing current ones before exit.
- **Drain time:** How long a worker is given to finish before it is forced to stop.

> 💡 **Think of It Like This**
> 
> Think of the office of a cotton ginning mill in Botad. The front desk talks to farmers and takes their papers. If the desk clerk also sat down to write the weekly bale report every farmer in line would wait.
> 
> So the desk drops report requests in a tray and two clerks in the back room work through the tray. At shift change a back room clerk finishes the report in hand before leaving.
> 
> **The front desk is the web process. The back room clerks are workers. Finishing the report before leaving is graceful shutdown.**

---

## 2. A Real Story: The Slow Chat

Botad is a district headquarters in Saurashtra in Gujarat. Cotton ginning mills and diamond polishing units are found across the town.

### 2.1 The Setup

A ginning mills association in Botad ran an agent with two jobs. It answered quick chat questions from mill owners. It also read weekly bale and price sheets and wrote a report for each mill. President Dilip Gajera wanted reports every Monday morning. Developer Krupa Dhola ran report generation inside the same web server as the chat.

### 2.2 What Went Wrong

On Monday mornings six reports started together and each took about a minute. The web server had four request slots. Chat messages waited close to a minute and owners thought the agent was down. A deploy at mid morning restarted the server and the reports in progress were lost and had to start again.

Mill owners stopped using the chat on Mondays.

![Reports ran inside the web server. All web slots were busy for minutes. Chat waited almost a minute. Deploys also killed half done reports](../images/aad-background-workers/starved.png)

*Long jobs crowded out short ones.*

### 2.3 Splitting Out Workers

Krupa moved reports to background workers.

> 💡 **Step by Step**
> 
> - Report requests were saved as jobs and answered with a job id.
> - Two worker processes took jobs from the queue.
> - The web server only handled chat and short requests.
> - Workers saved each report and marked the job done.
> - On a deploy workers stopped taking jobs and finished the one in hand.
> - A third worker was added on Mondays.

---

## 3. Splitting Web and Workers

Web servers and workers have different needs.

![Web servers handle short requests and add jobs to a shared job queue. Several worker processes take jobs from the queue](../images/aad-background-workers/split.png)

*Two kinds of process with one queue between them.*

| Point | Web Process | Worker Process |
|---|---|---|
| Work | Short requests | Long jobs |
| Goal | Fast replies | Steady throughput |
| Scaled by | Requests per second | Queue length |
| Restarts | Any time | After finishing current job |
| Timeout | Seconds | Minutes or hours |

> **Golden Rule**
> 
> Keep anything longer than a few seconds out of the web process. One slow job type should never decide how fast every user is served.

You rarely build the worker framework yourself. In Python common choices are Celery and RQ and Dramatiq and arq for async code. Each pairs a broker such as Redis or RabbitMQ with worker processes. For jobs that run for hours with many steps a durable workflow engine such as Temporal keeps progress across crashes. FastAPI `BackgroundTasks` is not one of these. It runs after the response inside the same web process so a deploy still kills it.

---

## 4. Sizing the Worker Pool

The right number of workers comes from simple sums. Too few and reports finish late. Too many and you pay for idle machines or hit the model provider's limit.

- **Work to do:** Multiply the number of jobs by the minutes each one takes. Six reports of one minute each are six worker minutes.
- **Target finish time:** Divide the work by the minutes you can allow. Six worker minutes done within two minutes needs three workers which is exactly what the example below shows.
- **Concurrency per worker:** Agent jobs mostly wait on the model so one async worker process can often run several jobs at once. Count job slots and not only processes.
- **Outside limits:** Model and database limits cap useful workers.
- **Scale on queue length:** Add workers when the queue grows and remove them when it empties.
- **Separate queues:** Give urgent jobs their own workers so big batches cannot block them.

---

## 5. Graceful Shutdown

Workers stop often for deploys and scaling.

- **Catch the stop signal:** Treat SIGTERM as a request to finish up. Celery for example does a warm shutdown on SIGTERM and finishes the tasks it is running.
- **Stop taking jobs:** Leave new jobs for other workers.
- **Finish or hand back:** Complete the current job or return it to the queue.
- **Drain time:** Set the platform's stop timeout longer than a typical job. Kubernetes waits only 30 seconds by default before it sends SIGKILL so set `terminationGracePeriodSeconds` higher for long jobs.
- **Checkpoint long jobs:** So a forced stop does not lose all progress.
- **Expect repeats:** A job handed back or cut off by a forced kill will run again. Write jobs so a second run does not send a second email or charge twice.

---

## 6. Workers in Python

This example is a small simulation in seconds. Six one minute reports arrive at the start along with twenty chat messages over two minutes. First reports run inside a web server with four slots. Then the web server only queues reports and two or three workers run them. Last a deploy at 90 seconds either kills workers at once or lets them finish their current job.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. It simulates time with a heap of free slot times so the output is exact.

```python
import heapq

REPORT_SECONDS = 60
CHAT_SECONDS = 1
WEB_SLOTS = 4
REPORTS = [f"R{n}" for n in range(1, 7)]
CHATS = [(t, f"C{i + 1}") for i, t in enumerate(range(2, 120, 6))]


def simulate_web(slots, jobs):
    free = [0.0] * slots
    heapq.heapify(free)
    waits = {}
    for arrive, name, seconds in sorted(jobs):
        start = max(arrive, heapq.heappop(free))
        waits[name] = start - arrive
        heapq.heappush(free, start + seconds)
    return waits


def inline_reports():
    jobs = [(0, r, REPORT_SECONDS) for r in REPORTS] + [(t, c, CHAT_SECONDS) for t, c in CHATS]
    waits = simulate_web(WEB_SLOTS, jobs)
    chat = [waits[c] for _, c in CHATS]
    return max(chat), sum(w > 5 for w in chat)


def with_workers(workers):
    jobs = [(0, r, 0.1) for r in REPORTS] + [(t, c, CHAT_SECONDS) for t, c in CHATS]
    waits = simulate_web(WEB_SLOTS, jobs)
    chat = [waits[c] for _, c in CHATS]
    done = simulate_web(workers, [(0, r, REPORT_SECONDS) for r in REPORTS])
    finish = max(done[r] + REPORT_SECONDS for r in REPORTS)
    return max(chat), sum(w > 5 for w in chat), finish


def shutdown(graceful, workers=2, stop_at=90, restart_gap=10):
    queue = list(REPORTS)
    slots = [None] * workers
    started, finished, lost = {}, [], []
    for t in range(0, 401):
        for i, job in enumerate(slots):
            if job and t - started[job] >= REPORT_SECONDS:
                finished.append((job, t))
                slots[i] = None
        if t == stop_at and not graceful:
            cut = [job for job in slots if job]
            lost += cut
            queue[:0] = cut
            slots = [None] * workers
        paused = stop_at <= t < stop_at + restart_gap
        for i in range(workers):
            if slots[i] is None and queue and not paused:
                slots[i] = queue.pop(0)
                started[slots[i]] = t
        if not queue and not any(slots):
            break
    return finished, lost, max(t for _, t in finished)


def main():
    print(f"{len(REPORTS)} weekly reports of {REPORT_SECONDS} s arrive with {len(CHATS)} chat messages over two minutes")
    print()
    worst, slow = inline_reports()
    print(f"Reports inside the web server with {WEB_SLOTS} slots")
    print(f"  worst chat wait {worst:.0f} s  chats waiting over 5 s: {slow} of {len(CHATS)}")
    print()
    for n in (2, 3):
        worst, slow, finish = with_workers(n)
        print(f"Web server queues reports and {n} background workers run them")
        print(f"  worst chat wait {worst:.0f} s  chats waiting over 5 s: {slow}  last report done at {finish:.0f} s")
    print()
    for graceful in (False, True):
        finished, lost, last = shutdown(graceful)
        name = "graceful" if graceful else "hard kill"
        print(f"Deploy at 90 s with {name}")
        print(f"  reports cut off and started again: {lost or 'none'}")
        print(f"  finish times: {' '.join(f'{j}@{t}' for j, t in finished)}  all done at {last} s")


main()
```

### 6.2 What You Will See

Save the file as workers.py and run `python workers.py`.

```text
6 weekly reports of 60 s arrive with 20 chat messages over two minutes

Reports inside the web server with 4 slots
  worst chat wait 58 s  chats waiting over 5 s: 10 of 20

Web server queues reports and 2 background workers run them
  worst chat wait 0 s  chats waiting over 5 s: 0  last report done at 180 s
Web server queues reports and 3 background workers run them
  worst chat wait 0 s  chats waiting over 5 s: 0  last report done at 120 s

Deploy at 90 s with hard kill
  reports cut off and started again: ['R3', 'R4']
  finish times: R1@60 R2@60 R3@160 R4@160 R5@220 R6@220  all done at 220 s
Deploy at 90 s with graceful
  reports cut off and started again: none
  finish times: R1@60 R2@60 R3@120 R4@120 R5@180 R6@180  all done at 180 s
```

### 6.3 How the Code Works

1. **simulate_web.** Gives each job the earliest free slot and records its wait.
2. **inline_reports.** Puts reports and chats in the same four slots.
3. **with_workers.** Queues reports quickly and runs them on separate workers.
4. **shutdown.** Runs workers through a deploy with a hard kill or a graceful stop.
5. **main.** Prints chat waits and report finish times for each setup.

Look at the first result. With reports in the web server ten of twenty chats waited more than five seconds and the worst waited 58. With workers no chat waited at all. Two workers finished the reports at 180 seconds and three at 120. The hard kill cut off R3 and R4 and everything finished at 220 seconds. The graceful stop lost nothing and finished at 180.

### 6.4 Try These Changes Yourself

1. Add a third worker to the shutdown runs.
2. Make reports take 90 seconds and see how long chats wait in the first setup.
3. Add a separate urgent queue with its own worker.

---

## 7. Common Mistakes

These mistakes let long jobs hurt the whole product.

### 7.1 Mistakes Teams Make

- Running long jobs in web request threads.
- Treating in process background tasks as workers when they still die with the web server.
- One worker pool for urgent and bulk jobs.
- Killing workers in the middle of jobs on every deploy.
- Drain time shorter than a typical job.
- More workers than the model provider allows.
- No way to see how long the queue is.

> **Golden Rule**
> 
> Give workers a drain time longer than a normal job. Otherwise every deploy throws away work in progress.

---

## 8. Interview Questions

These questions check whether you understand background workers.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why move long jobs out of the web server? | They hold request slots and slow every user. |
| What does a worker do? | Takes jobs from a queue and saves results. |
| How do you scale workers? | By queue length within outside limits. |
| What is graceful shutdown? | Stop taking jobs and finish the current one. |
| Why separate queues? | So bulk jobs cannot block urgent ones. |
| What is drain time? | How long a worker gets to finish before a forced stop. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Keep web requests short.
- Run long jobs on workers.
- Scale workers by queue length.
- Shut down gracefully.
- Split urgent and bulk queues.

### 9.2 What Comes Next

Workers depend on a good queue. The next lesson **Queue-Based Execution** covers designing the queue that feeds agent jobs.

