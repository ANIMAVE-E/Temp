# Job Queues

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-job-queues

Background workers need a reliable place to take jobs from. A plain list in memory is not enough. If the process crashes every job in it is lost. If a worker takes a job and dies the job is gone too. **Job queues** hold jobs in durable storage outside the workers. Producers add jobs and workers claim them. A claimed job is hidden from other workers for a set time. The worker acknowledges the job when it finishes. If no acknowledgement arrives in time the job becomes visible again and another worker takes it. Queues can also order jobs by priority so urgent work does not wait behind bulk work.

![Producers add jobs to a durable queue. A worker claims a job. It acknowledges when done. Unacknowledged jobs return after a timeout](../images/aad-job-queues/overview.png)

*Claim then acknowledge.*

This lesson covers how claims and acknowledgements keep jobs from being lost. It also covers priorities and fairness. A Python example then builds a small queue on SQLite and shows a crash and a priority alert.

---

## 1. Understanding Job Queues

These words describe a store of jobs waiting for workers.

- **Job queue:** Durable storage of jobs waiting to be run.
- **Producer:** The part of the system that adds jobs.
- **Consumer:** A worker that takes jobs and runs them.
- **Claim:** A worker taking a job and hiding it from others for a time.
- **Acknowledge:** A worker telling the queue a job is finished.
- **Visibility timeout:** How long a claimed job stays hidden before it returns.

> 💡 **Think of It Like This**
> 
> Think of a hotel association office in Tawang with a box of booking slips. A clerk takes a slip and writes her name and the time on the board. When she finishes she stamps the slip done.
> 
> If a slip has her name for more than an hour with no stamp another clerk takes it. Slips marked urgent such as road closure notices go on top of the box.
> 
> **The box is the queue. Writing her name is the claim. The stamp is the acknowledgement. The one hour rule is the visibility timeout.**

---

## 2. A Real Story: Lost in Memory

Tawang is a town in western Arunachal Pradesh known for its large monastery. Roads to it cross the high Sela pass which snow can close in winter.

### 2.1 The Setup

A hotel association in Tawang used an agent to send booking confirmations and travel alerts to tourists. Secretary Lobsang Tsering wanted messages sent within minutes. Developer Dorjee Khandu kept pending jobs in a list inside the worker process.

### 2.2 What Went Wrong

The worker crashed during a busy week. Every job in its list was lost and dozens of tourists never got confirmations. On another day snow closed Sela pass. The alert sat behind hundreds of festival offers and reached tourists hours late.

Some families were stuck on the road in the cold until the army turned them back.

![Jobs were kept in a memory list. A worker crashed mid batch. Confirmations were lost. A snow alert was stuck behind offers](../images/aad-job-queues/lost.png)

*No durable queue and no priority.*

### 2.3 A Real Queue

Dorjee moved jobs into a durable queue.

> 💡 **Step by Step**
> 
> - Jobs were stored in a database table.
> - A worker claimed a job and hid it for sixty seconds.
> - The worker acknowledged the job after sending the message.
> - Jobs whose claim expired became visible again.
> - Alerts got priority 1 and offers got priority 9.
> - Queue length and job age were watched on a screen.

---

## 3. Claim and Acknowledge

This pair is what keeps jobs from vanishing.

![A ready job is claimed with a timeout. It becomes done after acknowledgement. If the timeout passes it becomes ready again](../images/aad-job-queues/claim.png)

*A job only leaves when it is acknowledged.*

- **Claim hides the job:** Other workers do not take it meanwhile.
- **Acknowledge removes it:** Only finished jobs leave the queue.
- **Timeout brings it back:** A crashed worker cannot lose a job.
- **At least once:** A slow worker may finish after the job returns so a job can run twice.

> **Golden Rule**
> 
> Make every job safe to run twice. A queue that never loses jobs will sometimes deliver one job to two workers.

### 3.1 Claiming Safely With Many Workers

A claim must be atomic. If a worker first reads the next job and then marks it claimed in a second step then two workers can read the same row in between. Both run it. Real queues avoid this race in a few standard ways.

| Queue | How a claim works | How a job comes back |
|---|---|---|
| Amazon SQS | ReceiveMessage hides the message | It reappears when the visibility timeout ends without DeleteMessage |
| RabbitMQ | The broker delivers to one consumer with manual ack | It is requeued if the consumer channel closes without an ack |
| Redis Streams | XREADGROUP gives the entry to one consumer | Another consumer takes it with XAUTOCLAIM after it sits idle too long |
| PostgreSQL table | SELECT ... FOR UPDATE SKIP LOCKED or one UPDATE with RETURNING | A sweeper or the claim query picks rows whose lease has expired |

Celery and RQ and Arq sit on top of brokers like these. Check one setting in whichever you use. By default Celery acknowledges a task just before it starts running. Setting `acks_late` moves the acknowledgement to after the task finishes. Without it a worker crash loses the task just like the in memory list in the story.

---

## 4. Priority and Fairness

Not all jobs are equal.

| Job | Priority | Why |
|---|---|---|
| Road closure alert | 1 | Safety |
| Booking confirmation | 5 | Customers wait for it |
| Festival offer | 9 | Can wait an hour |

- **Separate urgent work:** A high priority or a separate queue.
- **Fair shares:** One big customer should not fill every worker.
- **Avoid starvation:** Low priority jobs still need to run eventually.

---

## 5. Watching a Queue

A queue needs a few numbers on a screen.

- **Length:** How many jobs are waiting.
- **Oldest job age:** How long the oldest job has waited.
- **Retries:** How many jobs came back after a timeout.
- **Backpressure:** Slow producers or add workers when the queue keeps growing.

---

## 6. A Job Queue in Python

This example first shows jobs lost from a list in memory. Then it builds a small queue on an in memory SQLite table. Worker A claims two jobs and crashes before acknowledging. Worker B runs the rest and picks up the two returned jobs once their claims expire. Last a snow alert and a confirmation jump ahead of six festival offers.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library including sqlite3. The claim uses `UPDATE ... RETURNING` which needs SQLite 3.35 or newer. Recent Python builds ship with it. Time is simulated in seconds so the output stays the same.

```python
import sqlite3

VISIBILITY = 60


class Queue:
    def __init__(self):
        self.db = sqlite3.connect(":memory:")
        self.db.execute("create table jobs (id integer primary key, kind text, priority integer, payload text, status text, visible_at integer, owner text, tries integer)")

    def push(self, kind, payload, priority=5, now=0):
        self.db.execute("insert into jobs (kind, priority, payload, status, visible_at, tries) values (?, ?, ?, 'ready', ?, 0)", (kind, priority, payload, now))

    def claim(self, worker, now):
        return self.db.execute(
            "update jobs set status = 'claimed', owner = ?, visible_at = ?, tries = tries + 1 "
            "where id = (select id from jobs where status != 'done' and visible_at <= ? order by priority, id limit 1) "
            "returning id, kind, payload",
            (worker, now + VISIBILITY, now),
        ).fetchone()

    def ack(self, job_id):
        self.db.execute("update jobs set status = 'done' where id = ?", (job_id,))

    def counts(self):
        return dict(self.db.execute("select status, count(*) from jobs group by status").fetchall())


def in_memory_demo():
    jobs = [f"confirm booking {i}" for i in range(1, 6)]
    taken = jobs.pop(0), jobs.pop(0)
    print("In memory list")
    print(f"  worker A popped {taken[0]} and {taken[1]} then crashed")
    print(f"  jobs left in the list {len(jobs)}  lost for good 2")
    print()


def visibility_demo():
    q = Queue()
    for i in range(1, 6):
        q.push("confirm", f"booking {i}")
    print("Queue with claim and acknowledge")
    a1 = q.claim("A", now=0)
    a2 = q.claim("A", now=1)
    print(f"  worker A claimed jobs {a1[0]} and {a2[0]} then crashed before acknowledging")
    now = 2
    done = []
    while True:
        job = q.claim("B", now)
        if job is None:
            if now < VISIBILITY + 1:
                now = VISIBILITY + 1
                print(f"  at {now} s the claims by A expired and the jobs became visible again")
                continue
            break
        q.ack(job[0])
        done.append(job[0])
        now += 5
    print(f"  worker B finished jobs {' '.join(map(str, done))}")
    print(f"  final counts {q.counts()}")
    print()


def priority_demo():
    q = Queue()
    for i in range(1, 7):
        q.push("promo", f"festival offer {i}", priority=9)
    q.push("alert", "Sela pass closed by snow", priority=1)
    q.push("confirm", "booking 41", priority=5)
    print("Priority order")
    now = 0
    while (job := q.claim("C", now)) is not None:
        q.ack(job[0])
        print(f"  {now:>3} s  {job[1]:<8}{job[2]}")
        now += 10


def main():
    in_memory_demo()
    visibility_demo()
    priority_demo()


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as job_queue.py and run `python job_queue.py`.

```text
In memory list
  worker A popped confirm booking 1 and confirm booking 2 then crashed
  jobs left in the list 3  lost for good 2

Queue with claim and acknowledge
  worker A claimed jobs 1 and 2 then crashed before acknowledging
  at 61 s the claims by A expired and the jobs became visible again
  worker B finished jobs 3 4 5 1 2
  final counts {'done': 5}

Priority order
    0 s  alert   Sela pass closed by snow
   10 s  confirm booking 41
   20 s  promo   festival offer 1
   30 s  promo   festival offer 2
   40 s  promo   festival offer 3
   50 s  promo   festival offer 4
   60 s  promo   festival offer 5
   70 s  promo   festival offer 6
```

### 6.3 How the Code Works

1. **Queue.push.** Stores a job with a kind and priority and visible time.
2. **Queue.claim.** One UPDATE statement picks the visible job with the best priority and hides it for VISIBILITY seconds. Because the pick and the hide happen in one statement two workers cannot both win the same job.
3. **Queue.ack.** Marks a job as done.
4. **visibility_demo.** Shows a crash and the return of unacknowledged jobs.
5. **priority_demo.** Shows urgent work running first.

Look at the in memory list. Two confirmations were lost for good. In the queue the two jobs claimed by A came back at 61 seconds and B finished all five. In the priority run the Sela pass alert went first and the booking second. The six offers ran after them.

### 6.4 Try These Changes Yourself

1. Let worker A finish late and acknowledge after B also ran the job.
2. Add a customer field and give each customer a fair turn.
3. Print the age of the oldest waiting job each step.

---

## 7. Common Mistakes

These mistakes lose or delay jobs.

### 7.1 Mistakes Teams Make

- Keeping jobs only in memory.
- Removing a job when it is taken instead of when it is done.
- No visibility timeout.
- One queue with no priority for urgent work.
- Jobs that are unsafe to run twice.
- Not watching queue length and job age.

> **Golden Rule**
> 
> Remove a job only after the worker acknowledges it. Removing it on claim means a crash loses it forever.

---

## 8. Interview Questions

These questions check whether you understand job queues.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why not keep jobs in memory? | A crash loses them all. |
| What does a claim do? | Hides a job from other workers for a time. |
| What is a visibility timeout? | How long a claimed job stays hidden. |
| What does at least once delivery mean? | A job is never lost but may run twice. |
| How do urgent jobs go first? | Priorities or a separate queue. |
| What should you watch? | Queue length and oldest job age. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Keep jobs in durable storage.
- Claim and then acknowledge.
- Let unacknowledged jobs come back to the queue.
- Give urgent work priority.
- Make jobs safe to run twice.

### 9.2 What Comes Next

Jobs fail and often deserve a second attempt. The next lesson **Retries and Exponential Backoff** covers retrying without making things worse.

