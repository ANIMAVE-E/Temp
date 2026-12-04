# Graph Invocation

*AI Engineer › LangGraph › LangGraph Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/graph-invocation

This final topic of the module looks at graph.invoke. It is the call that every example in this module has used to run a compiled graph with real input.

invoke takes an input and an optional config. It runs the whole execution loop from the Execution Flow topic and returns the final state. This lesson covers what to pass in and what comes back. It also covers the sibling methods ainvoke and batch and stream and the mistakes beginners make most often. The Streaming module later goes deeper into stream.

![graph.invoke called with a real initial state full execution running the genuine final state returned](../images/graph-invocation/1786063295021-681843306.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Arjun wired his first graph into a FastAPI route and called graph.invoke({"username": body.username}). The request failed with KeyError: 'name' inside the greet node. He assumed invoke would complain that "username" was not part of the state. It did not. invoke quietly drops keys that are not in the state schema and runs the graph anyway. The error only appeared when the node tried to read a key that was never set. Renaming the input key to "name" fixed it.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A compiled graph is only useful once real requests reach it. Each request needs a starting state and often extra settings such as a recursion limit or a user ID for tracing. Getting the input shape or the call style wrong shows up as confusing errors deep inside nodes or as a web server that blocks while the graph runs.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> invoke is the boundary between your application and the graph. Knowing exactly how it treats input keys and what it returns lets you build request handlers that are correct the first time. Knowing when to use ainvoke or batch or stream instead keeps an API fast.

---

## 2. Core Concepts

### 2.1 The input is a partial state

invoke takes a dict whose keys are state fields. You only pass the fields you have at the start. Missing fields are simply not set yet and a later node can fill them. Keys that are not in the state schema are dropped without any error. A node that reads a key nobody has set raises a KeyError so either pass that key or read it with state.get.

### 2.2 invoke blocks until the run is finished

invoke runs every step until no node is left to run and only then returns. In a script that is fine. Inside an async web framework such as FastAPI use await graph.ainvoke(...) instead so the event loop can serve other requests while the graph waits on an LLM or an API.

### 2.3 The return value is the final state

By default invoke returns the final state as a plain dict. It contains every field that has a value at the end of the run. The output_keys argument narrows it. output_keys=["greeting"] returns a dict with just that key and output_keys="greeting" returns the bare value.

### 2.4 The config argument

The second argument is a config dict. recursion_limit caps the number of steps. tags and metadata are attached to traces so you can find a run later. configurable carries values such as thread_id which a graph compiled with a checkpointer requires. You will use thread_id heavily in the Checkpointing module.

### 2.5 Sibling methods

A compiled graph is a LangChain Runnable so it has the standard family of run methods. ainvoke is the async version of invoke. batch runs a list of inputs and returns a list of results. stream yields results while the run is still going. The Streaming module covers stream in detail.

| Method | Returns | Use It When |
|---|---|---|
| invoke | The final state | A script or a sync worker needs one result |
| ainvoke | The final state (awaited) | Inside async code such as a FastAPI route |
| batch | A list of final states | You have many inputs to process at once |
| stream | Chunks during the run | The user should see progress before the end |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow for invoking a graph**
> 
> - Compile the graph once and keep the compiled object.
> - Build an input dict with the state fields you know at the start.
> - Add a config if you need a recursion limit or tracing tags or a thread_id.
> - Call invoke in sync code or await ainvoke in async code.
> - Read the fields you need from the returned dict.

![invoke genuinely waiting for the whole result stream genuinely yielding results as they happen](../images/graph-invocation/1786063297043-198650347.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The input dict is matched against the state schema. Keys that belong to the schema become the starting state. Keys that do not are dropped. Fields you leave out stay empty until a node writes them. This is why a typo in an input key does not fail at the call site but shows up later as a KeyError inside a node.

![The dict passed to invoke genuinely needing to match the state schema](../images/graph-invocation/1786063298852-408903951.png)

### 4.2 One compiled graph many calls

A compiled graph holds no per request state of its own unless you add a checkpointer. That makes it safe to create once at application start and share across all requests. Each invoke call gets its own fresh state built from its own input.

---

## 5. Examples

### 5.1 A simple example

Only the name field is passed in. The greeting field is filled by the node and appears in the result.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    name: str
    greeting: str

def greet(state: State) -> dict:
    return {"greeting": f"Hello, {state['name']}!"}

builder = StateGraph(State)
builder.add_node("greet", greet)
builder.add_edge(START, "greet")
builder.add_edge("greet", END)
graph = builder.compile()

result = graph.invoke({"name": "Priya"})
print(result)
print(result["greeting"])
```

Output:

```text
{'name': 'Priya', 'greeting': 'Hello, Priya!'}
Hello, Priya!
```

### 5.2 A slightly bigger example

The same compiled graph is invoked several times. Then two common input mistakes are shown. An extra unknown key is silently dropped. A wrong key name leads to a KeyError inside the node.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    name: str
    greeting: str

def greet(state: State) -> dict:
    return {"greeting": f"Hello, {state['name']}!"}

builder = StateGraph(State)
builder.add_node("greet", greet)
builder.add_edge(START, "greet")
builder.add_edge("greet", END)
graph = builder.compile()

for name in ["Priya", "Arjun", "Kavya"]:
    print(graph.invoke({"name": name})["greeting"])

print(graph.invoke({"name": "Priya", "nme": "typo"}))

try:
    graph.invoke({"username": "Arjun"})
except KeyError as e:
    print("KeyError:", e)
```

Output:

```text
Hello, Priya!
Hello, Arjun!
Hello, Kavya!
{'name': 'Priya', 'greeting': 'Hello, Priya!'}
KeyError: 'name'
```

The nme key vanished from the result without any warning. The username call failed in greet and not at invoke because invoke never checks for missing fields.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A support assistant served through FastAPI builds its graph once at startup. Each POST request turns the customer message into an input dict and awaits graph.ainvoke with a config that carries the request ID in metadata. If the team later wants the reply to appear word by word they switch that route to stream and the rest of the code stays the same.

---

## 6. Code Implementation

This code shows the main ways to call a compiled graph: invoke with a config and invoke with output_keys and batch and ainvoke.

```python
import asyncio
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    name: str
    greeting: str

def greet(state: State) -> dict:
    return {"greeting": f"Hello, {state['name']}!"}

builder = StateGraph(State)
builder.add_node("greet", greet)
builder.add_edge(START, "greet")
builder.add_edge("greet", END)
graph = builder.compile()

config = {"recursion_limit": 10, "tags": ["greeting-demo"], "metadata": {"user_id": "u42"}}
print(graph.invoke({"name": "Priya"}, config=config))

print(graph.invoke({"name": "Priya"}, output_keys=["greeting"]))

print(graph.batch([{"name": "Arjun"}, {"name": "Kavya"}]))

async def main():
    return await graph.ainvoke({"name": "Rahul"})

print(asyncio.run(main()))
```

Output:

```text
{'name': 'Priya', 'greeting': 'Hello, Priya!'}
{'greeting': 'Hello, Priya!'}
[{'name': 'Arjun', 'greeting': 'Hello, Arjun!'}, {'name': 'Kavya', 'greeting': 'Hello, Kavya!'}]
{'name': 'Rahul', 'greeting': 'Hello, Rahul!'}
```

The config does not change the result here. Its tags and metadata show up in tracing tools and its recursion_limit only matters for graphs with loops.

---

## 7. Libraries & Ecosystem

- CompiledStateGraph.invoke and ainvoke run a graph to completion and return the final state.
- CompiledStateGraph.batch and abatch run many inputs and return a list of results.
- CompiledStateGraph.stream and astream yield results during the run. The Streaming module covers them.
- FastAPI from the earlier part of this course is the usual place to call ainvoke behind an HTTP endpoint. The APIs module of this LangGraph course builds on it.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- One call in and one final state out keeps simple integrations short.
- The same compiled graph can be invoked any number of times with different inputs.
- The config argument adds limits and tracing data without changing the graph itself.

### 8.2 Limitations

- invoke shows nothing until the whole run ends so a slow graph feels frozen to the user.
- Calling sync invoke inside an async route blocks the event loop. Use ainvoke there.
- Unknown input keys are dropped silently so typos are not caught at the call site.

### 8.3 Alternatives to consider

Use stream when users should see progress or tokens as they arrive. Use batch when you have a list of inputs such as a nightly job over many documents. Validate request bodies with a Pydantic model before calling invoke so bad input is rejected at the edge of your API.

---

## 9. Best Practices

- Compile once at startup and reuse the compiled graph for every call.
- Validate incoming data with a Pydantic request model before it reaches invoke.
- Use ainvoke in async code and invoke in sync code.
- Pass a recursion_limit for any graph with loops and add tags or metadata so runs are easy to trace.

---

## 10. Real Company Usage

Every LangGraph application runs its graph through invoke or one of its siblings. There is no other way to execute a compiled graph.

The LangGraph documentation uses invoke for simple examples and stream for chat style interfaces where users expect to see output as it is produced.

Web services that host graphs commonly call ainvoke or astream inside async routes so one server process can handle many conversations at once.

---

## 11. Hands-on Project

Put a graph behind a FastAPI endpoint. The request body is validated by a Pydantic model. The route awaits ainvoke and returns one field of the final state. FastAPI's TestClient sends a request so you can run everything in one script without starting a server.

```python
from typing import TypedDict
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    question: str
    answer: str

def answer(state: State) -> dict:
    return {"answer": f"You asked about: {state['question']}"}

builder = StateGraph(State)
builder.add_node("answer", answer)
builder.add_edge(START, "answer")
builder.add_edge("answer", END)
graph = builder.compile()

app = FastAPI()

class AskRequest(BaseModel):
    question: str

@app.post("/ask")
async def ask(body: AskRequest) -> dict:
    result = await graph.ainvoke({"question": body.question})
    return {"answer": result["answer"]}

client = TestClient(app)
response = client.post("/ask", json={"question": "refund policy"})
print(response.status_code, response.json())
```

Output:

```text
200 {'answer': 'You asked about: refund policy'}
```

Next send a body without the question field. FastAPI rejects it with status 422 before the graph ever runs. That is the input check invoke itself does not do.

---

## 12. Production Tips & Debugging

- If a node raises KeyError check the input dict for a misspelt key. invoke drops unknown keys without warning.
- If an async API slows down under load look for a sync invoke call inside an async route and switch it to ainvoke.
- If invoke on a checkpointed graph raises a ValueError about configurable keys pass a thread_id in config["configurable"].
- Never compile inside a request handler. Compile once and reuse the graph.

> **Common mistake**
> 
> Assuming invoke validates the input against the state schema. It does not reject unknown keys or missing fields. Validate request data before calling invoke and read optional fields with state.get inside nodes.

---

## 13. Summary

graph.invoke runs a compiled graph from START to the end of the run and returns the final state as a dict. The input is a partial state and the config adds limits and tracing data.

- Unknown input keys are dropped and missing ones only fail when a node reads them.
- Use ainvoke in async code and batch for many inputs and stream for live progress.
- This completes Module 1 on LangGraph fundamentals. The next module covers State Management and starts with TypedDict State.

