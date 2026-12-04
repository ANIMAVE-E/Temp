# Designing Durable Agent Systems

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-designing-durable-agent-systems

Each lesson in this module solved one way that agent work goes wrong. Real systems face all of them at once. A service times out while an account declines and a process crashes in the middle of a step. **Designing durable agent systems** means putting the pieces together so every task finishes once or fails cleanly. Tasks live in a durable queue and their state lives in a store with an event log. Every step with a side effect carries an idempotency key and a timeout. Passing errors are retried with backoff and permanent errors trigger compensation. Failed tasks are parked as dead letters for people. On every start the system recovers work that was cut short.

![A durable queue and state store hold the work. Steps carry keys and timeouts. Retries use backoff. Failures are compensated and parked. The system recovers on every start](../images/aad-designing-durable-agent-systems/overview.png)

*Every task finishes once or fails cleanly.*

This lesson joins the ideas from this module into one design. It covers the layers and the order of steps and the checks for durability. A Python example then runs four fertiliser orders through a small durable engine with a timeout and a decline and a crash.

---

## 1. Understanding Durable Design

These words describe an agent system that survives failures.

- **Durable system:** One where work survives crashes and failures and finishes correctly.
- **Workflow engine:** The part that runs steps and records progress.
- **Exactly once effect:** Each real world action happens once even if code runs more.
- **Clean failure:** A failed task that leaves nothing half done.
- **Recovery routine:** The steps a system runs at startup to pick up cut off work.
- **Failure drill:** A test that breaks parts on purpose to check recovery.

> 💡 **Think of It Like This**
> 
> Think of a fertiliser depot in Dharmanagar that runs on a few firm habits. Every order is written in a register before work starts. Each stage is ticked with a slip number. If the truck office does not answer the clerk calls again after a short wait and then a longer one.
> 
> If payment fails the bags go back to the shelf and the order goes to the manager's tray. When the clerk returns after a power cut she reads the register and carries on.
> 
> **The register is the state store. The slip numbers are idempotency keys. The manager's tray holds the dead letters.**

---

## 2. A Real Story: Everything at Once

Dharmanagar is the headquarters of North Tripura district and a railway town on the line to Agartala. Farmers from nearby villages buy seed and fertiliser there.

### 2.1 The Setup

A fertiliser cooperative in Dharmanagar used an agent to process subsidised orders. It reserved bags and charged the subsidy account. Then it booked a truck and sent an SMS. Manager Pradip Nath wanted orders handled without the office staying late. Developer Jayasree Paul had added a few safety measures over time but never designed them as a whole.

### 2.2 What Went Wrong

In one busy week the truck service timed out often and orders stopped halfway. A declined subsidy account left bags held for an order that would never ship. A server crash right after a charge led to the account being charged again on restart.

Stock counts were short and several farmers were charged twice. Staff spent days matching the registers by hand.

![The truck service timed out. A declined account left stock held. A crash after a charge led to a second charge. Bags were short and accounts were wrong](../images/aad-designing-durable-agent-systems/fragile.png)

*Separate fixes did not make a whole design.*

### 2.3 One Durable Design

Jayasree rebuilt the agent around a small durable engine.

> 💡 **Step by Step**
> 
> - Each order became a task with saved state and an event log.
> - Each step had an idempotency key made from the order and step.
> - A step that timed out was tried up to three times with backoff and jitter.
> - A permanent error undid finished steps in reverse order.
> - Failed orders were parked for the manager with the reason.
> - On startup the engine resumed every running task.

---

## 3. The Layers

Each layer handles a different kind of trouble.

![A durable agent rests on state and an event log and idempotency keys and retries and breakers and compensation and dead letters](../images/aad-designing-durable-agent-systems/layers.png)

*Several layers working together.*

| Trouble | Layer That Handles It |
|---|---|
| Process crash | State store and event log and recovery |
| Repeated calls | Idempotency keys and duplicate checks |
| Short outages | Timeouts and retries with backoff |
| Long outages | Circuit breakers and graceful degradation |
| Failures mid task | Compensation or per item results |
| Jobs that never work | Dead letter queue and people |

> **Golden Rule**
> 
> Design durability as one system and not as separate patches. A retry without a key or a resume without a check creates the very damage it was meant to stop.

In production you rarely write this engine from scratch. Durable execution engines such as Temporal and AWS Step Functions and LangGraph with a persistent checkpointer save state after each step and retry failed steps and resume after a crash. They do not know your business rules. You still choose the idempotency keys and write the compensations and decide which errors are permanent.

---

## 4. Order of a Durable Step

Inside each step the order of actions matters.

- **Load state:** Skip the step if it is already done.
- **Make the key:** From the task and step so it is the same on every attempt.
- **Call with a timeout:** Never wait forever.
- **Handle the error kind:** Retry passing errors and compensate permanent ones.
- **Record the result:** Write it before moving to the next step.

---

## 5. Checking Durability

A design is only durable if it survives real failures.

- **Kill the process:** At every step and check nothing repeats or goes missing.
- **Break each service:** Make it slow and then down and then back.
- **Send duplicates:** Deliver the same trigger twice.
- **Compare the books:** Stock and charges and messages must match the tasks.
- **Watch dead letters:** Every parked task must reach a person.

---

## 6. A Durable Engine in Python

This example runs four fertiliser orders through four steps. These are reserve stock and charge subsidy and book truck and send SMS. Order O2 meets two truck timeouts and is retried with backoff and jitter. Order O3 has a declined account so reserved stock is released and the order is parked. The process crashes right after charging O4 but before that step is recorded as done. A new engine is then created with empty memory and recovers O4 from the store.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The store object stands in for a database and the seed is fixed.

```python
import random


class Crash(Exception):
    pass


class Transient(Exception):
    pass


class Permanent(Exception):
    pass


class Store:
    def __init__(self):
        self.tasks = {}
        self.log = []
        self.dead_letters = []


class Outside:
    def __init__(self):
        self.stock = 100
        self.reserved = {}
        self.charges = {}
        self.trucks = {}
        self.sms = []
        self.truck_failures = {"O2": 2}
        self.declined = {"O3"}

    def reserve(self, order, key):
        if key not in self.reserved:
            self.reserved[key] = 10
            self.stock -= 10

    def release(self, order, key):
        self.stock += self.reserved.pop(key, 0)

    def charge(self, order, key):
        if order in self.declined:
            raise Permanent("subsidy account declined")
        self.charges.setdefault(key, 4800)

    def refund(self, order, key):
        self.charges.pop(key, None)

    def book_truck(self, order, key):
        if self.truck_failures.get(order, 0) > 0:
            self.truck_failures[order] -= 1
            raise Transient("truck service timeout")
        self.trucks.setdefault(key, f"TRK-{order}")

    def cancel_truck(self, order, key):
        self.trucks.pop(key, None)

    def send_sms(self, order, key):
        if key not in [k for k, _ in self.sms]:
            self.sms.append((key, f"{order} on its way"))


class Engine:
    def __init__(self, store, outside, seed=3):
        self.s = store
        self.o = outside
        self.rng = random.Random(seed)
        self.steps = [
            ("reserve stock", outside.reserve, outside.release),
            ("charge subsidy", outside.charge, outside.refund),
            ("book truck", outside.book_truck, outside.cancel_truck),
            ("send SMS", outside.send_sms, None),
        ]

    def note(self, order, text):
        self.s.log.append(f"{order} {text}")

    def run(self, order, crash_after=None):
        task = self.s.tasks.setdefault(order, {"done": [], "status": "running"})
        if task["status"] != "running":
            return
        for name, act, undo in self.steps:
            if name in task["done"]:
                continue
            key = f"{order}:{name}"
            for attempt in range(1, 4):
                try:
                    act(order, key)
                    break
                except Transient as err:
                    wait = self.rng.randint(1, 2 ** attempt)
                    self.note(order, f"{name} try {attempt} failed  {err}  wait {wait} s")
                    if attempt == 3:
                        return self.fail(order, task, f"{name} kept failing")
                except Permanent as err:
                    return self.fail(order, task, f"{name}  {err}")
            if crash_after == name:
                raise Crash(f"process crashed after {name} on {order}")
            task["done"].append(name)
        task["status"] = "done"
        self.note(order, "finished")

    def fail(self, order, task, reason):
        for name, _, undo in reversed(self.steps):
            if name in task["done"] and undo:
                undo(order, f"{order}:{name}")
                self.note(order, f"compensated {name}")
        task["status"] = "failed"
        self.s.dead_letters.append((order, reason))
        self.note(order, f"sent to dead letters  {reason}")

    def recover(self):
        for order, task in self.s.tasks.items():
            if task["status"] == "running":
                self.note(order, f"recovered with steps done {task['done']}")
                self.run(order)


def main():
    store, outside = Store(), Outside()
    engine = Engine(store, outside)
    for order in ("O1", "O2", "O3"):
        engine.run(order)
    try:
        engine.run("O4", crash_after="charge subsidy")
    except Crash as err:
        store.log.append(f"O4 {err}")
    engine = Engine(store, outside)
    engine.recover()
    for line in store.log:
        print(line)
    print()
    print(f"stock left {outside.stock}  charges {len(outside.charges)}  trucks {len(outside.trucks)}  SMS {len(outside.sms)}")
    statuses = "  ".join(o + " " + t["status"] for o, t in store.tasks.items())
    print(f"tasks {statuses}")
    print(f"dead letters {store.dead_letters}")


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as durable_engine.py and run `python durable_engine.py`.

```text
O1 finished
O2 book truck try 1 failed  truck service timeout  wait 1 s
O2 book truck try 2 failed  truck service timeout  wait 2 s
O2 finished
O3 compensated reserve stock
O3 sent to dead letters  charge subsidy  subsidy account declined
O4 process crashed after charge subsidy on O4
O4 recovered with steps done ['reserve stock']
O4 finished

stock left 70  charges 3  trucks 3  SMS 3
tasks O1 done  O2 done  O3 failed  O4 done
dead letters [('O3', 'charge subsidy  subsidy account declined')]
```

### 6.3 How the Code Works

1. **Store.** Holds task state and the event log and dead letters and survives the crash.
2. **Outside.** Stock and charges and trucks and SMS that remember each key so a repeated call with the same key does nothing.
3. **Engine.run.** Skips done steps and retries passing errors and records each finished step.
4. **Engine.fail.** Undoes completed steps newest first and parks the order.
5. **Engine.recover.** Resumes every task still marked running after a restart.

Look at the log. O2 waited 1 and then 2 seconds before its truck was booked. O3 had its stock released and went to dead letters with the reason. After the crash the new engine saw only reserve stock as done for O4. It ran the charge step again with the same key O4:charge subsidy so the account was not charged a second time. The final count shows 70 bags left with three charges and three trucks and three messages. That matches the three finished orders.

### 6.4 Try These Changes Yourself

1. Crash O4 after booking the truck and check the totals.
2. Give O2 four truck failures and see it reach dead letters.
3. Remove the keys in Outside and watch the charge repeat after recovery.

---

## 7. Common Mistakes

These mistakes undermine durable designs.

### 7.1 Mistakes Teams Make

- Adding safety patches one at a time with no overall design.
- Retries without idempotency keys.
- Resuming without checking outside systems.
- Compensation that is never tested.
- Dead letters nobody reads.
- No failure drills before launch.

> **Golden Rule**
> 
> Run failure drills before real users arrive. Killing the process at every step is the only way to know recovery truly works.

---

## 8. Interview Questions

These questions check whether you can design durable agent systems.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What makes an agent system durable? | Each task ends exactly once with nothing left half done. |
| What does every side effect step need? | An idempotency key and a timeout. |
| How are permanent errors handled? | Compensate finished steps and park the task. |
| What happens on startup? | Recover tasks that were running. |
| Why design as a whole? | Patches can conflict and cause new damage. |
| How do you prove durability? | Failure drills that kill and break parts on purpose. |

---

## 9. Quick Revision

Here is the lesson and the module in brief.

### 9.1 Points to Remember From This Lesson

- Keep tasks and state in durable storage.
- Give every side effect a key and a timeout.
- Retry passing errors and compensate permanent ones.
- Park failures for people.
- Recover on every start and test it with drills.

### 9.2 Agent Reliability and Durable Execution on One Page

| Lesson | Key Idea |
|---|---|
| Stateless vs Stateful Execution | Save progress when repeats would cause harm |
| Agent Execution State | Clear status and step history and waiting reason |
| Checkpointing | Pick an interval and write safely with a rename |
| Resuming Interrupted Tasks | Find orphans and check outside before redoing |
| Long-Running Agent Jobs | Short bursts with stored timers and deadlines |
| Background Task Execution | Return a job id and work away from the request |
| Job Queues | Claim then acknowledge with priorities |
| Retries and Exponential Backoff | Retry passing errors with growing waits and jitter |
| Timeouts and Cancellation | Limit every wait and clean up on stop |
| Idempotent Tool Execution | One key per action reused on every attempt |
| Duplicate Execution Prevention | Event ids and fencing tokens and unique keys |
| Circuit Breakers | Fail fast on a broken service and test with one call |
| Dead-Letter Queues | Park jobs that cannot run and fix them later |
| Partial Failure Handling | Results per item and retry only failures |
| Compensation and Rollback | Undo finished steps in reverse order |
| Graceful Degradation | Step down to cached data and simpler answers |
| Recovery After Process Crashes | Replay the log and quarantine crash loops |
| Designing Durable Agent Systems | All the layers joined in one engine |

### 9.3 What Comes Next

Next comes **Agent Observability and AgentOps**. It starts with **Introduction to AgentOps** where teams learn to watch and run agents in production.

