# Checkpointing in LangGraph

*AI Engineer › AI Agent Development › Agent Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-checkpointing-in-langgraph

Checkpointing is one of the main reasons teams pick LangGraph. When you compile a graph with a checkpointer the framework saves the full state after every step. Each run belongs to a thread with its own ID. If the process crashes or the run pauses you can load the thread and see exactly where it stopped. You can fix the state and carry on from that step. You built this machinery by hand in **Persistent Agent State**. Here it comes with one setting.

![Four nodes run in order. check_stock and reserve_stock and make_invoice and book_truck. After each one the checkpointer saves the state for thread order-TMK-5531](../images/aad-checkpointing-in-langgraph/overview.png)

*After every node the checkpointer saves the state under the thread ID.*

This lesson shows how LangGraph checkpointing works and which checkpointer to use. You will learn how to resume a crashed run and fix its state first. You will also learn how to look back through every saved step. At the end you will crash an order run in Python and resume it from a SQLite file after a restart.

---

## 1. Understanding Checkpointing in LangGraph

These words come up whenever you save and resume graphs.

- **Checkpointer:** The store that saves state after each step. You pass it to compile.
- **Thread:** One run or conversation. It is named by a thread ID in the config.
- **Checkpoint:** One saved copy of the state with the next nodes to run.
- **get_state:** Returns the latest checkpoint of a thread with its values and next nodes.
- **update_state:** Writes a change to a thread's state as a new checkpoint.
- **Resume:** Calling invoke with None for that thread. The run carries on from its last checkpoint.

> 💡 **Think of It Like This**
> 
> Think of a bank passbook at a branch in Tumakuru. Every deposit and withdrawal is printed as a new line. If the branch computer restarts the passbook still shows the last line and the next clerk carries on from there.
> 
> When a wrong entry is found the clerk does not tear out the page. A correction entry is printed below it. Anyone can still read the full story line by line.
> 
> **The passbook is the thread. Each printed line is a checkpoint. Carrying on from the last line is resuming. The correction entry is update_state.**

---

## 2. A Real Story: The Invoice That Crashed Half Way

Tumakuru district grows a large share of Karnataka's coconuts. Oil mills there sell to traders and food companies in bulk tins.

### 2.1 The Setup

A coconut oil mill in Tumakuru runs an order agent in LangGraph. For each order it checks stock and reserves the tins. Then it makes a GST invoice and books a lorry. The first version had no checkpointer. Each run lived only in memory.

### 2.2 What Went Wrong

A new buyer ordered 400 tins of a new oil grade. The GST rate for that product had not been added. The invoice step crashed and the run was gone. A staff member simply placed the order again. The new run reserved another 400 tins. For two days the stock report showed 800 tins held for one order and other buyers were told stock was short.

![Comparison of two order agents. Without a checkpointer the invoice step crashed on a missing GST rate and the run was lost so restarting reserved 400 tins again and stock showed short for two days. With a SQLite checkpointer the crash left the run saved at make_invoice and the team added the GST rate to the saved state and resumed at the invoice step so stock was reserved once](../images/aad-checkpointing-in-langgraph/order-compare.png)

*Same bug in both. Only the saved run could be fixed and finished.*

### 2.3 Saving Every Step

Developer Kavya Shetty compiled the graph with a SQLite checkpointer and gave every order its own thread.

> 💡 **Step by Step**
> 
> - The graph is compiled with a SqliteSaver that writes to a file.
> - Each order runs with its order number as the thread ID.
> - The run for TMK-5531 crashes inside make_invoice. The checkpoint before it is already saved.
> - After a restart get_state shows the saved log and says make_invoice is next.
> - The team adds a GST rate of 5 percent with update_state.
> - Calling invoke with None picks the thread up. make_invoice runs again and book_truck follows.
> - reserve_stock ran only once across both runs.

---

## 3. Threads and Checkpoints

A handful of calls cover almost everything you will do with checkpoints.

| Call | What It Does |
|---|---|
| compile with checkpointer | Turns on saving after every step |
| config with thread_id | Names the run so it can be found again |
| get_state | Shows the latest values and which nodes run next |
| get_state_history | Lists every checkpoint of the thread from newest to oldest |
| update_state | Adds a change to the state as a new checkpoint |
| invoke with None | Resumes the thread from its latest checkpoint |

Every call that reads or resumes needs the same thread ID. Losing the thread ID is like losing the passbook number. The saved state still exists but nobody can find it.

> **Golden Rule**
> 
> Use a meaningful thread ID such as the order number or the chat ID. You will need it to find and resume the run later.

---

## 4. Choosing a Checkpointer

LangGraph ships several checkpointers. Some come in separate packages.

| Checkpointer | Where State Lives | Use It For |
|---|---|---|
| InMemorySaver | The process memory | Tests and demos. Lost on restart |
| SqliteSaver | A SQLite file | Single machine tools and small apps |
| PostgresSaver | A Postgres database | Production with many servers |

SqliteSaver comes from the `langgraph-checkpoint-sqlite` package and PostgresSaver from `langgraph-checkpoint-postgres`. Production agents behind several servers need a shared database so any server can resume any thread.

Recent LangGraph versions also let you choose when each checkpoint is written with the `durability` option of invoke and stream. The default `"async"` writes the checkpoint while the next step already starts. `"sync"` waits for the write before the next step runs. It is a little slower and the safest choice when the process may be killed without warning. `"exit"` writes only when the run finishes or fails or pauses. It is the fastest but a killed process loses every step of that run.

---

## 5. Resuming and Fixing State

Resuming is simple once you know what happens to each node.

![After a crash in make_invoice the team loads the thread with get_state and fixes the state with update_state. They resume with invoke and None. The run finishes and earlier nodes are not rerun](../images/aad-checkpointing-in-langgraph/resume.png)

*Load the thread and fix the state and resume. Nodes that already finished do not run again.*

- **Finished nodes do not rerun:** check_stock and reserve_stock were saved before the crash. They are skipped on resume.
- **The failed node runs again from its start:** Anything it did before crashing may happen twice. Make such nodes idempotent as **Idempotency in Tool Execution** showed.
- **Fix before resuming:** If bad data caused the crash change it with update_state first. Otherwise the run fails the same way again.

> **Golden Rule**
> 
> Write every node so it is safe to run twice. A crash in the middle of a node means that node will run again on resume.

---

## 6. Looking Back Through History

Because every step is saved you can see how the state changed over the whole run.

- **Read the history:** get_state_history lists every checkpoint with its step number and next nodes.
- **Debug a wrong result:** Find the first checkpoint where a value went wrong. The node just before it is the cause.
- **Replay from a point:** Passing an earlier checkpoint ID in the config runs the graph again from there.
- **Never edit old checkpoints:** update_state adds a new checkpoint so the history stays honest.

In the code the history shows step 3 created by update_state between the crash and the resumed invoice.

---

## 7. Crash and Resume in Python

This example runs an order graph with a SQLite checkpointer. The first run crashes on a missing GST rate. A fresh connection then loads the thread and fixes the state and resumes.

### 7.1 The Full Code

Install with `pip install langgraph langgraph-checkpoint-sqlite` on Python 3.10 or newer.

```python
import operator
import os
import sqlite3
import tempfile
from typing import Annotated, TypedDict

from langgraph.checkpoint.sqlite import SqliteSaver
from langgraph.graph import END, START, StateGraph

CALLS = {"reserve_stock": 0, "make_invoice": 0}


def inr(n):
    s = str(n)
    head, tail = s[:-3], s[-3:]
    parts = []
    while len(head) > 2:
        parts.insert(0, head[-2:])
        head = head[:-2]
    return ",".join(([head] if head else []) + parts + [tail])


class Order(TypedDict):
    order_id: str
    tins: int
    price_per_tin: int
    gst_rate: int
    reserved: bool
    invoice_total: int
    truck: str
    log: Annotated[list, operator.add]


def check_stock(s):
    return {"log": [f"stock ok for {s['tins']} tins"]}


def reserve_stock(s):
    CALLS["reserve_stock"] += 1
    return {"reserved": True, "log": ["stock reserved"]}


def make_invoice(s):
    CALLS["make_invoice"] += 1
    if not s.get("gst_rate"):
        raise KeyError("no GST rate for coconut oil")
    base = s["tins"] * s["price_per_tin"]
    total = base + base * s["gst_rate"] // 100
    return {"invoice_total": total, "log": [f"invoice Rs {inr(total)} with {s['gst_rate']} percent GST"]}


def book_truck(s):
    return {"truck": "KA-06 lorry for Friday", "log": ["truck booked"]}


def build(conn):
    g = StateGraph(Order)
    for name, fn in [("check_stock", check_stock), ("reserve_stock", reserve_stock), ("make_invoice", make_invoice), ("book_truck", book_truck)]:
        g.add_node(name, fn)
    g.add_edge(START, "check_stock")
    g.add_edge("check_stock", "reserve_stock")
    g.add_edge("reserve_stock", "make_invoice")
    g.add_edge("make_invoice", "book_truck")
    g.add_edge("book_truck", END)
    return g.compile(checkpointer=SqliteSaver(conn))


path = os.path.join(tempfile.mkdtemp(), "orders.db")
config = {"configurable": {"thread_id": "order-TMK-5531"}}

conn = sqlite3.connect(path, check_same_thread=False)
app = build(conn)
try:
    app.invoke({"order_id": "TMK-5531", "tins": 400, "price_per_tin": 2650, "gst_rate": 0, "log": []}, config)
except KeyError as e:
    print(f"Run 1 crashed inside make_invoice: {e}")
conn.close()

print("Process restarted with a new connection to the same file")
conn = sqlite3.connect(path, check_same_thread=False)
app = build(conn)
snap = app.get_state(config)
print(f"  saved log: {snap.values['log']}")
print(f"  next node to run: {snap.next}")

app.update_state(config, {"gst_rate": 5})
print("  GST rate of 5 percent added to the saved state")
final = app.invoke(None, config)
print(f"Resumed run finished: {final['log'][-2]} then {final['log'][-1]}")
print(f"reserve_stock ran {CALLS['reserve_stock']} time and make_invoice ran {CALLS['make_invoice']} times")
print()
print("Checkpoint history newest first")
for snap in app.get_state_history(config):
    step = snap.metadata.get("step")
    print(f"  step {step:>2}  next {snap.next or ('done',)}")
conn.close()
```

### 7.2 What You Will See

Save the file as `order_checkpoints.py` and run `python order_checkpoints.py`.

```text
Run 1 crashed inside make_invoice: 'no GST rate for coconut oil'
Process restarted with a new connection to the same file
  saved log: ['stock ok for 400 tins', 'stock reserved']
  next node to run: ('make_invoice',)
  GST rate of 5 percent added to the saved state
Resumed run finished: invoice Rs 11,13,000 with 5 percent GST then truck booked
reserve_stock ran 1 time and make_invoice ran 2 times

Checkpoint history newest first
  step  5  next ('done',)
  step  4  next ('book_truck',)
  step  3  next ('make_invoice',)
  step  2  next ('make_invoice',)
  step  1  next ('reserve_stock',)
  step  0  next ('check_stock',)
  step -1  next ('__start__',)
```

### 7.3 How the Code Works

1. **Order.** The state with order details and a log that keeps every line.
2. **make_invoice.** Raises an error when the GST rate is missing. This stands in for any real crash.
3. **build.** Compiles the graph with a SqliteSaver on the given connection.
4. **The first run.** Crashes and closes its connection like a process that died.
5. **The second connection.** Builds the graph again on the same file and reads the saved state.
6. **update_state and invoke with None.** Fix the rate and resume the same thread.
7. **CALLS.** Counts how often each node ran across both runs.

### 7.4 Try These Changes Yourself

1. Swap SqliteSaver for InMemorySaver and see that the second build finds no saved state for the thread. The memory store died with the first process.
2. Resume without update_state and watch the same crash happen again.
3. Pass the checkpoint ID of step 1 in the config and replay the run from there.

---

## 8. Common Mistakes

Checkpointing is easy to turn on and easy to use badly.

### 8.1 Mistakes Teams Make

- Using InMemorySaver in production and losing every run on restart.
- Using random thread IDs that nobody can find later.
- Starting a fresh run after a crash instead of resuming the old thread.
- Resuming without fixing the data that caused the crash.
- Writing nodes that are unsafe to run twice.
- Storing huge objects in state so every checkpoint is slow and large.

> **Golden Rule**
> 
> After a crash resume the existing thread. Starting a new run repeats every step that already changed the world.

---

## 9. Interview Questions

These questions check whether you can use LangGraph checkpoints in a real system.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| How do you turn on checkpointing? | Pass a checkpointer to compile and a thread ID in the config of each run. |
| How do you resume a crashed run? | Call invoke with None and the same thread ID. |
| Which nodes run again on resume? | Only the node that was running when it failed and those after it. |
| Which checkpointer suits production? | A shared database one such as PostgresSaver. |
| Why use update_state instead of editing the database? | It adds a new checkpoint and keeps the history honest. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- A checkpointer saves state after every node under a thread ID.
- get_state shows where a thread stopped and what runs next.
- update_state fixes data and a call to invoke with None carries on.
- Finished nodes are skipped but the failed node runs again.
- Use a shared database checkpointer in production.

### 10.2 What Comes Next

Checkpoints also let a graph stop on purpose and wait for a person. The next lesson **Interrupts and Human Approval** shows how.

