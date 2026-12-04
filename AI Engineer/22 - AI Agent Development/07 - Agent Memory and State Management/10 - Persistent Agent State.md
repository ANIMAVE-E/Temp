# Persistent Agent State

*AI Engineer › AI Agent Development › Agent Memory and State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-persistent-agent-state

Some agent tasks finish in seconds. Others take days or weeks because they wait for people. A permit application waits for an inspector and then for an officer's approval. A loan waits for documents. During those days servers restart and new versions are deployed. An agent that keeps its progress only inside a running process loses everything each time that happens. Persistent agent state means saving the progress of every run so it can carry on after any restart and any wait.

![An event or a restart loads the saved state. The agent runs the next step and saves a checkpoint. If it is not waiting for someone it runs the next step. If it is waiting it pauses with nothing running](../images/aad-persistent-agent-state/overview.png)

*Load the saved state and run a step and save a checkpoint. When a person is needed the run pauses with nothing running.*

**Managing Agent State** covered how to shape and change the state of a single run. This lesson is about keeping that state alive across restarts and long waits. You will learn when to save and how to resume without repeating steps that change the world. You will also see how to change the agent while old runs are still saved. At the end you will crash and restart a permit agent in Python and count the fees it charges.

---

## 1. Understanding Persistent State

These words describe how long runs survive.

- **Persistent state:** The progress of a run saved outside the process in a database.
- **Checkpoint:** One saved copy of the state after a step. The run can restart from it.
- **Resume:** Load a checkpoint and carry on from the step after it.
- **Pause:** A run that is waiting for an outside event. Nothing is running for it while it waits.
- **Idempotency key:** A fixed ID sent with an action so repeating the action has no extra effect.
- **State version:** A number saved with the state so new code knows how to read old checkpoints.

> 💡 **Think of It Like This**
> 
> Think of a file moving through a government office in Latur. Each officer who handles it writes a short noting on the file sheet. Fee received with receipt number. Site visit fixed for Tuesday. Report awaited from the inspector.
> 
> If one clerk goes on leave another picks up the file and reads the last noting. They do not start the case again. If an applicant says they already paid the clerk checks the receipt number and does not collect the fee twice.
> 
> **The file is the persistent state. Each noting is a checkpoint. Picking up from the last noting is resuming. The receipt number is an idempotency key. A file kept aside waiting for the report is a paused run.**

---

## 2. A Real Story: The Restart That Charged Twice

Building permits pass through several hands and can take weeks. Every step has to happen exactly once.

### 2.1 The Setup

The building permit office in Latur gave applicants an agent that handles each application from start to finish. It checks documents and collects the scrutiny fee and books a site inspection. Then it waits for the inspector's report and the town planner's approval and issues the permit. Each application ran as a loop inside the server and slept while it waited.

### 2.2 What Went Wrong

One Friday the team deployed a new version. Every sleeping loop vanished with the old process. About 230 applications were in the middle of waiting. The team restarted all of them from the first step. Every applicant was charged the scrutiny fee again and inspectors were booked a second time for the same plots. One applicant had been charged just before an earlier crash and was charged a third time. Refunds took three weeks.

![Comparison of two permit agents. The run in server memory lost every open run in a Friday deploy and the team restarted all 230 from the first step so fees were charged again and inspectors were sent twice. The run saved after each step loads every saved run on restart and keeps waiting runs paused and repeats a half done fee step with the same key so each application has one fee and one inspection](../images/aad-persistent-agent-state/permit-compare.png)

*Same steps on both sides. Only the saved run could survive a restart in the middle.*

### 2.3 Saving Every Step

The team moved each run's state into the database and gave every action that touches money or bookings an idempotency key.

> 💡 **Step by Step**
> 
> - When an application starts its state is saved with a step number and a state version.
> - After every step the new state is saved before the next step begins.
> - The fee step sends the key A-103-fee to the payment system.
> - When the run reaches a wait it saves the wait and stops. Nothing runs for it.
> - After a restart every saved run is loaded. Waiting runs stay paused.
> - A run that stopped inside the fee step repeats it. The payment system sees the same key and returns the first receipt.
> - When the inspector's report arrives the run is loaded and carries on from where it paused.

---

## 3. What to Save and When

A checkpoint is only useful if it is saved at the right moments with enough detail to carry on.

| Moment | What Is Saved | Why |
|---|---|---|
| Run starts | The input and step zero and the state version | So the run exists even if the first step fails |
| After each step | The step number and every result such as receipt numbers | So a restart begins at the next step |
| Before a wait | What the run is waiting for and since when | So an event can find and wake it |
| When an event arrives | The event itself | So the run knows the report came even after a crash |
| Run ends | The final result and a done flag | So nothing tries to resume it |

Save the results of outside actions as well as the step number. The receipt number from the fee step is what proves the fee was paid if anyone asks.

> **Golden Rule**
> 
> Save the state after every step that changes the outside world. Progress that is not saved will be done again.

You rarely build this layer by hand in production. Agent frameworks and workflow engines ship it for you.

- **LangGraph checkpointers:** Compile a graph with a checkpointer such as `InMemorySaver` for tests or `SqliteSaver` and `PostgresSaver` for real use. Every run is identified by a `thread_id` in its config and a checkpoint is written after each step of the graph.
- **Pauses in LangGraph:** A node calls `interrupt()` to stop and wait for a person. The run is resumed later with `Command(resume=...)` on the same `thread_id` even from a different server.
- **Durable execution engines:** Tools such as Temporal record the history of every workflow and replay it after a crash. Outside calls run as activities that are retried so they still need idempotency keys.

The ideas in this lesson are the same ones these tools use. Knowing them helps you choose what to save and spot when a framework alone is not enough.

---

## 4. Resuming Safely

A crash can happen between an action and its checkpoint. The fee is charged but the save never happens. A safe resume must handle that gap.

![On restart each saved run is loaded and checked for where it stopped. Runs that are waiting stay paused. A run that stopped mid step repeats that step with the same idempotency key. A finished run needs nothing](../images/aad-persistent-agent-state/resume.png)

*Waiting runs stay paused. A half done step repeats safely because its key is the same.*

- **Use idempotency keys:** Build the key from the run and the step such as A-103-fee. The outside system returns the first result when it sees a key again.
- **Check before acting:** If a system has no keys ask it first whether the booking already exists.
- **Mark steps that cannot repeat:** If a step has no key and no check send it to a person after a crash instead of guessing.
- **Resume from the database:** On startup load every run that is not done. Never depend on what was in memory.

**Idempotency in Tool Execution** covered how to design tools that accept keys. Persistent state is where those keys pay off.

> **Golden Rule**
> 
> Every step that charges money or books something must carry an idempotency key built from the run and the step.

---

## 5. Long Waits

A run that waits for days should not hold a process or a thread. It should be a saved record that an event can wake.

| Wait | Wakes Up On | If Nothing Comes |
|---|---|---|
| Inspector's report | Report uploaded in the inspector app | Remind the inspector after 5 days |
| Town planner approval | Approval or rejection recorded | Raise to the senior planner after 10 days |
| Missing document from the applicant | Applicant uploads the file | Remind after 3 days and close after 30 |

Each wait has a timeout because people forget. A scheduled job finds runs that have waited too long and wakes them with a timeout event. The run then follows its own rule for that situation.

---

## 6. Changing the Agent While Runs Are Saved

Saved runs outlive the code that started them. A new version may add a step or rename a field.

- **Save a version:** Every checkpoint carries the state version it was written with.
- **Upgrade old states:** A small function turns a version 1 state into version 2 when it is loaded.
- **Or finish on old rules:** Some teams let old runs finish on the old steps and start only new runs on the new ones.
- **Never guess:** A checkpoint with an unknown version goes to a person instead of being forced through.

---

## 7. Build a Checkpointed Agent in Python

This example runs three permit applications through a crash on day one and a deploy on day three. One runner keeps state in memory. The other saves to SQLite as each step ends and uses idempotency keys.

### 7.1 The Full Code

```python
import json
import sqlite3

STEPS = ["check_documents", "collect_fee", "book_inspection", "wait_inspection_report", "wait_planner_approval", "issue_permit"]
WAITS = {"wait_inspection_report": "report", "wait_planner_approval": "approval"}
APPS = ["A-101", "A-102", "A-103"]
STATE_VERSION = 2


class Payments:
    def __init__(self):
        self.charges = {}

    def charge(self, app, key):
        if key and key in self.charges:
            return self.charges[key]
        ref = f"PAY-{len(self.charges) + 1}"
        self.charges[key or ref] = ref
        return ref


class Inspections:
    def __init__(self):
        self.bookings = {}

    def book(self, app, key):
        if key and key in self.bookings:
            return self.bookings[key]
        ref = f"INS-{len(self.bookings) + 1}"
        self.bookings[key or ref] = ref
        return ref


def where(state):
    return "permit issued" if state["step"] >= len(STEPS) else STEPS[state["step"]]


def advance(state, pay, ins, use_keys, crash_on=None):
    while state["step"] < len(STEPS):
        step = STEPS[state["step"]]
        if step in WAITS and WAITS[step] not in state["events"]:
            return
        if step == "collect_fee":
            state["fee_ref"] = pay.charge(state["app"], f"{state['app']}-fee" if use_keys else None)
            if state["app"] == crash_on:
                raise RuntimeError("server crashed")
        if step == "book_inspection":
            state["inspection"] = ins.book(state["app"], f"{state['app']}-inspection" if use_keys else None)
        state["step"] += 1
        yield state


class MemoryRunner:
    def __init__(self, pay, ins, crash_on=None):
        self.runs, self.pay, self.ins, self.crash_on = {}, pay, ins, crash_on

    def start(self, app):
        self.runs[app] = {"app": app, "step": 0, "events": []}
        self.step_all(app)

    def step_all(self, app):
        for _ in advance(self.runs[app], self.pay, self.ins, False, self.crash_on):
            pass

    def status(self, app):
        run = self.runs[app]
        return f"{where(run)} with fee {run.get('fee_ref')} and inspection {run.get('inspection')}"

    def event(self, app, name):
        if app not in self.runs:
            return f"{app} {name} arrived but no run is known"
        self.runs[app]["events"].append(name)
        self.step_all(app)
        return f"{app} now at {where(self.runs[app])}"


class CheckpointRunner:
    def __init__(self, db, pay, ins, crash_on=None):
        self.db, self.pay, self.ins, self.crash_on = db, pay, ins, crash_on

    def save(self, state):
        self.db.execute("insert or replace into runs values (?, ?, ?)", (state["app"], STATE_VERSION, json.dumps(state)))
        self.db.commit()

    def load(self, app):
        row = self.db.execute("select version, state from runs where app = ?", (app,)).fetchone()
        if not row:
            return None
        if row[0] != STATE_VERSION:
            raise ValueError(f"{app} has state version {row[0]} so send it to a person")
        return json.loads(row[1])

    def start(self, app):
        state = self.load(app)
        if not state:
            state = {"app": app, "step": 0, "events": []}
            self.save(state)
        self.step_all(state)

    def step_all(self, state):
        for s in advance(state, self.pay, self.ins, True, self.crash_on):
            self.save(s)

    def status(self, app):
        state = self.load(app)
        return f"{where(state)} with fee {state.get('fee_ref')} and inspection {state.get('inspection')}"

    def event(self, app, name):
        state = self.load(app)
        state["events"].append(name)
        self.save(state)
        self.step_all(state)
        return f"{app} now at {where(state)}"


def play(name, make_runner):
    pay, ins = Payments(), Inspections()
    runner = make_runner(pay, ins, "A-103")
    print(name)
    for app in APPS:
        try:
            runner.start(app)
        except RuntimeError:
            print(f"  day 1  server crashed just after charging the fee for {app}")
    print("  day 1  A-101 and A-102 reach wait_inspection_report")
    runner = make_runner(pay, ins)
    print("  day 3  server restarts for a deploy")
    print("  day 3  the team starts all 3 applications again to be safe")
    for app in APPS:
        runner.start(app)
        print(f"  day 3  {app} at {runner.status(app)}")
    for app in ("A-101", "A-102"):
        print(f"  day 4  {runner.event(app, 'report')}")
    print(f"  day 6  {runner.event('A-101', 'approval')}")
    print(f"  fees charged {len(pay.charges)}  inspections booked {len(ins.bookings)}  for {len(APPS)} applications")
    print()


play("Run kept in server memory", lambda pay, ins, crash=None: MemoryRunner(pay, ins, crash))

db = sqlite3.connect(":memory:")
db.execute("create table runs (app text primary key, version int, state text)")
play("Run saved after every step with idempotency keys", lambda pay, ins, crash=None: CheckpointRunner(db, pay, ins, crash))

row = db.execute("select state from runs where app = 'A-101'").fetchone()[0]
print(f"Saved state of A-101: {row}")
```

### 7.2 What You Will See

Save the file as `persistent_state.py` and run `python persistent_state.py`.

```text
Run kept in server memory
  day 1  server crashed just after charging the fee for A-103
  day 1  A-101 and A-102 reach wait_inspection_report
  day 3  server restarts for a deploy
  day 3  the team starts all 3 applications again to be safe
  day 3  A-101 at wait_inspection_report with fee PAY-4 and inspection INS-3
  day 3  A-102 at wait_inspection_report with fee PAY-5 and inspection INS-4
  day 3  A-103 at wait_inspection_report with fee PAY-6 and inspection INS-5
  day 4  A-101 now at wait_planner_approval
  day 4  A-102 now at wait_planner_approval
  day 6  A-101 now at permit issued
  fees charged 6  inspections booked 5  for 3 applications

Run saved after every step with idempotency keys
  day 1  server crashed just after charging the fee for A-103
  day 1  A-101 and A-102 reach wait_inspection_report
  day 3  server restarts for a deploy
  day 3  the team starts all 3 applications again to be safe
  day 3  A-101 at wait_inspection_report with fee PAY-1 and inspection INS-1
  day 3  A-102 at wait_inspection_report with fee PAY-2 and inspection INS-2
  day 3  A-103 at wait_inspection_report with fee PAY-3 and inspection INS-3
  day 4  A-101 now at wait_planner_approval
  day 4  A-102 now at wait_planner_approval
  day 6  A-101 now at permit issued
  fees charged 3  inspections booked 3  for 3 applications

Saved state of A-101: {"app": "A-101", "step": 6, "events": ["report", "approval"], "fee_ref": "PAY-1", "inspection": "INS-1"}
```

### 7.3 How the Code Works

1. **STEPS and WAITS.** The six steps of an application. Two of them wait for an outside event.
2. **Payments and Inspections.** Each returns the first receipt or booking when it sees a key again. Without a key every call is a new charge or a new booking.
3. **advance.** Runs steps until the run must wait or finishes. It can crash right after the fee for one application.
4. **MemoryRunner.** Keeps runs in a dictionary that a restart empties. It sends no keys.
5. **CheckpointRunner.** Saves the state with its version once each step ends and loads it on start or event. A checkpoint with an unknown version raises an error instead of being guessed.
6. **play.** Runs the same days for both runners and counts fees and inspections.

### 7.4 Try These Changes Yourself

1. In `CheckpointRunner.step_all` pass `False` to `advance` instead of `True` and see A-103 charged twice.
2. Add `global STATE_VERSION` and `STATE_VERSION = 3` in `play` just before the day 3 restart and see `load` refuse the old checkpoints. Then write an upgrade function that turns a version 2 state into version 3.
3. Send the planner approval for A-102 on day six and check that only A-102 moves.

---

## 8. Common Mistakes

Persistence bugs show up as money charged twice or work that silently disappears.

### 8.1 Mistakes Teams Make

- Keeping long runs as sleeping loops inside a process.
- Saving the state only at the end of the run.
- Charging or booking with no idempotency key.
- Restarting lost runs from the first step by hand.
- Waiting forever with no timeout or reminder.
- Loading old checkpoints with new code and no version check.

> **Golden Rule**
> 
> Test every long running agent by killing it at random points. Each run must finish with every outside action done exactly once.

---

## 9. Interview Questions

These questions check whether you can build agents that survive real operations.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is persistent agent state? | The progress of a run saved outside the process so it can resume after a restart. |
| When should a checkpoint be saved? | At the start and after every step and before every wait. |
| What if a crash happens after an action but before the save? | The step repeats on resume. An idempotency key stops it from having a second effect. |
| How should an agent wait for days? | Save the wait and stop. An event or a timeout loads the run again. |
| Why save a state version? | So new code can upgrade or refuse checkpoints written by older code. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- Save a checkpoint after every step and before every wait.
- On restart load every unfinished run from the database.
- Give every money or booking step an idempotency key.
- Waits are saved records with timeouts and not sleeping loops.
- Save a state version and upgrade old checkpoints with care.

### 10.2 What Comes Next

All this memory has to fit into the model's context when it is needed. The next lesson **Context Window Management** shows how to share that limited space between instructions and memory and the task.

