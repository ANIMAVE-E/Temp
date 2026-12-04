# Async Graphs

*AI Engineer › LangGraph › Parallel Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/async-graphs

Each earlier topic in this module covered one parallel technique. Those were fan-out fan-in merging results and concurrency inside a node. Async Graphs closes the module by designing a whole graph around async execution from the start so all of these techniques work together.

It combines the Async Node topic from Module 3 with this module's fan-out fan-in and asyncio.gather. The rule of thumb is simple. If a graph will serve many users at once or spends most of its time waiting on model calls APIs or databases build it async from day one.

![Every node async the whole graph running via ainvoke genuine concurrency at every level](../images/async-graphs/1786087906831-76743036.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team built their first LangGraph agent with only sync nodes. When it went behind a busy web API every request held a worker thread while it waited for the model. They had to convert node by node to async and fix every invoke call. Their second agent was async from the start and handled many more simultaneous users on the same server without rework.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Converting a sync graph to async later touches every I/O node every invoke and stream call and often the checkpointer too. Designing for async at the start avoids that migration.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> An async graph lets one Python process handle many requests that are all waiting on I/O. It also lets every parallel technique in this module fit together cleanly.

---

## 2. Core Concepts

### 2.1 Async by default for I/O-heavy graphs

Model calls API calls and database queries spend most of their time waiting. While one async node awaits a response the event loop can run other nodes and other users' requests. A graph that serves concurrent traffic or does a lot of I/O benefits from async nodes.

### 2.2 Mixing sync and async nodes intentionally

Not every node needs to be async. A plain computation node from the Python Function Node topic can stay sync. When you run the graph with ainvoke LangGraph runs sync nodes in a thread pool so they do not block the event loop. The reverse does not work. Calling the sync invoke on a graph with async nodes raises a TypeError.

### 2.3 Composing fan-out fan-in and gather together

An async graph combines graph-level fan-out and fan-in with asyncio.gather inside nodes. Use each at the level that fits as explained in Concurrent Tasks.

### 2.4 Async all the way through

Once a graph contains an async node every call into it should use the async methods. That means ainvoke astream and aget_state. A checkpointer must also support async. InMemorySaver works with both and for databases use the async savers such as AsyncPostgresSaver or AsyncSqliteSaver.

| Node Type | When To Use | Example |
|---|---|---|
| Synchronous | Plain computation with no I/O | Validating input or formatting a reply |
| Asynchronous | Any waiting on I/O | Model calls HTTP APIs and database queries |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow designing an async graph**
> 
> - List every node that waits on I/O such as model calls API calls and database access.
> - Write those nodes with async def and use async clients inside them.
> - Keep pure computation nodes sync where that is simpler.
> - Pick an async capable checkpointer if the graph needs memory.
> - Call the compiled graph only through ainvoke and astream.

![A graph mixing sync nodes for plain logic and async nodes for I/O](../images/async-graphs/1786087909021-658363468.png)

---

## 4. Architecture & System Design

### 4.1 Every technique from this module composed

In an async graph fan-out branches are async nodes that await their model calls together. The fan-in node merges their results. Inside a node asyncio.gather handles small related calls. In a web service the endpoint itself is async so it can await graph.ainvoke and serve other requests while this one waits.

---

## 5. Examples

### 5.1 A simple example

A small graph with one sync node and one async node. The model call is faked with asyncio.sleep so it runs without a key. Five users are served at the same time with asyncio.gather over ainvoke.

```python
import asyncio
import time
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

async def fake_model(prompt: str) -> str:
    await asyncio.sleep(0.5)
    return f"answer to '{prompt}'"

class State(TypedDict):
    question: str
    answer: str

def clean_question(state: State) -> dict:
    return {"question": state["question"].strip()}

async def answer(state: State) -> dict:
    return {"answer": await fake_model(state["question"])}

builder = StateGraph(State)
builder.add_node("clean_question", clean_question)
builder.add_node("answer", answer)
builder.add_edge(START, "clean_question")
builder.add_edge("clean_question", "answer")
builder.add_edge("answer", END)
graph = builder.compile()

async def main():
    questions = [f"  question {i}  " for i in range(1, 6)]
    start = time.perf_counter()
    results = await asyncio.gather(
        *(graph.ainvoke({"question": q, "answer": ""}) for q in questions)
    )
    print(results[0]["answer"])
    print(f"5 users served in about {time.perf_counter() - start:.1f} seconds")

asyncio.run(main())
```

Output:

```text
answer to 'question 1'
5 users served in about 0.5 seconds
```

Each request waits 0.5 seconds on the fake model. Because the waits overlap five requests also finish in about 0.5 seconds and not 2.5.

### 5.2 A slightly bigger example

Two async nodes fan out and a sync node fans in. astream with stream_mode set to updates prints each node's update as soon as it finishes.

```python
import asyncio
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

async def fake_model(prompt: str, delay: float) -> str:
    await asyncio.sleep(delay)
    return prompt.upper()

class State(TypedDict):
    city: str
    hotels: str
    food: str
    plan: str

async def find_hotels(state: State) -> dict:
    return {"hotels": await fake_model(f"hotels in {state['city']}", 0.3)}

async def find_food(state: State) -> dict:
    return {"food": await fake_model(f"food in {state['city']}", 0.1)}

def make_plan(state: State) -> dict:
    return {"plan": f"{state['hotels']} + {state['food']}"}

builder = StateGraph(State)
builder.add_node("find_hotels", find_hotels)
builder.add_node("find_food", find_food)
builder.add_node("make_plan", make_plan)
builder.add_edge(START, "find_hotels")
builder.add_edge(START, "find_food")
builder.add_edge(["find_hotels", "find_food"], "make_plan")
builder.add_edge("make_plan", END)
graph = builder.compile()

async def main():
    inputs = {"city": "Jaipur", "hotels": "", "food": "", "plan": ""}
    async for update in graph.astream(inputs, stream_mode="updates"):
        print(update)

asyncio.run(main())
```

Output:

```text
{'find_food': {'food': 'FOOD IN JAIPUR'}}
{'find_hotels': {'hotels': 'HOTELS IN JAIPUR'}}
{'make_plan': {'plan': 'HOTELS IN JAIPUR + FOOD IN JAIPUR'}}
```

find_food appears first because its fake call takes 0.1 seconds and finishes before find_hotels. make_plan runs once after both are done.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A support platform that handles many chats at once can build its agent async from day one. Every model call and external API node uses async def and the FastAPI endpoint awaits graph.ainvoke. One server process can then keep many conversations in flight while each waits on the model.

---

## 6. Code Implementation

An async graph mixing a sync validation node with an async model calling node. This code needs the langchain-openai package and an OPENAI_API_KEY to run.

```python
import asyncio
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-5-mini")

class State(TypedDict):
    question: str
    is_valid: bool
    answer: str

def validate_question(state: State) -> dict:
    return {"is_valid": len(state["question"]) > 5}

async def answer_question(state: State) -> dict:
    if not state["is_valid"]:
        return {"answer": "Question too short"}
    response = await model.ainvoke(state["question"])
    return {"answer": response.content}

builder = StateGraph(State)
builder.add_node("validate_question", validate_question)
builder.add_node("answer_question", answer_question)
builder.add_edge(START, "validate_question")
builder.add_edge("validate_question", "answer_question")
builder.add_edge("answer_question", END)

graph = builder.compile()

async def main():
    result = await graph.ainvoke({"question": "What is LangGraph?", "is_valid": False, "answer": ""})
    print(result["answer"])

asyncio.run(main())
```

Output depends on the model's reply. If the question had five characters or fewer the graph would skip the model and print Question too short.

---

## 7. Libraries & Ecosystem

- asyncio from the Python standard library runs every async pattern in this module.
- graph.ainvoke and graph.astream are the entry points for a graph with async nodes.
- Async model clients such as ChatOpenAI.ainvoke or AsyncOpenAI keep model calls non-blocking.
- Async checkpointers such as AsyncPostgresSaver store state without blocking the event loop.
- FastAPI async endpoints are a common way to serve an async graph over HTTP.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Avoids a painful migration later by planning for concurrent traffic from the start.
- Lets every parallel technique in this module fit together in one design.
- One process can serve many users whose requests are waiting on I/O.

### 8.2 Limitations

- Async code is harder to debug and needs async clients for every I/O call.
- A single blocking call inside an async node stalls every request on that event loop.
- Mixing sync and async nodes still means calling the graph through the async interface.

### 8.3 Alternatives to consider

For a simple script or a batch job that handles one request at a time a fully sync graph is simpler and good enough. LangGraph still runs parallel sync branches in threads so fan-out keeps working there.

---

## 9. Best Practices

- Design async from the start when a graph will serve concurrent traffic or do heavy I/O.
- Keep pure computation nodes sync and use async for I/O bound work.
- Call an async graph only through ainvoke astream and the other async methods.
- Use async clients and an async checkpointer so nothing blocks the event loop.

---

## 10. Real Company Usage

LangGraph agents deployed behind web services usually use async nodes and async endpoints. LangGraph Platform and its server run graphs through the async API.

Teams expecting high traffic load test their async graph with realistic concurrent requests before calling it production ready.

Fan-out fan-in merge results and concurrent tasks form one toolkit. An async graph is where they are used together.

---

## 11. Hands-on Project

Here is an async graph with two async model calls in a fan-out and a sync fan-in step. It needs an OPENAI_API_KEY. To try it without a key swap model.ainvoke for the fake_model helper from the examples above.

```python
import asyncio
from typing import TypedDict
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

model = ChatOpenAI(model="gpt-5-mini")

class State(TypedDict):
    topic: str
    pros: str
    cons: str
    summary: str

async def generate_pros(state: State) -> dict:
    response = await model.ainvoke(f"List one pro of {state['topic']} in a short phrase")
    return {"pros": response.content}

async def generate_cons(state: State) -> dict:
    response = await model.ainvoke(f"List one con of {state['topic']} in a short phrase")
    return {"cons": response.content}

def combine_summary(state: State) -> dict:
    return {"summary": f"Pro: {state['pros']} | Con: {state['cons']}"}

builder = StateGraph(State)
builder.add_node("generate_pros", generate_pros)
builder.add_node("generate_cons", generate_cons)
builder.add_node("combine_summary", combine_summary)
builder.add_edge(START, "generate_pros")
builder.add_edge(START, "generate_cons")
builder.add_edge(["generate_pros", "generate_cons"], "combine_summary")
builder.add_edge("combine_summary", END)

graph = builder.compile()

async def main():
    result = await graph.ainvoke({"topic": "remote work", "pros": "", "cons": "", "summary": ""})
    print(result["summary"])

asyncio.run(main())
```

The two model calls run at the same time and the plain sync node combines their answers. The exact text of the summary depends on the model's reply.

---

## 12. Production Tips & Debugging

- Decide early whether a new graph needs async based on expected traffic and I/O.
- Choose sync or async per node on purpose and do not make every node async out of habit.
- If an async graph is slow under load search for blocking calls such as requests.get or a sync SDK inside async nodes.
- Load test concurrent throughput before going live.

> **Common mistake**
> 
> Building a graph with only sync nodes for a use case that will serve concurrent web traffic. The problem shows up only under real load and the fix means rewriting every I/O node and every call site.

---

## 13. Summary

An async graph designed from the start lets fan-out fan-in merge results and concurrent tasks work together while one process serves many waiting requests.

- Use async nodes for I/O and keep pure computation sync.
- Call the graph through ainvoke and astream and use an async checkpointer.
- This completes the Parallel Execution module. The next module Subgraphs covers building larger systems out of smaller graphs.

