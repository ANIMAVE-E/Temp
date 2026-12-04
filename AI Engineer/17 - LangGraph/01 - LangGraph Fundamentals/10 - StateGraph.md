# StateGraph

*AI Engineer › LangGraph › LangGraph Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/stategraph

Every example in this module has used StateGraph to hold nodes and edges and START and END together. This topic looks at the class itself.

StateGraph is a builder. You create it with your state class and then call add_node and add_edge on it as many times as you need. Nothing runs yet. When you call compile() it checks the structure and returns a CompiledStateGraph. That compiled object is the one you invoke.

![The StateGraph class as the genuine graph builder assembling nodes and edges together](../images/stategraph/1786063078599-715627125.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Vikram copied a LangGraph example and tried to run builder.invoke(...) before calling compile. Python raised AttributeError: 'StateGraph' object has no attribute 'invoke'. His lead explained it with a house. StateGraph is the blueprint where you draw the rooms and doors. compile() is the construction that checks the blueprint and builds the house. You can only walk into the built house. After that he never mixed up the builder and the graph again.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A multi step AI app has many parts. Something must collect them and check that they fit before any request is served. If wiring errors only show up when a user hits a broken path the cost is high. A builder that validates at compile time moves those errors to the moment you start the app.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Every graph in this track is created with StateGraph. Knowing the difference between the builder and the compiled graph explains common errors and opens up options such as checkpointers and input and output schemas that are passed to the builder or to compile.

---

## 2. Core Concepts

### 2.1 Creating a StateGraph instance

StateGraph(State) creates a builder for one state shape. The State class tells the builder which fields exist. Each field becomes a channel that nodes read and write as you saw in the State topic.

### 2.2 The builder pattern

You call add_node and add_edge and add_conditional_edges on the same builder again and again. Each call adds to the structure. These methods also return the builder so you can chain them in one expression. Long graphs are easier to read when you split the calls into helper functions that each add one related group of nodes.

### 2.3 compile turns the builder into a runnable graph

builder.compile() validates the structure and returns a CompiledStateGraph. It checks for things like a missing START edge or an edge to an unknown node and raises ValueError if it finds one. The compiled graph has invoke and stream and their async versions ainvoke and astream. compile() also accepts options such as a checkpointer which the Checkpointing module covers. The Graph Compilation topic later in this module looks at compile() in more depth.

### 2.4 The state schema matters

The class you pass tells LangGraph which keys exist and how each is merged. It also lets your editor and type checker catch typos. StateGraph accepts optional input_schema and output_schema arguments too. They let a graph accept fewer fields than it uses inside and return only the fields the caller needs. Section 11 shows both.

| Step | Code | What you get |
|---|---|---|
| Create | builder = StateGraph(State) | A builder that knows the state shape |
| Add parts | add_node and add_edge and add_conditional_edges | The structure grows inside the builder |
| Compile | graph = builder.compile() | A CompiledStateGraph after validation |
| Run | graph.invoke(input) | The final state as a dict |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using StateGraph**
> 
> - Define the state as a TypedDict or Pydantic model.
> - Create the builder with StateGraph(State).
> - Add nodes and edges. Group related parts into helper functions for big graphs.
> - Call compile() once to validate the structure and get the runnable graph.
> - Call invoke or stream on the compiled graph as many times as you like.

![A builder created from StateGraph genuinely adding nodes and edges then compiled into a real runnable graph](../images/stategraph/1786063080602-769617083.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The builder and the compiled graph are two separate objects. The builder holds a description of nodes and edges and the schema. The compiled graph is built on LangGraph's Pregel runtime which runs nodes in steps and applies state updates to channels. It is also a LangChain Runnable so it has the same invoke and stream and batch methods as a chat model or a chain. Compile once when your app starts and reuse the compiled graph for every request.

![StateGraph given the State type genuinely knowing the shape every node expects](../images/stategraph/1786063082310-661123139.png)

---

## 5. Examples

### 5.1 A simple example

This shows the difference between the two objects. The builder has no invoke method. The compiled graph does.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    count: int

def increment(state: State) -> dict:
    return {"count": state["count"] + 1}

builder = StateGraph(State)
builder.add_node("increment", increment)
builder.add_edge(START, "increment")
builder.add_edge("increment", END)

print(type(builder).__name__, hasattr(builder, "invoke"))
graph = builder.compile()
print(type(graph).__name__, hasattr(graph, "invoke"))

# Output:
# StateGraph False
# CompiledStateGraph True
```

### 5.2 A slightly bigger example

Because each builder method returns the builder you can chain the calls. This is handy for small graphs. For bigger graphs separate lines or helper functions are easier to read and review.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    marks: list
    average: float
    grade: str

def average(state: State) -> dict:
    return {"average": sum(state["marks"]) / len(state["marks"])}

def grade(state: State) -> dict:
    return {"grade": "A" if state["average"] >= 80 else "B"}

graph = (
    StateGraph(State)
    .add_node("average", average)
    .add_node("grade", grade)
    .add_edge(START, "average")
    .add_edge("average", "grade")
    .add_edge("grade", END)
    .compile()
)
print(graph.invoke({"marks": [78, 92, 85]}))

# Output:
# {'marks': [78, 92, 85], 'average': 85.0, 'grade': 'A'}
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A hiring platform runs a resume screening graph with many steps. The team splits the builder code into helper functions such as add_parsing and add_scoring and add_notifications. Each helper adds one group of nodes and edges to the same builder. The graph is compiled once when the FastAPI app starts and every request reuses it. They also set an output schema so the API returns only the verdict and not the internal scores. Section 11 builds a small version of this.

---

## 6. Code Implementation

The three steps in order. Create the builder. Add the structure. Compile and run. The same compiled graph is invoked twice with different inputs.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    count: int

def increment(state: State) -> dict:
    return {"count": state["count"] + 1}

builder = StateGraph(State)

builder.add_node("increment", increment)
builder.add_edge(START, "increment")
builder.add_edge("increment", END)

graph = builder.compile()

print(graph.invoke({"count": 0}))
print(graph.invoke({"count": 10}))

# Output:
# {'count': 1}
# {'count': 11}
```

---

## 7. Libraries & Ecosystem

- langgraph.graph.StateGraph is the builder class covered in this topic.
- CompiledStateGraph is what compile() returns. It has invoke and stream and ainvoke and astream.
- typing.TypedDict or pydantic.BaseModel define the state schema passed to StateGraph.
- MessagesState from langgraph.graph is a ready made schema for chat apps that you pass to StateGraph like any other.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A clear build then compile then run pattern that works the same for tiny and huge graphs.
- The schema documents the data every node shares and helps type checkers.
- compile() catches wiring mistakes before any request is served.

### 8.2 Limitations

- A long block of add_node and add_edge calls becomes hard to read without helper functions.
- Forgetting compile() leaves you with a builder that cannot run.
- Changes made to the builder after compile() do not affect the graph you already compiled. You must compile again.

### 8.3 Alternatives to consider

The next topic covers MessageGraph which was an older class for chat apps whose state is only a list of messages. It is deprecated since LangGraph 1.0 and the docs now recommend StateGraph with MessagesState instead. LangGraph also has a Functional API with @entrypoint and @task decorators for people who prefer plain functions over an explicit graph. StateGraph remains the main tool in this track.

---

## 9. Best Practices

- Always pass a clear state schema to StateGraph.
- Split big graphs into helper functions that each add one related group of nodes and edges.
- Compile once at app start and reuse the compiled graph for every request.
- Use input_schema and output_schema when callers should not see internal fields.

---

## 10. Real Company Usage

Every LangGraph example in the official docs builds its graph with StateGraph and compile. Prebuilt helpers such as create_agent in LangChain 1.x also produce a compiled LangGraph graph under the hood.

Teams serving graphs through FastAPI usually compile the graph once at module level or in the app startup hook and share it across requests.

Larger codebases split graph construction into small builder functions so that each part of the graph can be reviewed and tested on its own.

---

## 11. Hands-on Project

Build the resume screener from section 5.3. Two helper functions add groups of nodes to the same builder. The input schema means callers only send resume. The output schema means invoke returns only verdict even though skills and score exist inside the graph.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class Input(TypedDict):
    resume: str

class Output(TypedDict):
    verdict: str

class State(Input, Output):
    skills: list
    score: int

def parse(state: State) -> dict:
    return {"skills": [s.strip().lower() for s in state["resume"].split(",")]}

def score(state: State) -> dict:
    wanted = {"python", "sql", "fastapi"}
    return {"score": len(wanted & set(state["skills"]))}

def decide(state: State) -> dict:
    return {"verdict": "Shortlist" if state["score"] >= 2 else "Reject"}

def add_parsing(builder: StateGraph) -> None:
    builder.add_node("parse", parse)
    builder.add_edge(START, "parse")

def add_scoring(builder: StateGraph) -> None:
    builder.add_node("score", score)
    builder.add_node("decide", decide)
    builder.add_edge("parse", "score")
    builder.add_edge("score", "decide")
    builder.add_edge("decide", END)

builder = StateGraph(State, input_schema=Input, output_schema=Output)
add_parsing(builder)
add_scoring(builder)
graph = builder.compile()

print(graph.invoke({"resume": "Python, SQL, Excel"}))
print(graph.invoke({"resume": "Java, Excel"}))

# Output:
# {'verdict': 'Shortlist'}
# {'verdict': 'Reject'}
```

Remove output_schema=Output from the StateGraph call and run it again. invoke now returns every field including skills and score. That is how an output schema keeps internal details out of your API responses.

---

## 12. Production Tips & Debugging

- AttributeError: 'StateGraph' object has no attribute 'invoke' means you forgot compile(). Call invoke on the compiled graph.
- If a change to the graph has no effect check that you compiled again after the change.
- Keep the schema in sync with what nodes read and write. A typo in a key name means the update is ignored.
- Do not compile inside a request handler. Compile once and reuse the graph.

> **Common mistake**
> 
> Calling invoke on the builder instead of the compiled graph. The builder only describes the graph and cannot run it. Always keep two names such as builder and graph so the difference stays obvious.

---

## 13. Summary

StateGraph is the builder class for LangGraph apps. You give it a state schema and add nodes and edges and then compile() turns it into a runnable CompiledStateGraph.

- The schema tells LangGraph which fields exist. Optional input and output schemas control what callers send and receive.
- compile() validates the structure and is a required step before invoke.
- Compile once and reuse the graph. Split big builders into helper functions.
- The next topic covers MessageGraph which is the older and now deprecated class for message only chat graphs.

