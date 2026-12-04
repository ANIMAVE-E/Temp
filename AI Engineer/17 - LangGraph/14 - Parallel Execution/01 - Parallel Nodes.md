# Parallel Nodes

*AI Engineer › LangGraph › Parallel Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/parallel-nodes

Module 4's Parallel Edge topic introduced the basic mechanism of several edges leaving one node. This module treats parallel execution as its own subject. It starts here with parallel nodes and the timing maths behind why running independent work at the same time helps.

The core idea is simple: running three independent steps one after another takes the sum of their durations while running them in parallel takes roughly as long as the slowest one.

![Independent nodes running at the same time total time shrinking to the slowest one not the sum](../images/parallel-nodes/1786087592576-331758572.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team ran three independent API calls sequentially each taking about one second for a total of three seconds before their graph could proceed. Running the exact same three calls in parallel cut total wait time down to roughly one second the duration of the single slowest call a genuine measurable improvement with zero change to any individual call itself.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Running genuinely independent steps sequentially wastes real time since nothing about the steps themselves actually requires waiting for one before starting the next.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Understanding the real performance mathematics behind parallel execution sum versus slowest motivates deliberately identifying and parallelizing independent work wherever it exists in a graph.

---

## 2. Core Concepts

### 2.1 Sequential time is a sum

Running node A then B then C one after another takes A plus B plus C even if none of them depend on each other's output.

### 2.2 Parallel time is the maximum

Running the same three nodes at the same time takes roughly as long as the slowest one (plus a little overhead) because the others finish within that window.

### 2.3 The benefit scales with how uneven the durations are

The speedup is the sum divided by the slowest. Three nodes of one second each go from three seconds to one which is a 3x gain. Nodes of 0.2 and 0.2 and 2.6 seconds go from three seconds to 2.6 which is barely faster. So parallelising pays most when the branches take similar time.

### 2.4 Real gains require genuine independence

This math only holds when the nodes are genuinely independent exactly the requirement already established in Module 4's Parallel Edge topic. A hidden dependency breaks the whole benefit.

| Execution Style | Total Time |
|---|---|
| Sequential | Sum of every node's duration |
| Parallel | Duration of the single slowest node |

### 2.5 Parallel means waiting at the same time

LangGraph runs sync nodes in a thread pool and async nodes on the event loop. That overlaps time spent waiting on networks, disks and sleeps which is where LLM and API heavy graphs spend most of their time. CPU heavy pure Python work such as a big loop does not speed up because Python's GIL lets only one thread run Python code at a time.

### 2.6 What parallel branches see

All nodes in the same step read the state as it was when the step started. One branch cannot see what another branch writes until the step ends. If two branches write the same key in one step LangGraph raises InvalidUpdateError unless that key has a reducer that says how to combine the values.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow identifying parallelization opportunities**
> 
> - List every node in a graph and what each one genuinely depends on.
> - Identify nodes with no dependency on each other's output.
> - Wire those nodes as parallel branches from a shared source exactly like Module 4's Parallel Edge pattern.
> - Measure actual before-and-after latency confirming the real improvement.

![Sequential three nodes taking the sum of all three times versus parallel three nodes taking the time of the single slowest one](../images/parallel-nodes/1786087594741-836878885.png)

---

## 4. Architecture & System Design

### 4.1 Where the real benefit comes from

The performance benefit comes entirely from overlapping independent wait time not from making any individual step itself faster.

---

## 5. Examples

### 5.1 A simple example

Two independent lookups for a train booking timed once in a chain and once in parallel. The same node functions are used for both graphs.

```python
import time
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    pnr: str
    seat: str
    meal: str

def fetch_seat(state: State) -> dict:
    time.sleep(0.5)
    return {"seat": "S4 32"}

def fetch_meal(state: State) -> dict:
    time.sleep(0.5)
    return {"meal": "veg thali"}

def build(edges):
    builder = StateGraph(State)
    builder.add_node("fetch_seat", fetch_seat)
    builder.add_node("fetch_meal", fetch_meal)
    for a, b in edges:
        builder.add_edge(a, b)
    return builder.compile()

sequential = build([(START, "fetch_seat"), ("fetch_seat", "fetch_meal"), ("fetch_meal", END)])
parallel = build([(START, "fetch_seat"), (START, "fetch_meal"), ("fetch_seat", END), ("fetch_meal", END)])

for name, graph in [("sequential", sequential), ("parallel", parallel)]:
    start = time.perf_counter()
    result = graph.invoke({"pnr": "4521873390", "seat": "", "meal": ""})
    print(f"{name}: {time.perf_counter() - start:.1f}s -> {result['seat']} and {result['meal']}")
```

Output: sequential: 1.0s -> S4 32 and veg thali then parallel: 0.5s -> S4 32 and veg thali. Same result in half the time because the two half second waits overlap.

### 5.2 A slightly bigger example

Two parallel branches that both write a shared status field. The first graph fails and the second fixes it with a reducer.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.errors import InvalidUpdateError

class PlainState(TypedDict):
    city: str
    weather: str
    hotels: str
    status: list[str]

class SafeState(TypedDict):
    city: str
    weather: str
    hotels: str
    status: Annotated[list[str], operator.add]

def get_weather(state) -> dict:
    return {"weather": f"{state['city']}: 31C", "status": ["weather ready"]}

def get_hotels(state) -> dict:
    return {"hotels": f"12 hotels in {state['city']}", "status": ["hotels ready"]}

def build(state_class):
    builder = StateGraph(state_class)
    builder.add_node("get_weather", get_weather)
    builder.add_node("get_hotels", get_hotels)
    builder.add_edge(START, "get_weather")
    builder.add_edge(START, "get_hotels")
    builder.add_edge("get_weather", END)
    builder.add_edge("get_hotels", END)
    return builder.compile()

start = {"city": "Goa", "weather": "", "hotels": "", "status": []}

try:
    build(PlainState).invoke(start)
except InvalidUpdateError as error:
    print("Plain state:", str(error).splitlines()[0])

result = build(SafeState).invoke(start)
print("Safe state:", sorted(result["status"]))
print(result["weather"], "|", result["hotels"])
```

Output: Plain state: At key 'status': Can receive only one value per step. Use an Annotated key to handle multiple values. Then Safe state: ['hotels ready', 'weather ready'] and Goa: 31C | 12 hotels in Goa. The weather and hotels keys are fine because each branch writes its own key. Only the shared status key needs the operator.add reducer. Merge Results later in this module covers reducers for parallel branches in depth.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A candidate screening agent ran a resume parser a skills database lookup and a background check API call in parallel since all three were genuinely independent cutting total screening latency from the sum of all three calls down to just the duration of the slowest one the background check.

---

## 6. Code Implementation

Three simulated independent nodes wired in parallel from START and timed. Each one sleeps for a second to stand in for a slow API call.

```python
import time
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    a_result: str
    b_result: str
    c_result: str

def slow_a(state: State) -> dict:
    time.sleep(1)
    return {"a_result": "A done"}

def slow_b(state: State) -> dict:
    time.sleep(1)
    return {"b_result": "B done"}

def slow_c(state: State) -> dict:
    time.sleep(1)
    return {"c_result": "C done"}

parallel_builder = StateGraph(State)
parallel_builder.add_node("slow_a", slow_a)
parallel_builder.add_node("slow_b", slow_b)
parallel_builder.add_node("slow_c", slow_c)
parallel_builder.add_edge(START, "slow_a")
parallel_builder.add_edge(START, "slow_b")
parallel_builder.add_edge(START, "slow_c")
parallel_builder.add_edge("slow_a", END)
parallel_builder.add_edge("slow_b", END)
parallel_builder.add_edge("slow_c", END)

parallel_graph = parallel_builder.compile()

start = time.time()
parallel_graph.invoke({"a_result": "", "b_result": "", "c_result": ""})
print(f"Parallel took: {time.time() - start:.2f} seconds")
```

Output: Parallel took: 1.01 seconds (your number may differ by a few hundredths). Three one second sleeps finished in about one second instead of three.

---

## 7. Libraries & Ecosystem

- LangGraph StateGraph runs every node that is ready in the same step concurrently. Several edges from one source (Module 4 Parallel Edge) are the simplest way to get there.
- Sync nodes run in a thread pool and async nodes (Module 3 Async Node) run on the event loop. Both overlap waiting time. Async Graphs later in this module goes deeper.
- Annotated keys with reducers such as operator.add let several branches write to the same field safely.
- Python's time.perf_counter is the right clock for measuring before and after latency.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A genuine measurable latency improvement for graphs with independent work.
- The benefit requires no change to any individual node's own logic or duration.
- Scales naturally to any number of genuinely independent parallel branches.

### 8.2 Limitations

- Only helps when nodes are genuinely independent a hidden dependency breaks the benefit entirely.
- The total speedup is capped by the single slowest branch not eliminated by adding more parallel branches.
- CPU heavy pure Python work does not get faster because LangGraph runs sync nodes in threads and Python's GIL lets only one thread run Python code at a time.
- Parallel branches cannot see each other's writes until the step ends.

### 8.3 Alternatives to consider

For understanding the specific mechanism of splitting one node's output into multiple parallel branches Fan-Out the next topic in this module covers that pattern directly.

---

## 9. Best Practices

- Always measure actual before-and-after latency confirming a real improvement rather than assuming one.
- Double check genuine independence before parallelizing exactly the same caution from Module 4's Parallel Edge topic.
- Focus parallelization effort on the nodes with the most significant individual duration first for the biggest relative gain.

---

## 10. Real Company Usage

Retrieval heavy agents are the most common case. A RAG graph often searches a vector store and a keyword index and a web API at the same time because each search spends almost all its time waiting on the network.

LangChain's own documentation teaches this as the parallelization workflow pattern for LLM apps: run independent subtasks such as several checks on one answer side by side and then combine their results.

The same idea appears in the tool calling loop. Models from OpenAI and Anthropic can ask for several tool calls in one turn (Module 9 Parallel Tool Calling) and ToolNode runs them concurrently for the same reason.

---

## 11. Hands-on Project

Here is a working comparison directly measuring sequential versus parallel execution time for the same three independent steps.

```python
import time
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    a_result: str
    b_result: str
    c_result: str

def slow_a(state: State) -> dict:
    time.sleep(0.5)
    return {"a_result": "A done"}

def slow_b(state: State) -> dict:
    time.sleep(0.8)
    return {"b_result": "B done"}

def slow_c(state: State) -> dict:
    time.sleep(0.3)
    return {"c_result": "C done"}

sequential_builder = StateGraph(State)
sequential_builder.add_node("slow_a", slow_a)
sequential_builder.add_node("slow_b", slow_b)
sequential_builder.add_node("slow_c", slow_c)
sequential_builder.add_edge(START, "slow_a")
sequential_builder.add_edge("slow_a", "slow_b")
sequential_builder.add_edge("slow_b", "slow_c")
sequential_builder.add_edge("slow_c", END)
sequential_graph = sequential_builder.compile()

parallel_builder = StateGraph(State)
parallel_builder.add_node("slow_a", slow_a)
parallel_builder.add_node("slow_b", slow_b)
parallel_builder.add_node("slow_c", slow_c)
parallel_builder.add_edge(START, "slow_a")
parallel_builder.add_edge(START, "slow_b")
parallel_builder.add_edge(START, "slow_c")
parallel_builder.add_edge("slow_a", END)
parallel_builder.add_edge("slow_b", END)
parallel_builder.add_edge("slow_c", END)
parallel_graph = parallel_builder.compile()

start = time.time()
sequential_graph.invoke({"a_result": "", "b_result": "", "c_result": ""})
sequential_time = time.time() - start

start = time.time()
parallel_graph.invoke({"a_result": "", "b_result": "", "c_result": ""})
parallel_time = time.time() - start

print(f"Sequential: {sequential_time:.2f}s (sum of 0.5 + 0.8 + 0.3)")
print(f"Parallel: {parallel_time:.2f}s (roughly the slowest, 0.8)")
```

Run this script and you see about Sequential: 1.60s and Parallel: 0.80s. The exact numbers vary by a few hundredths of a second on each machine but the sequential run is close to the sum and the parallel run is close to the slowest node.

---

## 12. Production Tips & Debugging

- Always measure real latency before and after parallelizing rather than assuming the theoretical benefit automatically applies.
- Focus on parallelizing the nodes contributing the most to total sequential time first for the biggest practical impact.
- Re-verify genuine independence carefully before parallelizing since a subtle hidden dependency silently breaks correctness not just performance.
- If a parallel run fails with InvalidUpdateError: At key ... Can receive only one value per step two branches wrote the same key. Give that key a reducer or let each branch write its own key.
- Watch out for rate limits. Three parallel LLM calls hit your provider at the same moment so a tight per minute quota can turn a speedup into retries.

> **Common mistake**
> 
> Parallelising nodes without confirming they are independent. Nodes in the same step all read the state as it was when the step began so a node that needs another branch's result sees the old empty value. If two branches also write the same key without a reducer the run fails with InvalidUpdateError.

---

## 13. Summary

Parallel nodes cut the time of independent work from the sum of every node's duration down to roughly the slowest one. That is a real and measurable gain for independent steps that spend their time waiting.

- The benefit only holds for genuinely independent nodes exactly the requirement from Module 4's Parallel Edge topic.
- Parallel nodes in one step all read the same starting state and two of them writing one key need a reducer.
- The speedup comes from overlapping waiting time (API calls and sleeps) and not from CPU heavy Python work.
- Always measure actual latency improvement focusing effort on the most time-consuming independent steps first.
- The next topic Fan-Out covers the specific pattern of splitting execution into multiple parallel branches.

