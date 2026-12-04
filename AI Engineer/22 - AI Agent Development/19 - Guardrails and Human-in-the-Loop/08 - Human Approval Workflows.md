# Human Approval Workflows

*AI Engineer › AI Agent Development › Guardrails and Human-in-the-Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-human-approval-workflows

An agent that needs a person's yes has to stop and wait. That wait is a workflow of its own. The request must reach the right person and not everyone's manager. It must still find someone when that person is on leave. It needs a deadline and a backup when nobody answers. The agent's place in the task must be saved so a restart does not lose it. When the answer comes the agent must carry on from where it stopped. **Human approval workflows** handle that path from the pause to the resume. Users are told what is happening throughout.

![The agent pauses and saves its state. The request is routed to the right approver. It waits with a deadline. The approver approves or rejects. The agent resumes and tells the user](../images/aad-human-approval-workflows/overview.png)

*A pause that survives restarts and reaches the right person.*

This lesson covers routing and deadlines and delegation. It also covers saving state so agents can pause and resume. A Python example then runs three purchase requests through a workflow with a restart and an escalation.

---

## 1. Understanding Approval Workflows

These words describe how approvals move.

- **Approval workflow:** The path a request takes from the agent to a decision and back.
- **Routing rule:** A rule that picks the approver from the request's type and amount.
- **Deadline:** The time by which the approver should answer.
- **Escalation:** Moving the request to a backup approver after the deadline.
- **Delegation:** Passing approval duties to a colleague during leave.
- **Durable state:** Saving the pending request so it survives restarts.

> 💡 **Think of It Like This**
> 
> Think of the office of a small tea growers society in North Lakhimpur. Purchase slips go into a tray marked for the right officer. Small fertiliser orders go to the field officer and large ones to the manager. When the manager is away his tray goes to the accountant.
> 
> A slip left for a day moves to the president's tray. Every slip is kept in a register so a power cut cannot lose it.
> 
> **The right tray is routing and the accountant's tray is delegation. Moving after a day is escalation and the register is durable state.**

---

## 2. A Real Story: The Manager Was Away

North Lakhimpur is a district town on the north bank of the Brahmaputra in Assam. Thousands of small tea growers there sell green leaf to bought leaf factories.

### 2.1 The Setup

A small tea growers society in North Lakhimpur ran an agent that raised purchase requests for fertiliser and machinery. Manager Ranjit Gogoi had to approve them. Developer Nandita Phukan sent every request to his inbox and kept pending requests in the agent's memory.

### 2.2 What Went Wrong

Ranjit went on leave for a week. Requests piled up with nobody else able to approve them. Midweek the server restarted and every pending request vanished from memory. Growers were never told anything.

A fertiliser order needed before the pre monsoon flush was missed. Growers who had paid their share had to buy fertiliser at retail prices.

![Every request went to one manager. The manager was on leave for a week. A restart wiped pending requests. A fertiliser order missed the season](../images/aad-human-approval-workflows/one-inbox.png)

*One inbox and no saved state stopped everything.*

### 2.3 A Real Workflow

Nandita rebuilt approvals as a proper workflow.

> 💡 **Step by Step**
> 
> - Small fertiliser orders went to the field officer and large ones to the manager.
> - When the manager was on leave his requests went to the accountant.
> - Each request had a deadline in hours.
> - Unanswered requests moved to a backup approver.
> - Pending requests were saved to storage after every change.
> - Growers were told who was reviewing and when to expect an answer.

---

## 3. Routing and Delegation

Routing sends each request to the person best placed to decide.

| Request | Approver | Deadline |
|---|---|---|
| Fertiliser up to Rs 50,000 | Field officer | 4 hours |
| Fertiliser above Rs 50,000 | Manager | 8 hours |
| Machinery | Manager | 24 hours |
| Anything else | President | 24 hours |

- **Delegate on leave:** Requests for an absent approver go to the named delegate.
- **Check the approver:** Only the current approver can decide.
- **Keep routing in code:** Rules are versioned and testable.

> **Golden Rule**
> 
> Save every pending approval to storage the moment it is created. An approval kept only in the agent's memory disappears with the next restart.

---

## 4. Deadlines and Escalation

A request with no deadline can wait forever.

![While waiting for the approver the workflow checks the deadline. If it has not passed it keeps waiting. If it has the request moves to the backup approver with a new deadline and a reminder](../images/aad-human-approval-workflows/escalate.png)

*Silence moves the request up.*

- **Deadlines match urgency:** Seasonal orders get hours and machinery gets a day.
- **Backups are named:** Each approver has a backup.
- **Remind first:** A reminder before the deadline often avoids escalation.
- **Log every move:** Who had it and when it moved.

---

## 5. Pausing and Resuming the Agent

The agent must stop cleanly and pick up exactly where it left off.

- **Save the task:** What was asked and what the agent planned to do next.
- **Release resources:** No open connections while waiting hours.
- **Resume on the decision:** Approval continues the plan and rejection tells the user.
- **Keep users informed:** Who is reviewing and by when.
- **Handle late answers:** Re-check the request if conditions changed while waiting.

Agent frameworks give you this pause and resume. In LangGraph a node calls `interrupt()` with the details the approver needs. The graph must be compiled with a checkpointer so its state is saved under a thread id. The run stops and returns the interrupt. Later you resume the same thread with `Command(resume=...)` and the node receives the approver's answer. The short example below uses an in memory checkpointer. A real deployment uses a database backed checkpointer such as the Postgres one so a restart does not lose the pause.

```python
from typing import TypedDict

from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import StateGraph, START, END
from langgraph.types import Command, interrupt


class State(TypedDict):
    request: str
    decision: str


def ask_approver(state: State):
    answer = interrupt({"request": state["request"], "approver": "field-officer-bora"})
    return {"decision": answer}


def place_order(state: State):
    print(f"order step sees decision: {state['decision']}")
    return {}


builder = StateGraph(State)
builder.add_node("ask_approver", ask_approver)
builder.add_node("place_order", place_order)
builder.add_edge(START, "ask_approver")
builder.add_edge("ask_approver", "place_order")
builder.add_edge("place_order", END)
graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "PR-1"}}
first = graph.invoke({"request": "80 urea bags"}, config)
print("paused with:", first["__interrupt__"][0].value)
graph.invoke(Command(resume="approved"), config)
```

```text
paused with: {'request': '80 urea bags', 'approver': 'field-officer-bora'}
order step sees decision: approved
```

One detail catches many teams. When the run resumes the node that called `interrupt()` runs again from its first line. Keep side effects such as sending the approval message out of that node or make them safe to repeat.

---

## 6. Run an Approval Workflow in Python

This example submits three purchase requests. Routing sends them to the field officer or to the accountant who covers for the manager on leave. The server restarts and the workflow reloads from its file. One request is approved and the agent resumes. Another passes its deadline and escalates to the president. A wrong person tries to approve it and is refused. The last request is rejected and the agent tells the grower.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Hours are passed as numbers so the output stays the same.

```python
import json
import tempfile
from pathlib import Path

ROUTES = [
    (lambda r: r["kind"] == "fertiliser" and r["amount"] <= 50000, "field-officer-bora", 4),
    (lambda r: r["kind"] == "fertiliser", "manager-gogoi", 8),
    (lambda r: r["kind"] == "machinery", "manager-gogoi", 24),
]
BACKUP = {"field-officer-bora": "manager-gogoi", "manager-gogoi": "president-dutta"}
ON_LEAVE = {"manager-gogoi": "accounts-saikia"}


def route(request):
    for test, approver, hours in ROUTES:
        if test(request):
            return ON_LEAVE.get(approver, approver), hours
    return "president-dutta", 24


class Workflow:
    def __init__(self, path):
        self.path = path
        self.items = json.loads(path.read_text()) if path.exists() else {}

    def save(self):
        self.path.write_text(json.dumps(self.items, sort_keys=True))

    def submit(self, rid, request, now):
        approver, hours = route(request)
        self.items[rid] = {"request": request, "approver": approver, "due": now + hours, "status": "waiting"}
        self.save()
        return f"{rid} sent to {approver} and due in {hours} h"

    def tick(self, now):
        notes = []
        for rid, item in self.items.items():
            if item["status"] == "waiting" and now >= item["due"]:
                old = item["approver"]
                item["approver"] = BACKUP.get(old, "president-dutta")
                item["due"] = now + 4
                notes.append(f"{rid} not answered by {old} so escalated to {item['approver']}")
        self.save()
        return notes

    def decide(self, rid, who, approve):
        item = self.items[rid]
        if who != item["approver"]:
            return f"{who} is not the approver for {rid}"
        item["status"] = "approved" if approve else "rejected"
        self.save()
        return f"{rid} {item['status']} by {who}"


def resume(item):
    r = item["request"]
    if item["status"] == "approved":
        return f"agent resumes: places order for {r['qty']} of {r['what']}"
    return "agent resumes: tells the grower the request was not approved"


def main():
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "approvals.json"
        flow = Workflow(path)
        print("hour 0 ", flow.submit("PR-1", {"kind": "fertiliser", "amount": 32000, "what": "urea bags", "qty": 80}, 0))
        print("hour 0 ", flow.submit("PR-2", {"kind": "fertiliser", "amount": 120000, "what": "dolomite bags", "qty": 300}, 0))
        print("hour 0 ", flow.submit("PR-3", {"kind": "machinery", "amount": 260000, "what": "pruning machines", "qty": 4}, 0))
        print("-- server restarts and the workflow is loaded from disk --")
        flow = Workflow(path)
        print(f"hour 1  pending after restart: {sorted(flow.items)}")
        print("hour 2 ", flow.decide("PR-1", "field-officer-bora", True))
        print("hour 2 ", resume(flow.items["PR-1"]))
        for note in flow.tick(5):
            print("hour 5 ", note)
        for note in flow.tick(9):
            print("hour 9 ", note)
        print("hour 10", flow.decide("PR-2", "field-officer-bora", True))
        print("hour 10", flow.decide("PR-2", "president-dutta", True))
        print("hour 10", resume(flow.items["PR-2"]))
        print("hour 11", flow.decide("PR-3", "accounts-saikia", False))
        print("hour 11", resume(flow.items["PR-3"]))


main()
```

### 6.2 What You Will See

Save the file as approval_workflow.py and run `python approval_workflow.py`.

```text
hour 0  PR-1 sent to field-officer-bora and due in 4 h
hour 0  PR-2 sent to accounts-saikia and due in 8 h
hour 0  PR-3 sent to accounts-saikia and due in 24 h
-- server restarts and the workflow is loaded from disk --
hour 1  pending after restart: ['PR-1', 'PR-2', 'PR-3']
hour 2  PR-1 approved by field-officer-bora
hour 2  agent resumes: places order for 80 of urea bags
hour 9  PR-2 not answered by accounts-saikia so escalated to president-dutta
hour 10 field-officer-bora is not the approver for PR-2
hour 10 PR-2 approved by president-dutta
hour 10 agent resumes: places order for 300 of dolomite bags
hour 11 PR-3 rejected by accounts-saikia
hour 11 agent resumes: tells the grower the request was not approved
```

### 6.3 How the Code Works

1. **ROUTES and ON_LEAVE.** Pick the approver and deadline and swap in a delegate during leave.
2. **Workflow.submit.** Records the request with its approver and deadline and saves to the file.
3. **Workflow.tick.** Escalates waiting requests whose deadline has passed.
4. **Workflow.decide.** Accepts a decision only from the current approver.
5. **resume.** Continues the agent's plan or tells the grower about a rejection.

Look at the restart line. All three requests were still there after reloading. PR-1 was approved in two hours and the order went out. PR-2 sat with the accountant past its deadline and moved to the president. The field officer could not approve it once it had moved. PR-3 was rejected and the grower was told.

### 6.4 Try These Changes Yourself

1. Remove the manager from ON_LEAVE and see where requests go.
2. Add a reminder message one hour before each deadline.
3. Let the president delegate too and test an escalation to the delegate.

---

## 7. Common Mistakes

These mistakes make approvals the slowest part of the agent.

### 7.1 Mistakes Teams Make

- Sending every request to one person.
- No delegation during leave.
- No deadlines or backups.
- Keeping pending requests only in memory.
- Letting anyone approve any request.
- Leaving users with no news while they wait.

> **Golden Rule**
> 
> Give every approval a deadline and a named backup. Requests without them wait for whoever happens to notice.

---

## 8. Interview Questions

These questions check whether you can design approval workflows.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does routing decide? | Which person approves a request. |
| What is delegation? | Passing approval duties to a colleague during leave. |
| What is escalation? | Moving a request to a backup after the deadline. |
| Why save pending approvals to storage? | So restarts do not lose them. |
| Who may decide a request? | Only its current approver. |
| What should users be told while waiting? | Who is reviewing and when to expect an answer. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Route requests by type and amount.
- Delegate during leave.
- Set deadlines and escalate to backups.
- Save pending approvals to storage.
- Resume the agent and keep users informed.

### 9.2 What Comes Next

A decision can be yes or no. The next lesson **Approval and Rejection Paths** covers what the agent should do after each answer.

