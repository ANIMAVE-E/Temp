# Parallel Execution

*AI Engineer › LangGraph › Performance Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/parallel-execution

Module 14 built fan-out and fan-in as a structural pattern for running multiple nodes at once. This topic revisits that exact same mechanism through a performance lens specifically quantifying why running independent LLM calls concurrently rather than one after another is often the single biggest latency win available in a graph with multiple independent steps.

If three independent LLM calls each take two seconds running them serially costs six seconds total running them in parallel exactly Module 14's fan-out pattern costs only two the time of the single slowest call.

![Parallel Execution independent LLM calls run at once wall-clock time drops to the slowest one](../images/parallel-execution/1786095028919-768547559.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A research agent similar to Module 16's research agent pattern queried three separate data sources sequentially one node after another each taking roughly two seconds for a unnecessary six-second total wait. Restructuring the graph to fan out to all three sources at once exactly Module 14's pattern and fan back in once all three completed cut the total wait to just over two seconds since the three calls were independent of each other.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Running independent LLM calls one after another wastes real wall-clock time waiting on work that has no actual dependency on the previous call's result.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Running independent LLM calls concurrently exactly Module 14's fan-out and fan-in pattern drops total wall-clock time to the single slowest call instead of the sum of every call.

---

## 2. Core Concepts

### 2.1 Identifying independent work

This optimization only applies to steps with no genuine data dependency between them if one call needs another's result exactly Module 4's normal edge they must stay sequential.

### 2.2 Fan-out fan-in as the mechanism

The implementation is Module 14's fan-out and fan-in. Several edges from one node start branches that run in the same step. add_edge(["a", "b"], "combine") makes the combine node wait until every listed branch has finished. When the number of branches is only known at run time such as one branch per document a conditional edge can return a list of Send objects and LangGraph runs one copy of the node per Send in parallel.

### 2.3 Total time equals the slowest branch

Once parallelized the graph's total latency for that section becomes the single slowest branch's time not the sum of every branch exactly this topic's real-life example.

### 2.4 Diminishing returns beyond a point

Running too many LLM calls at once can hit the provider's rate limits. LangGraph lets you cap this per run with the max_concurrency key in the config passed to invoke. With six one second calls and max_concurrency set to 3 the run takes about two seconds instead of one but stays inside the limit.

| Structure | Total Time for Three 2-Second Calls |
|---|---|
| Serial one after another | 6 seconds |
| Parallel this topic Module 14's pattern | About 2 seconds |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow parallelizing independent LLM calls**
> 
> - Identify independent steps with no data dependency between them.
> - Fan out to a node per independent step exactly Module 14's pattern.
> - Let LangGraph run all fanned-out nodes concurrently.
> - Fan back in once every branch completes merging their results.

![Serial execution taking the sum of three call times versus parallel execution taking only the slowest one](../images/parallel-execution/1786095030945-858127042.png)

---

## 4. Architecture & System Design

### 4.1 The critical path shrinks to the slowest branch

Once independent work is parallelized the graph's overall critical path for that section is bounded by its slowest single branch exactly the latency mechanics this topic quantifies.

---

## 5. Examples

### 5.1 A simple example

Two independent summarization calls run in parallel and a combine node waits for both. time.sleep(1) stands in for each LLM call so the timing is easy to see.

```python
import time
from typing import TypedDict, Annotated
from operator import add
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    summaries: Annotated[list, add]
    report: str

def summarize_news(state: State) -> dict:
    time.sleep(1)
    return {"summaries": ["news summary"]}

def summarize_filings(state: State) -> dict:
    time.sleep(1)
    return {"summaries": ["filings summary"]}

def combine(state: State) -> dict:
    return {"report": " + ".join(sorted(state["summaries"]))}

builder = StateGraph(State)
builder.add_node("news", summarize_news)
builder.add_node("filings", summarize_filings)
builder.add_node("combine", combine)
builder.add_edge(START, "news")
builder.add_edge(START, "filings")
builder.add_edge(["news", "filings"], "combine")
builder.add_edge("combine", END)
graph = builder.compile()

start = time.time()
result = graph.invoke({"summaries": []})
print(result["report"])
print(f"Took {time.time() - start:.1f}s for two 1 second calls")
```

Output:

```text
filings summary + news summary
Took 1.0s for two 1 second calls
```

### 5.2 A slightly bigger example

Six documents fanned out with the Send API so the graph does not need one hard coded node per document. The second run caps concurrency at 3 to stay within a rate limit.

```python
import time
from typing import TypedDict, Annotated
from operator import add
from langgraph.graph import StateGraph, START, END
from langgraph.types import Send

class State(TypedDict):
    documents: list[str]
    summaries: Annotated[list, add]

class DocState(TypedDict):
    document: str

def fan_out(state: State) -> list[Send]:
    return [Send("summarize", {"document": doc}) for doc in state["documents"]]

def summarize(state: DocState) -> dict:
    time.sleep(1)
    return {"summaries": [f"summary of {state['document']}"]}

builder = StateGraph(State)
builder.add_node("summarize", summarize)
builder.add_conditional_edges(START, fan_out, ["summarize"])
builder.add_edge("summarize", END)
graph = builder.compile()

docs = [f"doc_{i}" for i in range(1, 7)]
for limit in (6, 3):
    start = time.time()
    result = graph.invoke({"documents": docs, "summaries": []}, {"max_concurrency": limit})
    print(f"max_concurrency={limit}: {len(result['summaries'])} summaries in {time.time() - start:.1f}s")
```

Output:

```text
max_concurrency=6: 6 summaries in 1.0s
max_concurrency=3: 6 summaries in 2.0s
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A due-diligence agent that needed to summarize five independent documents restructured its graph to process all five concurrently using Module 14's fan-out pattern reducing total processing time from roughly the sum of five sequential calls down to just the slowest single document's processing time.

---

## 6. Code Implementation

The same three source queries built as a serial chain and as a parallel fan-out. Each query sleeps for one second in place of a real LLM call so you can measure the difference on your own laptop.

```python
import time
from typing import TypedDict, Annotated
from operator import add
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    results: Annotated[list, add]

def query_source_a(state: State) -> dict:
    time.sleep(1)
    return {"results": ["Result from source A"]}

def query_source_b(state: State) -> dict:
    time.sleep(1)
    return {"results": ["Result from source B"]}

def query_source_c(state: State) -> dict:
    time.sleep(1)
    return {"results": ["Result from source C"]}

def build(parallel: bool):
    builder = StateGraph(State)
    builder.add_node("source_a", query_source_a)
    builder.add_node("source_b", query_source_b)
    builder.add_node("source_c", query_source_c)
    if parallel:
        for name in ("source_a", "source_b", "source_c"):
            builder.add_edge(START, name)
            builder.add_edge(name, END)
    else:
        builder.add_edge(START, "source_a")
        builder.add_edge("source_a", "source_b")
        builder.add_edge("source_b", "source_c")
        builder.add_edge("source_c", END)
    return builder.compile()

for label, parallel in (("Serial", False), ("Parallel", True)):
    graph = build(parallel)
    start = time.time()
    result = graph.invoke({"results": []})
    print(f"{label}: {len(result['results'])} results in {time.time() - start:.1f}s")
```

Output:

```text
Serial: 3 results in 3.0s
Parallel: 3 results in 1.0s
```

---

## 7. Libraries & Ecosystem

- LangGraph's built-in fan-out and fan-in support from Module 14 including list edges for fan-in and the Send API for a dynamic number of branches.
- The max_concurrency config key which caps how many tasks LangGraph runs at once in a single invoke.
- LangGraph runs sync nodes of the same step in a thread pool and async nodes as asyncio tasks when you call ainvoke. Use async nodes with the model's ainvoke when you fan out to many calls.
- Module 21's tracing tools for confirming branches really overlapped in time rather than running one after another.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Reduces total wall-clock time to the slowest single branch exactly this topic's real-life example's six-to-two-second improvement.
- Requires no change to each individual call's own logic only a change to how the graph is structured.
- Scales naturally with more independent branches up to a genuine practical ceiling.

### 8.2 Limitations

- Only applies to independent work a real data dependency forces sequential execution instead.
- Too many concurrent calls at once can hit provider rate limits a real practical ceiling on this optimization.

### 8.3 Alternatives to consider

For reducing the number of LLM calls needed in the first place rather than running existing calls concurrently Batch Processing the next topic addresses a complementary angle.

---

## 9. Best Practices

- Parallelize only independent steps never force-parallelize work with a real data dependency between branches.
- Watch for provider rate limits when fanning out to many concurrent calls at once a genuine practical ceiling.
- Use Module 21's tracing tools to confirm branches execute concurrently not just appear structurally parallel.

---

## 10. Real Company Usage

Agents querying multiple independent data sources or documents commonly restructure their graph around Module 14's fan-out pattern specifically for this topic's latency benefit.

Teams quantify the benefit directly comparing serial versus parallel wall-clock time exactly this topic's six-to-two-second example to justify the restructuring effort.

Watching provider rate limits when scaling up concurrent calls is considered essential avoiding a genuine practical ceiling on this optimization's benefit.

---

## 11. Hands-on Project

Here is a script that measures the real latency of three independent LLM calls run one after another and then in parallel through Module 14's fan-out pattern. It needs an OpenAI API key.

```python
import time
from typing import TypedDict, Annotated
from operator import add
from langgraph.graph import StateGraph, START, END
from langchain_openai import ChatOpenAI

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    summaries: Annotated[list, add]

def summarize_doc_a(state: State) -> dict:
    result = model.invoke("Summarize in one sentence: Company A had strong Q3 earnings.")
    return {"summaries": [result.content]}

def summarize_doc_b(state: State) -> dict:
    result = model.invoke("Summarize in one sentence: Company B launched a new product.")
    return {"summaries": [result.content]}

def summarize_doc_c(state: State) -> dict:
    result = model.invoke("Summarize in one sentence: Company C faced regulatory challenges.")
    return {"summaries": [result.content]}

builder = StateGraph(State)
builder.add_node("doc_a", summarize_doc_a)
builder.add_node("doc_b", summarize_doc_b)
builder.add_node("doc_c", summarize_doc_c)
builder.add_edge(START, "doc_a")
builder.add_edge(START, "doc_b")
builder.add_edge(START, "doc_c")
builder.add_edge("doc_a", END)
builder.add_edge("doc_b", END)
builder.add_edge("doc_c", END)
graph = builder.compile()

start = time.time()
for node in (summarize_doc_a, summarize_doc_b, summarize_doc_c):
    node({"summaries": []})
serial_time = time.time() - start

start = time.time()
result = graph.invoke({"summaries": []})
parallel_time = time.time() - start

print(f"Serial: 3 LLM calls took {serial_time:.2f}s")
print(f"Parallel: 3 LLM calls took {parallel_time:.2f}s")
for summary in result["summaries"]:
    print("-", summary)
```

The serial time is roughly the sum of the three call times while the parallel time is close to the slowest single call. The exact numbers change from run to run with network and model load but the gap is what this topic is about.

---

## 12. Production Tips & Debugging

- Confirm branches are independent before parallelizing. Forcing a dependent step into a parallel branch produces wrong results not just wasted effort.
- Give every state key that parallel branches write to a reducer such as Annotated[list, add]. Two branches writing a plain key in the same step raise an InvalidUpdateError.
- Monitor provider rate limits as concurrent call volume grows and cap it with max_concurrency.
- Use Module 21's tracing to confirm parallel branches actually overlap in time rather than only looking parallel in the graph drawing.

> **Common mistake**
> 
> Fanning out steps that actually have a hidden data dependency like one branch needing a value another branch computes producing subtly wrong results since both now run concurrently with neither having the other's output yet.

---

## 13. Summary

Running independent LLM calls concurrently exactly Module 14's fan-out and fan-in pattern drops total wall-clock time to the single slowest call instead of the sum of every call.

- It only applies to independent steps a real data dependency forces sequential execution.
- It requires no change to any individual call's own logic only to how the graph is structured.
- The next topic Batch Processing addresses a complementary angle reducing the number of calls needed rather than running existing ones concurrently.

