# Async Node

*AI Engineer › LangGraph › Nodes* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/async-node

Every node so far in this module has been a plain synchronous function. LangGraph also supports async nodes. You define them with async def and use await inside for anything that waits on external I/O such as a model call or an API request.

Async matters most once a graph handles real traffic and not just one request at a time. A synchronous call holds its thread for the whole wait. An async node hands control back to the event loop while it waits. One thread can then serve many requests at once.

![An async def node using await inside for a non-blocking I/O wait](../images/async-node/1786064288209-285398921.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team served a LangGraph agent from an async FastAPI endpoint but called the synchronous graph.invoke inside it. While one user's model call was waiting every other request on that worker was stuck behind it. Switching the nodes to async and calling await graph.ainvoke let the server handle many conversations concurrently.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A blocking call to a slow external service inside an async web server stalls the event loop during that wait. Throughput drops sharply for any application serving more than one user at a time.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> An async node lets a graph do I/O bound work such as a model or API call without blocking other concurrent requests during the wait.

---

## 2. Core Concepts

### 2.1 async def and await

An async node is defined with async def instead of def. It uses await for any call that supports async such as a chat model's ainvoke method.

### 2.2 Calling the graph asynchronously

A graph containing an async node is called with await graph.ainvoke from inside an async function. The async forms of the other methods such as astream work the same way.

### 2.3 Mixing sync and async nodes

A graph can mix synchronous and asynchronous nodes. When you call ainvoke LangGraph runs the sync nodes in a background thread pool so they do not block the event loop. The reverse does not work. Calling the synchronous invoke on a graph with an async node raises a TypeError saying no synchronous function was provided.

### 2.4 When async genuinely helps

Async helps with I/O bound work where the program is waiting on a network call or a database. It does not speed up CPU bound work such as parsing a huge file or running a local model on the CPU. That work keeps the processor busy whether the code is sync or async.

| Node Type | Definition | Call Style |
|---|---|---|
| Synchronous | def node(state) | graph.invoke(...) or await graph.ainvoke(...) |
| Asynchronous | async def node(state) | await graph.ainvoke(...) only |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow writing an async node**
> 
> - Define the node function with async def instead of def.
> - Inside it use await for any call that supports async such as a model's ainvoke method.
> - Register it with add_node exactly like a synchronous node.
> - Call the compiled graph with await graph.ainvoke(...) instead of graph.invoke(...).

![Calling the graph synchronous invoke versus asynchronous await ainvoke](../images/async-node/1786064290108-336796937.png)

---

## 4. Architecture & System Design

### 4.1 When async genuinely helps

A node doing I/O such as a model call or an API call or a database query benefits from being async. It stops waiting time from blocking other concurrent work.

![A node doing I/O model call API call or database query benefiting from async to avoid blocking](../images/async-node/1786064291755-711374600.png)

---

## 5. Examples

### 5.1 A simple example

A minimal async node that uses asyncio.sleep to stand in for a one second network wait. It runs without any API key.

```python
import asyncio
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    city: str
    report: str

async def fetch_weather(state: State) -> dict:
    await asyncio.sleep(1)
    return {"report": f"Weather for {state['city']}: 31 C and humid"}

builder = StateGraph(State)
builder.add_node("fetch_weather", fetch_weather)
builder.add_edge(START, "fetch_weather")
builder.add_edge("fetch_weather", END)

graph = builder.compile()

async def main():
    result = await graph.ainvoke({"city": "Chennai", "report": ""})
    print(result["report"])

asyncio.run(main())
```

```text
Weather for Chennai: 31 C and humid
```

### 5.2 A slightly bigger example

Async also helps inside a single node. This node needs three slow lookups. With asyncio.gather they wait at the same time so the node takes about one second instead of three.

```python
import asyncio
import time
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    cities: list
    reports: list

async def fetch_one(city: str) -> str:
    await asyncio.sleep(1)
    return f"{city}: ok"

async def fetch_all(state: State) -> dict:
    reports = await asyncio.gather(*(fetch_one(city) for city in state["cities"]))
    return {"reports": list(reports)}

builder = StateGraph(State)
builder.add_node("fetch_all", fetch_all)
builder.add_edge(START, "fetch_all")
builder.add_edge("fetch_all", END)

graph = builder.compile()

async def main():
    start = time.perf_counter()
    result = await graph.ainvoke({"cities": ["Delhi", "Mumbai", "Kolkata"], "reports": []})
    print(result["reports"])
    print(f"Took about {time.perf_counter() - start:.0f} second")

asyncio.run(main())
```

```text
['Delhi: ok', 'Mumbai: ok', 'Kolkata: ok']
Took about 1 second
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer facing chat application served many simultaneous conversations from one async web server. Every model and API call in its LangGraph agent used await. The server stayed responsive under real concurrent load because no request blocked the event loop.

---

## 6. Code Implementation

An async node calling a chat model with ainvoke and the graph run through its async interface. Set OPENAI_API_KEY before running it. The printed answer varies from run to run.

```python
import asyncio
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-5-mini")

class State(TypedDict):
    question: str
    answer: str

async def answer_node(state: State) -> dict:
    response = await model.ainvoke(state["question"])
    return {"answer": response.text}

builder = StateGraph(State)
builder.add_node("answer_node", answer_node)
builder.add_edge(START, "answer_node")
builder.add_edge("answer_node", END)

graph = builder.compile()

async def main():
    result = await graph.ainvoke({"question": "What is an async node?", "answer": ""})
    print(result["answer"])

asyncio.run(main())
```

---

## 7. Libraries & Ecosystem

- asyncio Python's standard library for writing and running async code.
- A chat model's ainvoke method which is the async counterpart of invoke.
- LangGraph's ainvoke and astream on the compiled graph which run the whole graph asynchronously.
- Async database and HTTP clients such as httpx.AsyncClient or motor for MongoDB so the rest of your I/O can be awaited too.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets a graph handle many concurrent requests without one slow call blocking the rest.
- Fits naturally with async web frameworks such as FastAPI without an awkward sync to async bridge.
- Lets a single node run several independent waits at the same time with asyncio.gather.
- Reuses the same node and state patterns from earlier topics with only async def and await added.

### 8.2 Limitations

- Adds complexity. An async codebase needs care about what can and cannot be awaited.
- Gives no benefit for CPU bound work. It only helps with I/O waits.

### 8.3 Alternatives to consider

For a graph serving one request at a time such as a simple script or a batch job a synchronous node stays simpler and works fine. That is why this module uses sync nodes by default.

---

## 9. Best Practices

- Use async nodes for I/O bound work such as model calls and API calls and database queries.
- Match the choice to how the whole application runs. Inside an async web server use async nodes and ainvoke.
- Inside an async node use async clients. A blocking call such as requests.get or time.sleep freezes the event loop for everyone.
- Test async nodes with asyncio.run or an async test plugin such as pytest-asyncio and not by calling them like sync functions.

---

## 10. Real Company Usage

Graphs served from async web frameworks such as FastAPI usually make every model and API node async and call await graph.ainvoke or graph.astream inside the endpoint.

Teams moving to async often measure throughput with a load test before and after. The gain shows up only when many requests overlap.

Moving the model calling nodes to async is a common step when a LangGraph prototype becomes a production service.

---

## 11. Hands-on Project

Here is a working async graph with two chained async nodes that both await model calls. The main function then runs the graph for three topics at the same time with asyncio.gather. Set OPENAI_API_KEY before running it.

```python
import asyncio
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-5-mini")

class State(TypedDict):
    topic: str
    outline: str
    summary: str

async def generate_outline(state: State) -> dict:
    response = await model.ainvoke(f"Give a one line outline for a post about {state['topic']}")
    return {"outline": response.text}

async def summarize_outline(state: State) -> dict:
    response = await model.ainvoke(f"Summarise this outline in five words: {state['outline']}")
    return {"summary": response.text}

builder = StateGraph(State)
builder.add_node("generate_outline", generate_outline)
builder.add_node("summarize_outline", summarize_outline)
builder.add_edge(START, "generate_outline")
builder.add_edge("generate_outline", "summarize_outline")
builder.add_edge("summarize_outline", END)

graph = builder.compile()

async def main():
    topics = ["remote work productivity", "UPI payments", "learning DSA"]
    results = await asyncio.gather(*(
        graph.ainvoke({"topic": topic, "outline": "", "summary": ""}) for topic in topics
    ))
    for result in results:
        print(result["topic"], "->", result["summary"])

asyncio.run(main())
```

Run this script and check the three printed summaries. Inside one run the two nodes still execute in order because the second needs the first one's outline. The three runs however overlap. The total time is close to one run instead of three. That is the concurrency benefit a server gets when many users arrive together.

---

## 12. Production Tips & Debugging

- Never call graph.invoke on a graph containing async nodes. Use await graph.ainvoke from inside an async function instead.
- Avoid blocking synchronous I/O calls inside an async node. They defeat the purpose of async.
- Recent LangGraph versions accept a timeout argument on add_node. It only works for async nodes because a running sync function cannot be safely cancelled.
- Measure real concurrent throughput before assuming async improved performance.

> **Common mistake**
> 
> Defining a node with async def but calling the compiled graph with the synchronous invoke. LangGraph raises a TypeError saying no synchronous function was provided. Use await graph.ainvoke instead.

---

## 13. Summary

An async node uses async def and await. It lets a graph handle I/O bound work without blocking other concurrent requests during the wait.

- Call a graph with async nodes using await graph.ainvoke and not the synchronous invoke.
- Async helps model calls and API calls and database queries. It does not help CPU bound work.
- The next topic Multiple Output Node covers a node that returns several state fields at once.

