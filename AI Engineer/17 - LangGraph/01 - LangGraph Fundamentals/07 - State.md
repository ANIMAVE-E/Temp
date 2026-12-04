# State

*AI Engineer › LangGraph › LangGraph Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/state

Every example so far used a TypedDict called State without explaining it fully. This topic does that. State is the shared data that flows through the graph. Every node reads from it and writes to it.

How state updates are merged is the most important rule in LangGraph. Get it right now and later topics on messages and memory and checkpointing will be much easier. The State Management module goes deeper into advanced patterns later in this track.

![A TypedDict schema defining the genuine shared state flowing through every node](../images/state/1786062914343-251682014.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A travel startup built a trip planner with five steps. Parse the request. Find trains. Find hotels. Check the budget. Write the plan. The last step needed the original request from step one and the results from steps two and three. In their first version each function passed values to the next by hand and every new field meant editing five function signatures. With LangGraph they put all of it in one state object. Each node reads what it needs and writes what it produces. Adding a new field now means one new line in the State class.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Passing values between many functions by hand is fragile. One missing argument breaks a step far down the line and the bug is hard to trace. As workflows grow the plumbing code grows faster than the useful code.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> State is the single object every node shares. Any node can read what an earlier node produced. Nodes stay small because they return only what they change and LangGraph handles the rest.

---

## 2. Core Concepts

### 2.1 Defining the state shape

You describe the state with a TypedDict from Python's typing module. Each key is a field and each annotation is its type. This is similar to a Pydantic model that defines a request body in the FastAPI part of this course. You pass the class to StateGraph(State) so LangGraph knows which fields exist.

### 2.2 Reading state inside a node

Each node receives the current state as a plain dict. It reads the fields it needs such as state["question"]. A field that no one has written yet is simply missing. Use state.get("field") when a field may not be set.

### 2.3 Returning an update and not the whole state

A node returns a dict with only the fields it wants to change. LangGraph merges that dict into the existing state. By default each returned key overwrites the old value and all other keys stay as they were. You do not need to copy the rest of the state with {**state}.

### 2.4 State flows forward through the graph

Each node sees the state as updated by every node that ran before it. If two nodes write the same key the later write wins. When invoke finishes it returns the final state as a dict. You also do not need to pass every field in the input. Fields you leave out stay unset until a node writes them.

| What a node does | Effect on state |
|---|---|
| Reads a field | Sees the latest value written by any earlier node |
| Returns {"answer": "..."} | Only answer changes and every other field is kept |
| Returns {} or None | Nothing changes |
| Writes a key another node also wrote | The later write replaces the earlier one by default |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow working with state**
> 
> - List every piece of data the workflow needs and produces.
> - Write a TypedDict with one field per item.
> - Pass that class to StateGraph.
> - In each node read only the fields you need.
> - Return a dict with only the fields that node changes.
> - LangGraph merges the update and hands the new state to the next node.

![Node A reading and updating state node B reading that update and updating further](../images/state/1786062916401-75797379.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Think of state as a shared notebook. Node A writes on one page. Node B reads that page and writes on another. Each field in LangGraph is stored in its own slot called a channel. When a node returns an update LangGraph applies each key to its channel. The default rule for a channel is overwrite. The State Management module shows how a reducer can change that rule so that a list grows instead of being replaced. That is how chat messages pile up in later modules.

![A node returning a partial dict genuinely merged into the existing state](../images/state/1786062918090-296952858.png)

---

## 5. Examples

### 5.1 A simple example

Two nodes write the same field. The second node reads what the first wrote and replaces it. The name field is never touched so it survives unchanged.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    name: str
    greeting: str

def make_greeting(state: State) -> dict:
    return {"greeting": f"Hello {state['name']}"}

def shout(state: State) -> dict:
    return {"greeting": state["greeting"].upper() + "!"}

builder = StateGraph(State)
builder.add_node("make_greeting", make_greeting)
builder.add_node("shout", shout)
builder.add_edge(START, "make_greeting")
builder.add_edge("make_greeting", "shout")
builder.add_edge("shout", END)

print(builder.compile().invoke({"name": "Meera"}))

# Output:
# {'name': 'Meera', 'greeting': 'HELLO MEERA!'}
```

### 5.2 A slightly bigger example

Three nodes and four fields. The last node reads the original question plus values written by two different earlier nodes. No function passes anything to another by hand.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    question: str
    city: str
    temperature: int
    answer: str

def extract_city(state: State) -> dict:
    return {"city": state["question"].split()[-1].strip("?")}

def fetch_weather(state: State) -> dict:
    readings = {"Chennai": 34, "Shimla": 12}
    return {"temperature": readings.get(state["city"], 25)}

def write_answer(state: State) -> dict:
    return {"answer": f"You asked: {state['question']} It is {state['temperature']} C in {state['city']}."}

builder = StateGraph(State)
builder.add_sequence([extract_city, fetch_weather, write_answer])
builder.add_edge(START, "extract_city")
builder.add_edge("write_answer", END)

print(builder.compile().invoke({"question": "How hot is it in Chennai?"})["answer"])

# Output:
# You asked: How hot is it in Chennai? It is 34 C in Chennai.
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A research assistant agent keeps the user's original question in state for the whole run. Middle nodes add search results and summaries. The final node uses the original question to make sure the answer stays on topic even after several search rounds. Without shared state the question would have to be threaded through every function by hand.

---

## 6. Code Implementation

A three field state. The input sets only question. search adds search_results and answer reads both fields to build its reply. The printed result shows all three fields in the final state.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    question: str
    search_results: str
    answer: str

def search(state: State) -> dict:
    return {"search_results": f"3 articles about {state['question'].lower()}"}

def answer(state: State) -> dict:
    return {"answer": f"Q: {state['question']} | Based on {state['search_results']}"}

builder = StateGraph(State)
builder.add_node("search", search)
builder.add_node("answer", answer)
builder.add_edge(START, "search")
builder.add_edge("search", "answer")
builder.add_edge("answer", END)

graph = builder.compile()
result = graph.invoke({"question": "Benefits of millets"})
print(result)

# Output:
# {'question': 'Benefits of millets', 'search_results': '3 articles about benefits of millets', 'answer': 'Q: Benefits of millets | Based on 3 articles about benefits of millets'}
```

---

## 7. Libraries & Ecosystem

- typing.TypedDict is the most common way to define state. It gives type hints but no runtime checks.
- pydantic.BaseModel can be used as the state class instead. LangGraph then validates the input at runtime and nodes read fields with dot access such as state.city.
- typing.Annotated with a reducer function changes how a field merges. The State Management module covers it.
- MessagesState from langgraph.graph is a ready made state with a messages list for chat apps. The Messages module covers it.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- No manual passing of values between functions.
- Any node can use data produced by any earlier node.
- Nodes stay short because they return only what they change.

### 8.2 Limitations

- A state with too many fields becomes hard to follow. Keep only what the graph needs.
- Two nodes writing the same field can overwrite each other in surprising ways. Reducers fix this when it is intended.
- TypedDict is not checked at runtime. A wrong type slips through until a node fails on it.

### 8.3 Alternatives to consider

If you want the input checked at runtime use a Pydantic model as the state class. It costs a little speed and a little simplicity. A Python dataclass is also accepted. For most graphs in this track a TypedDict is enough.

---

## 9. Best Practices

- Design the state first. It is the contract between all your nodes just like a database schema.
- Return only changed fields from each node.
- Use clear field names such as search_results rather than data or temp.
- Keep large objects such as PDFs or images out of state. Store them elsewhere and keep a path or id in state.

---

## 10. Real Company Usage

Every LangGraph app uses this shared state model. The official LangGraph tutorials for chatbots and retrieval agents all start by defining a state class.

Teams building larger agents usually review the state class first in design reviews because every node depends on it. Changing a field name later touches many nodes.

Keeping state small also matters once you add checkpointing in a later module. A checkpointer saves the state after each step so a bloated state means bigger and slower saves.

---

## 11. Hands-on Project

This project uses a Pydantic model as the state to show runtime checks. Nodes read fields with dot access. The first run works. The second run passes text where a number is expected and LangGraph raises a Pydantic ValidationError before any node runs. With a TypedDict state that bad input would have slipped through.

```python
from pydantic import BaseModel
from langgraph.graph import StateGraph, START, END

class Booking(BaseModel):
    passengers: int
    fare_per_person: int = 0
    total: int = 0

def set_fare(state: Booking) -> dict:
    return {"fare_per_person": 1450}

def compute_total(state: Booking) -> dict:
    return {"total": state.passengers * state.fare_per_person}

builder = StateGraph(Booking)
builder.add_node("set_fare", set_fare)
builder.add_node("compute_total", compute_total)
builder.add_edge(START, "set_fare")
builder.add_edge("set_fare", "compute_total")
builder.add_edge("compute_total", END)
graph = builder.compile()

print(graph.invoke({"passengers": 3}))

try:
    graph.invoke({"passengers": "three"})
except Exception as err:
    print(type(err).__name__)

# Output:
# {'passengers': 3, 'fare_per_person': 1450, 'total': 4350}
# ValidationError
```

Change the State to a TypedDict with the same three fields and run the second invoke again. It no longer fails at the start. That is the trade off between the two styles.

---

## 12. Production Tips & Debugging

- If a field is missing in a later node check that an earlier node really returned that key with the exact same spelling.
- While learning print the state at the start of each node to see how it changes step by step.
- A KeyError on state["field"] means no node has written it yet. Use state.get() or set it in the input.
- When an update seems lost look for a later node that writes the same key.

> **Common mistake**
> 
> Returning {**state, "field": value} from every node. It works but it hides which fields a node really changes and it can quietly overwrite values when reducers are added later. Return only the changed fields.

---

## 13. Summary

State is the single shared object that flows through the graph. Each node reads it and returns only the fields it changes.

- Define the state with a TypedDict or a Pydantic model and pass it to StateGraph.
- LangGraph merges each update and by default a returned key overwrites the old value.
- Fields you do not return are kept and invoke returns the final state.
- The next topic covers the START Node which marks where a graph begins.

