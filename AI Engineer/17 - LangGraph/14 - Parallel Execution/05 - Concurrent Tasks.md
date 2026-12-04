# Concurrent Tasks

*AI Engineer › LangGraph › Parallel Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/concurrent-tasks

Every parallel pattern so far in this module worked at the graph level with several nodes running in the same superstep. Concurrent tasks work one level lower. A single async node starts several operations at once with asyncio.gather and waits for all of them. No extra graph nodes are needed.

This fits when the parallel work is small and tightly related. Fetching three pieces of data for one summary step is a good example. Creating three separate graph nodes just for that would add structure without adding clarity.

![Inside one node asyncio.gather running several async calls concurrently still just one node](../images/concurrent-tasks/1786087842149-968431257.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A support bot needed a user's profile their recent orders and their open tickets before writing one summary. All three were small API calls used by the same step. Three separate graph nodes felt like overkill. One async node with asyncio.gather ran all three calls at the same time and the graph stayed a simple straight line.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some parallel work is small and belongs to one logical step. Splitting it into separate graph nodes only to get concurrency makes the graph harder to read without any real benefit.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> asyncio.gather inside one async node gives concurrency for tightly related work while the graph keeps one clear node for one clear step.

---

## 2. Core Concepts

### 2.1 asyncio.gather runs coroutines together

asyncio.gather takes several awaitables such as coroutines and runs them concurrently on the event loop. It returns their results as a list in the same order you passed them in no matter which one finished first. By default the first exception is raised to the caller. With return_exceptions=True exceptions are returned in the list instead so one failure does not hide the other results.

### 2.2 Requires an async node

This pattern needs a node defined with async def from the Async Node topic in Module 3 because asyncio.gather must be awaited. A graph that contains an async node is run with graph.ainvoke or graph.astream. Calling the plain sync invoke on it fails.

### 2.3 Graph-level versus within-node concurrency

Fan-out from earlier in this module gets parallelism through separate graph nodes. LangGraph schedules them and each one shows up in streaming and tracing. Concurrent tasks get parallelism inside one node. LangGraph sees only one node and the inner calls are invisible to it.

### 2.4 Choosing the right level

Use graph-level fan-out when each piece of work is substantial or needs its own retries checkpoints or visibility in traces. Use concurrency inside a node for small related calls that only make sense together.

| Approach | Visible In The Graph | Best Fit |
|---|---|---|
| Graph-level fan-out (earlier topics) | Yes. Each branch is a node | Substantial independent work that needs its own retries or tracing |
| Concurrency inside a node (this topic) | No. One node only | Small tightly related calls that form one logical step |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using concurrent tasks within a node**
> 
> - Define the node with async def as in the Async Node topic of Module 3.
> - Write one async helper per operation using async clients such as httpx.AsyncClient or AsyncOpenAI.
> - Await asyncio.gather with all the helper calls.
> - Handle errors with return_exceptions=True or a try block.
> - Return the combined results as the node's state update and run the graph with ainvoke.

![Graph-level parallelism using multiple nodes versus within-node concurrency using asyncio.gather inside one node](../images/concurrent-tasks/1786087844168-110138265.png)

---

## 4. Architecture & System Design

### 4.1 Keeping the graph structure simple

Concurrency inside a node keeps the graph short and readable. The cost is that the node becomes one unit for retries and checkpoints. If one of the three inner calls fails and the node is retried all three calls run again. Keep this in mind when the inner calls are expensive.

---

## 5. Examples

### 5.1 A simple example

A node prices a shopping basket by fetching every item's price at once. One item has no price. return_exceptions=True keeps the good results and collects the error separately.

```python
import asyncio
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

async def fetch_price(item: str) -> int:
    await asyncio.sleep(0.2)
    prices = {"rice": 62, "dal": 140}
    if item not in prices:
        raise KeyError(f"no price for {item}")
    return prices[item]

class State(TypedDict):
    items: list
    prices: dict
    errors: list

async def price_basket(state: State) -> dict:
    results = await asyncio.gather(
        *(fetch_price(item) for item in state["items"]),
        return_exceptions=True,
    )
    prices, errors = {}, []
    for item, result in zip(state["items"], results):
        if isinstance(result, Exception):
            errors.append(f"{item}: {result}")
        else:
            prices[item] = result
    return {"prices": prices, "errors": errors}

builder = StateGraph(State)
builder.add_node("price_basket", price_basket)
builder.add_edge(START, "price_basket")
builder.add_edge("price_basket", END)
graph = builder.compile()

result = asyncio.run(graph.ainvoke({"items": ["rice", "ghee", "dal"], "prices": {}, "errors": []}))
print(result["prices"])
print(result["errors"])
```

Output:

```text
{'rice': 62, 'dal': 140}
["ghee: 'no price for ghee'"]
```

### 5.2 A slightly bigger example

A node checks six pincodes using an old blocking function. asyncio.to_thread moves each blocking call to a worker thread so it does not freeze the event loop. A Semaphore allows only three checks at a time and asyncio.wait_for adds a timeout to each one.

```python
import asyncio
import time
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

def legacy_lookup(pincode: str) -> str:
    time.sleep(0.3)
    return f"{pincode}: serviceable"

async def check_pincode(pincode: str, limit: asyncio.Semaphore) -> str:
    async with limit:
        return await asyncio.wait_for(asyncio.to_thread(legacy_lookup, pincode), timeout=2)

class State(TypedDict):
    pincodes: list
    results: list

async def check_all(state: State) -> dict:
    limit = asyncio.Semaphore(3)
    results = await asyncio.gather(*(check_pincode(p, limit) for p in state["pincodes"]))
    return {"results": results}

builder = StateGraph(State)
builder.add_node("check_all", check_all)
builder.add_edge(START, "check_all")
builder.add_edge("check_all", END)
graph = builder.compile()

async def main():
    pincodes = ["560001", "411001", "110001", "600001", "700001", "400001"]
    start = time.perf_counter()
    result = await graph.ainvoke({"pincodes": pincodes, "results": []})
    print(len(result["results"]), "checked")
    print(result["results"][0])
    print(f"took about {time.perf_counter() - start:.1f} seconds")

asyncio.run(main())
```

Output:

```text
6 checked
560001: serviceable
took about 0.6 seconds
```

Six lookups of 0.3 seconds each run three at a time. That makes two rounds or about 0.6 seconds instead of 1.8 seconds one after another.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer profile node can use asyncio.gather to fetch account details recent activity and loyalty points from three internal services. The three lookups always go together and each takes a few milliseconds. One node keeps the graph clean where three fan-out branches would only add noise.

---

## 6. Code Implementation

An async node uses asyncio.gather to fetch two related pieces of data at the same time. The graph is run with ainvoke because it contains an async node.

```python
import asyncio
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

async def fetch_profile(user_id: str) -> str:
    await asyncio.sleep(0.3)
    return f"Profile for {user_id}"

async def fetch_orders(user_id: str) -> str:
    await asyncio.sleep(0.3)
    return f"Orders for {user_id}"

class State(TypedDict):
    user_id: str
    profile: str
    orders: str

async def gather_user_data(state: State) -> dict:
    profile, orders = await asyncio.gather(
        fetch_profile(state["user_id"]),
        fetch_orders(state["user_id"]),
    )
    return {"profile": profile, "orders": orders}

builder = StateGraph(State)
builder.add_node("gather_user_data", gather_user_data)
builder.add_edge(START, "gather_user_data")
builder.add_edge("gather_user_data", END)

graph = builder.compile()

async def main():
    result = await graph.ainvoke({"user_id": "user-42", "profile": "", "orders": ""})
    print(result)

asyncio.run(main())
```

Output:

```text
{'user_id': 'user-42', 'profile': 'Profile for user-42', 'orders': 'Orders for user-42'}
```

---

## 7. Libraries & Ecosystem

- asyncio.gather from the Python standard library starts awaitables together and collects results in order.
- asyncio.Semaphore limits how many calls run at once and asyncio.wait_for or asyncio.timeout adds deadlines.
- asyncio.to_thread runs an old blocking function in a thread so it does not block the event loop.
- Async clients such as httpx.AsyncClient and AsyncOpenAI make the inner calls truly concurrent.
- graph.ainvoke and graph.astream run a graph that contains async nodes.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Keeps the graph structure simple for small related concurrent work.
- Fast because the awaited calls overlap instead of running one after another.
- Fits operations that belong together as one step.

### 8.2 Limitations

- Only works inside an async node and only helps when the inner calls are really non-blocking.
- The inner calls are invisible to LangGraph streaming and tracing.
- The node retries as one unit so all inner calls run again on a retry.

### 8.3 Alternatives to consider

For substantial independent work that needs its own visibility retries or checkpoints Fan-Out from earlier in this module is the better choice. For sync code that cannot become async a ThreadPoolExecutor inside a normal node is another option.

---

## 9. Best Practices

- Use concurrency inside a node for small tightly related calls and not as a habit for every parallel need.
- Use graph-level fan-out when the parallel work is substantial or needs independent visibility.
- Never call a blocking function like time.sleep or requests.get inside an async node. Use an async client or asyncio.to_thread.
- Cap concurrency with a Semaphore when gathering over a long list.

---

## 10. Real Company Usage

Nodes that need several small pieces of data from different services commonly use asyncio.gather. It keeps both latency and graph structure under control.

The pattern is especially common when one node pulls data from several internal microservices. Each call is small but the combined result is one logical unit.

Choosing between graph-level fan-out and concurrency inside a node is a design decision. It affects tracing retries and checkpoint size and should be made on purpose.

---

## 11. Hands-on Project

Here is a node that gathers three related lookups at the same time and times the whole run.

```python
import asyncio
import time
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

async def fetch_account(user_id: str) -> str:
    await asyncio.sleep(0.4)
    return "active"

async def fetch_activity(user_id: str) -> str:
    await asyncio.sleep(0.4)
    return "5 recent logins"

async def fetch_loyalty(user_id: str) -> str:
    await asyncio.sleep(0.4)
    return "1200 points"

class State(TypedDict):
    user_id: str
    account_status: str
    activity: str
    loyalty_points: str

async def gather_summary(state: State) -> dict:
    status, activity, loyalty = await asyncio.gather(
        fetch_account(state["user_id"]),
        fetch_activity(state["user_id"]),
        fetch_loyalty(state["user_id"]),
    )
    return {"account_status": status, "activity": activity, "loyalty_points": loyalty}

builder = StateGraph(State)
builder.add_node("gather_summary", gather_summary)
builder.add_edge(START, "gather_summary")
builder.add_edge("gather_summary", END)

graph = builder.compile()

async def main():
    start = time.perf_counter()
    result = await graph.ainvoke({"user_id": "user-77", "account_status": "", "activity": "", "loyalty_points": ""})
    print(result)
    print(f"took about {time.perf_counter() - start:.1f} seconds")

asyncio.run(main())
```

Output:

```text
{'user_id': 'user-77', 'account_status': 'active', 'activity': '5 recent logins', 'loyalty_points': '1200 points'}
took about 0.4 seconds
```

Three lookups of 0.4 seconds each finish in about 0.4 seconds in total. Run one after another they would take about 1.2 seconds.

---

## 12. Production Tips & Debugging

- If gather gives no speed up look for a blocking call such as time.sleep requests.get or a sync SDK inside one of the coroutines.
- Measure timing to confirm the concurrency benefit is real.
- Use return_exceptions=True when partial results are still useful.
- Add a timeout to every external call so one slow service cannot hold the node forever.

> **Common mistake**
> 
> Calling a blocking function such as requests.get or time.sleep inside an async helper and expecting gather to overlap it. The blocking call freezes the whole event loop so the calls run one after another. Use an async client or wrap the blocking call with asyncio.to_thread.

---

## 13. Summary

Concurrent tasks use asyncio.gather inside an async node to run small related operations at the same time without adding graph nodes.

- It complements graph-level fan-out and does not replace it.
- gather returns results in argument order and needs truly non-blocking calls.
- Use a Semaphore timeouts and return_exceptions for safe production use.
- The next topic Async Graphs covers designing a whole graph around async execution.

