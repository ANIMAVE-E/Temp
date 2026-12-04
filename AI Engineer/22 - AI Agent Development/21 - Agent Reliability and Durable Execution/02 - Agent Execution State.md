# Agent Execution State

*AI Engineer › AI Agent Development › Agent Reliability and Durable Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-agent-execution-state

Saving progress is only useful if the saved record says clearly where the task stands. A copy of the chat is not enough. After a restart the agent must know whether it was running or waiting or finished. It must know which steps are done and what they produced and what it still needs. **Agent execution state** is that record. It holds the task id and goal and a status from a short fixed list. It also holds the current step and a history of finished steps with their outputs and the reason for any wait. Status changes follow allowed paths so a finished task cannot quietly start running again.

![A task moves from pending to running. It can wait and run again and then finish as done. From running it can also end as failed](../images/aad-agent-execution-state/overview.png)

*A small set of statuses with clear paths.*

This lesson covers what execution state should hold and how statuses should change. It also covers saving and loading state. A Python example then runs a hostel admission task through a restart while it waits for approval.

---

## 1. Understanding Execution State

These words describe the record of a running agent task.

- **Execution state:** A saved record of where a task stands.
- **Status:** One word for the task's condition such as running or waiting.
- **Transition:** A change from one status to another.
- **Step history:** The finished steps with their outputs and times.
- **Waiting reason:** What the task needs before it can go on such as an approval.
- **Serialise:** Turning the state into text such as JSON so it can be saved.

> 💡 **Think of It Like This**
> 
> Think of a hostel admission file at a college in Zunheboto. A slip on the front says which stage the file is at. Inside are the papers checked so far with a note on each.
> 
> A clip marks files that are waiting for the warden's signature. A clerk who picks up the file after a holiday knows at once what is done and what comes next.
> 
> **The front slip is the status. The checked papers are the step history. The clip is the waiting reason.**

---

## 2. A Real Story: Asked Again

Zunheboto is a district in central Nagaland and the home of the Sumi Naga people. Students from its villages travel to its colleges and hostels.

### 2.1 The Setup

A college in Zunheboto used an agent to handle hostel admissions. Warden Kiyezhe Chishi approved each seat. Developer Inaho Zhimomi saved only the chat with each student and let the agent work out progress from the chat.

### 2.2 What Went Wrong

One night the server restarted while many requests were waiting for the warden. After the restart the agent read the chats and misjudged where each task stood. Some students were asked to upload documents again. Others were told they had a seat though the warden had not yet approved.

Rooms were promised twice and the college had to call students one by one to sort it out.

![Only the chat was saved. The server restarted while tasks awaited approval. The agent asked for documents again. Some students were admitted with no approval](../images/aad-agent-execution-state/chat-only.png)

*The chat did not say where the task stood.*

### 2.3 A Clear Record

Inaho added an explicit execution state.

> 💡 **Step by Step**
> 
> - Each admission got a task id and a goal.
> - Status could only be pending or running or waiting or done or failed.
> - Each finished step was stored with its output and time.
> - A waiting task stored the reason for its wait.
> - Status changes were checked against a list of allowed paths.
> - The whole record was saved as JSON after every change.

---

## 3. What the State Holds

A good record answers every question a restarted agent might ask. Agent frameworks keep a similar record for you. LangGraph for example saves the graph state values together with the node that runs next. Knowing the fields yourself helps you read and debug what such a framework stores.

![Execution state holds the task id and goal and the status and current step. It also holds the step history with outputs and the waiting reason and attempts](../images/aad-agent-execution-state/record.png)

*Enough to pick up without guessing.*

| Field | Example |
|---|---|
| Task id | hostel-0417 |
| Goal | Hostel seat for Akali Sema |
| Status | waiting |
| Current step | Empty while waiting |
| History | verify_documents and check_fee with outputs |
| Waiting for | Warden approval |
| Attempts | How many tries each step has had |
| Version | 1 so newer code can read it |

---

## 4. Allowed Status Changes

Clear rules stop impossible moves.

- **Pending to running:** The task starts.
- **Running to waiting:** The task needs something outside the agent.
- **Waiting to running:** The thing arrived.
- **Waiting to failed:** The wait ended badly such as a rejection or a deadline that passed.
- **Running to done or failed:** The task ends.
- **Done and failed are final:** Nothing moves out of them.

> **Golden Rule**
> 
> Check every status change against the allowed list. A finished task that starts running again can repeat payments or messages without anyone noticing.

---

## 5. Saving and Loading

State is only safe once it is written outside the process.

- **Save after every change:** Not only at the end.
- **Plain format:** JSON is easy to read and debug.
- **Load before acting:** The agent reads state before deciding the next step.
- **Keep outputs small:** Store ids and summaries and not whole documents.
- **Version the shape:** Old records must still load after code changes.

---

## 6. Execution State in Python

This example tracks a hostel admission task. It verifies documents and checks the fee and then waits for the warden. The state is saved as JSON while waiting. A restart loads the state which shows exactly where the task stood. After approval the room is allotted and the task is marked done. Two impossible moves out of done are then refused.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library including dataclasses. Time is counted in minutes so the output stays the same.

```python
import json
from dataclasses import asdict, dataclass, field

ALLOWED = {
    "pending": {"running"},
    "running": {"waiting", "done", "failed"},
    "waiting": {"running", "failed"},
    "done": set(),
    "failed": set(),
}


class BadTransition(Exception):
    pass


@dataclass
class ExecutionState:
    task_id: str
    goal: str
    status: str = "pending"
    step: str = ""
    history: list = field(default_factory=list)
    waiting_for: str = ""
    attempts: dict = field(default_factory=dict)
    clock: int = 0
    version: int = 1

    def move(self, new_status):
        if new_status not in ALLOWED[self.status]:
            raise BadTransition(f"{self.status} to {new_status} is not allowed")
        self.status = new_status

    def tick(self, minutes):
        self.clock += minutes

    def start_step(self, name):
        if self.status == "pending":
            self.move("running")
        elif self.status != "running":
            raise BadTransition(f"cannot start a step while {self.status}")
        self.step = name
        self.attempts[name] = self.attempts.get(name, 0) + 1
        self.tick(1)

    def finish_step(self, output):
        self.history.append({"step": self.step, "output": output, "at_min": self.clock})
        self.step = ""

    def wait(self, reason):
        self.move("waiting")
        self.waiting_for = reason

    def resume(self):
        self.move("running")
        self.waiting_for = ""

    def save(self):
        return json.dumps(asdict(self))

    @classmethod
    def load(cls, text):
        return cls(**json.loads(text))


def main():
    st = ExecutionState(task_id="hostel-0417", goal="Hostel seat for Akali Sema")
    st.start_step("verify_documents")
    st.finish_step("marksheet and ID verified")
    st.start_step("check_fee")
    st.finish_step("fee of Rs 6500 received")
    st.wait("warden approval")
    saved = st.save()
    print("State saved while waiting")
    print(json.dumps(json.loads(saved), indent=2))
    print()
    print("Server restarts and the state is loaded")
    st = ExecutionState.load(saved)
    print(f"  status {st.status}  waiting for {st.waiting_for}  steps done {[h['step'] for h in st.history]}")
    st.tick(180)
    st.resume()
    st.start_step("allot_room")
    st.finish_step("room B12 allotted")
    st.move("done")
    print(f"  finished with status {st.status} after {st.clock} minutes and {len(st.history)} steps")
    print()
    for bad in ("running", "waiting"):
        try:
            st.move(bad)
        except BadTransition as err:
            print(f"Refused: {err}")


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as execution_state.py and run `python execution_state.py`.

```text
State saved while waiting
{
  "task_id": "hostel-0417",
  "goal": "Hostel seat for Akali Sema",
  "status": "waiting",
  "step": "",
  "history": [
    {
      "step": "verify_documents",
      "output": "marksheet and ID verified",
      "at_min": 1
    },
    {
      "step": "check_fee",
      "output": "fee of Rs 6500 received",
      "at_min": 2
    }
  ],
  "waiting_for": "warden approval",
  "attempts": {
    "verify_documents": 1,
    "check_fee": 1
  },
  "clock": 2,
  "version": 1
}

Server restarts and the state is loaded
  status waiting  waiting for warden approval  steps done ['verify_documents', 'check_fee']
  finished with status done after 183 minutes and 3 steps

Refused: done to running is not allowed
Refused: done to waiting is not allowed
```

### 6.3 How the Code Works

1. **ALLOWED.** The status changes that are permitted from each status.
2. **ExecutionState.** A dataclass with id and goal and status and history and attempts.
3. **move.** Changes status only along an allowed path.
4. **start_step and finish_step.** Count attempts and record outputs with times. A step can start only from pending or running so a waiting task must be resumed first.
5. **save and load.** Turn the state into JSON and back.

Look at the saved JSON. It shows the task waiting for warden approval with two steps done and their outputs. After loading the agent knew exactly where to carry on. The task finished after 183 minutes with three steps. Moving a done task back to running or waiting was refused.

### 6.4 Try These Changes Yourself

1. Add a failed path when the warden rejects the request.
2. Add a field for the warden's name and save it with the approval.
3. Bump version to 2 and load a version 1 record safely.

---

## 7. Common Mistakes

These mistakes leave a restarted agent guessing.

### 7.1 Mistakes Teams Make

- Saving only the chat.
- No clear status field.
- Letting any status change to any other.
- Forgetting why the task is paused.
- Storing huge outputs in the state.
- No version on the record.

> **Golden Rule**
> 
> Store the reason a task is waiting. Without it a restarted agent either asks again or acts without the approval.

---

## 8. Interview Questions

These questions check whether you can design execution state.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is execution state? | A saved record of where a task stands. |
| Why is the chat not enough? | It does not say clearly what is done or awaited. |
| What statuses are common? | Pending and running and waiting and done and failed. |
| Why check transitions? | To stop impossible moves like done back to running. |
| What goes in step history? | Finished steps with outputs and times. |
| Why add a version? | So old records still load after code changes. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Keep a clear status from a short list.
- Record finished steps with outputs.
- Store the waiting reason.
- Allow only valid status changes.
- Save after every change.

### 9.2 What Comes Next

State must be saved at the right moments. The next lesson **Checkpointing** covers when and how to save it.

