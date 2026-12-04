# Resuming Interrupted Tasks

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-resuming-interrupted-tasks

A checkpoint tells an agent where it stopped. Resuming well needs more than that. The agent must find which tasks were really interrupted and not ones another worker is still running. It must find out whether the step in progress actually happened in the outside world before redoing it. It must check whether anything changed while it was down. The customer may have cancelled or a quote may have expired. **Resuming interrupted tasks** means running these checks before carrying on. A task that keeps failing after many resumes should go to a person instead of looping forever.

![Find tasks with stale heartbeats. Check the step in the outside system. Recheck facts that may have changed. Count the resumes. Carry on or stop or hand over](../images/aad-resuming-interrupted-tasks/overview.png)

*Look before you pick up again.*

This lesson covers how to find interrupted tasks and what to check before resuming. It also covers when to stop resuming. A Python example then compares a blind resume with a careful one for five truck bookings.

---

## 1. Understanding Resumption

These words describe picking up tasks that were cut short.

- **Interrupted task:** A task that stopped before finishing because of a crash or restart.
- **Heartbeat:** A regular signal a worker writes to show it is still working on a task.
- **Lease:** How long a worker owns a task without a new heartbeat.
- **Orphan task:** A running task whose lease has run out.
- **Reference:** An id sent with an outside action so it can be looked up later.
- **Resume limit:** The most times a task may be resumed before a person steps in.

> 💡 **Think of It Like This**
> 
> Think of a booking clerk at an orange collection point in Tamenglong who returns after a day of road closure. She does not simply rebook every truck on her list.
> 
> She first calls the transporter to ask which bookings went through. She checks if any grower cancelled and whether yesterday's freight rate still holds. A load that has failed three times she passes to the manager.
> 
> **Her list is the checkpoint. The call to the transporter is checking the outside system. Passing a load to the manager is the resume limit.**

---

## 2. A Real Story: Two Trucks

Tamenglong is a hill district in western Manipur known for its oranges and its waterfalls. In the season growers send loads to markets in Imphal and Silchar.

### 2.1 The Setup

An orange growers collective in Tamenglong used an agent to book trucks for consignments. Coordinator Gaikhangam Kamei wanted bookings handled day and night. Developer Ramthuilung Panmei saved checkpoints and let the agent rerun the current step after any restart.

### 2.2 What Went Wrong

After a long network outage the agent restarted and rebooked every truck that was mid booking. Some bookings had already reached the transporter so two trucks arrived for one load. A consignment cancelled during the outage was still booked. Others went ahead on a freight quote that had expired.

The collective paid for empty trucks and argued with transporters for days.

![The agent came back after an outage. It booked trucks again blindly. Two trucks came for one consignment. The collective paid for trucks nobody needed](../images/aad-resuming-interrupted-tasks/two-trucks.png)

*The checkpoint said where but not what happened.*

### 2.3 Checking Before Carrying On

Ramthuilung added checks to every resume.

> 💡 **Step by Step**
> 
> - Workers wrote a heartbeat every minute while running a task.
> - Only tasks with no heartbeat for ten minutes were treated as interrupted.
> - Each booking carried a reference that the transporter stored.
> - Before rebooking the agent asked the transporter about that reference.
> - Cancellations and quote age were checked again.
> - Tasks resumed three times went to staff.

---

## 3. Finding Interrupted Tasks

Not every running task is abandoned.

| Task | Last Heartbeat | Action |
|---|---|---|
| Done | Any | Leave alone |
| Running | 3 minutes ago | Leave alone as a worker owns it |
| Running | 50 minutes ago | Treat as interrupted |
| Waiting | Any | Leave until its event arrives |

> **Golden Rule**
> 
> Treat a task as interrupted only after its lease runs out. Resuming a task another worker is still running creates two workers doing the same job.

---

## 4. Checks Before Resuming

Each check catches a different way a blind resume goes wrong.

![An interrupted task may already be done outside or cancelled meanwhile. It may have a stale quote or data or may have been resumed too many times](../images/aad-resuming-interrupted-tasks/checks.png)

*Four questions before carrying on.*

- **Already done outside:** Look up the step by its reference and mark it done.
- **Cancelled meanwhile:** Stop and tell the user nothing more will happen.
- **Stale data:** Refresh quotes and prices before acting on them.
- **Too many resumes:** Hand to a person instead of looping.

---

## 5. Good Habits

A few habits make resuming safe.

- **Claim before resuming:** Take over an orphan with one atomic update that sets the new owner only if the heartbeat is still old. Two recovery workers then cannot both pick up the same task.
- **Send references:** Every outside action carries an id you can look up.
- **Reuse the same reference:** A retried booking uses the old id and not a new one. Many outside services accept such an id as an idempotency key and ignore a repeat. The lesson on idempotent tool execution later in this module goes deeper.
- **Tell the user:** Explain any delay caused by the outage.
- **Log every resume:** Record what was checked and decided.

---

## 6. Resume Tasks in Python

This example has seven truck booking tasks after an outage. One is done and one has a fresh heartbeat so both are left alone. The other five are interrupted. A naive resume books a truck again for all five. A careful resume checks the transporter's bookings and cancellations and quote age and the resume count.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Time is counted in minutes so the output stays the same.

```python
NOW = 1000
LEASE_MIN = 10
QUOTE_LIFE_MIN = 24 * 60
MAX_RESUMES = 3

TASKS = [
    {"id": "C1", "status": "done", "heartbeat": 990, "step": None, "ref": "TR-501",
     "quote_at": 900, "resumes": 0, "cancelled": False},
    {"id": "C2", "status": "running", "heartbeat": 950, "step": "book_truck", "ref": "TR-502",
     "quote_at": 900, "resumes": 0, "cancelled": False},
    {"id": "C3", "status": "running", "heartbeat": 940, "step": "book_truck", "ref": "TR-503",
     "quote_at": 920, "resumes": 0, "cancelled": False},
    {"id": "C4", "status": "running", "heartbeat": 930, "step": "book_truck", "ref": "TR-504",
     "quote_at": -900, "resumes": 1, "cancelled": False},
    {"id": "C5", "status": "running", "heartbeat": 960, "step": "book_truck", "ref": "TR-505",
     "quote_at": 950, "resumes": 0, "cancelled": True},
    {"id": "C6", "status": "running", "heartbeat": 935, "step": "book_truck", "ref": "TR-506",
     "quote_at": 940, "resumes": 3, "cancelled": False},
    {"id": "C7", "status": "running", "heartbeat": 997, "step": "book_truck", "ref": "TR-507",
     "quote_at": 990, "resumes": 0, "cancelled": False},
]

TRANSPORTER_BOOKINGS = {"TR-502"}


def find_orphans(tasks):
    return [t for t in tasks if t["status"] == "running" and NOW - t["heartbeat"] > LEASE_MIN]


def naive_resume(task):
    return "book_truck again"


def careful_resume(task):
    if task["cancelled"]:
        return "stop  customer cancelled while the agent was down"
    if task["resumes"] >= MAX_RESUMES:
        return "hand to staff  resumed too many times"
    task["resumes"] += 1
    if task["step"] == "book_truck" and task["ref"] in TRANSPORTER_BOOKINGS:
        return "mark step done  transporter already has the booking"
    if NOW - task["quote_at"] > QUOTE_LIFE_MIN:
        return "get a new freight quote  old quote expired"
    return "book_truck again with the same reference"


def main():
    orphans = find_orphans(TASKS)
    print(f"Found {len(orphans)} interrupted tasks")
    for t in TASKS:
        if t in orphans:
            continue
        why = "already done" if t["status"] == "done" else f"heartbeat {NOW - t['heartbeat']} min ago so a worker still owns it"
        print(f"  left alone {t['id']}  {why}")
    print()
    print("Naive resume")
    for t in orphans:
        print(f"  {t['id']}  {naive_resume(t)}")
    print()
    print("Careful resume")
    for t in orphans:
        print(f"  {t['id']}  {careful_resume(t)}")


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as resume_tasks.py and run `python resume_tasks.py`.

```text
Found 5 interrupted tasks
  left alone C1  already done
  left alone C7  heartbeat 3 min ago so a worker still owns it

Naive resume
  C2  book_truck again
  C3  book_truck again
  C4  book_truck again
  C5  book_truck again
  C6  book_truck again

Careful resume
  C2  mark step done  transporter already has the booking
  C3  book_truck again with the same reference
  C4  get a new freight quote  old quote expired
  C5  stop  customer cancelled while the agent was down
  C6  hand to staff  resumed too many times
```

### 6.3 How the Code Works

1. **TASKS.** Each task has a status and heartbeat and step and reference and quote time and resume count.
2. **find_orphans.** Picks running tasks whose heartbeat is older than the lease.
3. **TRANSPORTER_BOOKINGS.** The references the transporter already holds.
4. **naive_resume.** Reruns the step with no checks.
5. **careful_resume.** Checks cancellation and resume count and the outside booking and the quote age.

Look at the naive resume. It booked a truck again for all five tasks. The careful resume found C2 already booked and marked it done. C4 needed a fresh quote and C5 was cancelled during the outage. C6 had been resumed three times and went to staff. Only C3 was booked again and with the same reference. Try the first change below too. With a lease of two minutes C7 looks abandoned and the careful resume books it again while its own worker is still busy. A lease must be longer than the gap between heartbeats with room to spare.

### 6.4 Try These Changes Yourself

1. Lower LEASE_MIN to 2 and see what happens to C7.
2. Add TR-503 to the transporter's bookings and rerun.
3. Print a message for the customer of each stopped task.

---

## 7. Common Mistakes

These mistakes turn a restart into new damage.

### 7.1 Mistakes Teams Make

- Rerunning the last step without checking outside.
- Resuming tasks another worker still owns.
- Ignoring cancellations made during downtime.
- Acting on expired quotes or prices.
- Making a new reference on every retry.
- Resuming forever with no limit.

> **Golden Rule**
> 
> Look up the step in the outside system before redoing it. The booking may have gone through just before the crash.

---

## 8. Interview Questions

These questions check whether you can resume tasks safely.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| How do you find interrupted tasks? | Running tasks whose heartbeat lease has run out. |
| Why check the outside system first? | The step may have finished before the crash. |
| What is a reference used for? | Looking up an outside action later. |
| What can change during downtime? | Cancellations and prices and quotes. |
| Why limit resumes? | A task that keeps failing needs a person. |
| Should a retry use a new reference? | No it should reuse the original one. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Use heartbeats and leases to find orphans.
- Check the outside system before redoing a step.
- Recheck cancellations and stale data.
- Reuse references on retries.
- Hand over after too many resumes.

### 9.2 What Comes Next

Some tasks run for hours or days. The next lesson **Long-Running Agent Jobs** covers designing work that lasts for days.

