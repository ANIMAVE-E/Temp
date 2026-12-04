# Error Recovery

*AI Engineer › Orchestration Frameworks › Reliability & Observability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/error-recovery

The previous lesson covered the fallback pattern. It switches to another way of finishing a task when the first way fails. This lesson covers error recovery. It deals with a different worry: a failure in the middle of a multi step job can leave the system itself half changed. Error recovery puts the system back into a known good state so the next run starts clean.

![An agent left in a broken or inconsistent state after a failure restored to a known working state by error recovery resulting in the agent resuming normal operation without lasting damage](../images/error-recovery/1785918506444-678947206.png)

*This is exactly what error recovery does: restoring a system left broken or inconsistent by a failure back to a known working state.*

---

## 1. Introduction

### 1.1 What is it?

Error recovery is the set of techniques that bring a system back to a known good state after a failure has left it broken or inconsistent. For an agent this usually means undoing the side effects of tool calls that already succeeded or resuming the job from the last safe point instead of from zero.

### 1.2 Why does it exist?

An agent does not only produce text. It calls tools that book tickets and charge cards and write rows into databases. If step three of five fails then steps one and two have already changed the outside world. Returning an error message to the user does not undo those changes. Without recovery the system keeps a hotel booking that nobody will pay for or a stock count that is wrong.

### 1.3 Why should you learn it?

Retries and fallbacks from the earlier lessons in this module try to finish the task. Error recovery answers the next question: what if the task cannot be finished? Every production agent that touches real systems needs a clear answer to that question. Interviewers for agent and backend roles also ask about sagas and compensation often.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a Diwali sweet order at a halwai shop. The shop packs the box and reserves a delivery slot. Then the customer's UPI payment fails. A careful shopkeeper unpacks the box back onto the shelf and frees the delivery slot. A careless one leaves the packed box sitting in the corner and the slot blocked. Error recovery is the careful shopkeeper.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A travel startup built an agent that booked a flight and then a hotel and then charged the card. When the card was declined the agent told the user the booking failed. But the flight and hotel holds stayed live in the supplier systems. The team had to cancel dozens of holds by hand every week. Adding compensation steps that cancel each hold in reverse order removed that manual work.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The fallback pattern from the previous lesson looks for another route to success. Error recovery cleans up the mess when no route succeeds. You need both. A fallback that also fails still leaves partial work behind and only recovery logic removes it.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Inconsistent state | A system left partly changed by an operation that did not finish |
| Rollback | Undoing uncommitted changes inside one database transaction so nothing is saved |
| Compensation | A new action that reverses an earlier committed action such as cancel booking or refund payment |
| Saga | A sequence of steps where each step has a matching compensation that runs in reverse order on failure |
| Checkpoint | Saved progress after a step so a crashed job can resume from there |
| Idempotent action | An action that gives the same result if it runs twice which makes retries and resumes safe |

### 3.2 Fundamental principles

There are two kinds of undo. Inside a single database a transaction gives you a true rollback. The database simply never commits the partial changes. Across many services and external APIs there is no shared transaction. An agent cannot roll back an email or a flight booking. It can only send a new action that cancels the old one. That is compensation. Most agent workflows need compensation because their tools live in different systems.

![Fallback pattern covered previously finding a different way to complete the task compared with error recovery restoring the system itself to a working state after damage](../images/error-recovery/1785918509459-625779612.png)

*This comparison shows exactly what error recovery addresses: fixing the system's own state not just finding another way to finish the task.*

### 3.3 Important components

- Failure detection that notices an exception or a timeout or a bad tool result and stops the forward flow.
- A record of completed steps so the system knows exactly what must be undone or skipped.
- Recovery actions: rollback for one database and compensation for external side effects.
- Checkpoints so long jobs resume from the last safe step instead of starting over.
- An escalation path that alerts a human when an undo action itself fails.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The agent runs a step and records that it completed.
> - A later step fails with an error or a timeout.
> - The agent stops moving forward and reads its list of completed steps.
> - It runs the compensation for each completed step in reverse order.
> - If every undo succeeds the system is back to its starting state. If an undo fails the job is marked for a human.

### 4.2 Internal processing

Order matters during recovery. Later steps often depend on earlier ones. A payment refers to a booking and a booking refers to a customer record. So compensations run in reverse order: the last completed step is undone first. Each compensation must be safe to run twice because the recovery process itself can crash and restart.

![Failure leaving the system in a broken or inconsistent state system detecting the inconsistency needs correction recovery steps restoring the system to a known working state normal operation resuming without lasting damage](../images/error-recovery/1785918511224-972117300.png)

*This flow is exactly the practical process behind cleanly recovering a system after a failure.*

### 4.3 Data flow

Three techniques cover most cases. Rollback uses a database transaction so partial writes are never committed. Compensation sends reversing actions for side effects that already left the system. Checkpointing saves progress after each step so a crashed job resumes from the last saved point. Real systems often combine them: each step writes inside a transaction and the workflow as a whole uses compensation and checkpoints.

![Common error recovery techniques including rollback reverting to the last known good state checkpointing saving progress to recover from partway and cleanup undoing partial changes left by a failed operation](../images/error-recovery/1785918513058-53698460.png)

*Recognizing these techniques together is exactly what a developer needs to implement reliable error recovery.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In production an agent workflow runs inside a workflow engine or a graph runner. Every step writes its result to durable storage before the next step starts. When a step fails the engine reads the stored history and runs compensations in reverse. If the worker process dies the engine starts a new worker that loads the last checkpoint and carries on. Failed compensations go to an alert queue for a human to finish.

![A system needing to recover cleanly after a failure mid-operation failure detected and the resulting inconsistency identified recovery steps applied like rollback or cleanup system restored to a known working state for normal operation to resume](../images/error-recovery/1785918514783-270669900.png)

*This end-to-end view is exactly how error recovery fits into a real system needing to recover cleanly after a mid-operation failure.*

### 5.2 Component interaction

- The next lesson covers human approval which asks a person to confirm a sensitive action before it runs.
- This builds on the retry pattern and the fallback pattern from earlier in this module. Retries handle short glitches and fallbacks find another route. Recovery cleans up when both fail.
- It connects to the state machine workflow lesson in the Workflow Patterns module. A clear set of states makes it easy to know what was done and what must be undone.

### 5.3 Scalability considerations

Checkpoint cost grows with state size and step count. Save only what a resume needs such as step outputs and IDs of created records. For long jobs with hundreds of steps keep checkpoints in a fast store like Postgres or Redis and clean up old ones once a job finishes.

### 5.4 Where it fits in production

Use error recovery for any multi step operation with side effects outside your own process: payments and bookings and emails and database writes across services. Pure read only agents that only search and summarise rarely need compensation. A retry or a fresh run is enough for them.

---

## 6. Examples

### 6.1 Beginner example

A single database order that touches two rows. The CHECK constraint fails on the second update and the whole transaction rolls back so the first update is not saved either.

```python
import sqlite3

conn = sqlite3.connect(":memory:")
conn.execute("CREATE TABLE stock (item TEXT PRIMARY KEY, qty INTEGER CHECK (qty >= 0))")
conn.execute("INSERT INTO stock VALUES ('kurta', 5), ('saree', 2)")
conn.commit()


def place_order(lines):
    try:
        with conn:
            for item, qty in lines:
                conn.execute("UPDATE stock SET qty = qty - ? WHERE item = ?", (qty, item))
        return "committed"
    except sqlite3.IntegrityError as error:
        return f"rolled back ({error})"


def stock():
    return dict(conn.execute("SELECT item, qty FROM stock ORDER BY item"))


print("Order 1:", place_order([("kurta", 2), ("saree", 3)]))
print("Stock:", stock())
print("Order 2:", place_order([("kurta", 2), ("saree", 1)]))
print("Stock:", stock())
```

Running the file prints this output.

```text
Order 1: rolled back (CHECK constraint failed: qty >= 0)
Stock: {'kurta': 5, 'saree': 2}
Order 2: committed
Stock: {'kurta': 3, 'saree': 1}
```

### 6.2 Intermediate example

A long ticket processing job saves a JSON checkpoint after every step. The first run crashes during the third step. The second run loads the checkpoint and resumes from that step without repeating the first two.

```python
import json
import tempfile
from pathlib import Path

STEPS = ["fetch_tickets", "classify", "draft_replies", "send_summary"]


def run_job(checkpoint_file, crash_at=None):
    state = {"done": [], "data": {}}
    if checkpoint_file.exists():
        state = json.loads(checkpoint_file.read_text())
        print("Resuming after:", state["done"][-1])
    for step in STEPS:
        if step in state["done"]:
            continue
        if step == crash_at:
            raise RuntimeError(f"process killed during {step}")
        state["data"][step] = f"{step} output"
        state["done"].append(step)
        checkpoint_file.write_text(json.dumps(state))
        print("Finished", step)
    checkpoint_file.unlink()
    return state["done"]


with tempfile.TemporaryDirectory() as folder:
    checkpoint = Path(folder) / "job-42.json"
    try:
        run_job(checkpoint, crash_at="draft_replies")
    except RuntimeError as error:
        print("Crash:", error)
    print("Second run finished:", run_job(checkpoint))
```

Running the file prints this output.

```text
Finished fetch_tickets
Finished classify
Crash: process killed during draft_replies
Resuming after: classify
Finished draft_replies
Finished send_summary
Second run finished: ['fetch_tickets', 'classify', 'draft_replies', 'send_summary']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The AWS Prescriptive Guidance and the Microsoft Azure Architecture Center both describe the saga pattern for workflows like travel booking. A trip workflow reserves a flight and a hotel and then charges the card. If the payment step fails the workflow cancels the hotel and then the flight. The customer never sees a half booked trip.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below implements a small saga for a trip booking agent. Each step has an action and a compensation. When the card is declined the completed steps are undone in reverse order. If an undo itself fails the result is marked needs_human instead of pretending all is well.

```python
from dataclasses import dataclass
from typing import Callable


@dataclass
class Step:
    name: str
    action: Callable[[dict], None]
    compensate: Callable[[dict], None]


def run_saga(steps, ctx):
    completed = []
    for step in steps:
        try:
            step.action(ctx)
            completed.append(step)
            print(f"done        {step.name}")
        except Exception as error:
            print(f"failed      {step.name}: {error}")
            stuck = []
            for done in reversed(completed):
                try:
                    done.compensate(ctx)
                    print(f"compensated {done.name}")
                except Exception as undo_error:
                    stuck.append(done.name)
                    print(f"UNDO FAILED {done.name}: {undo_error}")
            status = "needs_human" if stuck else "rolled_back"
            return {"status": status, "failed_step": step.name, "stuck": stuck}
    return {"status": "completed", "failed_step": None, "stuck": []}


def reserve_flight(ctx):
    ctx["bookings"]["flight"] = "6E-2134 DEL-BLR"


def cancel_flight(ctx):
    ctx["bookings"].pop("flight", None)


def reserve_hotel(ctx):
    ctx["bookings"]["hotel"] = "2 nights Indiranagar"


def cancel_hotel(ctx):
    ctx["bookings"].pop("hotel", None)


def charge_card(ctx):
    if ctx["amount"] > ctx["card_limit"]:
        raise ValueError("card declined")
    ctx["bookings"]["payment"] = ctx["amount"]


def refund_card(ctx):
    ctx["bookings"].pop("payment", None)


trip = [
    Step("reserve_flight", reserve_flight, cancel_flight),
    Step("reserve_hotel", reserve_hotel, cancel_hotel),
    Step("charge_card", charge_card, refund_card),
]

ctx = {"bookings": {}, "amount": 18500, "card_limit": 15000}
print(run_saga(trip, ctx))
print("Bookings left behind:", ctx["bookings"])

ctx = {"bookings": {}, "amount": 12000, "card_limit": 15000}
print(run_saga(trip, ctx))
print("Bookings:", ctx["bookings"])
```

Running the file prints this output.

```text
done        reserve_flight
done        reserve_hotel
failed      charge_card: card declined
compensated reserve_hotel
compensated reserve_flight
{'status': 'rolled_back', 'failed_step': 'charge_card', 'stuck': []}
Bookings left behind: {}
done        reserve_flight
done        reserve_hotel
done        charge_card
{'status': 'completed', 'failed_step': None, 'stuck': []}
Bookings: {'flight': '6E-2134 DEL-BLR', 'hotel': '2 nights Indiranagar', 'payment': 12000}
```

### 7.2 Code explanation

- Step pairs each forward action with the action that reverses it.
- run_saga keeps a list of completed steps. On failure it walks that list backwards and calls each compensation.
- A failed compensation is caught and recorded in stuck. The status becomes needs_human so an operator can finish the cleanup.
- The first trip costs 18500 rupees against a 15000 limit so the payment fails and both holds are cancelled. The second trip fits the limit and completes.

### 7.3 Best coding practices

- Write the compensation at the same time as the action. A step without an undo is a step you cannot recover from.
- Make every action and compensation idempotent. Use an idempotency key or check before acting so a repeat run does no harm.
- Persist the list of completed steps outside memory in real systems so recovery still works after a crash.
- Test the failure path on purpose by injecting errors at every step.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Database transactions in sqlite3 and SQLAlchemy and every major database for true rollback inside one store.
- LangGraph checkpointers such as InMemorySaver and the SQLite and Postgres savers which store graph state after each step so a run can resume.
- Temporal and AWS Step Functions which run long workflows durably and support retries and catch handlers for compensation.

### 8.2 Frameworks

LangGraph from the Frameworks and Tools module of the Prompting and APIs category saves a checkpoint after each step of a graph when you compile it with a checkpointer. If a node fails you can fix the cause and invoke the graph again with the same thread_id. It resumes from the last saved checkpoint instead of starting over.

### 8.3 Tools

Workflow engines like Temporal show the full event history of each run. Database consoles and structured logs let you compare the state after recovery with the state before the job started. LangSmith shows each step of a LangGraph run.

### 8.4 When to use each

Use a database transaction when every change lives in one database. Use compensation when steps touch external APIs. Use checkpoints for long jobs where repeating finished steps would waste time or money. Reach for a workflow engine when you need all three at scale.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Users never see half finished results such as a booked flight with no hotel.
- Checkpoints save time and token cost because finished steps are not repeated after a crash.
- A clear recovery path makes it safe to let agents perform actions with real side effects.

### 9.2 Drawbacks

- Every action needs a matching compensation which adds code and testing work.
- Some actions cannot be undone at all such as a sent email or an SMS. They need a correction message or human approval before they run.
- Compensation code can fail too and must have its own alerting.

### 9.3 Trade-offs

Error recovery costs extra design and code for each step. In return a failure stays a clean failure instead of becoming a data clean up job. For read only agents the trade is rarely worth it. For agents that move money or book resources it is essential.

### 9.4 Common mistakes

- Using try and except to log the error and move on while the side effects of earlier steps stay in place.
- Compensating in the wrong order such as cancelling a booking before refunding the payment that refers to it.
- Writing compensations that are not idempotent so a retried recovery refunds a customer twice.
- Never testing the recovery path until a real outage.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice in payment and booking systems is the saga pattern with idempotent steps. Each external call carries an idempotency key. Stripe for example accepts an Idempotency-Key header so a retried request does not create a second charge. Progress is saved in durable storage and recovery runs are logged and alerted.

### 10.2 Optimization techniques

Checkpoint after expensive steps such as long LLM calls or large tool calls. Skip checkpoints after cheap steps. Group several small database writes into one transaction so there is less to undo.

### 10.3 Performance recommendations

Measure how long recovery takes and how often it succeeds fully. Run chaos tests that kill the worker at random steps and confirm the system always ends in either the completed state or the clean starting state.

---

## 11. Real Company Usage

### 11.1 Stripe

Stripe documents idempotent requests in its public API reference. A client sends an Idempotency-Key header and Stripe returns the same result for a repeated request instead of charging twice. This is what makes retrying and recovering a payment step safe.

### 11.2 Amazon Web Services

AWS Step Functions lets a workflow declare Retry and Catch rules for each state. The AWS Prescriptive Guidance describes using Catch to run compensating steps in a saga for travel style bookings.

### 11.3 Microsoft

The Azure Architecture Center publishes the Compensating Transaction pattern. It explains how to undo work done by a series of steps when one step fails in a system without a single shared transaction.

### 11.4 Uber and Temporal

Uber built and open sourced Cadence a durable workflow engine that records each step so workflows survive crashes. Temporal was later created by engineers from that project and is widely used for long running workflows with retries and compensation.

### 11.5 Netflix

Netflix open sourced Conductor a workflow orchestration engine. Conductor lets a workflow define a failure workflow that runs when the main workflow fails so cleanup logic has a clear home.

### 11.6 LangChain

LangGraph from LangChain persists graph state through checkpointers. The documentation describes resuming a failed run from its last successful step which is checkpoint based recovery for agent graphs.

### 11.7 Production architecture

A typical production setup runs the agent inside a durable workflow or a checkpointed graph. Each tool call has an idempotency key and a compensation. Progress is stored after every step. A failure triggers compensations in reverse order. Any failed undo raises an alert for a human.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small trip booking agent that reserves a flight and a hotel and then charges a card. Make it recover cleanly when any one of the three steps fails.

### 12.2 Step-by-step implementation

1. Write each step as a function plus a compensation function.
2. Run the steps with a saga runner that records completed steps.
3. Inject a failure into each step in turn and check that no bookings are left behind.
4. Add a JSON checkpoint file so a killed process resumes from the last finished step.
5. Make one compensation fail on purpose and check that the job is marked needs_human.

### 12.3 Production-ready approach

Move the step history and checkpoints into a database. Add idempotency keys to every external call. Run the workflow in an engine such as Temporal or a LangGraph graph with a Postgres checkpointer. Alert on every run that ends in needs_human.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a compensation that assumes the forward step succeeded fully. For example cancel_booking crashes because the booking ID was never saved when the forward call timed out. Compensations must handle missing or partial records.

### 13.2 Debugging techniques

Replay the run from its step history. Compare the state before the job and after recovery field by field. Workflow engines and LangGraph checkpoints let you inspect the exact state at each step which shows where the undo went wrong.

### 13.3 Monitoring

Track how often recovery runs and how often it ends in needs_human. A rising recovery rate points to a failing upstream tool. Any needs_human count above zero deserves an alert.

### 13.4 Logging

Log each step start and finish and each compensation with the run ID and the idempotency key. These logs are your audit trail when finance or support asks what happened to an order.

### 13.5 Security

Compensation actions such as refunds and deletions are powerful. Run them with the same permission checks as the forward actions and never let model output alone decide to trigger a refund outside the saga.

### 13.6 Cost optimization

Checkpoints avoid paying again for expensive LLM and tool calls after a crash. A job that fails at step nine of ten resumes at step nine instead of paying for all ten steps again.

---

## 14. Summary

### 14.1 Key takeaways

- Error recovery brings a system back to a known good state after a failure.
- Use rollback inside one database and compensation for side effects in external systems.
- Run compensations in reverse order and make every action idempotent.
- Checkpoints let long jobs resume instead of starting over.

### 14.2 Important points to remember

- Every forward step needs a matching undo.
- Test failure at every step on purpose.
- Escalate to a human when an undo fails.
- The next lesson covers human approval which asks a person to confirm a sensitive action before it runs.

### 14.3 Quick revision

Error recovery restores a known good state after a failure. Rollback handles one database. The saga pattern runs compensations in reverse order for external side effects. Checkpoints let crashed jobs resume. The next lesson covers human approval which asks a person to confirm a sensitive action before it runs.

