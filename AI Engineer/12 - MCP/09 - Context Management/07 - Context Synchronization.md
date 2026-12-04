# Context Synchronization

*AI Engineer › MCP › Context Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/context-synchronization

The previous lesson covered shared context visible across multiple sessions. This lesson covers context synchronization examining exactly how to keep that shared data consistent when multiple sessions access it concurrently.

![Session 1 and session 2 both writing going through a lock or version check resulting in a consistent update](../images/context-synchronization/1785828200773-889586838.png)

*Context synchronization is exactly this: coordinating concurrent access so shared data stays consistent rather than corrupted or lost.*

---

## 1. Introduction

### 1.1 What is it?

Context synchronization is the set of techniques that keep shared context correct when several sessions or agents read and write it at the same time. The three common techniques are locking and optimistic versioning and append only logs.

In an MCP system the shared store usually sits behind a server. Two hosts or two agents can call the same update tool within milliseconds of each other. The protocol does not coordinate these calls for you. The server's store must do it.

### 1.2 Why does it exist?

The classic failure is the lost update. Two writers read the same value. Each changes its copy. Each writes back. The second write silently replaces the first. Nothing crashes and no error appears. Data simply goes missing.

### 1.3 Why should you learn it?

Agents make this more likely than in normal apps. They run in parallel and they take seconds between reading context and writing a result because a model call sits in between. That long gap between read and write is exactly when another agent can change the data.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Two people editing the same physical document at the same time without any coordination risk one person's changes overwriting the other's. Context synchronization prevents this exact same problem for shared digital context.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Two AI agents both updating a shared task list without coordination could each overwrite the other's update silently losing one agent's genuine progress.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without synchronization the exact race condition risk introduced in the previous lesson becomes a real recurring problem as concurrent access increases.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Lost update | A write silently overwritten by another concurrent write |
| Locking | Preventing concurrent writes by requiring exclusive access first |
| Optimistic versioning | Saving a version number with the data and rejecting a write whose expected version is stale |
| Compare and set | A single atomic write that succeeds only if the current value or version still matches |
| Append only log | Recording every change as a new event instead of overwriting old values |

### 3.2 Fundamental principles

When session 1 and session 2 both read the same value and write without coordination one update can be silently lost entirely.

![Session 1 and session 2 both reading value 5 writing without coordination and one update being silently lost](../images/context-synchronization/1785828202636-597225708.png)

*This lost update is exactly the concrete failure mode that context synchronization is designed to prevent.*

### 3.3 Important components

- Locking covered in this lesson as one synchronization strategy.
- Optimistic versioning covered here as an alternative often more scalable strategy.
- Append-only logs covered here as a third approach avoiding overwrites entirely.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A session wants to update a piece of shared context.
> - Using a chosen strategy like optimistic versioning it checks whether the data has changed since it was last read.
> - If unchanged the write proceeds and the version increments.
> - If changed by another session in the meantime the write is rejected and the session retries with fresh data.

### 4.2 Internal processing

Common synchronization strategies include locking optimistic versioning and an append-only log each with different trade-offs.

![Locking optimistic versioning and append-only log as synchronization strategies](../images/context-synchronization/1785828204222-11638221.png)

*These are exactly the main approaches available for keeping shared context consistent each suited to different concurrency patterns.*

### 4.3 Data flow

With optimistic versioning a write request at version 3 succeeds only if the current version is still 3 otherwise it gets rejected and needs a retry.

![A write request at version 3 succeeding if the current version is still 3 or being rejected needing a retry if not](../images/context-synchronization/1785828205732-827474628.png)

*This version check is exactly how optimistic versioning detects and prevents lost updates without needing an exclusive lock.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A synchronization layer sits between concurrent sessions and the shared context store coordinating access to keep the underlying data consistent.

![Session 1 and session 2 going through a synchronization layer before reaching a shared context store](../images/context-synchronization/1785828207601-554794952.png)

*This end-to-end view is exactly how synchronization fits within the broader architecture protecting shared context from concurrent access issues.*

### 5.2 Component interaction

- The next lesson covers memory management deciding what to keep and forget as context accumulates.
- This connects directly to shared context covered in the previous lesson that introduced the concurrency risk this lesson addresses.
- It also connects to state management covered in Module 3 that introduced storage trade-offs at a more general level.

### 5.3 Scalability considerations

Locks make other writers wait. With many writers that queue becomes a bottleneck and a crashed lock holder can block everyone until a timeout. Optimistic versioning never makes anyone wait but each conflict costs a retry. It works best when conflicts are rare. When many agents fight over the same record all the time a lock or a queue that processes updates one by one can be cheaper than endless retries.

### 5.4 Where it fits in production

Any production system relying on shared context accessed by multiple concurrent sessions needs a deliberate synchronization strategy.

---

## 6. Examples

### 6.1 Beginner example

This short script plays out a lost update step by step. Both agents read 5. Both add one. The final value is 6 instead of 7.

```python
shared = {"tasks_done": 5}

agent_a_view = shared["tasks_done"]
agent_b_view = shared["tasks_done"]

shared["tasks_done"] = agent_a_view + 1
shared["tasks_done"] = agent_b_view + 1

print("expected 7 got", shared["tasks_done"])
```

```text
expected 7 got 6
```

### 6.2 Intermediate example

An append only log avoids overwrites. Each agent adds an event. The current state is rebuilt by replaying the events. The lock only guards the tiny append step.

```python
import threading

events: list[dict] = []
lock = threading.Lock()


def append(event: dict) -> None:
    with lock:
        events.append(event)


def current_tasks(log: list[dict]) -> dict[str, str]:
    state: dict[str, str] = {}
    for event in log:
        state[event["task"]] = event["status"]
    return state


threads = [
    threading.Thread(target=append, args=({"agent": "A", "task": "book-hotel", "status": "done"},)),
    threading.Thread(target=append, args=({"agent": "B", "task": "book-train", "status": "done"},)),
]
for t in threads:
    t.start()
for t in threads:
    t.join()

print("events stored:", len(events))
print("current state:", dict(sorted(current_tasks(events).items())))
```

```text
events stored: 2
current state: {'book-hotel': 'done', 'book-train': 'done'}
```

Nothing is lost because nothing is overwritten. The cost is that the log keeps growing so real systems take snapshots from time to time.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production multi-agent system uses optimistic versioning on its shared task list ensuring that when two agents attempt to update the same task concurrently one succeeds cleanly while the other retries with fresh data instead of silently overwriting it.

---

## 7. Code Implementation

### 7.1 Complete implementation

This MCP task board uses optimistic versioning in SQLite. The update is one conditional UPDATE statement so the check and the write happen together. Agent B works from a snapshot it read before agent A saved. Its first attempt is rejected and it retries with fresh data.

```python
import asyncio
import json
import sqlite3
import tempfile
from pathlib import Path

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

DB = Path(tempfile.gettempdir()) / "task_board_demo.db"
DB.unlink(missing_ok=True)


def run(sql: str, params: tuple = ()) -> tuple[list[tuple], int]:
    conn = sqlite3.connect(DB)
    try:
        cur = conn.execute(sql, params)
        rows = cur.fetchall()
        conn.commit()
        return rows, cur.rowcount
    finally:
        conn.close()


run("CREATE TABLE tasks (id TEXT PRIMARY KEY, notes TEXT, version INTEGER)")
run("INSERT INTO tasks VALUES ('trip-plan', '', 1)")

board = MCPServer("task-board")


@board.tool()
def read_task(task_id: str) -> str:
    """Read a task's notes and its current version"""
    rows, _ = run("SELECT notes, version FROM tasks WHERE id = ?", (task_id,))
    notes, version = rows[0]
    return json.dumps({"notes": notes, "version": version})


@board.tool()
def update_task(task_id: str, notes: str, expected_version: int) -> str:
    """Replace a task's notes only if nobody changed it since expected_version"""
    _, changed = run(
        "UPDATE tasks SET notes = ?, version = version + 1 WHERE id = ? AND version = ?",
        (notes, task_id, expected_version),
    )
    if changed == 0:
        raise ToolError(f"version conflict on {task_id}: re-read and try again")
    return f"saved at version {expected_version + 1}"


async def add_note(client: Client, who: str, note: str, stale: dict | None = None) -> None:
    for attempt in range(1, 4):
        task = stale or json.loads((await client.call_tool("read_task", {"task_id": "trip-plan"})).content[0].text)
        stale = None
        notes = (task["notes"] + "; " if task["notes"] else "") + note
        result = await client.call_tool(
            "update_task", {"task_id": "trip-plan", "notes": notes, "expected_version": task["version"]}
        )
        print(f"{who} attempt {attempt}: {result.content[0].text}")
        if not result.is_error:
            return


async def main() -> None:
    async with Client(board) as agent_a, Client(board) as agent_b:
        snapshot_b = json.loads((await agent_b.call_tool("read_task", {"task_id": "trip-plan"})).content[0].text)
        await add_note(agent_a, "agent A", "hotel booked")
        await add_note(agent_b, "agent B", "train booked", stale=snapshot_b)
        final = await agent_a.call_tool("read_task", {"task_id": "trip-plan"})
        print("final:", final.content[0].text)


asyncio.run(main())
```

```text
agent A attempt 1: saved at version 2
agent B attempt 1: Error executing tool update_task: version conflict on trip-plan: re-read and try again
agent B attempt 2: saved at version 3
final: {"notes": "hotel booked; train booked", "version": 3}
```

The server also writes an INFO log line about the failed call. That goes to standard error and is not shown above.

### 7.2 Code explanation

- UPDATE ... WHERE id = ? AND version = ? is a compare and set. The database checks the version and writes in one step so no other writer can slip in between.
- rowcount tells the tool whether a row matched. Zero means someone else changed the task first.
- ToolError from mcp.server.mcpserver.exceptions sends the conflict back as a tool result with is_error set. The model or the agent loop can read it and retry.
- add_note re-reads the task before every retry and gives up after three attempts so a busy record cannot cause an endless loop.
- Both agents keep their own note. Without the version check agent B would have overwritten hotel booked.

### 7.3 Best coding practices

- Do the version check and the write in one atomic operation such as a conditional UPDATE. A separate read then write in application code still has a gap.
- On a conflict re-read the latest data and apply your change again. Never just resend the old payload.
- Cap the number of retries and report a clear error when the cap is hit.
- Use locks only for short critical sections and always with a timeout.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- SQL databases such as PostgreSQL support compare and set through a version column in the WHERE clause.
- Redis supports optimistic transactions with WATCH and MULTI and EXEC.
- Distributed lock helpers exist for Redis and etcd and ZooKeeper when strict exclusive access is needed.

### 8.2 Frameworks

LangGraph runs parallel nodes in the same step. If two nodes write the same state key without a reducer it raises an InvalidUpdateError. Declaring a reducer such as operator.add tells it how to merge the writes so neither is lost.

```python
import operator
from typing import Annotated, TypedDict

from langgraph.graph import END, START, StateGraph


class State(TypedDict):
    findings: Annotated[list[str], operator.add]


def hotel_agent(state: State):
    return {"findings": ["hotel booked"]}


def train_agent(state: State):
    return {"findings": ["train booked"]}


builder = StateGraph(State)
builder.add_node("hotel", hotel_agent)
builder.add_node("train", train_agent)
builder.add_edge(START, "hotel")
builder.add_edge(START, "train")
builder.add_edge("hotel", END)
builder.add_edge("train", END)
print(builder.compile().invoke({"findings": []}))
```

```text
{'findings': ['hotel booked', 'train booked']}
```

### 8.3 Tools

Database transaction monitoring tools can help identify version conflicts and lock contention in production.

### 8.4 When to use each

Use optimistic versioning for most shared context scenarios reserving locking for cases genuinely requiring strict exclusive coordination.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Synchronization prevents lost updates and corruption in shared context.
- Optimistic versioning generally scales better than locking under typical low-conflict workloads.

### 9.2 Drawbacks

- Locking can become a bottleneck under high contention.
- Optimistic versioning requires handling retries adding some implementation complexity.

### 9.3 Trade-offs

Synchronization trades some added implementation complexity for reliable consistent shared context under concurrent access.

### 9.4 Common mistakes

- Ignoring concurrency entirely leading to silent lost updates in shared context.
- Choosing locking by default even when optimistic versioning would scale significantly better.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice defaults to optimistic versioning for most shared context scenarios reserving locking for genuinely high-contention strict-consistency needs.

### 10.2 Optimization techniques

Retry conflicting writes automatically with fresh data rather than surfacing every conflict as a hard failure to the user.

### 10.3 Performance recommendations

Keep the critical section requiring synchronization as small as possible minimizing contention and retry overhead.

---

## 11. Real Company Usage

### 11.1 Amazon

Amazon DynamoDB supports conditional writes. Its SDKs offer optimistic locking with a version attribute so a stale update fails instead of overwriting newer data.

### 11.2 Microsoft

Azure Cosmos DB gives every item an ETag. A client sends the ETag it read in an If-Match header and the write fails if the item changed in between.

### 11.3 Google

Kubernetes which began at Google stores a resourceVersion on every object. An update based on an old version is rejected with a conflict and the client must re-read and retry.

### 11.4 Redis

Redis offers WATCH to mark keys and then runs a MULTI and EXEC transaction only if none of the watched keys changed.

### 11.5 LangChain

LangGraph uses reducers to merge state updates from nodes that run in parallel. Without one it refuses conflicting writes to the same key.

### 11.6 LinkedIn

Apache Kafka was created at LinkedIn around an append only log. Many systems use it so that writers add events and readers rebuild state instead of overwriting shared records.

### 11.7 Production architecture

A typical production system keeps shared agent context in a database. It uses conditional writes with a version or ETag for records and an append only event log for history. A queue serialises updates to a few very busy records.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a shared context store using optimistic versioning and demonstrate it correctly rejecting a conflicting write.

### 12.2 Step-by-step implementation

1. Create a SQLite table with an id and notes and a version column.
2. Expose read_task and update_task tools on an MCPServer. update_task must use a conditional UPDATE on the version.
3. Open two in memory clients. Read the task with both.
4. Save from the first client. Then save from the second with its old version and confirm it gets a conflict error.
5. Add a retry loop that re-reads and reapplies the change and confirm both changes survive.

### 12.3 Production-ready approach

A production-ready approach implements optimistic versioning with automatic retry logic handling conflicts gracefully rather than surfacing them as hard failures.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a silent lost update because no synchronization strategy was implemented at all for shared context.

### 13.2 Debugging techniques

When shared context seems to lose updates unexpectedly check whether any synchronization strategy is actually in place.

### 13.3 Monitoring

Track version conflict rates giving visibility into how much real contention exists on shared context.

### 13.4 Logging

Log every write attempt and its outcome success or conflict making synchronization issues easier to trace.

### 13.5 Security

Ensure synchronization mechanisms themselves cannot be bypassed by a malicious or misbehaving session.

### 13.6 Cost optimization

Optimistic versioning generally reduces contention-related overhead compared to heavy exclusive locking.

---

## 14. Summary

### 14.1 Key takeaways

- Context synchronization keeps shared data consistent under concurrent access.
- Locking optimistic versioning and append-only logs are the main synchronization strategies.
- Optimistic versioning generally scales better than locking for typical low-conflict workloads.

### 14.2 Important points to remember

- Without synchronization concurrent writes to shared context risk silent lost updates.
- Always handle version conflicts by retrying with fresh data.
- The next lesson covers memory management deciding what to keep and forget.

### 14.3 Quick revision

Context synchronization keeps shared data consistent under concurrent access typically using optimistic versioning to detect and prevent silent lost updates. The next lesson covers memory management deciding what to keep and forget as context accumulates.

