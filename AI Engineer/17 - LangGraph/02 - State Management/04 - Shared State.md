# Shared State

*AI Engineer › LangGraph › State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/shared-state

By default every node in a LangGraph graph reads from and writes to the same state. There is no separate memory for each node. This shared state is exactly what lets one node pass its output to the next without any manual wiring.

Understanding shared state explains why LangGraph never asks you to pass data between nodes directly. The graph carries the state and every node reads what it needs and returns what it produces. This lesson also covers the two places where sharing goes wrong. One is two nodes writing the same field. The other is a node changing the state object in place instead of returning an update.

![Two nodes both reading from and writing to the same shared state object](../images/shared-state/1786063638828-48119469.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Divya was new to LangGraph and tried to call analyze(search_output) from inside her search node as she would in normal Python. The graph ran analyze twice and the trace made no sense. Her mentor showed her that nodes never call each other. search returns {"search_results": ...} and the edge to analyze makes LangGraph run analyze next with the updated state. Once she removed the direct call the graph ran each node exactly once.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Without shared state every edge would need custom glue code to move outputs into inputs. Adding one new step to a research pipeline would mean changing the function signatures of the steps around it. Shared state lets a team add or reorder nodes without touching the others.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Shared state removes manual wiring between nodes. It also creates a contract that every node depends on. Knowing who writes which field and how LangGraph handles two writes to the same field is what keeps a growing graph predictable.

---

## 2. Core Concepts

### 2.1 One state for the whole graph

You define the state once with TypedDict or Pydantic or a dataclass as the last three topics showed. LangGraph stores each field as a separate channel and builds the state view that each node receives from those channels. Advanced graphs can also declare separate input and output schemas with StateGraph(State, input_schema=..., output_schema=...) but every node still works on the same underlying channels.

### 2.2 Every node sees the full state

A node receives the whole current state and not only the fields it cares about. It can read any field including ones written by nodes far earlier in the graph. Fields that nobody has written yet are simply missing so read them with state.get if a node may run before they are set.

### 2.3 A node returns only a partial update

A node does not return the whole state. It returns a dict with just the fields it changed. LangGraph merges that dict into the shared state at the end of the step. Changing the state object in place inside a node is not a supported way to update it. Reassigning a key that way is lost and mutating a list in place can leak into the state in ways that are hard to reason about.

### 2.4 Two writes to the same field

If nodes in different steps write the same field the later write replaces the earlier one. Nothing warns you. If two nodes in the same step write the same field and that field has no reducer LangGraph raises InvalidUpdateError because it cannot pick one value. A reducer which the Reducers topic covers tells LangGraph how to combine such writes. The simplest way to avoid both problems is to give each field one owner node.

| Situation | What Happens |
|---|---|
| Node reads a field | It sees the value merged at the end of the previous step |
| Node returns a partial dict | Only those fields change |
| Two nodes in different steps write one field | The later write replaces the earlier one silently |
| Two nodes in the same step write one field without a reducer | InvalidUpdateError |
| Node changes the state object in place | Unsupported and unreliable |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow shared state across nodes**
> 
> - Define one state shape for the whole graph.
> - Each node function takes the full state as its argument.
> - Each node returns only the fields it changed.
> - LangGraph merges the returned fields into the shared state at the end of the step.
> - The next node reads the merged state.

![Every node reading the full state and returning only a partial update](../images/shared-state/1786063640853-303881538.png)

---

## 4. Architecture & System Design

### 4.1 Field ownership pattern

A well designed graph has each state field written by exactly one node even though every node can read every field. In the diagram search owns search_results and summarize owns summary. When a field has one owner you always know where to look when its value is wrong.

![Shared state with search_results owned by the search node and summary owned by the summarize node](../images/shared-state/1786063642455-235967814.png)

### 4.2 Treat the state as an internal API

Once several people work on a graph the state class becomes a contract between them. Renaming a field breaks every node that reads it. Name fields after what they hold such as web_result rather than data. Keep the list of fields small and focused and review changes to it carefully.

---

## 5. Examples

### 5.1 A simple example

Two nodes share one state. The second node reads a field written by the first and prints the keys it can see.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    city: str
    weather: str
    advice: str

def get_weather(state: State) -> dict:
    return {"weather": f"36 C and humid in {state['city']}"}

def give_advice(state: State) -> dict:
    print("give_advice can read:", sorted(state.keys()))
    return {"advice": f"Carry water. It is {state['weather']}."}

builder = StateGraph(State)
builder.add_node("get_weather", get_weather)
builder.add_node("give_advice", give_advice)
builder.add_edge(START, "get_weather")
builder.add_edge("get_weather", "give_advice")
builder.add_edge("give_advice", END)
graph = builder.compile()

print(graph.invoke({"city": "Chennai"}))
```

Output:

```text
give_advice can read: ['city', 'weather']
{'city': 'Chennai', 'weather': '36 C and humid in Chennai', 'advice': 'Carry water. It is 36 C and humid in Chennai.'}
```

give_advice saw city and weather. advice did not exist yet because give_advice itself writes it.

### 5.2 A slightly bigger example

Three nodes in a row all write the status field. The stream shows each write and the final state keeps only the last one.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    order_id: str
    status: str

def validate(state: State) -> dict:
    return {"status": "validated"}

def charge(state: State) -> dict:
    return {"status": "charged"}

def ship(state: State) -> dict:
    return {"status": "shipped"}

builder = StateGraph(State)
builder.add_node("validate", validate)
builder.add_node("charge", charge)
builder.add_node("ship", ship)
builder.add_edge(START, "validate")
builder.add_edge("validate", "charge")
builder.add_edge("charge", "ship")
builder.add_edge("ship", END)
graph = builder.compile()

for update in graph.stream({"order_id": "ORD-7"}, stream_mode="updates"):
    print(update)
print(graph.invoke({"order_id": "ORD-7"}))
```

Output:

```text
{'validate': {'status': 'validated'}}
{'charge': {'status': 'charged'}}
{'ship': {'status': 'shipped'}}
{'order_id': 'ORD-7', 'status': 'shipped'}
```

This is fine when status is meant to hold only the latest stage. If you needed the full history you would use a list field with a reducer instead.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A research assistant graph has a search node that writes raw results and an analysis node that reads them and writes insights. A report node reads both and writes the final summary. All three share one state with no direct calls between them. When the team later added a fact check node between analysis and report they only added the node and two edges. No existing node changed.

---

## 6. Code Implementation

Three nodes share one state and each reads what earlier nodes produced. Only query is passed to invoke because the other fields are filled by the nodes.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    query: str
    search_results: str
    insights: str
    report: str

def search(state: State) -> dict:
    return {"search_results": f"Results for: {state['query']}"}

def analyze(state: State) -> dict:
    return {"insights": f"Key insight from: {state['search_results']}"}

def report(state: State) -> dict:
    return {"report": f"Report using: {state['insights']} and {state['search_results']}"}

builder = StateGraph(State)
builder.add_node("search", search)
builder.add_node("analyze", analyze)
builder.add_node("report", report)
builder.add_edge(START, "search")
builder.add_edge("search", "analyze")
builder.add_edge("analyze", "report")
builder.add_edge("report", END)

graph = builder.compile()
result = graph.invoke({"query": "market trends"})
print(result["report"])
```

Output:

```text
Report using: Key insight from: Results for: market trends and Results for: market trends
```

report read insights from analyze and search_results from search even though neither node passed anything to it directly.

---

## 7. Libraries & Ecosystem

- StateGraph stores the shared state as channels and merges node updates at the end of each step.
- langgraph.errors.InvalidUpdateError is raised when two nodes in one step write the same field without a reducer.
- TypedDict and Pydantic and dataclass state all share state the same way.
- typing.Annotated attaches reducers to fields. The Reducers topic later in this module covers it.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- No manual wiring between nodes. Every node reads and writes the same state.
- A new node can read existing fields without changes to earlier nodes.
- The graph definition stays focused on flow rather than on passing data.

### 8.2 Limitations

- Two nodes in different steps writing one field overwrite each other silently.
- Two nodes in the same step writing one field without a reducer fail with InvalidUpdateError.
- A large state with many vaguely named fields becomes hard to follow as the graph grows.

### 8.3 Alternatives to consider

When several nodes really must write one field use a reducer as the Reducers topic later in this module explains. When a part of the graph needs its own private working data a subgraph with its own state is often cleaner. The Subgraphs module covers that.

---

## 9. Best Practices

- Give each state field one clear owner node wherever possible.
- Always return updates as a dict. Never change the state object in place.
- Give parallel nodes separate output fields and combine them in a later node.
- Keep field names specific such as web_result and docs_result rather than result.

---

## 10. Real Company Usage

The LangGraph documentation describes state as the shared data structure that every node reads and updates. It uses reducers for fields such as messages that many nodes add to.

Multi step pipelines such as research and report generation use shared state to move data between search and analysis and writing without glue code.

Teams that work on large graphs together often review changes to the state class with the same care as changes to a public API because every node depends on it.

---

## 11. Hands-on Project

This project shows the parallel write problem and its fix. Two nodes run in the same step. First both write a shared result field and the graph fails. Then each writes its own field and a combine node merges them.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.errors import InvalidUpdateError

class State(TypedDict):
    query: str
    result: str
    web_result: str
    docs_result: str
    answer: str

def web_shared(state: State) -> dict:
    return {"result": "from the web"}

def docs_shared(state: State) -> dict:
    return {"result": "from internal docs"}

clash = StateGraph(State)
clash.add_node("web", web_shared)
clash.add_node("docs", docs_shared)
clash.add_edge(START, "web")
clash.add_edge(START, "docs")
try:
    clash.compile().invoke({"query": "leave policy"})
except InvalidUpdateError as e:
    print("InvalidUpdateError:", str(e).splitlines()[0])

def web_owned(state: State) -> dict:
    return {"web_result": f"web says: {state['query']}"}

def docs_owned(state: State) -> dict:
    return {"docs_result": f"docs say: {state['query']}"}

def combine(state: State) -> dict:
    return {"answer": f"{state['web_result']} | {state['docs_result']}"}

fixed = StateGraph(State)
fixed.add_node("web", web_owned)
fixed.add_node("docs", docs_owned)
fixed.add_node("combine", combine)
fixed.add_edge(START, "web")
fixed.add_edge(START, "docs")
fixed.add_edge("web", "combine")
fixed.add_edge("docs", "combine")
fixed.add_edge("combine", END)
print(fixed.compile().invoke({"query": "leave policy"})["answer"])
```

Output:

```text
InvalidUpdateError: At key 'result': Can receive only one value per step. Use an Annotated key to handle multiple values.
web says: leave policy | docs say: leave policy
```

Next run this short script to see why in place changes are unreliable. The reassigned count is lost but the appended list item leaks through. Neither behaviour is something to rely on.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    count: int
    items: list

def mutate_in_place(state: State) -> dict:
    state["count"] = 99
    state["items"].append("sneaky")
    return {}

builder = StateGraph(State)
builder.add_node("mutate", mutate_in_place)
builder.add_edge(START, "mutate")
builder.add_edge("mutate", END)
print(builder.compile().invoke({"count": 0, "items": []}))
```

Output:

```text
{'count': 0, 'items': ['sneaky']}
```

---

## 12. Production Tips & Debugging

- If a field seems to disappear between nodes check whether the node that should set it actually returned it in its update dict.
- If you see InvalidUpdateError find the two nodes in the same step that write the named key. Split the field or add a reducer.
- If a value changes unexpectedly trace the run with stream_mode="updates" to see which node wrote it.
- If list fields grow in strange ways look for a node that appends to state in place instead of returning a new list.

> **Common mistake**
> 
> Passing data between nodes by calling one node function from another or by changing the state object in place. Nodes should only communicate by returning updates to the shared state.

---

## 13. Summary

Shared state is the single state that every node in a graph reads from and writes to. It removes the need for manual wiring between nodes.

- Every node sees the full state and returns only a partial update that LangGraph merges at the end of the step.
- Later writes replace earlier ones and parallel writes to one field without a reducer raise InvalidUpdateError.
- The next topic covers State Updates and looks closely at how that merging works.

