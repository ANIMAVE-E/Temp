# Nodes, Edges and State Graphs

*AI Engineer › AI Agent Development › Agent Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-nodes-edges-and-state-graphs

A graph with one straight line of nodes is easy. Real agents need more. Some steps can run at the same time. Some steps must wait for several others to finish. Sometimes the number of branches is only known when the run starts. LangGraph handles all of this with a few kinds of edges. It also has strict rules about how parallel branches write to the shared state. Knowing those rules saves you from crashes that only appear when two branches finish together.

![From START the plan node and the fetch_rate node run. Plan sends one read_centre branch for each centre such as Koregaon and Wai and Karad. All branches and fetch_rate join at the quality node which leads to pay and then END](../images/aad-nodes-edges-and-state-graphs/overview.png)

*Plan fans out one branch per centre. The quality node waits for every branch and the rate before pay runs.*

This lesson goes deeper into nodes and edges and the state graph. You will learn fixed edges and parallel edges and joins and dynamic branches with Send. You will also learn why fields written by parallel branches need reducers. At the end you will build a milk payout graph that reads centres in parallel and see the error that appears without a reducer.

---

## 1. Understanding Graph Building Blocks

These words describe how LangGraph runs more than one node at a time.

- **Superstep:** One round of the graph. Every node that is ready runs in the same round.
- **Fan out:** One node leads to several nodes that run in parallel.
- **Join:** A node that waits until several earlier nodes have all finished.
- **Send:** An object that starts one branch of a node with its own input. A list of Sends starts a branch for every item.
- **Parallel write:** Two branches in the same superstep updating the same state field.

> 💡 **Think of It Like This**
> 
> Think of the head cook at a wedding kitchen in Satara. She sends one helper to cut onions and another to grind masala. A third starts the rice. They all work at the same time. The biryani layering waits until every bowl is ready.
> 
> Each helper puts their bowl on the counter next to the others. Nobody swaps out another helper's bowl. If two helpers tried to use the same bowl the cook would stop them.
> 
> **Sending helpers out together is a fan out. Waiting for every bowl is a join. Putting bowls side by side is a reducer. Two helpers fighting over one bowl is a parallel write with no reducer.**

---

## 2. A Real Story: The Evening Payout That Took Too Long

Dairy cooperatives in Satara district pay farmers based on the litres and fat content they deliver at village collection centres.

### 2.1 The Setup

A milk cooperative in Satara runs a payout agent every evening. It reads litres and fat from forty collection centres and fetches the day's rate. It flags low fat and works out the payout. The first version read the centres one after another. The run took about three minutes.

### 2.2 What Went Wrong

A developer made the centre reads run in parallel to save time. Both new branches also wrote a status field. The field had no reducer. The first time two branches finished in the same round LangGraph refused the update and the run stopped. It was late at night and nobody noticed until morning. Farmers got their payout a day late.

![Comparison of two payout graphs. One centre at a time read forty centres in sequence in three minutes and a rushed parallel change had two branches write one status field so the run crashed and payouts slipped a day. Planned parallel branches start one branch per centre and fetch rates at the same time with a join that waits for all and a reducer on every shared list](../images/aad-nodes-edges-and-state-graphs/payout-compare.png)

*Parallel branches made the run fast. Reducers made it safe.*

### 2.3 Planned Branches

The team redesigned the graph with clear fan out and join points and gave every shared list a reducer.

> 💡 **Step by Step**
> 
> - From START two nodes run together. plan and fetch_rate.
> - plan returns one Send for each centre. LangGraph starts a read_centre branch for each.
> - Each branch adds one reading to the readings list. The list has an add reducer.
> - The quality node is a join. It waits for every read_centre branch and for fetch_rate.
> - quality flags any centre with fat below 4.0. Wai is flagged at 3.9.
> - pay works out the total and the run ends. Four waits finish in two rounds instead of four.

---

## 3. Kinds of Edges

Every flow in LangGraph is built from a few kinds of edges.

| Edge | How You Write It | What It Does |
|---|---|---|
| Fixed edge | add_edge from one node to another | The second always runs after the first |
| Parallel start | Several edges from the same node | All targets run in the next round together |
| Join | add_edge with a list of sources | The target waits for every source to finish |
| Dynamic fan out | A conditional edge that returns a list of Sends | One branch per item with its own input |
| Conditional edge | A function that returns the next node name | Picks a path at run time |

Conditional edges get their own lesson next in **Conditional Routing and Cycles**. Here they appear only as the way to return a list of Sends.

---

## 4. How Parallel Rounds Work

LangGraph runs a graph in rounds called supersteps. In each round every node that is ready runs. Their updates are merged into the state at the end of the round.

- **Round one:** plan and fetch_rate both start from START and run together.
- **Round two:** The three read_centre branches sent by plan run together.
- **Round three:** quality runs once every branch and fetch_rate have finished.
- **Round four:** pay runs and the graph ends.

In the code each read waits 0.2 seconds and so does the rate fetch. Run one by one they would take 0.8 seconds. In parallel rounds they take about 0.4 seconds. With forty real centres the saving is far larger.

---

## 5. Writing State From Parallel Branches

Updates from one round are merged together. If two branches write the same field LangGraph needs to know how to combine them.

![Branch A and branch B both write a note field. If the field has a reducer both values are merged. If it has no reducer LangGraph raises InvalidUpdateError and the run stops](../images/aad-nodes-edges-and-state-graphs/parallel-write.png)

*With a reducer both writes are kept. Without one the run stops with an error.*

- **Give shared lists a reducer:** readings and quality flags use an add reducer so every branch's items are kept.
- **Give each branch its own field when possible:** A field written by only one node needs no reducer.
- **Never rely on order:** Branches in one round can finish in any order. Sort results when order matters.

> **Golden Rule**
> 
> Every state field that parallel branches can write must have a reducer. Find these fields before you add a fan out.

---

## 6. Build a Parallel Payout Graph in Python

This example builds the Satara payout graph with Send branches and a join. It then shows the error LangGraph raises when two parallel nodes write one field with no reducer.

### 6.1 The Full Code

Install LangGraph with `pip install langgraph` on Python 3.10 or newer.

```python
import operator
import time
from typing import Annotated, TypedDict

from langgraph.errors import InvalidUpdateError
from langgraph.graph import END, START, StateGraph
from langgraph.types import Send

CENTRES = {"Koregaon": (1840, 4.1), "Wai": (2210, 3.9), "Karad": (2975, 4.3)}
RATE_PER_FAT_LITRE = 9.0


class DayState(TypedDict):
    centres: list
    readings: Annotated[list, operator.add]
    rate: float
    quality_flags: Annotated[list, operator.add]
    payout: int


def plan(state):
    return {}


def fan_out(state):
    return [Send("read_centre", {"centre": c}) for c in state["centres"]]


def read_centre(arg):
    time.sleep(0.2)
    litres, fat = CENTRES[arg["centre"]]
    return {"readings": [(arg["centre"], litres, fat)]}


def fetch_rate(state):
    time.sleep(0.2)
    return {"rate": RATE_PER_FAT_LITRE}


def quality(state):
    flags = [f"{c} fat {f} below 4.0" for c, _, f in state["readings"] if f < 4.0]
    return {"quality_flags": flags}


def pay(state):
    total = sum(litres * fat * state["rate"] for _, litres, fat in state["readings"])
    return {"payout": round(total)}


g = StateGraph(DayState)
g.add_node("plan", plan)
g.add_node("read_centre", read_centre)
g.add_node("fetch_rate", fetch_rate)
g.add_node("quality", quality)
g.add_node("pay", pay)
g.add_edge(START, "plan")
g.add_conditional_edges("plan", fan_out, ["read_centre"])
g.add_edge(START, "fetch_rate")
g.add_edge(["read_centre", "fetch_rate"], "quality")
g.add_edge("quality", "pay")
g.add_edge("pay", END)
app = g.compile()

start = time.time()
out = app.invoke({"centres": list(CENTRES), "readings": [], "quality_flags": []})
took = time.time() - start
for centre, litres, fat in sorted(out["readings"]):
    print(f"  {centre:<9} {litres} litres at fat {fat}")
print(f"Quality flags: {out['quality_flags']}")
lakh = out["payout"] / 100000
print(f"Payout for the day: Rs {lakh:.2f} lakh")
print(f"Four waits of 0.2 s ran in two parallel steps and took {took:.1f} s instead of 0.8 s")
print()


class Clash(TypedDict):
    note: str


bad = StateGraph(Clash)
bad.add_node("a", lambda s: {"note": "from a"})
bad.add_node("b", lambda s: {"note": "from b"})
bad.add_edge(START, "a")
bad.add_edge(START, "b")
bad.add_edge("a", END)
bad.add_edge("b", END)
try:
    bad.compile().invoke({"note": ""})
except InvalidUpdateError as e:
    print("Two parallel nodes wrote one field with no reducer:")
    print(f"  {str(e).splitlines()[0]}")
```

### 6.2 What You Will See

Save the file as `payout_graph.py` and run `python payout_graph.py`.

```text
  Karad     2975 litres at fat 4.3
  Koregaon  1840 litres at fat 4.1
  Wai       2210 litres at fat 3.9
Quality flags: ['Wai fat 3.9 below 4.0']
Payout for the day: Rs 2.61 lakh
Four waits of 0.2 s ran in two parallel steps and took 0.4 s instead of 0.8 s

Two parallel nodes wrote one field with no reducer:
  At key 'note': Can receive only one value per step. Use an Annotated key to handle multiple values.
```

### 6.3 How the Code Works

1. **DayState.** readings and quality_flags have add reducers because many branches write them.
2. **fan_out.** Returns one Send per centre. Each Send carries its own small input.
3. **read_centre.** Receives the Send input and adds one reading.
4. **add_edge with a list.** Makes quality wait for every read_centre branch and for fetch_rate.
5. **pay.** Multiplies litres by fat by the rate and adds it up.
6. **Clash.** A small graph where two branches update one plain field. LangGraph raises InvalidUpdateError.

### 6.4 Try These Changes Yourself

1. Add a fourth centre and check that a fourth branch runs with no other change.
2. Remove the reducer from readings and read the error message.
3. Make fetch_rate wait 1 second and see how the total time changes.

---

## 7. Common Mistakes

Parallel graphs are fast but less forgiving than straight ones.

### 7.1 Mistakes Teams Make

- Adding a fan out without checking which fields the branches write.
- Forgetting the join so a later node runs before all branches finish.
- Assuming branches finish in the order they were sent.
- Passing the whole state into every Send instead of just what the branch needs.
- Making dozens of branches call an API that limits requests per second.
- Testing parallel graphs only with one item so clashes never appear.

> **Golden Rule**
> 
> Test every fan out with several items at once. Clashes and ordering bugs only show up when branches truly overlap.

---

## 8. Interview Questions

These questions check whether you can build parallel flows in LangGraph.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a superstep? | One round of the graph in which every ready node runs together. |
| How do you make a node wait for several others? | Add an edge from a list of source nodes to it. |
| What does Send do? | Starts one branch of a node with its own input. A list of them makes a dynamic fan out. |
| What happens if parallel nodes write one field with no reducer? | LangGraph raises InvalidUpdateError and the run stops. |
| Why sort results from parallel branches? | Branches can finish in any order. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Graphs run in rounds and ready nodes run together.
- Several edges from one node fan out and a list of sources makes a join.
- A list of Sends creates one branch per item at run time.
- Fields written by parallel branches need reducers.
- Never depend on the order parallel branches finish in.

### 9.2 What Comes Next

Graphs also need to choose paths and loop back. The next lesson **Conditional Routing and Cycles** shows how.

