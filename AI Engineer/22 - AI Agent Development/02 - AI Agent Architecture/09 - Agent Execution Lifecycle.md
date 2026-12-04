# Agent Execution Lifecycle

*AI Engineer › AI Agent Development › AI Agent Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-execution-lifecycle

A chat reply takes a few seconds. Many agent tasks take much longer. Some wait hours for a document or days for an approval. Servers restart and users change their minds. To handle all of this every agent task needs a clear life story with defined stages. That life story is called the execution lifecycle.

![Lifecycle states where a run is created and then running and may wait and return to running and finally ends as completed or failed or timed out or cancelled](../images/aad-agent-execution-lifecycle/overview.png)

*The lifecycle of one agent run. It starts as created and ends in exactly one final state.*

In this lesson you will follow one task through every stage and learn how to make it survive restarts and long waits.

---

## 1. Understanding the Lifecycle

Every time an agent starts a task it creates a run. The lifecycle describes what can happen to that run from its first moment to its last.

### 1.1 What Is an Execution Lifecycle?

An execution lifecycle is the set of stages a run moves through and the rules for moving between them. Each run has an ID and a status. The status tells everyone where the run is right now.

### 1.2 Why Agents Need One

Without a lifecycle a task that waits for a document simply disappears when the server restarts. Nobody can tell whether it is still working or stuck or finished. A clear lifecycle makes every run visible and recoverable.

> 💡 **Think of It Like This**
> 
> Think about tracking a parcel you ordered online. The status says booked and then picked up and then in transit. Sometimes it says held at the hub because the address needs checking. Then it moves on to out for delivery and finally delivered. Sometimes it ends as returned to sender instead.
> 
> The parcel never just vanishes. At any moment you can see where it is. Even if the hub closes for the night the parcel picks up from where it stopped the next morning.
> 
> **Parcel statuses are a lifecycle. An agent run needs the same kind of statuses and the same ability to continue after a stop.**

### 1.3 What You Will Learn in This Lesson

- The stages of an agent run from created to a final state
- Which moves between stages are allowed
- How checkpoints let a run survive restarts
- How deadlines and cancellation keep runs under control
- How to build a small lifecycle in Python

---

## 2. A Real Story: The Visa File That Took Three Days

Document checks are a good example of a long running agent task. They often depend on people who upload things later.

### 2.1 The Task

A travel agency in Delhi helps customers apply for tourist visas. Neha uploads her passport and photo on Monday. The agent must check three documents before the file is ready. Her bank statement is still missing. She says she will upload it in a couple of days.

### 2.2 Three Days in the Life of One Run

![Visa file agent checking passport and photo on day 1 and waiting for the bank statement and surviving a server restart on day 2 and resuming on day 3 to complete the file](../images/aad-agent-execution-lifecycle/visa-run.png)

*One run across three days. It waited and survived a restart and finished without repeating work.*

> 💡 **Step by Step**
> 
> - On day 1 the run is created and starts running. The passport and photo are checked and found valid.
> - The bank statement is missing so the run moves to waiting. The agent saves a checkpoint with what it has checked so far.
> - On day 2 the server restarts for maintenance. Everything in memory is lost but the checkpoint is safe in the database.
> - On day 3 Neha uploads her bank statement. The agent loads the checkpoint and the run moves back to running.
> - It skips the passport and photo because the checkpoint shows they are done. It checks only the bank statement.
> - All three documents are valid so the run moves to completed.

---

## 3. The Lifecycle Stages

Most agent runs use the same small set of stages. Naming them clearly is half the work.

### 3.1 All the Stages

| Status | Meaning | Visa Example |
|---|---|---|
| Created | The run exists but has not started | File opened for Neha |
| Running | The agent is working on it right now | Checking the passport |
| Waiting | Paused until something outside happens | Waiting for the bank statement |
| Completed | Finished successfully | All documents valid |
| Failed | Stopped because of an error it cannot fix | Passport scan unreadable after retries |
| Cancelled | Stopped on purpose by a person | Neha drops her travel plan |
| Timed out | Waited longer than allowed | No bank statement after 10 days |

### 3.2 Waiting Is Normal

Waiting is not an error. Many real tasks spend most of their life waiting for a person or another system. A good lifecycle treats waiting as a normal stage. A waiting run should cost almost nothing because it is only a saved record in a database. It holds no server process and makes no model calls until something wakes it up.

### 3.3 Final States

Completed and failed and cancelled and timed out are final states. Once a run reaches one of them it never moves again. If the customer wants to try again a new run is created.

---

## 4. Allowed Transitions

A lifecycle is not just a list of stages. It also says which moves between them are allowed.

### 4.1 Not Every Move Is Allowed

| From | Can Move To |
|---|---|
| Created | Running or cancelled |
| Running | Waiting or completed or failed or cancelled |
| Waiting | Running or cancelled or timed out |
| Any final state | Nothing |

### 4.2 Enforce the Rules in Code

Check every status change against the allowed moves. If some bug tries to move a completed run back to running the code should refuse. This prevents a finished visa file from being processed twice and sent to the embassy again.

---

## 5. Checkpoints and Resuming

Checkpoints are what let a run survive restarts and long waits. They are the most important part of the lifecycle.

### 5.1 Save After Every Step

![After finishing a step the run saves a checkpoint to the database and when the server restarts it loads the checkpoint and continues from the next step](../images/aad-agent-execution-lifecycle/checkpoint.png)

*A checkpoint after every step means a restart costs nothing. The run continues from where it stopped.*

A checkpoint is a saved copy of the run's state. Save one after every important step and every status change. Keep it in a database and not in memory. Memory is lost on restart but the database is not.

### 5.2 Resume From the Checkpoint

When the run wakes up it loads the latest checkpoint and continues from there. It does not start over. The visa agent continued at the bank statement because the checkpoint said the passport and photo were done.

### 5.3 Skip Work Already Done

Resuming safely means each step must know whether it already ran. Checking the passport twice is harmless. Sending a payment twice is not. Steps with side effects must therefore be **idempotent**. An idempotent step gives the same result whether it runs once or twice. A common way to get this is to send a unique request ID with each payment so the payment service ignores a repeat. **Agent Reliability and Durable Execution** covers this in depth.

> **Golden Rule**
> 
> Save a checkpoint to a database after every step. A run that lives only in memory will be lost the first time the server restarts.

---

## 6. Deadlines and Cancellation

Runs that wait forever and runs nobody can stop both cause trouble. Two simple controls fix both problems.

### 6.1 Every Run Needs a Deadline

![A waiting run is checked against its deadline and keeps waiting if not past it and otherwise is marked timed out and the user is told and resources are cleaned up](../images/aad-agent-execution-lifecycle/deadline.png)

*A deadline turns a forgotten run into a clear timed out state with a message to the user.*

Give every waiting run a deadline. If the bank statement does not arrive within 10 days the run moves to timed out and Neha gets a message. Without a deadline forgotten runs pile up and nobody knows which ones still matter.

### 6.2 Let People Cancel

A customer may change plans. Give users and staff a clear way to cancel a run. Cancellation should stop all further steps at once and record who cancelled and when.

### 6.3 Clean Up at the End

When a run reaches a final state release anything it was holding. Temporary files and locks and open sessions should be closed. Leaving them behind slowly fills up the system.

---

## 7. Build a Lifecycle in Python

Here is the visa run with a status and allowed transitions and a checkpoint store. The program simulates a server restart by deleting the run from memory and loading it again from the store.

### 7.1 The Full Code

```python
import json

STORE = {}
ALLOWED = {
    "created": {"running", "cancelled"},
    "running": {"waiting", "completed", "failed", "cancelled"},
    "waiting": {"running", "cancelled", "timed_out"},
    "completed": set(),
    "failed": set(),
    "cancelled": set(),
    "timed_out": set(),
}
REQUIRED_DOCS = ["passport", "photo", "bank_statement"]


class VisaRun:
    def __init__(self, run_id, data=None):
        self.run_id = run_id
        self.data = data or {"status": "created", "checked": [], "events": []}

    def save(self):
        STORE[self.run_id] = json.dumps(self.data)

    @classmethod
    def load(cls, run_id):
        return cls(run_id, json.loads(STORE[run_id]))

    def set_status(self, new_status, note):
        old_status = self.data["status"]
        if new_status not in ALLOWED[old_status]:
            raise ValueError(f"cannot go from {old_status} to {new_status}")
        self.data["status"] = new_status
        self.data["events"].append(f"{old_status} -> {new_status}: {note}")
        self.save()

    def work(self, uploaded):
        self.set_status("running", "work started or resumed")
        for doc in REQUIRED_DOCS:
            if doc in self.data["checked"]:
                continue
            if doc not in uploaded:
                self.set_status("waiting", f"{doc} not uploaded yet")
                return
            self.data["checked"].append(doc)
            self.save()
        self.set_status("completed", "all documents checked")


if __name__ == "__main__":
    run = VisaRun("VISA-0912")
    run.save()
    run.work(uploaded={"passport", "photo"})
    print("Day 1 status:", run.data["status"], "| checked:", run.data["checked"])

    del run
    print("Server restarts overnight. Everything in memory is gone.")

    run = VisaRun.load("VISA-0912")
    print("Day 3 loaded from checkpoint:", run.data["status"], "| checked:", run.data["checked"])
    run.work(uploaded={"passport", "photo", "bank_statement"})
    print("Day 3 status:", run.data["status"])

    try:
        run.set_status("running", "someone tries to restart it")
    except ValueError as error:
        print("Blocked:", error)

    print()
    print("Event log:")
    for event in run.data["events"]:
        print(" ", event)
```

### 7.2 What You Will See

Save the file as `visa_run.py` and run `python visa_run.py`.

```text
Day 1 status: waiting | checked: ['passport', 'photo']
Server restarts overnight. Everything in memory is gone.
Day 3 loaded from checkpoint: waiting | checked: ['passport', 'photo']
Day 3 status: completed
Blocked: cannot go from completed to running

Event log:
  created -> running: work started or resumed
  running -> waiting: bank_statement not uploaded yet
  waiting -> running: work started or resumed
  running -> completed: all documents checked
```

### 7.3 How the Code Works

1. **ALLOWED.** Lists every legal move between statuses. Final states have no moves at all.
2. **set_status.** Refuses any move not in `ALLOWED` and writes every change to the event log and the store.
3. **save and load.** The run is saved as JSON in `STORE`. In a real system this would be a database table.
4. **work.** Skips documents already checked. Stops in waiting when a document is missing and completes when all are checked.
5. **The restart.** Deleting the run object and loading it again proves that nothing depended on memory.

### 7.4 Try These Changes Yourself

1. Cancel the run while it is waiting. Then try to resume it and check that the code refuses.
2. Add a deadline check that moves a waiting run to timed out.
3. Add a fourth required document and see the run wait twice before it completes.

---

## 8. Common Mistakes

Lifecycle bugs usually appear only in production when runs get long and servers restart.

### 8.1 Mistakes Teams Make

- Keeping a run only in memory so a restart loses it completely.
- Restarting a resumed run from the first step and repeating actions.
- Having no deadline so waiting runs are never cleaned up.
- Allowing any status change so finished runs can be processed again.
- Treating waiting as failure and sending users confusing error messages.

> **Golden Rule**
> 
> A run in a final state must never move again. If someone needs to try again create a new run instead of reopening an old one.

---

## 9. Interview Questions

Lifecycle questions are common in system design rounds for agent platforms. Draw the states as you answer.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an execution lifecycle? | The stages a run moves through and the rules for moving between them. |
| Name the common final states. | Completed and failed and cancelled and timed out. |
| What is a checkpoint? | A saved copy of the run's state in a database so it can resume after a restart. |
| Why give waiting runs a deadline? | So forgotten runs end clearly instead of piling up forever. |
| How do you stop a finished run from running again? | Enforce allowed transitions in code so final states cannot move. |

---

## 10. Quick Revision

Here is the execution lifecycle in a few lines.

### 10.1 Points to Remember

- Every agent task is a run with an ID and a status.
- A run moves from created to running and may wait before it ends.
- A run ends in exactly one final state such as completed or timed out.
- Enforce allowed transitions in code.
- Save a checkpoint after every step and resume from it.
- Give waiting runs a deadline and let people cancel.

### 10.2 What Comes Next

Checkpoints mean the agent keeps state between steps. Not every agent needs that. In the next lesson **Stateless vs Stateful Agents** you will learn when to keep state and when to avoid it.

