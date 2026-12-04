# State Recovery

*AI Engineer › LangGraph › Checkpointing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/state-recovery

Earlier topics in this module used get_state to read the latest checkpoint of a thread. State recovery goes further. get_state_history returns every checkpoint saved for a thread and not just the newest one. You can inspect any point in the conversation's past and you can restart the graph from that point.

This topic closes the Checkpointing module and ties the earlier topics together. Whichever backend stores the checkpoints and however a run resumes the same two moves apply. First look back through the history. Then replay or fork from the checkpoint you need.

![Checkpoint history get_state_history returning every past snapshot in order](../images/state-recovery/1786086530262-686811036.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team got a customer complaint that their order agent had quoted the wrong price. get_state only showed the final wrong total. They used get_state_history to walk through every checkpoint of that thread and found the exact step where a discount node had applied the discount twice. They then forked the thread from the checkpoint just before that node with the corrected total and finished the order without asking the customer to start again.

### 1.2 The business problem

> 💡 **The business problem**
> 
> If you can only see the latest state you cannot tell how the conversation got there. Debugging a wrong outcome after the fact becomes guesswork. Worse a single bad step forces the user to start the whole conversation again.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> get_state_history gives you the full past of a thread for debugging and auditing. Passing an older checkpoint_id lets you replay or fork from a good point so one bad step does not ruin the whole run.

---

## 2. Core Concepts

### 2.1 get_state returns only the latest snapshot

get_state(config) returns one StateSnapshot for the thread. It is the most recent checkpoint. The snapshot has values (the state) and next (the nodes that will run next) and config (which holds the checkpoint_id) and metadata.

### 2.2 get_state_history returns every past snapshot

get_state_history(config) returns every checkpoint saved for the thread. The newest comes first and the oldest comes last. Wrap it in list() and reverse it when you want to read the run from start to finish. You can pass limit to fetch only the most recent few and before to page further back.

### 2.3 What each snapshot tells you

Each snapshot carries metadata with a step number and a source. The source is input for the very first checkpoint and loop for checkpoints written while the graph ran and update when you changed state with update_state. The source is not the node name. To find which node produced a change look at the next field of the older snapshot. If snapshot N has next equal to add_tax then snapshot N+1 holds the state after add_tax ran.

### 2.4 Recovery scenarios beyond simple resuming

Inspecting history is only half of recovery. Every snapshot has its own config with a checkpoint_id. Calling graph.invoke(None, snapshot.config) replays the graph from that checkpoint. Nodes before it are not run again and nodes after it run again. Calling graph.update_state(snapshot.config, new_values) creates a fork. It is a new checkpoint branching from that point with corrected values and you then invoke(None, fork_config) to continue. LangGraph calls this time travel.

| Method | Returns or does |
|---|---|
| get_state(config) | The single latest checkpoint as a StateSnapshot |
| get_state_history(config) | Every checkpoint for the thread with the newest first |
| invoke(None and snapshot.config) | Replays the graph from that past checkpoint |
| update_state(snapshot.config and values) | Creates a forked checkpoint with edited values |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using state recovery**
> 
> - Run a graph with any checkpointer and a thread_id.
> - Call graph.get_state_history(config) for that thread and turn it into a list.
> - Reverse the list and read each snapshot's values and next to see which node changed what.
> - Pick the last good snapshot. Replay with graph.invoke(None, snapshot.config) or fork with graph.update_state(snapshot.config, fixed_values).
> - Continue the fork with graph.invoke(None, fork_config). The old checkpoints stay in history for audit.

![get_state returning just the latest snapshot versus get_state_history returning every snapshot ever saved](../images/state-recovery/1786086532582-471457293.png)

---

## 4. Architecture & System Design

### 4.1 Common recovery use cases

State recovery supports three jobs. Debugging tells you which step went wrong in a specific conversation. Auditing gives a complete record of what the graph saw and produced at each step. Recovery lets you continue from a good checkpoint instead of starting over.

![Recovery scenarios debugging what went wrong auditing a conversation's full history](../images/state-recovery/1786086534750-492299755.png)

---

## 5. Examples

### 5.1 A simple example

A three node graph whose full checkpoint history is printed after it runs. The code is in section 6.

### 5.2 A slightly bigger example

Using history to find which node changed an order total and then replaying and forking from the checkpoint before tax. The code is in section 11.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A financial advisory agent kept full checkpoint history for every conversation. An internal reviewer could later rebuild exactly what the agent showed the customer at each step. When a step was found to be wrong the team forked from the checkpoint before it so the fixed answer and the original record both stayed in history.

---

## 6. Code Implementation

A three node graph that prints its complete checkpoint history from oldest to newest. It runs as shown without any API key.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver


class State(TypedDict):
    value: int


def add_one(state: State) -> dict:
    return {"value": state["value"] + 1}


def double_it(state: State) -> dict:
    return {"value": state["value"] * 2}


def subtract_three(state: State) -> dict:
    return {"value": state["value"] - 3}


builder = StateGraph(State)
builder.add_node("add_one", add_one)
builder.add_node("double_it", double_it)
builder.add_node("subtract_three", subtract_three)
builder.add_edge(START, "add_one")
builder.add_edge("add_one", "double_it")
builder.add_edge("double_it", "subtract_three")
builder.add_edge("subtract_three", END)

graph = builder.compile(checkpointer=InMemorySaver())
config = {"configurable": {"thread_id": "history-demo"}}

graph.invoke({"value": 5}, config=config)

history = list(graph.get_state_history(config))
for snapshot in reversed(history):
    step = snapshot.metadata["step"]
    print(f"step={step} value={snapshot.values.get('value')} next={snapshot.next}")

# Output:
# step=-1 value=None next=('__start__',)
# step=0 value=5 next=('add_one',)
# step=1 value=6 next=('double_it',)
# step=2 value=12 next=('subtract_three',)
# step=3 value=9 next=()
```

One invoke produced five checkpoints. Step -1 is the empty state before the input was written. Step 0 holds the input value 5 and next says add_one runs next. Each later step shows the value after the previous node ran. The last snapshot has an empty next because the graph has finished.

---

## 7. Libraries & Ecosystem

- graph.get_state_history(config) to list every checkpoint of a thread with the newest first.
- StateSnapshot fields values and next and config and metadata and tasks to read what the state was and what would run next.
- graph.invoke(None, snapshot.config) to replay from a past checkpoint.
- graph.update_state(snapshot.config, values) to fork a thread from a past checkpoint.
- Every checkpointer in this module supports history in the same way. InMemorySaver loses it when the process stops so use SQLite or Postgres or Redis when history must survive.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Gives complete visibility into how a conversation reached its current state.
- Makes debugging a wrong outcome after the fact much easier.
- Lets you recover from a bad step by replaying or forking instead of restarting the conversation.
- Supports audit needs that require a traceable record of every step.

### 8.2 Limitations

- Storing every checkpoint for every conversation adds storage cost over time.
- A long running thread produces many checkpoints to sift through.
- Replaying re-runs every node after the checkpoint. LLM calls and tool calls run again and cost money or repeat side effects like sending an email.

### 8.3 Alternatives to consider

For live monitoring rather than after-the-fact inspection Module 21 Observability later in this course covers tracing tools such as LangSmith. To save storage on very long threads some checkpointers can keep only the latest checkpoint per thread and that trades away history for space.

---

## 9. Best Practices

- Use get_state_history when debugging or auditing. It is not something to call on every request.
- Read the next field of the older snapshot to know which node produced a change.
- Prefer forking with update_state over editing the database by hand. The original history stays intact.
- Make nodes with side effects idempotent before you rely on replay in production.
- Set a retention policy for old threads and watch checkpoint storage growth.

---

## 10. Real Company Usage

The LangGraph documentation presents replay and fork as its time travel feature and the LangGraph Studio debugger is built on it. In Studio you can click any past checkpoint of a thread and edit state and rerun from there.

Regulated sectors such as banking and insurance and healthcare need records of what an automated system showed a customer. Full checkpoint history in a durable store like Postgres is one way teams meet that need for agent workflows.

Storage cost and retention are real operational concerns for any high-volume deployment. Many teams delete or archive threads after a fixed number of days and keep longer history only where audit rules require it.

---

## 11. Hands-on Project

This example finds which node changed an order total by comparing neighbouring snapshots. It then replays from the checkpoint before tax and forks with a corrected total. Tax is 18 percent GST.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver


class State(TypedDict):
    order_total: float
    discount_applied: bool


def apply_discount(state: State) -> dict:
    if state["order_total"] > 100:
        return {"order_total": state["order_total"] * 0.9, "discount_applied": True}
    return {"discount_applied": False}


def add_tax(state: State) -> dict:
    return {"order_total": state["order_total"] * 1.18}


builder = StateGraph(State)
builder.add_node("apply_discount", apply_discount)
builder.add_node("add_tax", add_tax)
builder.add_edge(START, "apply_discount")
builder.add_edge("apply_discount", "add_tax")
builder.add_edge("add_tax", END)

graph = builder.compile(checkpointer=InMemorySaver())
config = {"configurable": {"thread_id": "order-debug-1"}}

result = graph.invoke({"order_total": 1500.0, "discount_applied": False}, config=config)
print("Final total:", round(result["order_total"], 2))

history = list(reversed(list(graph.get_state_history(config))))
print("\nWhich node changed what:")
for before, after in zip(history, history[1:]):
    if not before.next:
        continue
    node = before.next[0]
    old_total = before.values.get("order_total")
    new_total = after.values.get("order_total")
    print(f"  {node}: {old_total} -> {round(new_total, 2)}")

print("\nRecovery: go back to the checkpoint before add_tax")
before_tax = next(s for s in history if s.next == ("add_tax",))
print("  saved total there:", before_tax.values["order_total"])

replayed = graph.invoke(None, before_tax.config)
print("  replayed total:", round(replayed["order_total"], 2))

fork_config = graph.update_state(before_tax.config, {"order_total": 1000.0})
forked = graph.invoke(None, fork_config)
print("  forked total with a corrected value:", round(forked["order_total"], 2))
print("  checkpoints now saved:", len(list(graph.get_state_history(config))))

# Output:
# Final total: 1593.0
#
# Which node changed what:
#   __start__: None -> 1500.0
#   apply_discount: 1500.0 -> 1350.0
#   add_tax: 1350.0 -> 1593.0
#
# Recovery: go back to the checkpoint before add_tax
#   saved total there: 1350.0
#   replayed total: 1593.0
#   forked total with a corrected value: 1180.0
#   checkpoints now saved: 8
```

The history shows the discount took 1500 down to 1350 and tax took it to 1593. Replaying from the checkpoint before add_tax gives the same 1593 because nothing changed. The fork sets the total to 1000 at that checkpoint so add_tax produces 1180. The thread now holds eight checkpoints because the replay and the fork added new ones. Nothing old was deleted.

---

## 12. Production Tips & Debugging

- When a final result looks wrong compare each snapshot with the one before it to find the step that changed it.
- Use the next field and metadata step to label each change. Do not rely on metadata source for the node name.
- After a fork call get_state(config) to confirm the thread now points at the new branch.
- Set a retention policy for checkpoint history that balances audit value against storage cost.

> **Common mistake**
> 
> Reading metadata source as the node name. It only says input or loop or update. Another common mistake is forgetting that get_state_history returns the newest checkpoint first and reading the run backwards.

---

## 13. Summary

get_state_history shows every checkpoint saved for a thread. Replay and fork let you restart from any of them. Together they make debugging and auditing and recovery possible without starting a conversation again.

- get_state gives the current state and get_state_history gives the full path that led there with the newest first.
- invoke(None, snapshot.config) replays from a past checkpoint and update_state on that config creates a fork.
- Replay re-runs later nodes so make side effects safe to repeat.
- This completes the Checkpointing module. The next module Human in the Loop starts with interrupt() for pausing a graph to wait for a person.

