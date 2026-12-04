# Long-Running Agent Jobs

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-long-running-agent-jobs

Some agent jobs last hours or days. An agent may ask six suppliers for quotes and wait two days for replies. It may send reminders and then decide. Most of that time is spent waiting and not working. If the job waits by sleeping inside a worker process it holds that worker the whole time. Enough such jobs fill every worker. Any deploy or crash then kills every wait. **Long running agent jobs** work in short bursts instead. After each burst the job stores its state and a timer or the event it needs next. Then it frees the worker. When the timer fires or a reply arrives a worker picks the job up again. Deadlines and budgets stop jobs from running forever.

![Do a short burst of work. Store a timer or event wait. Free the worker. Wake on the timer or a reply. Do the next burst until the deadline](../images/aad-long-running-agent-jobs/overview.png)

*Wait in the store and not in the worker.*

This lesson covers how long jobs should wait and what they need to stay healthy. It also covers progress and deploys. A Python example then runs a two day quote job with stored timers and compares it with a sleeping job.

---

## 1. Understanding Long Jobs

These words describe agent jobs that last a long time.

- **Long running job:** An agent task that lasts hours or days.
- **Durable timer:** A wake up time saved in a store instead of a sleep in memory.
- **Event wait:** A pause until something outside happens such as a reply.
- **Worker:** A process that runs jobs and can be freed between bursts.
- **Deadline:** The time by which the job must finish or give up.
- **Progress report:** A short status the user can see while the job runs.

> 💡 **Think of It Like This**
> 
> Think of the store officer at a district hospital in Tezu asking suppliers for medicine quotes. He does not sit by the phone for two days. He writes in his diary to call back tomorrow and goes on with other work.
> 
> When a quote arrives or the diary date comes he picks the file up again. If he is transferred the diary stays and the next officer carries on.
> 
> **The diary entry is the durable timer. Waiting for a quote is the event wait. His other work is the freed worker.**

---

## 2. A Real Story: Sleeping Jobs

Tezu is the headquarters of Lohit district in eastern Arunachal Pradesh. Its hospital serves villages spread across the Lohit valley.

### 2.1 The Setup

The district hospital in Tezu used an agent to collect quotes for medicines from suppliers in Assam and Arunachal. Storekeeper Abu Krisikro needed the best quote within two days. Developer Lalit Manyu wrote each job as a loop that slept between checks inside a worker.

### 2.2 What Went Wrong

Each quote job held a worker for two days. When several orders came at once every worker was asleep and new jobs queued for hours. Then a deploy restarted the workers. Every sleeping job lost its place and replies that came later were never read.

One urgent order of antibiotics was placed late. The ward ran short for two days.

![Each job slept inside a worker. Workers filled up with waiting jobs. A deploy killed every wait. Quotes were lost and medicines arrived late](../images/aad-long-running-agent-jobs/sleeping.png)

*Waiting held workers and lost state.*

### 2.3 Waiting the Durable Way

Lalit split the job into short bursts.

> 💡 **Step by Step**
> 
> - The job sent requests and then stored a reminder timer and a deadline.
> - The worker was freed right away.
> - A reply or a timer woke the job for a short burst of work.
> - Reminders went out after 24 hours to suppliers who had not replied.
> - At 48 hours the job closed with the quotes it had.
> - Timers lived in the database so deploys lost nothing.

---

## 3. What Long Jobs Need

A long job is more than a long loop. You can build durable timers yourself with a table of wake up times and a small scheduler. Durable workflow engines such as Temporal and AWS Step Functions give you the same thing ready made. A workflow there can wait for days and the engine keeps the timer and the state.

![A long job needs stored state and timers and progress reports and a deadline and budget and version safe records](../images/aad-long-running-agent-jobs/parts.png)

*Four things keep long jobs healthy.*

| Need | Why |
|---|---|
| Stored state and timers | Waits survive crashes and deploys |
| Short bursts | Workers stay free for other jobs |
| Deadline | Jobs end even if replies never come |
| Budget | Model calls and messages stay capped |
| Progress report | Users see what is happening |
| Version safe records | New code can read old jobs |

> **Golden Rule**
> 
> Wait by storing a timer and not by sleeping in a worker. A sleeping job holds a worker for nothing and vanishes on the next restart.

---

## 4. Progress and Deadlines

Users waiting for days need to know what is going on.

- **Show stages:** Requests sent and four of six quotes received.
- **Show the next event:** Reminders go out tomorrow at 10 AM.
- **Set a deadline:** Close with what is available when time runs out.
- **Allow cancel:** Users should be able to stop a long job.

---

## 5. Deploys During Long Jobs

Code changes while jobs are still running.

- **Store versions:** Each job records which code version started it.
- **Read old records:** New code must handle state saved by old code.
- **Finish or migrate:** Let old jobs finish on old rules or move them with care.
- **Never keep waits in memory:** A deploy restarts every process.

---

## 6. A Long Job in Python

This example asks six suppliers for quotes over 48 hours. Replies arrive at different hours and two suppliers never reply. The durable version stores timers in a queue and wakes only for sends and replies and reminders and the deadline. A deploy at hour 30 changes nothing. The blocking version sleeps in one worker and dies at the deploy.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library including heapq. Time is counted in hours so the output stays the same.

```python
import heapq

SUPPLIERS = {"Lohit Pharma": 5, "Namsai Medicals": 30, "Dibru Distributors": None, "Tinsukia Health": 14, "Roing Supplies": None, "Wakro Traders": 40}
REMIND_AT = 24
DEADLINE = 48
DEPLOY_AT = 30
WORK_MIN = 2


def durable_job():
    timers = []
    state = {"replied": {}, "reminded": [], "log": []}
    for name in SUPPLIERS:
        heapq.heappush(timers, (0, "send", name))
        heapq.heappush(timers, (REMIND_AT, "remind", name))
        if SUPPLIERS[name] is not None:
            heapq.heappush(timers, (SUPPLIERS[name], "reply", name))
    heapq.heappush(timers, (DEPLOY_AT, "deploy", ""))
    heapq.heappush(timers, (DEADLINE, "close", ""))
    busy = 0
    while timers:
        hour, kind, name = heapq.heappop(timers)
        if kind == "deploy":
            state["log"].append(f"h{hour:>2}  new code deployed  timers are in the store so nothing is lost")
            continue
        busy += WORK_MIN
        if kind == "send":
            continue
        if kind == "reply":
            state["replied"][name] = hour
            state["log"].append(f"h{hour:>2}  quote from {name}")
        elif kind == "remind" and name not in state["replied"]:
            state["reminded"].append(name)
            state["log"].append(f"h{hour:>2}  reminder to {name}")
        elif kind == "close":
            state["log"].append(f"h{hour:>2}  deadline  {len(state['replied'])} quotes  {len(SUPPLIERS) - len(state['replied'])} no reply")
            break
    return state, busy


def blocking_job():
    replied = {n: h for n, h in SUPPLIERS.items() if h is not None and h < DEPLOY_AT}
    return replied, DEPLOY_AT * 60


def main():
    print("Durable job with stored timers")
    state, busy = durable_job()
    for line in state["log"]:
        print("  " + line)
    print(f"  worker time used {busy} minutes over {DEADLINE} hours")
    print()
    replied, held = blocking_job()
    print("Blocking job that sleeps inside one worker")
    print(f"  worker held for {held} minutes until the deploy at hour {DEPLOY_AT}")
    print(f"  deploy killed the job  quotes read before it {len(replied)}  waits and reminders lost")
    late = [n for n, h in SUPPLIERS.items() if h is not None and h >= DEPLOY_AT]
    print(f"  replies after the deploy never read  {' and '.join(late)}")


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as long_job.py and run `python long_job.py`.

```text
Durable job with stored timers
  h 5  quote from Lohit Pharma
  h14  quote from Tinsukia Health
  h24  reminder to Dibru Distributors
  h24  reminder to Namsai Medicals
  h24  reminder to Roing Supplies
  h24  reminder to Wakro Traders
  h30  new code deployed  timers are in the store so nothing is lost
  h30  quote from Namsai Medicals
  h40  quote from Wakro Traders
  h48  deadline  4 quotes  2 no reply
  worker time used 34 minutes over 48 hours

Blocking job that sleeps inside one worker
  worker held for 1800 minutes until the deploy at hour 30
  deploy killed the job  quotes read before it 2  waits and reminders lost
  replies after the deploy never read  Namsai Medicals and Wakro Traders
```

### 6.3 How the Code Works

1. **SUPPLIERS.** The hour each supplier replies or None for no reply.
2. **durable_job.** Puts every send and reminder and reply and the deadline in a timer queue.
3. **WORK_MIN.** Each wake up uses two minutes of worker time.
4. **blocking_job.** Holds a worker until the deploy and reads only the replies that came before it.
5. **main.** Prints the durable timeline and the blocking losses.

Look at the durable job. Reminders went out at hour 24 to four suppliers. The deploy at hour 30 lost nothing and two more quotes arrived after it. The job closed at hour 48 with four quotes using only 34 minutes of worker time. The blocking job held a worker for 1800 minutes and lost two quotes at the deploy.

### 6.4 Try These Changes Yourself

1. Move the deadline to 36 hours and see which quotes are kept.
2. Add a second reminder at hour 40.
3. Print a progress line after every quote such as 2 of 6 received.

---

## 7. Common Mistakes

These mistakes make long jobs fragile and costly.

### 7.1 Mistakes Teams Make

- Sleeping inside a worker to wait.
- Keeping timers only in memory.
- No deadline on the job.
- No progress shown to users.
- New code that cannot read old job records.
- No way to cancel a running job.

> **Golden Rule**
> 
> Give every long job a deadline. Without one a job waiting for a reply that never comes lives forever.

---

## 8. Interview Questions

These questions check whether you can design long running jobs.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why not sleep inside a worker? | It holds the worker and is lost on restart. |
| What is a durable timer? | A wake up time saved in a store. |
| How should a long job wait for replies? | Store an event wait and free the worker. |
| Why set a deadline? | So the job ends even if replies never come. |
| What happens to long jobs on deploy? | Stored state lets them carry on. |
| Why show progress? | Users waiting for days need to know the status. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Work in short bursts.
- Store timers and event waits.
- Free workers between bursts.
- Set deadlines and budgets.
- Show progress and survive deploys.

### 9.2 What Comes Next

Users should not wait on a spinner for long work. The next lesson **Background Task Execution** covers running work away from the chat.

