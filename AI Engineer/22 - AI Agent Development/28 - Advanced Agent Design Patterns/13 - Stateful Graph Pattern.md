# Stateful Graph Pattern

*AI Engineer › AI Agent Development › Advanced Agent Design Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-stateful-graph-pattern

Simple agents fit in a loop. As they grow they gather branches and retries and loops back for revisions. The code turns into nested ifs that nobody can follow. Progress lives in local variables and is lost on any crash. **The stateful graph pattern** draws the agent as a graph. Each node is a small step that reads a shared state and returns changes to it. Edges say which node comes next and some edges check the state to choose a branch. The engine saves a checkpoint after every node. A crash resumes from the last checkpoint. A step limit stops loops that never end. Frameworks like LangGraph are built on this idea but the pattern itself is simple.

![Take order leads to a check of stock. When in stock quote a price. Otherwise ask the artisan and then quote. If the buyer agrees confirm. If not quote again](../images/aad-stateful-graph-pattern/overview.png)

*The agent drawn as nodes and edges.*

This lesson covers the parts of a stateful graph and how to design state. It also covers loops and limits and checkpoints. A Python example then builds a small graph engine for embroidery orders with a crash and a step limit.

---

## 1. Understanding Stateful Graphs

These words describe an agent built as a graph.

- **Node:** A step that reads state and returns updates.
- **Edge:** A link that says which node runs next.
- **Conditional edge:** An edge that reads the state to choose where to go.
- **State:** The shared data every node reads and updates.
- **Checkpoint:** A saved copy of state and the next node after a step.
- **Step limit:** The most nodes a run may execute.

> 💡 **Think of It Like This**
> 
> Think of the order board at a rumal embroidery cooperative in Chamba. It has boxes for take order and check stock and ask artisan and quote and buyer reply and confirm. Arrows join the boxes and some arrows say yes or no.
> 
> Each order has a card that moves from box to box. Every person writes on the card and puts it on the next box. If the office closes the card stays on its box for tomorrow.
> 
> **The boxes are nodes. Arrows are edges. The card is the state and leaving it on its box is the checkpoint.**

---

## 2. A Real Story: The Tangled Order Agent

Chamba is a hill town on the Ravi in Himachal Pradesh. It is famous for the Chamba rumal with fine embroidery on both sides of the cloth.

### 2.1 The Setup

An embroidery cooperative in Chamba used an agent to take orders for rumals. It checked stock and asked artisans when needed and quoted prices and handled buyer replies. Secretary Kamla Devi Thakur wanted orders handled without staff writing every message. Developer Rohit Pathania wrote the agent as one function with nested ifs.

### 2.2 What Went Wrong

Buyers began asking for revised prices so Rohit added a loop. The function grew to hundreds of lines. When the server restarted during a revision all progress was lost. The agent started over and sent the buyer a fresh quote with the old price.

One buyer received two quotes with different prices and cancelled. Nobody could easily see which path an order had taken.

![Nested ifs and loops grew. A new revision step was added. A crash lost all progress. The buyer was quoted twice and lost](../images/aad-stateful-graph-pattern/tangle.png)

*Hidden control flow and no saved state.*

### 2.3 Drawing the Agent

Rohit rebuilt the agent as a stateful graph.

> 💡 **Step by Step**
> 
> - Each step became a node that returned changes to the state.
> - Edges joined the nodes and two of them checked the state.
> - The state held quantity and price and revisions and the path taken.
> - A checkpoint was saved after every node.
> - After a crash the run resumed from the saved node and state.
> - A step limit and a revision limit stopped endless haggling.

---

## 3. Parts of a Stateful Graph

Four parts make the whole pattern.

![A stateful graph has shared state and nodes that update state and edges with conditions and a checkpoint after every node](../images/aad-stateful-graph-pattern/parts.png)

*Small parts with clear jobs.*

| Part | Job |
|---|---|
| State | Holds everything the run knows |
| Nodes | Do one step and return changes |
| Edges | Choose the next node |
| Engine | Runs nodes and saves checkpoints |

> **Golden Rule**
> 
> Keep every node small and make it return only the changes it makes. Small nodes are easy to test and a crash between them loses little.

---

## 4. Designing the State

Good state makes the rest simple.

- **Only what is needed:** Inputs and results and counters.
- **Plain data:** So it can be saved and loaded.
- **Counters for loops:** Such as revisions so edges can stop them.
- **Path record:** The nodes visited help debugging.
- **No secrets:** Checkpoints are stored and read later.

---

## 5. Loops and Limits

Graphs make loops easy and that is a risk.

| Guard | What It Stops |
|---|---|
| Loop counter in state | One loop running too often |
| Step limit in engine | Any run that never ends |
| Interrupt node | Actions that need a person |
| Clear end node | Runs that stop in the wrong place |

---

## 6. A Stateful Graph in Python

This example builds a tiny graph engine. Nodes are functions and edges are names or functions that read the state. A checkpoint is saved after every node. The order graph takes an order and checks stock and may ask an artisan. It then quotes and loops on buyer replies for up to two revisions. Four runs show a simple order and a haggled one and a crash and resume and a step limit.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. A list stands in for the checkpoint store.

```python
import copy

END = "END"


class Graph:
    def __init__(self):
        self.nodes = {}
        self.edges = {}

    def node(self, name, fn):
        self.nodes[name] = fn

    def edge(self, src, route):
        self.edges[src] = route

    def run(self, state, start, store, max_steps=12, crash_at=None):
        current = start
        steps = 0
        while current != END:
            steps += 1
            if steps > max_steps:
                state["status"] = "stopped at step limit"
                break
            if current == crash_at:
                raise RuntimeError(f"process crashed in {current}")
            state.update(self.nodes[current](state))
            state["path"].append(current)
            route = self.edges[current]
            current = route(state) if callable(route) else route
            store.append({"next": current, "state": copy.deepcopy(state)})
        return state


def take_order(s):
    return {"item": "Chamba rumal", "qty": s["qty"]}


def check_stock(s):
    return {"in_stock": s["qty"] <= 3}


def ask_artisan(s):
    return {"days": 12}


def quote(s):
    price = 4500 * s["qty"] - 500 * s["revisions"]
    return {"price": price}


def buyer_reply(s):
    wants_less = s["revisions"] < s["haggles"]
    return {"accepted": not wants_less, "revisions": s["revisions"] + (1 if wants_less else 0)}


def confirm(s):
    return {"status": f"confirmed at Rs {s['price']}" + (f" ready in {s['days']} days" if s.get("days") else "")}


def build():
    g = Graph()
    for name, fn in [("take_order", take_order), ("check_stock", check_stock), ("ask_artisan", ask_artisan),
                     ("quote", quote), ("buyer_reply", buyer_reply), ("confirm", confirm)]:
        g.node(name, fn)
    g.edge("take_order", "check_stock")
    g.edge("check_stock", lambda s: "quote" if s["in_stock"] else "ask_artisan")
    g.edge("ask_artisan", "quote")
    g.edge("quote", "buyer_reply")
    g.edge("buyer_reply", lambda s: "confirm" if s["accepted"] or s["revisions"] >= 2 else "quote")
    g.edge("confirm", END)
    return g


def fresh(qty, haggles):
    return {"qty": qty, "haggles": haggles, "revisions": 0, "path": []}


def main():
    g = build()
    store = []
    out = g.run(fresh(2, 0), "take_order", store)
    print("Order of 2 with no haggling")
    print("  path:", " > ".join(out["path"]))
    print("  result:", out["status"])
    print()
    store = []
    out = g.run(fresh(5, 1), "take_order", store)
    print("Order of 5 with one round of haggling")
    print("  path:", " > ".join(out["path"]))
    print("  result:", out["status"])
    print()
    store = []
    try:
        g.run(fresh(5, 1), "take_order", store, crash_at="buyer_reply")
    except RuntimeError as exc:
        print("Crash:", exc)
    last = store[-1]
    print(f"  checkpoints saved {len(store)}  resume at {last['next']}")
    out = g.run(last["state"], last["next"], store)
    print("  path after resume:", " > ".join(out["path"]))
    print("  result:", out["status"])
    print()
    out = g.run(fresh(2, 9), "take_order", [], max_steps=6)
    print("Buyer who never agrees with a 6 step limit")
    print("  path:", " > ".join(out["path"]))
    print("  result:", out["status"])


main()
```

### 6.2 What You Will See

Save the file as stateful_graph.py and run `python stateful_graph.py`.

```text
Order of 2 with no haggling
  path: take_order > check_stock > quote > buyer_reply > confirm
  result: confirmed at Rs 9000

Order of 5 with one round of haggling
  path: take_order > check_stock > ask_artisan > quote > buyer_reply > quote > buyer_reply > confirm
  result: confirmed at Rs 22000 ready in 12 days

Crash: process crashed in buyer_reply
  checkpoints saved 4  resume at buyer_reply
  path after resume: take_order > check_stock > ask_artisan > quote > buyer_reply > quote > buyer_reply > confirm
  result: confirmed at Rs 22000 ready in 12 days

Buyer who never agrees with a 6 step limit
  path: take_order > check_stock > quote > buyer_reply > quote > buyer_reply
  result: stopped at step limit
```

### 6.3 How the Code Works

1. **Graph.run.** Runs a node and applies its changes and picks the next node and saves a checkpoint.
2. **Nodes.** Small functions such as check_stock and quote that return updates.
3. **Conditional edges.** Lambdas that read the state and name a node.
4. **crash_at.** Raises an error inside a node to show recovery.
5. **max_steps.** Stops a run that takes more steps than allowed.

Look at the order of five. It went through ask_artisan and looped once through quote and buyer_reply before confirming at Rs 22,000. In the crash run four checkpoints were saved. The engine resumed at buyer_reply with the saved state and reached the same result with no second fresh quote. The last run stopped at the six step limit.

### 6.4 Try These Changes Yourself

1. Add a payment node between confirm and the end.
2. Raise the revision limit to three and run the haggled order.
3. Print the checkpoint list after the crash run.

### 6.5 The Same Graph in LangGraph

LangGraph gives you the engine so you write only the state and nodes and edges. The state is a `TypedDict`. Each node returns a dict of changes. `add_conditional_edges` takes a function that reads the state and names the next node. A checkpointer saves state after every step under a `thread_id`. The `recursion_limit` in the run config plays the role of max_steps. The example needs the langgraph package and makes no model calls.

```python
from typing import TypedDict

from langgraph.checkpoint.memory import InMemorySaver
from langgraph.errors import GraphRecursionError
from langgraph.graph import END, START, StateGraph


class OrderState(TypedDict, total=False):
    qty: int
    haggles: int
    revisions: int
    in_stock: bool
    price: int
    accepted: bool
    status: str


def check_stock(s: OrderState) -> dict:
    return {"in_stock": s["qty"] <= 3}


def ask_artisan(s: OrderState) -> dict:
    return {"status": "artisan asked"}


def quote(s: OrderState) -> dict:
    return {"price": 4500 * s["qty"] - 500 * s["revisions"]}


def buyer_reply(s: OrderState) -> dict:
    wants_less = s["revisions"] < s["haggles"]
    return {"accepted": not wants_less, "revisions": s["revisions"] + (1 if wants_less else 0)}


def confirm(s: OrderState) -> dict:
    return {"status": f"confirmed at Rs {s['price']}"}


builder = StateGraph(OrderState)
builder.add_node("check_stock", check_stock)
builder.add_node("ask_artisan", ask_artisan)
builder.add_node("quote", quote)
builder.add_node("buyer_reply", buyer_reply)
builder.add_node("confirm", confirm)
builder.add_edge(START, "check_stock")
builder.add_conditional_edges("check_stock", lambda s: "quote" if s["in_stock"] else "ask_artisan", ["quote", "ask_artisan"])
builder.add_edge("ask_artisan", "quote")
builder.add_edge("quote", "buyer_reply")
builder.add_conditional_edges("buyer_reply", lambda s: "confirm" if s["accepted"] or s["revisions"] >= 2 else "quote", ["confirm", "quote"])
builder.add_edge("confirm", END)
graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "rumal-order-17"}}
out = graph.invoke({"qty": 5, "haggles": 1, "revisions": 0}, config)
print("result:", out["status"])
history = list(graph.get_state_history(config))
print("checkpoints saved:", len(history))

try:
    graph.invoke({"qty": 2, "haggles": 9, "revisions": 0}, {"configurable": {"thread_id": "never-agrees"}, "recursion_limit": 4})
except GraphRecursionError:
    print("stopped: recursion limit of 4 steps reached")
```

```text
result: confirmed at Rs 22000
checkpoints saved: 9
stopped: recursion limit of 4 steps reached
```

The order of five reaches the same Rs 22,000 as the hand made engine. Seven nodes ran but nine checkpoints were saved because LangGraph also records the input before the first node. You can read them with `get_state_history` to see the path an order took. The buyer who never agrees is stopped by the recursion limit with a `GraphRecursionError`. In production swap `InMemorySaver` for a database checkpointer so a crash or restart resumes from the last saved step.

---

## 7. Common Mistakes

These mistakes bring back the tangle that graphs are meant to clear up.

### 7.1 Mistakes Teams Make

- Huge nodes that do many things.
- Nodes that change state they do not own.
- Loops with no counter.
- No step limit in the engine.
- State that cannot be saved as plain data.
- No record of the path taken.

> **Golden Rule**
> 
> Put a counter in the state for every loop and a step limit in the engine. A graph with a loop and no limit can run until the budget is gone.

---

## 8. Interview Questions

These questions check whether you understand stateful graphs.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does a node do? | Reads state and returns updates. |
| What is a conditional edge? | An edge that picks the next node from the state. |
| Why save a checkpoint per step? | So a crash resumes from the last finished step. |
| How are loops kept safe? | A counter in state and a step limit in the engine. |
| What should state hold? | Plain data needed by the nodes. |
| Why record the path? | To see which way a run went when debugging. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Draw the agent as nodes and edges.
- Keep nodes small.
- Store plain shared state.
- Save state after each step.
- Limit loops and steps.

### 9.2 What Comes Next

Real systems mix several patterns. The next lesson **Combining Multiple Design Patterns** covers joining them into one design.

