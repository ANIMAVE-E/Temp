# Workflow Retries and Recovery

*AI Engineer › AI Agent Development › Agentic Workflows and Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-workflow-retries-and-recovery

Steps in a workflow fail. A service times out or a payment is declined. Ferries get cancelled and LLMs return broken JSON. Retrying blindly can make things worse. It can book the same room three times or keep money for a trip that cannot happen. **Retries and recovery** means sorting each failure and responding the right way. Some failures are retried with care. Others undo the work already done. A few park the run until a person or a service is ready.

![Handling a failed step. The workflow asks what kind of error it is. A transient error is retried with growing waits and a limit and the run is parked when retries run out. A permanent error undoes earlier steps in reverse order. Bad LLM output is asked again once with the error in the prompt](../images/aad-workflow-retries-and-recovery/overview.png)

*Sort the error first. Only transient errors are worth retrying. Permanent errors need the earlier work undone.*

The lesson **Retries and Timeouts** in **Tool Calling and Function Execution** covered retrying one tool call. This lesson works at the level of a whole workflow with many steps. You will learn how to sort errors and how to undo finished steps with compensation. You will also see how a circuit breaker protects a failing service. A Python example then runs four trip bookings that end in four different ways.

---

## 1. Understanding Retries and Recovery

These words come up whenever a workflow handles failure.

- **Transient error:** A failure that may pass on its own such as a timeout or a service that is briefly down.
- **Permanent error:** A failure that will not change on retry such as a declined card or a cancelled ferry.
- **Backoff with jitter:** Waiting longer before each retry with a small random extra so many runs do not retry at the same moment.
- **Idempotency key:** A fixed ID sent with a booking so the service makes only one booking however many times it is asked.
- **Compensation:** A step that undoes an earlier finished step such as a refund for a payment.
- **Circuit breaker:** A switch that stops calls to a service after repeated failures and tests it again later.
- **Parked run:** A run set aside with its reason so it can resume later from the step that failed.

> 💡 **Think of It Like This**
> 
> Think of calling an uncle in a village near Jorhat on a weak mobile network. If the call drops you wait a minute and try again. Hearing that the number is not in service you stop trying and ask a cousin instead.
> 
> If every call fails for an hour because the tower is down you stop calling and plan to try in the evening. And if the uncle's visit is called off you cancel the taxi you had booked for him.
> 
> **The dropped call is a transient error. The dead number is a permanent error. Waiting for the tower is a circuit breaker. Cancelling the taxi is compensation.**

---

## 2. A Real Story: Three Rooms for One Family

Majuli is one of the largest river islands in the world. Visitors reach it by ferry from Nimati Ghat near Jorhat. During high water on the Brahmaputra the ferries can be suspended at short notice.

### 2.1 The Setup

A travel company in Jorhat sells Majuli trips online. Each booking runs a workflow with four steps. It books a homestay on the island and takes the payment. It then confirms ferry seats and sends a confirmation. Owner Dipankar Saikia asked for a simple rule. Any failed step was retried five times at once.

### 2.2 What Went Wrong

The homestay booking service sometimes took too long to answer. It had actually made the booking but the workflow saw a timeout and asked again. One family ended up with three rooms booked in their name. In July the district suspended ferries because of high water. The workflow failed at the ferry step after the payment was taken. Fourteen families were charged for trips that could not happen.

A week later the homestay booking site went down for two hours. Hundreds of runs retried at once and kept retrying. The flood of calls slowed its recovery. When it came back the failed runs were gone and staff rebooked them by hand from emails.

![Comparison of two designs. Retry everything five times booked three rooms for one family and charged 14 families when ferries were suspended and flooded a homestay site that was down and lost failed runs. Sorted retries with recovery retried timeouts with growing waits and one booking key and undid payment and homestay when the ferry was suspended and stopped calls with a breaker and resumed parked runs later](../images/aad-workflow-retries-and-recovery/retry-vs-recovery.png)

*The services did not change. Knowing which errors to retry and how to undo work turned failures into clean outcomes.*

### 2.3 Sorting the Failures

Developer Moushumi Hazarika rewrote the error handling over two weeks.

> 💡 **Step by Step**
> 
> - Every error is sorted as transient or permanent or bad output before anything else happens.
> - Transient errors are tried up to four times in all with waits of about 2 then 4 then 8 seconds plus a little randomness between them.
> - Every booking call carries a key made from the booking ID and the step name. The homestay service books once per key.
> - A permanent error runs compensation steps from last to first. The payment is refunded and then the homestay is cancelled.
> - A circuit breaker opens after three homestay failures in a row. New runs are parked without calling the service.
> - Parked runs are listed with their reason and resume from the failed step when the service is back.

---

## 3. Sort Errors Before Retrying

The first question after a failure is not how many times to retry. It is whether a retry can help at all.

| Error | Kind | Response |
|---|---|---|
| Timeout or connection reset | Transient | Retry with backoff and the same idempotency key |
| Service unavailable | Transient | Retry with backoff and count it toward the breaker |
| Rate limit reached | Transient | Wait for the time the service asks in its Retry-After header and then retry |
| Card declined or ferry suspended | Permanent | Stop and run compensation for earlier steps |
| LLM returned broken JSON | Bad output | Ask again once with the parse error in the prompt |
| Input fails validation | Permanent | Stop and send it to a person |

> **Golden Rule**
> 
> Never retry an error you have not sorted. A retry on a permanent error wastes time and can repeat a side effect.

---

## 4. Retrying Safely

Transient errors deserve retries. These rules keep the retries from causing harm.

- **Growing waits:** Wait longer before each try so a struggling service has time to recover.
- **Jitter:** Add a small random amount so hundreds of runs spread their retries over time.
- **A limit:** Stop after a few attempts and park the run instead of retrying forever.
- **An overall deadline:** A booking that cannot finish within an hour should stop even if attempts remain.
- **The same key every time:** An idempotency key as in **Idempotency in Tool Execution** makes a retried booking safe.

---

## 5. Compensation

Some failures happen after earlier steps already changed the world. Money was taken and a room was booked. Recovery then means undoing those steps. Each step that changes something outside the workflow gets a matching compensation step.

| Step | Compensation | Note |
|---|---|---|
| Book homestay | Cancel the homestay booking | Uses the same booking key |
| Take payment | Refund the payment | Must also be safe to retry |
| Confirm ferry seats | Release the seats | Often fails because the ferry is cancelled anyway |
| Send confirmation | None | A sent message cannot be unsent so it goes last |

Compensations run in reverse order. The last finished step is undone first. Compensations can fail too so they are retried like any other step. Put steps that cannot be undone such as messages at the very end of the workflow. This pattern of steps with matching undo steps is called a **saga**. Interviewers often use that word and workflow engines such as Temporal show it in their samples.

---

## 6. Circuit Breakers and Parked Runs

When a service is down retries from many runs pile up. A circuit breaker stops the pile up.

![A circuit breaker. Closed lets calls go through. After 3 failures in a row it becomes open with no calls and runs parked. After a cool off time it becomes half open and makes one test call. If the test works it closes again. If the test fails it opens again](../images/aad-workflow-retries-and-recovery/breaker.png)

*The breaker stops calls to a failing service and checks it again with a single test call.*

Runs that cannot continue are parked and not lost.

- **Save the reason:** A parked run records the failed step and the error and the time.
- **Resume from the failed step:** The step journal from **Workflow State Persistence** lets the run continue without repeating finished steps.
- **A daily list:** Someone looks at parked runs every day and decides which to resume or cancel.

---

## 7. Build Retries and Recovery in Python

This example runs four Majuli bookings. One recovers after two timeouts. Another meets a permanent error and undoes its earlier steps. A third trips the circuit breaker. The last is parked without making a call.

### 7.1 The Full Code

The code needs only Python 3.9 or newer. Waits are printed and not slept so it finishes at once.

```python
import random

RNG = random.Random(5)
MAX_ATTEMPTS = 4
BREAKER = {"failures": 0, "limit": 3, "open": False}


class Transient(Exception):
    pass


class Permanent(Exception):
    pass


SCRIPT = {
    ("B1", "book_homestay"): ["timeout", "timeout", "ok"],
    ("B2", "confirm_ferry"): ["river closed by the district office"],
    ("B3", "book_homestay"): ["service down"] * 4,
}
STEPS = [
    ("book_homestay", "cancel_homestay"),
    ("take_payment", "refund_payment"),
    ("confirm_ferry", "release_ferry_seats"),
    ("send_confirmation", None),
]


def call(booking, step, attempt):
    outcomes = SCRIPT.get((booking, step), ["ok"])
    outcome = outcomes[min(attempt, len(outcomes)) - 1]
    if outcome in ("timeout", "service down"):
        raise Transient(outcome)
    if outcome != "ok":
        raise Permanent(outcome)
    return f"{step} done with key {booking}-{step}"


def backoff(attempt):
    return round(2 ** attempt + RNG.uniform(0, 1), 1)


def run(booking):
    print(f"== {booking}")
    done = []
    for step, undo in STEPS:
        if step == "book_homestay" and BREAKER["open"]:
            print(f"  {step:<17} breaker open so no call is made")
            return "PARKED until the homestay service recovers"
        for attempt in range(1, MAX_ATTEMPTS + 1):
            try:
                result = call(booking, step, attempt)
            except Transient as why:
                if step == "book_homestay":
                    BREAKER["failures"] += 1
                    if BREAKER["failures"] >= BREAKER["limit"]:
                        BREAKER["open"] = True
                        print(f"  {step:<17} attempt {attempt} {why}. Breaker opens after {BREAKER['failures']} failures")
                        return "PARKED until the homestay service recovers"
                if attempt == MAX_ATTEMPTS:
                    return f"PARKED after {attempt} attempts at {step}"
                print(f"  {step:<17} attempt {attempt} {why}. Retry in {backoff(attempt)} s")
                continue
            except Permanent as why:
                print(f"  {step:<17} attempt {attempt} PERMANENT {why}")
                for _, u in reversed(done):
                    if u:
                        print(f"  {u:<17} compensation done")
                return "CANCELLED with every earlier step undone"
            if step == "book_homestay":
                BREAKER["failures"] = 0
            print(f"  {step:<17} attempt {attempt} {result}")
            done.append((step, undo))
            break
    return "CONFIRMED"


for b in ["B1", "B2", "B3", "B4"]:
    print(f"  RESULT {run(b)}")
    print()
```

### 7.2 What You Will See

Save the file as `trip_recovery.py` and run `python trip_recovery.py`.

```text
== B1
  book_homestay     attempt 1 timeout. Retry in 2.6 s
  book_homestay     attempt 2 timeout. Retry in 4.7 s
  book_homestay     attempt 3 book_homestay done with key B1-book_homestay
  take_payment      attempt 1 take_payment done with key B1-take_payment
  confirm_ferry     attempt 1 confirm_ferry done with key B1-confirm_ferry
  send_confirmation attempt 1 send_confirmation done with key B1-send_confirmation
  RESULT CONFIRMED

== B2
  book_homestay     attempt 1 book_homestay done with key B2-book_homestay
  take_payment      attempt 1 take_payment done with key B2-take_payment
  confirm_ferry     attempt 1 PERMANENT river closed by the district office
  refund_payment    compensation done
  cancel_homestay   compensation done
  RESULT CANCELLED with every earlier step undone

== B3
  book_homestay     attempt 1 service down. Retry in 2.8 s
  book_homestay     attempt 2 service down. Retry in 4.9 s
  book_homestay     attempt 3 service down. Breaker opens after 3 failures
  RESULT PARKED until the homestay service recovers

== B4
  book_homestay     breaker open so no call is made
  RESULT PARKED until the homestay service recovers
```

### 7.3 How the Code Works

1. **Transient and Permanent.** Two error types. The workflow treats them in completely different ways.
2. **STEPS.** Each step is listed with its compensation step as in the table in section 5. Only the confirmation message cannot be undone so it has none and comes last.
3. **backoff.** Doubles the wait each attempt and adds up to one second of jitter from a seeded generator.
4. **BREAKER.** Counts homestay failures in a row. At three it opens and later runs are parked at once.
5. **run.** Retries transient errors and undoes finished steps in reverse after a permanent error.

Look at B2. The ferry failed after the payment and the homestay were done. The refund ran first and the homestay was cancelled after it.

### 7.4 Try These Changes Yourself

1. Make the refund fail once with a timeout and retry it like any other step.
2. Add a half open test so B4 makes one call and closes the breaker if it works.
3. Add an overall deadline of 10 seconds of total waiting and park B1 when it is crossed.

---

## 8. Common Mistakes

Error handling is where workflows most often hurt real people.

### 8.1 Mistakes Teams Make

- Retrying every error the same way without sorting it.
- Trying again at once with no wait and no randomness.
- Retrying a booking or a payment without an idempotency key.
- Leaving finished steps in place after a later step fails permanently.
- Putting a step that cannot be undone early in the workflow.
- Dropping failed runs instead of parking them with a reason.

> **Golden Rule**
> 
> Give every step that changes the outside world a compensation step before it goes live. If you cannot write one put that step as late as possible.

---

## 9. Interview Questions

These questions check whether you can design recovery for a workflow.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the first thing to do after a step fails? | Sort the error as transient or permanent or bad output. |
| Why add jitter to backoff? | So many runs do not retry at the same moment. |
| What makes a retried booking safe? | An idempotency key that the service uses to book only once. |
| What is compensation? | A step that undoes an earlier finished step. They run in reverse order. |
| What does a circuit breaker do? | Stops calls to a failing service and tests it again later. |
| What happens to a run that cannot continue? | It is parked with its reason and resumes from the failed step. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Sort every error before deciding to retry.
- Retry transient errors with growing waits and jitter and a limit.
- Use idempotency keys so retries never repeat a booking or a payment.
- Undo finished steps in reverse order after a permanent failure.
- Use a breaker for failing services and park runs instead of losing them.

### 10.2 What Comes Next

Some workflows must run at set times or on a regular rhythm. The next lesson **Workflow Scheduling** shows how to schedule them safely.

