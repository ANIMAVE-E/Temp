# LangGraph Fundamentals

*AI Engineer › AI Agent Development › Agent Frameworks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-langgraph-fundamentals

LangGraph is one of the most widely used agent frameworks. It describes an agent as a graph. Each step is a node and the paths between steps are edges. All nodes share one state that moves through the graph. A node reads the state and returns the fields it wants to change. LangGraph merges those changes and decides which node runs next. This makes even a large agent easy to see and change one step at a time.

![A LangGraph graph runs from START to fetch_lab to grade_lot to price_lot to END. A shared state with the lot and lab values and grade and price and notes is read by every node](../images/aad-langgraph-fundamentals/overview.png)

*Steps are nodes joined by edges. Every node reads and updates one shared state.*

This lesson covers the core pieces of LangGraph. You will learn the state and its schema and nodes and edges and reducers. You will also learn the ways to run a graph and how to see it. At the end you will build a turmeric grading graph and watch every update as it happens. **Nodes, Edges and State Graphs** goes deeper into each piece next.

---

## 1. Understanding LangGraph

These words are the basic vocabulary of LangGraph.

- **State:** The shared data that moves through the graph. Usually a typed dictionary.
- **State schema:** The class that lists the fields of the state and their types.
- **Node:** A function that takes the state and returns a dictionary of the fields it changes.
- **Edge:** A link that says which node runs after which.
- **START and END:** Special markers for where the graph begins and finishes.
- **Reducer:** A rule for merging a node's update into a field. By default a new value replaces the old one.
- **Compile:** The step that checks the wiring of the graph and turns it into something you can run.

> 💡 **Think of It Like This**
> 
> Think of a turmeric processing unit in Sangli. A batch moves on a tray from station to station. Boiling and then drying and then polishing and then grading. Each worker does one job and writes a line on the batch sheet that travels with the tray.
> 
> The conveyor decides where the tray goes next. Nobody at the grading station needs to know how boiling works. They only read what is on the tray and the sheet.
> 
> **Each station is a node. The conveyor is the edges. The tray with its sheet is the state. Adding a line to the sheet instead of rewriting it is a reducer.**

---

## 2. A Real Story: The Function Nobody Could Change

Sangli is one of India's biggest turmeric markets. Traders grade every lot by curcumin and moisture before they quote a price.

### 2.1 The Setup

A turmeric trading firm in Sangli had an agent that reads the lab report for a lot. It grades the lot and suggests a price per quintal. It was written as one large function with a loop and many if blocks. Over two years it grew to about four hundred lines.

### 2.2 What Went Wrong

The quality team asked for a new rule. Grade A now needs moisture at or below ten percent. A developer added it inside the big function. The change moved a variable that the price step depended on. For a week every grade A lot was priced as grade B. Nobody could see the order of the steps without reading the whole function. There was no record of what each step had changed.

![Comparison of one big function and a state graph. The big function mixed reading and grading and pricing so a new moisture rule broke pricing and nobody could see the step order. The state graph has one small function per step with the moisture rule only in the grade node and the graph can be drawn and every update streamed](../images/aad-langgraph-fundamentals/graph-compare.png)

*The grading rules stayed the same. Only the wiring changed.*

### 2.3 Rebuilding as a Graph

Developer Snehal Patil rebuilt the agent in LangGraph. Each step became a node and the state became a typed dictionary.

> 💡 **Step by Step**
> 
> - The state schema lists lot ID and curcumin and moisture and grade and price and notes.
> - fetch_lab reads the lab report and returns curcumin and moisture.
> - grade_lot applies the rules and returns only the grade.
> - price_lot reads the grade and returns only the price.
> - Edges run them in order from START to END.
> - Each node adds a line to notes and a reducer keeps every line.
> - The moisture rule now lives in grade_lot alone. Nothing else can be broken by it.

---

## 3. State and Its Schema

The state is the only way nodes talk to each other. Its schema says which fields exist and how updates to them are merged.

| Field | Type | How Updates Merge |
|---|---|---|
| lot_id | Text | Replaced by the new value |
| curcumin and moisture | Numbers | Replaced by the new value |
| grade | Text | Replaced by the new value |
| price | Whole number | Replaced by the new value |
| notes | List with an add reducer | New items are added to the end |

A node returns only the fields it changes. It never returns the whole state. LangGraph takes the update and merges it field by field using each field's reducer.

![The notes so far hold lab report read. grade_lot returns graded A. The add lists reducer merges them so notes now hold lab report read and graded A](../images/aad-langgraph-fundamentals/reducer.png)

*With an add reducer each node's notes are kept. Without it the last note would replace the rest.*

Reducers are set with `Annotated` in the schema. The common ones add to a list or merge chat messages. Chat agents often use the built in message reducer so new messages are appended.

> **Golden Rule**
> 
> Return only the fields a node changes. Give list fields that many nodes write a reducer so no update is lost.

---

## 4. Nodes and Edges

Nodes are plain Python functions. Edges are added with one line each.

- **add_node:** Registers a function under a name.
- **add_edge:** Says that one node always runs after another.
- **START and END:** Edges from START pick the first node and edges to END finish the run.
- **compile:** Checks the wiring and returns a runnable graph. It fails if there is no edge from START or if an edge points to a node that does not exist. It does not warn about a node that nothing leads to so check the drawing.

Because nodes are plain functions they are easy to test on their own. You can call grade_lot with a dictionary and check the result without running the graph. Branches and loops come from conditional edges which **Conditional Routing and Cycles** covers.

---

## 5. Running a Graph

A compiled graph can be run in a few ways.

| Method | What It Returns | Use It For |
|---|---|---|
| invoke | The final state | Getting a result in one call |
| stream with updates mode | Each node's update as it finishes | Showing progress and logging every step |
| stream with values mode | The full state after each step | Debugging how the state grows |
| get_graph and draw_mermaid | A text drawing of the graph | Reviews and documentation |

Streaming updates is the easiest way to see what each node did. The grading team now logs every update so a wrong price can be traced to the node that caused it.

---

## 6. Build a Grading Graph in Python

This example builds the Sangli grading agent as a LangGraph graph. It streams one lot and invokes another. It then prints the graph as Mermaid text.

### 6.1 The Full Code

Install LangGraph with `pip install langgraph` on Python 3.10 or newer.

```python
import operator
from typing import Annotated, TypedDict

from langgraph.graph import END, START, StateGraph

LAB = {"SG-2291": {"curcumin": 4.6, "moisture": 9.5}, "SG-2292": {"curcumin": 2.8, "moisture": 12.5}}
BASE_PRICE = 14200


class LotState(TypedDict):
    lot_id: str
    curcumin: float
    moisture: float
    grade: str
    price: int
    notes: Annotated[list, operator.add]


def fetch_lab(state: LotState):
    lab = LAB[state["lot_id"]]
    return {"curcumin": lab["curcumin"], "moisture": lab["moisture"], "notes": ["lab report read"]}


def grade_lot(state: LotState):
    if state["curcumin"] >= 4.0 and state["moisture"] <= 10:
        grade = "A"
    elif state["curcumin"] >= 3.0:
        grade = "B"
    else:
        grade = "C"
    return {"grade": grade, "notes": [f"graded {grade}"]}


def price_lot(state: LotState):
    factor = {"A": 1.15, "B": 1.0, "C": 0.85}[state["grade"]]
    price = round(BASE_PRICE * factor / 50) * 50
    return {"price": price, "notes": [f"priced at Rs {price:,} a quintal"]}


builder = StateGraph(LotState)
builder.add_node("fetch_lab", fetch_lab)
builder.add_node("grade_lot", grade_lot)
builder.add_node("price_lot", price_lot)
builder.add_edge(START, "fetch_lab")
builder.add_edge("fetch_lab", "grade_lot")
builder.add_edge("grade_lot", "price_lot")
builder.add_edge("price_lot", END)
graph = builder.compile()

print("Updates as each node finishes for lot SG-2291")
for update in graph.stream({"lot_id": "SG-2291", "notes": []}, stream_mode="updates"):
    for node, change in update.items():
        print(f"  {node:<10} {change}")
print()
final = graph.invoke({"lot_id": "SG-2292", "notes": []})
print(f"Final state for SG-2292: grade {final['grade']} at Rs {final['price']:,} a quintal")
print(f"Notes collected by the reducer: {final['notes']}")
print()
print("The graph as Mermaid text")
print(graph.get_graph().draw_mermaid())
```

### 6.2 What You Will See

Save the file as `turmeric_graph.py` and run `python turmeric_graph.py`.

```text
Updates as each node finishes for lot SG-2291
  fetch_lab  {'curcumin': 4.6, 'moisture': 9.5, 'notes': ['lab report read']}
  grade_lot  {'grade': 'A', 'notes': ['graded A']}
  price_lot  {'price': 16350, 'notes': ['priced at Rs 16,350 a quintal']}

Final state for SG-2292: grade C at Rs 12,050 a quintal
Notes collected by the reducer: ['lab report read', 'graded C', 'priced at Rs 12,050 a quintal']

The graph as Mermaid text
---
config:
  flowchart:
    curve: linear
---
graph TD;
	__start__([<p>__start__</p>]):::first
	fetch_lab(fetch_lab)
	grade_lot(grade_lot)
	price_lot(price_lot)
	__end__([<p>__end__</p>]):::last
	__start__ --> fetch_lab;
	fetch_lab --> grade_lot;
	grade_lot --> price_lot;
	price_lot --> __end__;
	classDef default fill:#f2f0ff,line-height:1.2
	classDef first fill-opacity:0
	classDef last fill:#bfb6fc
```

### 6.3 How the Code Works

1. **LotState.** The schema. notes uses `Annotated` with `operator.add` so lists are joined.
2. **fetch_lab and grade_lot and price_lot.** Three nodes. Each returns only the fields it changes and one note.
3. **builder.** Adds the nodes and the edges from START to END and compiles the graph.
4. **stream.** With updates mode it yields each node's update as soon as that node finishes.
5. **invoke.** Runs the second lot and returns the final state.
6. **draw_mermaid.** Prints the graph so it can be pasted into any Mermaid viewer.

### 6.4 Try These Changes Yourself

1. Remove the reducer from notes and see only the last note survive.
2. Add a node that writes a reply to the trader and put it before END.
3. Change the moisture limit in grade_lot and confirm no other node needs a change.

---

## 7. Common Mistakes

Most LangGraph bugs come from how state is updated.

### 7.1 Mistakes Teams Make

- Returning the whole state from every node and overwriting other nodes' work.
- Forgetting a reducer on a list that several nodes write.
- Putting several steps in one node so the graph hides the real flow.
- Storing large raw data in the state instead of a short summary.
- Testing only the whole graph and never the nodes on their own.
- Never looking at streamed updates when a result is wrong.

> **Golden Rule**
> 
> Keep each node small and give it one job. A graph is only as clear as its nodes.

---

## 8. Interview Questions

These questions check the basics of LangGraph.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a node in LangGraph? | A function that takes the state and returns the fields it changes. |
| What does a reducer do? | Decides how a node's update merges into a field. Such as adding to a list. |
| What happens to a field with no reducer? | The new value replaces the old one. |
| What is the difference between invoke and stream? | invoke returns the final state. stream yields updates as nodes finish. |
| Why are small nodes better? | Each can be tested alone and a change in one cannot break the others. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- LangGraph builds agents as nodes and edges around one shared state.
- Nodes return only the fields they change.
- Reducers decide how updates merge. Lists often need an add reducer.
- invoke gives the final state and stream gives updates step by step.
- Graphs can be drawn as Mermaid for review.

### 9.2 What Comes Next

Real graphs have parallel steps and richer state. The next lesson **Nodes, Edges and State Graphs** looks at each piece in more depth.

