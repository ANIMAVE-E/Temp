# Background Task Execution

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-background-task-execution

Some agent work takes longer than a user will wait on a loading screen. Building a full trip plan with hotel checks can take a minute or two. Many web gateways cut a request after about thirty seconds. The user sees an error and presses again while the first run is still working. That can create duplicate holds and bookings. **Background task execution** separates asking for work from doing it. The request saves a job and returns a job id at once. A worker runs the job in the background and keeps its status up to date. The user checks the status or gets a message when the result is ready.

![A user request saves a job and returns its id. A worker runs it in the background. The status is kept up to date. The user checks it or gets notified](../images/aad-background-task-execution/overview.png)

*Accept fast and work later.*

This lesson covers why long work should leave the request and how to track it. It also covers telling users about progress. A Python example then compares doing long work inside the request with running it in the background.

---

## 1. Understanding Background Tasks

These words describe running work away from the user's request.

- **Background task:** Work that runs after the request has already been answered.
- **Job id:** A handle the user gets to check on the work later.
- **Gateway timeout:** The limit after which a web request is cut off.
- **Status check:** Asking whether a job is queued or running or done.
- **Notification:** A message sent to the user when the job finishes.
- **Worker:** A process that picks jobs up and runs them.

> 💡 **Think of It Like This**
> 
> Think of a travel desk in Bomdila where a tourist asks for a full trip plan to Tawang with hotels. The clerk does not make the tourist stand at the counter for an hour.
> 
> He writes a token number and says he will call when it is ready. The tourist can ask about the token anytime. When the plan is done the clerk phones.
> 
> **The token number is the job id. Working after the tourist leaves is the background task. The phone call is the notification.**

---

## 2. A Real Story: Pressed Again

Bomdila is a hill town in West Kameng district of Arunachal Pradesh on the road to Tawang. It is known for its monastery and its apple orchards.

### 2.1 The Setup

A travel agency in Bomdila used an agent to build trip plans for Tawang with hotel holds and permit checks. Owner Pema Wangchu wanted plans ready in one chat. Developer Tsering Lhamu ran the whole plan inside the chat request.

### 2.2 What Went Wrong

Simple plans came back in seconds. Longer plans took over a minute and the web gateway cut them off at thirty seconds. Tourists saw an error and pressed again. Each press started a new run while the old one kept working in the dark.

Hotels found the same rooms held two or three times. Some tourists gave up and booked elsewhere.

![The itinerary was built inside the request. The gateway cut it at 30 seconds. The user pressed again. Rooms were held twice and there was no reply](../images/aad-background-task-execution/timeouts.png)

*Long work in a short request.*

### 2.3 Moving Work to the Background

Tsering moved plan building into background jobs.

> 💡 **Step by Step**
> 
> - The chat saved a job and replied with a job id in under a second.
> - A worker picked the job from a queue and built the plan.
> - Job status moved through queued and running and done or failed.
> - Tourists could ask about their job id at any time.
> - A message went out as soon as the plan was ready.
> - Pressing again with the same request returned the same job.

---

## 3. Request Work or Background Work

Not every task should move to the background.

| Work | Where | Why |
|---|---|---|
| Short answer | In the request | Done in a second or two |
| Lookup of one booking | In the request | Fast and safe |
| Full trip plan | Background | Takes over a minute |
| Report on a season of data | Background | Takes many minutes |
| Bulk messages | Background | Many slow steps |

> **Golden Rule**
> 
> Move any work that may exceed the gateway limit to the background. A request cut off halfway leaves the user confused and the work running unseen.

---

## 4. Tracking Job Status

A clear status lets users and staff see what is happening.

![A job moves from queued to running. It ends as done with a result or failed with a reason](../images/aad-background-task-execution/status.png)

*Every job has a visible state.*

- **Queued:** Waiting for a free worker.
- **Running:** A worker has it and may report progress.
- **Done:** The result is stored and linked to the job id.
- **Failed:** A plain reason is stored for the user and staff.

### 4.1 The HTTP Shape of a Background Job

Most teams expose a background job through two small endpoints. The submit endpoint saves the job and answers with HTTP status `202 Accepted`. That status means the server took the work but has not finished it. The body carries the job id and often a `Location` header that points to the status URL. The status endpoint reads the job record and returns its state and any progress. Once the job ends it also returns the result or the failure reason.

| Call | Returns | Notes |
|---|---|---|
| POST /trip-plans | 202 with job id and status URL | Saves the job and enqueues it. Never waits for the agent. |
| GET /jobs/{id} while queued or running | 200 with status and progress | Cheap read from the job store. Safe to call often. |
| GET /jobs/{id} when done | 200 with status done and the result | The result can also live at its own URL. |
| GET /jobs/{id} when failed | 200 with status failed and a reason | The reason is written for people. It is not a stack trace. |

The job record must live in shared storage such as a database or Redis. If it sits only in the memory of one web process then a status check that lands on another process will not find the job.

---

## 5. Keeping Users Informed

Background work should not feel like silence.

- **Reply at once:** Confirm the job and give a rough wait.
- **Allow status checks:** But not too often to save load.
- **Notify on finish:** Push a message so users need not keep checking.
- **Same request same job:** A second press should return the existing job.
- **Scale workers:** Add workers when jobs pile up.

### 5.1 Polling or Push

Polling means the client calls the status endpoint on a timer. It is simple and works through any firewall. But each check costs a request and the user learns the result only at the next check. Push means the server tells the client when something changes. A webhook can call the caller's server. Server Sent Events or a WebSocket can update a page that stays open. An SMS or WhatsApp message reaches people who have left. Many teams use both. The page streams progress while it is open and a message goes out at the end in case the user closed it.

### 5.2 In Process Tasks or Durable Workers

Some web frameworks offer a quick way to run a function after the response is sent. FastAPI `BackgroundTasks` is one example. The function still runs inside the same web process. If that process restarts during a deploy or crashes then the task is lost and no one is told. That is fine for small jobs such as sending a log line. Agent runs call tools and hold rooms and take minutes. For them put the job in a durable store and let separate worker processes pick it up. Celery and RQ and Arq are common Python choices. Durable workflow engines such as Temporal go further. They save every step so a run can resume after a crash. The checkpointing and resuming lessons earlier in this module covered that idea.

---

## 6. Background Jobs in Python

This example has three trip plan requests that take 12 and 45 and 70 seconds. First each plan is built while the chat request waits with a 30 second gateway limit. Each timeout leads to one retry and a new room hold. Then the same requests become background jobs with job ids. Pema and Karma press again and get their existing job back. A single worker runs the jobs in order and each user checks status every 20 seconds until notified.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time is counted in simulated seconds so the output stays the same.

```python
from collections import deque

GATEWAY_TIMEOUT = 30
POLL_EVERY = 20
REQUESTS = [("Tenzin", 0, 12), ("Pema", 2, 45), ("Karma", 5, 70)]
PRESSED_AGAIN = ["Pema", "Karma"]


def synchronous():
    print("Work done inside the chat request")
    holds = {}
    for user, at, need in REQUESTS:
        tries = 0
        for attempt in range(2):
            tries += 1
            holds[user] = holds.get(user, 0) + 1
            if need <= GATEWAY_TIMEOUT:
                print(f"  {user:<7}reply after {need} s")
                break
            print(f"  {user:<7}try {attempt + 1} timed out at {GATEWAY_TIMEOUT} s and work kept running")
        else:
            print(f"  {user:<7}gave up after {tries} tries")
    dup = {u: n for u, n in holds.items() if n > 1}
    print(f"  room holds made {sum(holds.values())}  duplicate holds {sum(n - 1 for n in dup.values())}")
    print()


def submit(jobs, by_key, queue, user, at, need):
    if user in by_key:
        return by_key[user], False
    job_id = f"job-{len(jobs) + 1:03d}"
    jobs[job_id] = {"user": user, "status": "queued", "submitted": at, "need": need}
    by_key[user] = job_id
    queue.append(job_id)
    return job_id, True


def background():
    print("Work done in the background with a job id")
    queue = deque()
    jobs = {}
    by_key = {}
    for user, at, need in REQUESTS:
        job_id, new = submit(jobs, by_key, queue, user, at, need)
        print(f"  {user:<7}got {job_id} back in under 1 s")
    for user in PRESSED_AGAIN:
        job_id, new = submit(jobs, by_key, queue, user, 0, 0)
        print(f"  {user:<7}pressed again and got the same {job_id}  new job {new}")
    clock = 0
    while queue:
        job_id = queue.popleft()
        job = jobs[job_id]
        clock = max(clock, job["submitted"])
        job["status"] = "running"
        clock += job["need"]
        job["status"] = "done"
        job["done_at"] = clock
    print()
    for job_id, job in jobs.items():
        waited = job["done_at"] - job["submitted"]
        polls = -(-waited // POLL_EVERY)
        print(f"  {job_id} {job['user']:<7}done at {job['done_at']:>3} s  waited {waited:>3} s  status checks {polls}  then notified")
    print(f"  room holds made {len(jobs)}  duplicate holds 0")


def main():
    synchronous()
    background()


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as background_jobs.py and run `python background_jobs.py`.

```text
Work done inside the chat request
  Tenzin reply after 12 s
  Pema   try 1 timed out at 30 s and work kept running
  Pema   try 2 timed out at 30 s and work kept running
  Pema   gave up after 2 tries
  Karma  try 1 timed out at 30 s and work kept running
  Karma  try 2 timed out at 30 s and work kept running
  Karma  gave up after 2 tries
  room holds made 5  duplicate holds 2

Work done in the background with a job id
  Tenzin got job-001 back in under 1 s
  Pema   got job-002 back in under 1 s
  Karma  got job-003 back in under 1 s
  Pema   pressed again and got the same job-002  new job False
  Karma  pressed again and got the same job-003  new job False

  job-001 Tenzin done at  12 s  waited  12 s  status checks 1  then notified
  job-002 Pema   done at  57 s  waited  55 s  status checks 3  then notified
  job-003 Karma  done at 127 s  waited 122 s  status checks 7  then notified
  room holds made 3  duplicate holds 0
```

### 6.3 How the Code Works

1. **REQUESTS.** Each user with the time they asked and how long the work takes.
2. **synchronous.** Builds the plan while the request waits and retries once after a timeout.
3. **submit.** Looks up the request key in `by_key` first. A repeat press gets the existing job id and no new job is queued. Here the key is the user name because each user sends one request. A real system would use an idempotency key sent by the client.
4. **background.** Saves jobs with ids and runs them from a queue.
5. **POLL_EVERY.** How often a user checks the job status.
6. **main.** Runs both styles one after the other.

Look at the first part. Only Tenzin got a reply. Pema and Karma timed out twice and gave up while five room holds were made including two duplicates. In the background version all three got a job id at once. When Pema and Karma pressed again they got the same job ids and `new job False`. So no extra holds were made. Every job finished and each user was notified. Karma waited longest because one worker ran the jobs in turn.

### 6.4 Try These Changes Yourself

1. Add a second worker and see how Karma's wait changes.
2. Raise GATEWAY_TIMEOUT to 60 and rerun the first part.
3. Make the 70 second job fail and print its reason.

---

## 7. Common Mistakes

These mistakes turn slow work into duplicate work.

### 7.1 Mistakes Teams Make

- Running long work inside the request.
- Starting a new job on every press.
- No status for users to check.
- No notification when work is done.
- Failed jobs with no reason stored.
- One worker for a long queue.

> **Golden Rule**
> 
> Return the existing job when the same request comes again. Otherwise every impatient press starts the work over.

---

## 8. Interview Questions

These questions check whether you can run work in the background.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why move work to the background? | Long work exceeds request time limits. |
| What does the user get at once? | A job id. |
| What statuses does a job have? | Queued and running and done or failed. |
| How does the user learn the result? | Status checks or a notification. |
| What happens if the user presses again? | The same job is returned. |
| What keeps waits short? | Enough workers for the queue. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Accept fast and return a job id.
- Run long work in a worker.
- Keep a clear job status.
- Notify users when done.
- Reuse the job on repeat presses.

### 9.2 What Comes Next

Background workers need a place to take jobs from. The next lesson **Job Queues** covers that.

