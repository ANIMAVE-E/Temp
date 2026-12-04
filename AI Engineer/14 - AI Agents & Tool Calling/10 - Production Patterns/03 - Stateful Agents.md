# Stateful Agents

*AI Engineer › AI Agents & Tool Calling › Production Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/stateful-agents

The previous lesson covered distributed agents where many workers share a queue. A task can start on one worker and finish on another. That only works if the agent's progress lives outside the worker. This lesson covers stateful agents. They save their state to durable storage so a run survives a crash or a restart or a move to another machine.

![An agent progress mid-task persisted outside its own process by a stateful agent resulting in the agent resuming exactly where it left off after a restart or failure](../images/stateful-agents/1785918830656-315620386.png)

*This is exactly what a stateful agent provides: persisting progress so it survives a restart or failure resuming exactly where it left off.*

---

## 1. Introduction

### 1.1 What is it?

A stateful agent keeps its working state in durable storage and not only in process memory. The state includes the conversation messages and the step it has reached and the results of tool calls and any decisions waiting for a human. After a restart the agent loads this state and continues from where it stopped.

### 1.2 Why does it exist?

Agent runs can be long. A research agent may run for twenty minutes and a support conversation may stretch over two days. Processes do not live that long reliably. Deploys restart them and cloud machines get replaced and model APIs time out. If state lives only in memory every restart throws away paid model calls and forces the user to repeat themselves.

### 1.3 Why should you learn it?

This builds on the error recovery lesson in the Reliability Patterns module where checkpoints let a job resume. It also builds on long term memory from the Memory Patterns module. The difference is scope. Long term memory stores facts about a user across many conversations. Stateful agents persist the working state of one run so that run can continue.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> When you fill a long government form online such as a passport application the portal saves your draft. If the power goes out you log in again and continue from the same page. You do not start from the first field. A stateful agent saves its draft after every step in the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A loan advisory chatbot collected income and documents and preferences over several messages. It kept everything in server memory. Each deploy wiped every open conversation and customers had to start again. The team moved conversation state into Postgres keyed by conversation ID. Deploys became invisible to users and drop offs fell.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Distributed agents from the previous lesson let any worker pick up any task. Stateful design is what makes that safe. Without saved state a task that moves to a new worker starts from zero. With saved state the new worker simply loads the latest checkpoint and continues.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Stateless agent | An agent that keeps nothing between requests except what the caller sends again |
| Persisted state | The run's messages and step and tool results saved outside the process |
| Checkpoint | A saved snapshot of state after a step |
| Thread or session ID | The key that identifies one conversation or run in the state store |
| Durable storage | Storage that survives process restarts such as Postgres or SQLite or Redis with persistence |
| Optimistic concurrency | Saving only if the state version has not changed since it was read |

### 3.2 Fundamental principles

Stateless does not mean the agent has no memory. It means the process keeps none. A stateless API server can still run a stateful agent by loading state at the start of each request and saving it at the end. This is the standard design. Processes stay disposable while the state store is the single source of truth.

![Stateless agent losing all progress the instant its process stops compared with a stateful agent persisting progress so it survives a restart or failure](../images/stateful-agents/1785918832699-199534839.png)

*This comparison shows exactly what a stateful agent provides: durability of progress across restarts not just in-memory state that disappears.*

### 3.3 Important components

- A state schema that lists exactly what is saved such as messages and step and pending actions.
- A durable store keyed by thread ID.
- Save points after each meaningful step or node.
- A load and resume path that continues from the last saved point.
- Concurrency control so two workers do not overwrite each other's updates.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A request arrives with a thread ID.
> - The agent loads the latest state for that thread from the store.
> - It runs the next step such as a model call or a tool call.
> - It saves the new state as a checkpoint before moving on.
> - After a crash a new process loads the last checkpoint and runs only the remaining steps.

### 4.2 Internal processing

LangGraph shows this clearly. When a graph is compiled with a checkpointer it saves state after each super step under the thread_id in the config. If a node raises an error the earlier checkpoints remain. Calling invoke with None as input on the same thread resumes from the failed node. Nodes that already finished are not run again.

![Agent making progress on a multi-step task agent persisting that progress to durable storage agent process restarting or failing unexpectedly agent reloading its persisted state and resuming exactly where it left off](../images/stateful-agents/1785918834417-808672270.png)

*This flow is exactly the practical process behind an agent surviving a restart or failure without losing its progress.*

### 4.3 Data flow

Choose what to save carefully. Save messages and step results and IDs of records the agent created. Do not save open network connections or large raw files. Store large blobs in object storage and keep a link in the state. Version the state schema so an old checkpoint can still be loaded after you change the code.

![Stateful agent considerations including persistence where and how state is reliably stored consistency ensuring persisted state genuinely reflects progress and recovery correctly resuming from persisted state after a restart](../images/stateful-agents/1785918836217-315923056.png)

*Recognizing these considerations together is exactly what a developer needs to build a genuinely reliable stateful agent.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A typical design has a thin API layer and stateless workers and one state store. Each request or task carries a thread ID. The worker loads the latest checkpoint and runs one or more steps and writes a new checkpoint. Postgres is the common store for durable checkpoints. Redis is often added for fast short lived data such as locks.

![A long-running agent task that must survive a restart or failure agent progress persisted to durable storage as the task runs process restarting or failing then reloading its persisted state agent resuming the task exactly where it left off without losing progress](../images/stateful-agents/1785918837939-85573738.png)

*This end-to-end view is exactly how a stateful agent fits into a real long-running task that must survive a restart or failure.*

### 5.2 Component interaction

- The next lesson covers event driven agents which wake up when an event arrives instead of running all the time.
- This builds on checkpointing from the error recovery lesson and long term memory from the Memory Patterns module.
- It connects to distributed agents from the previous lesson. Saved state lets a run move between workers.

### 5.3 Scalability considerations

State grows with every message. Long conversations need trimming or summarisation before the state becomes slow to load and expensive to send to the model. Old checkpoints should be pruned once a run finishes. Index the store by thread ID so loads stay fast with millions of threads.

### 5.4 Where it fits in production

Stateful agents are the default for chat assistants and long research or coding agents and any workflow that waits for humans. Short single shot tasks such as classifying one email can stay stateless.

---

## 6. Examples

### 6.1 Beginner example

A form filling agent asks four questions. It saves its state to a SQLite file after each answer. The code closes the store to simulate a restart and opens it again. The agent knows it already has two answers and asks the third question.

```python
import json
import sqlite3
import tempfile
from pathlib import Path


class StateStore:
    def __init__(self, path):
        self.db = sqlite3.connect(path)
        self.db.execute("CREATE TABLE IF NOT EXISTS runs (id TEXT PRIMARY KEY, state TEXT)")

    def load(self, run_id):
        row = self.db.execute("SELECT state FROM runs WHERE id = ?", (run_id,)).fetchone()
        return json.loads(row[0]) if row else {"step": 0, "answers": []}

    def save(self, run_id, state):
        with self.db:
            self.db.execute("INSERT OR REPLACE INTO runs VALUES (?, ?)", (run_id, json.dumps(state)))


QUESTIONS = ["name", "city", "budget", "dates"]

with tempfile.TemporaryDirectory() as folder:
    db_path = Path(folder) / "agent.db"

    store = StateStore(db_path)
    state = store.load("trip-55")
    for _ in range(2):
        state["answers"].append(f"answer for {QUESTIONS[state['step']]}")
        state["step"] += 1
        store.save("trip-55", state)
    print("Before restart:", state)
    store.db.close()

    store = StateStore(db_path)
    state = store.load("trip-55")
    print("After restart the agent asks for:", QUESTIONS[state["step"]])
    store.db.close()
```

Running the file prints this output.

```text
Before restart: {'step': 2, 'answers': ['answer for name', 'answer for city']}
After restart the agent asks for: budget
```

### 6.2 Intermediate example

Two workers read the same conversation at version 3. Worker A saves first and the version becomes 4. Worker B tries to save based on version 3 and gets a conflict instead of silently overwriting A's message. B reloads and retries. This is optimistic concurrency and it protects state when several workers touch the same thread.

```python
store = {"conv-9": {"version": 3, "messages": ["hi", "need refund", "order 551"]}}


def save_if_unchanged(conv_id, expected_version, new_messages):
    current = store[conv_id]
    if current["version"] != expected_version:
        return f"conflict: expected v{expected_version} but store has v{current['version']}"
    store[conv_id] = {"version": expected_version + 1, "messages": new_messages}
    return f"saved v{expected_version + 1}"


worker_a = dict(store["conv-9"])
worker_b = dict(store["conv-9"])

print("A:", save_if_unchanged("conv-9", worker_a["version"], worker_a["messages"] + ["refund approved"]))
print("B:", save_if_unchanged("conv-9", worker_b["version"], worker_b["messages"] + ["please wait"]))

fresh = dict(store["conv-9"])
print("B retry:", save_if_unchanged("conv-9", fresh["version"], fresh["messages"] + ["please wait"]))
print(store["conv-9"])
```

Running the file prints this output.

```text
A: saved v4
B: conflict: expected v3 but store has v4
B retry: saved v5
{'version': 5, 'messages': ['hi', 'need refund', 'order 551', 'refund approved', 'please wait']}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI's Responses API can keep conversation state on the server. A client passes previous_response_id or a conversation object and does not need to resend the full history. Coding agents such as Claude Code save each session locally so a user can resume an earlier session later with its context intact.

---

## 7. Code Implementation

### 7.1 Complete implementation

The code below uses LangGraph with InMemorySaver. The write node fails once with a timeout. The saved state still holds the research notes. Calling invoke with None on the same thread resumes at the write node. The research node is not run again so its model cost is not paid twice. In production swap InMemorySaver for a SQLite or Postgres checkpointer so state survives a real process restart.

```python
import operator
from typing import Annotated, TypedDict

from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import END, START, StateGraph

calls = {"research": 0, "write": 0}
flaky = {"fail_once": True}


class ReportState(TypedDict, total=False):
    topic: str
    notes: Annotated[list[str], operator.add]
    report: str


def research(state: ReportState):
    calls["research"] += 1
    return {"notes": [f"3 sources found on {state['topic']}"]}


def write(state: ReportState):
    calls["write"] += 1
    if flaky["fail_once"]:
        flaky["fail_once"] = False
        raise TimeoutError("model API timed out")
    return {"report": f"Report on {state['topic']} using {state['notes'][0]}"}


builder = StateGraph(ReportState)
builder.add_node("research", research)
builder.add_node("write", write)
builder.add_edge(START, "research")
builder.add_edge("research", "write")
builder.add_edge("write", END)
graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "report-7"}}
try:
    graph.invoke({"topic": "UPI fraud trends"}, config)
except TimeoutError as error:
    print("First run failed:", error)

saved = graph.get_state(config)
print("Saved notes:", saved.values["notes"])
print("Next node to run:", saved.next)

result = graph.invoke(None, config)
print(result["report"])
print("Node calls:", calls)
```

Running the file prints this output.

```text
First run failed: model API timed out
Saved notes: ['3 sources found on UPI fraud trends']
Next node to run: ('write',)
Report on UPI fraud trends using 3 sources found on UPI fraud trends
Node calls: {'research': 1, 'write': 2}
```

### 7.2 Code explanation

- notes uses an Annotated reducer with operator.add so each node appends to the list instead of replacing it.
- compile with a checkpointer saves state after each step under thread_id report-7.
- get_state shows the saved notes and that write is the next node to run.
- invoke with None resumes the thread. calls shows research ran once and write ran twice: once failing and once succeeding.

### 7.3 Best coding practices

- Define a typed state schema and save only what a resume needs.
- Give every run a stable thread ID and pass it on every call.
- Make nodes idempotent because a failed node runs again on resume.
- Use a durable checkpointer in production and an in memory one only in tests.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangGraph checkpointers: InMemorySaver for tests plus the SQLite and Postgres savers from the langgraph-checkpoint-sqlite and langgraph-checkpoint-postgres packages.
- Database drivers such as psycopg and redis-py for custom state stores.
- Durable execution engines such as Temporal and Azure Durable Functions which rebuild state by replaying recorded history.

### 8.2 Frameworks

LangGraph covered in the Prompting and APIs category is the most direct way to build stateful agents in Python. Threads and checkpoints and get_state and resume are built in. The LangGraph category later in this course goes deeper into each checkpointer.

### 8.3 Tools

LangSmith and LangGraph Studio show the checkpoints of a thread step by step. A plain SQL client is enough to inspect a custom state table.

### 8.4 When to use each

Use InMemorySaver for tests and notebooks. Use SQLite for a single machine app. Use Postgres when several workers share state. Use a durable execution engine when runs last hours or days and need detailed history.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Runs survive crashes and deploys and machine changes.
- Paid model and tool calls are not repeated after a failure.
- Users can leave and come back to the same conversation.
- Saved checkpoints make debugging and replay possible.

### 9.2 Drawbacks

- A state store adds infrastructure and latency on every step.
- State schemas must be versioned when code changes.
- Concurrent updates to the same thread need locking or version checks.

### 9.3 Trade-offs

Stateful design costs one read and one write per step. In return runs become resumable and debuggable. For short single request tasks the cost is not worth it. For anything conversational or long running it almost always is.

### 9.4 Common mistakes

- Keeping conversation history in a Python dict inside the server process.
- Saving state only at the end of a run so a crash loses everything.
- Changing the state schema without handling old checkpoints.
- Letting two workers write the same thread without a version check.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is stateless processes with a durable state store. Every run has a thread ID. State is saved after each step. Checkpoints are pruned after completion and personal data in state follows the same retention rules as other user data.

### 10.2 Optimization techniques

Save after expensive steps. Keep big files out of state and store links instead. Summarise long message histories so loading and sending state stays small.

### 10.3 Performance recommendations

Measure state load and save time per step and state size per thread. Test by killing the process at random steps and checking that every run finishes correctly after restart.

---

## 11. Real Company Usage

### 11.1 LangChain

LangGraph has built in checkpointers and threads. Its documentation shows resuming a graph from the last successful step and inspecting state history for time travel debugging.

### 11.2 OpenAI

The Responses API can store conversation state on OpenAI's side. Developers pass previous_response_id or a conversation ID instead of resending the full message history.

### 11.3 Anthropic

Claude Code stores session history on the user's machine. A user can continue the most recent session or pick an older one to resume with its context.

### 11.4 Cloudflare

Cloudflare's Agents SDK runs each agent on a Durable Object. Each agent instance has its own built in SQL storage so its state survives between requests and restarts.

### 11.5 Microsoft

Azure Durable Functions checkpoints orchestration progress to storage. After a restart it replays the recorded history to rebuild state and continues from the last completed step.

### 11.6 Temporal

Temporal records every workflow step in an event history. A workflow can run for days and survive worker crashes because its state is rebuilt from that history.

### 11.7 Production architecture

A common production design is stateless API servers and workers with Postgres for checkpoints keyed by thread ID. Redis handles locks and caches. Large files go to object storage. Old checkpoints are pruned on a schedule.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a research agent graph that survives a failure halfway through and resumes without repeating finished steps.

### 12.2 Step-by-step implementation

1. Define a typed state with topic and notes and report.
2. Build a LangGraph graph with research and write nodes and compile it with a checkpointer.
3. Make the write node fail once and check the saved state with get_state.
4. Resume with invoke None on the same thread and confirm research ran only once.
5. Add a version field and reject stale writes from a second worker.

### 12.3 Production-ready approach

Use the Postgres checkpointer and run the graph in a worker behind a queue. Trim or summarise long histories. Prune finished threads. Add a migration step when the state schema changes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a new thread ID on every request. The agent then starts fresh each time and seems to forget everything. Another is a node that sends an email before failing. On resume the node runs again and sends the email twice.

### 13.2 Debugging techniques

Load the thread's state history and walk through each checkpoint. Find the last good checkpoint and the node that failed. Replay from that point in a test environment.

### 13.3 Monitoring

Track resumes per day and state size per thread and load and save latency. A rise in resumes points to an unstable model API or tool.

### 13.4 Logging

Log thread ID and checkpoint ID and node name for every step so a user complaint can be traced to the exact saved state.

### 13.5 Security

State often contains personal data and tool outputs. Encrypt it at rest and restrict who can read the store. Apply deletion requests to checkpoints too.

### 13.6 Cost optimization

Resuming from a checkpoint avoids paying again for finished model calls. Trimming old messages keeps the tokens sent with each call low.

---

## 14. Summary

### 14.1 Key takeaways

- A stateful agent saves its working state outside the process so a run survives restarts.
- Processes stay stateless while a durable store keyed by thread ID holds the state.
- LangGraph checkpointers save after each step and resume from the failed node.
- Version checks stop two workers from overwriting each other.

### 14.2 Important points to remember

- Give every run a thread ID.
- Save after each meaningful step and make steps idempotent.
- Use a durable checkpointer in production.
- The next lesson covers event driven agents which wake up when an event arrives.

### 14.3 Quick revision

A stateful agent keeps its working state in durable storage and resumes from the last checkpoint after a crash. Stateless processes plus a shared state store is the standard design. The next lesson covers event driven agents which wake up when an event arrives.

