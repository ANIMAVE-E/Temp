# Dead-Letter Queues

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-dead-letter-queues

Some jobs fail every time no matter how often they run. A record has a bad bank code or an account has been closed. If such a job keeps returning to the front of the queue it blocks everything behind it. If it is simply dropped nobody learns about it. **A dead letter queue** is a separate place for jobs that cannot be done. Jobs with permanent errors go there at once. Jobs with passing errors go there after a set number of tries. Each dead letter keeps the job and the error and the number of tries. Staff are alerted and look at the dead letters. Once the data is fixed or the service is back the job is sent back to the main queue.

![A worker tries a job from the main queue. If the error is permanent or there were too many tries the job is parked with the dead letters. Staff fix it and send it back. Otherwise the job returns to the main queue](../images/aad-dead-letter-queues/overview.png)

*Park the jobs that cannot run.*

This lesson covers when a job should become a dead letter and what to store with it. It also covers handling dead letters. A Python example then runs farmer payments with a mistyped IFSC and a closed account and a bank outage.

---

## 1. Understanding Dead Letters

These words describe jobs that cannot be processed.

- **Dead letter queue:** A separate queue for jobs that failed for good.
- **Permanent error:** An error that will happen again on every try such as a closed account.
- **Passing error:** A temporary error such as a timeout that may work on a later try.
- **Poison message:** A job that fails every time it runs.
- **Head of line blocking:** One stuck job holding up all jobs behind it.
- **Max attempts:** The number of tries before a job is moved aside.
- **Redrive:** Sending dead letters back to the main queue after a fix.
- **Triage:** Sorting dead letters by what they need.

Head of line blocking is worst in queues that keep strict order such as a FIFO queue or a Kafka partition. There one stuck job really does stop every job behind it. In an unordered queue a failing job comes back again and again and wastes worker time instead.

> 💡 **Think of It Like This**
> 
> Think of the post office in Kakching. A letter with a wrong address does not go round the sorting table forever. After a couple of tries it goes into a tray marked returned with a note of what was wrong.
> 
> A clerk checks that tray every day. If the address can be found the letter goes back out. If not the sender is contacted.
> 
> **The returned tray holds the dead letters. The note is the stored error. Sending the letter back out is the redrive.**

---

## 2. A Real Story: The Stuck Payment

Kakching is a town in southern Manipur often praised as one of the cleanest towns in the north east. Rice from its fields is milled and sold across the valley.

### 2.1 The Setup

A rice mill cooperative in Kakching used an agent to pay farmers after each delivery. Manager Ibomcha Laishram wanted payments made the same evening. Developer Thoibi Ningthoujam kept retrying the job at the front of the queue until it worked.

### 2.2 What Went Wrong

One farmer's record had a mistyped bank code. The payment failed every time and stayed at the front of the queue. Every payment behind it waited.

Farmers went unpaid for two days until someone looked at the logs. Many came to the mill to ask what had happened.

![One record had a bad bank code. It was retried at the head of the queue forever. Every payment behind it waited. Farmers were unpaid for two days](../images/aad-dead-letter-queues/blocked.png)

*One poison job blocked the rest.*

### 2.3 Parking Failed Jobs

Thoibi added a side queue for failed jobs.

> 💡 **Step by Step**
> 
> - Permanent errors such as a wrong IFSC were parked at once.
> - Passing errors such as a bank timeout got three tries.
> - Each dead letter kept the job and the error and the tries.
> - The office got an alert for every new dead letter.
> - Staff fixed data or waited for banks and then sent jobs back.
> - Jobs needing a decision were passed to the manager.

---

## 3. When a Job Becomes a Dead Letter

The error type decides how quickly a job is parked.

| Error | Kind | Move to Dead Letters |
|---|---|---|
| Bad bank code | Permanent | At once |
| Account closed | Permanent | At once |
| Bank timeout | Passing | After three tries |
| Service down | Passing | After three tries |
| Code bug | Permanent until fixed | At once |

> **Golden Rule**
> 
> Move a job aside after a set number of tries. A job that retries at the front of the queue forever blocks every job behind it.

---

## 4. Handling Dead Letters

Parked jobs help nobody if nobody looks at them.

![A dead letter may need the data fixed and resent or a wait for the service and resend. It may need a person to decide or a code bug fixed](../images/aad-dead-letter-queues/triage.png)

*Each dead letter needs a next step.*

- **Alert on arrival:** Staff learn about new dead letters at once.
- **Store enough detail:** The job and error and tries and time.
- **Redrive with care:** Resend only after the cause is fixed.
- **Watch the count:** A sudden rise means a bug or an outage.

---

## 5. Good Practice

A few habits keep parked jobs useful.

- **Separate per job type:** Payment dead letters differ from message ones.
- **Keep them long enough:** Days and not hours. On Amazon SQS a standard message keeps its first enqueue time when it moves to the dead letter queue so the dead letter queue should keep messages longer than the main queue.
- **Make redrive safe:** Jobs must be idempotent so a resend does no harm.
- **Keep agent context:** For an agent job store the run id and the last tool call and its arguments with the dead letter. The person fixing it then sees what the model was trying to do.
- **Tell the user:** A farmer whose payment is stuck should hear why.

Most queue systems have this built in. Amazon SQS moves a message to a dead letter queue after it has been received more times than the maxReceiveCount in its redrive policy and the console can move messages back to the source queue. RabbitMQ sends rejected or expired messages to a dead letter exchange. Kafka has no dead letter topic for plain consumers so the consumer writes failed records to its own topic. Kafka Connect has a setting for one.

---

## 6. Park Failed Jobs in Python

This example pays six farmers. One has a wrong IFSC and one has a closed account. One bank times out once and another bank is down for the whole evening. Without a place to park failures the first one blocks everything. With one the bad jobs are moved aside and the rest are paid. Next morning the bank is back and the bank code is fixed. The dead letters are then sent back.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
import re
from collections import deque

JOBS = [
    {"id": "P01", "farmer": "Ibomcha", "ifsc": "SBIN0001234", "account_open": True},
    {"id": "P02", "farmer": "Tombi", "ifsc": "SBIN00X", "account_open": True},
    {"id": "P03", "farmer": "Sanatombi", "ifsc": "UBIN0545678", "account_open": True, "flaky": 1},
    {"id": "P04", "farmer": "Biren", "ifsc": "SBIN0009876", "account_open": False},
    {"id": "P05", "farmer": "Memcha", "ifsc": "PUNB0123400", "account_open": True},
    {"id": "P06", "farmer": "Ningol", "ifsc": "SBIN0004321", "account_open": True},
]
MAX_ATTEMPTS = 3
BANKS_DOWN = {"PUNB"}
IFSC = re.compile(r"[A-Z]{4}0[A-Z0-9]{6}")


def pay(job, attempt):
    if not IFSC.fullmatch(job["ifsc"]):
        raise ValueError("bad IFSC code")
    if not job["account_open"]:
        raise ValueError("account closed")
    if attempt <= job.get("flaky", 0) or job["ifsc"][:4] in BANKS_DOWN:
        raise TimeoutError("bank timeout")
    return f"paid {job['farmer']}"


def run_no_dlq(ticks=12):
    queue = deque(dict(j) for j in JOBS)
    done = []
    attempts = {}
    for _ in range(ticks):
        if not queue:
            break
        job = queue[0]
        attempts[job["id"]] = attempts.get(job["id"], 0) + 1
        try:
            pay(job, attempts[job["id"]])
            done.append(job["id"])
            queue.popleft()
        except Exception:
            pass
    return done, [j["id"] for j in queue]


def run_with_dlq(jobs):
    queue = deque(dict(j) for j in jobs)
    done, dlq = [], []
    attempts = {}
    while queue:
        job = queue.popleft()
        attempts[job["id"]] = attempts.get(job["id"], 0) + 1
        try:
            pay(job, attempts[job["id"]])
            done.append(job["id"])
        except Exception as err:
            if attempts[job["id"]] >= MAX_ATTEMPTS or isinstance(err, ValueError):
                dlq.append({"id": job["id"], "farmer": job["farmer"], "error": str(err), "attempts": attempts[job["id"]], "job": job})
            else:
                queue.append(job)
    return done, dlq


def main():
    done, stuck = run_no_dlq()
    print("Retry at the head with no dead letter queue  12 ticks")
    print(f"  paid {' '.join(done) or 'nobody'}  still waiting {' '.join(stuck)}")
    print()
    done, dlq = run_with_dlq(JOBS)
    print("With a dead letter queue")
    print(f"  paid {' '.join(done)}")
    for d in dlq:
        print(f"  dead letter {d['id']} {d['farmer']:<10}{d['error']:<16}tries {d['attempts']}")
    print()
    BANKS_DOWN.clear()
    print("Next morning the bank is back and staff fix the IFSC for P02 then send dead letters back")
    for d in dlq:
        if d["id"] == "P02":
            d["job"]["ifsc"] = "SBIN0007788"
    done, dlq = run_with_dlq([d["job"] for d in dlq])
    print(f"  paid {' '.join(done)}")
    for d in dlq:
        print(f"  still dead {d['id']} {d['farmer']}  {d['error']}  needs a call to the farmer")


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as dead_letters.py and run `python dead_letters.py`.

```text
Retry at the head with no dead letter queue  12 ticks
  paid P01  still waiting P02 P03 P04 P05 P06

With a dead letter queue
  paid P01 P06 P03
  dead letter P02 Tombi     bad IFSC code   tries 1
  dead letter P04 Biren     account closed  tries 1
  dead letter P05 Memcha    bank timeout    tries 3

Next morning the bank is back and staff fix the IFSC for P02 then send dead letters back
  paid P02 P05
  still dead P04 Biren  account closed  needs a call to the farmer
```

### 6.3 How the Code Works

1. **pay.** Fails for an IFSC that does not match the format or a closed account or a down bank or a one time timeout.
2. **run_no_dlq.** Retries the job at the head of the queue each tick.
3. **run_with_dlq.** Moves permanent errors aside at once and passing errors after three tries.
4. **BANKS_DOWN.** Bank codes that are down for the evening.
5. **main.** Runs both styles and then fixes data and resends the dead letters.

Look at the first run. Only P01 was paid and five farmers waited behind the bad bank code. With failed jobs parked three farmers were paid that evening. P02 and P04 were parked at once and P05 after three tries. Next morning P02 and P05 were paid. P04 stayed because a closed account needs a call to the farmer.

### 6.4 Try These Changes Yourself

1. Set MAX_ATTEMPTS to 1 and see where P03 ends up.
2. Add the time each dead letter arrived.
3. Print an alert line whenever a job is parked.

---

## 7. Common Mistakes

These mistakes block queues or hide failures.

### 7.1 Mistakes Teams Make

- Retrying failed jobs at the head forever.
- Dropping failed jobs without a trace.
- Dead letters with no error stored.
- No alert when dead letters arrive.
- Resending before fixing the cause.
- Retrying permanent errors several times.

> **Golden Rule**
> 
> Store the error and the tries with every dead letter. Staff cannot fix a job when they do not know why it failed.

---

## 8. Interview Questions

These questions check whether you understand dead letter queues.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a dead letter queue? | A separate queue for jobs that failed for good. |
| What is a poison message? | A job that fails every time it runs. |
| When do permanent errors move aside? | At once. |
| When do passing errors move aside? | Once they use up their allowed tries. |
| What is redrive? | Sending dead letters back after a fix. |
| Why must jobs be idempotent? | So resending them does no harm. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Move permanent errors aside at once.
- Cap tries for passing errors.
- Store the job and error and tries.
- Alert staff and triage.
- Resend only after a fix.

### 9.2 What Comes Next

Some tasks succeed in part and fail in part. The next lesson **Partial Failure Handling** covers what to do then.

