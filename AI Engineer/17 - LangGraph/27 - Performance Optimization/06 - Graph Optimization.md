# Graph Optimization

*AI Engineer › LangGraph › Performance Optimization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/graph-optimization

Every earlier topic in this module made individual calls cheaper or faster. Caching reuses answers. Batching groups requests. Prompt optimization and token reduction shrink what is sent. Graph Optimization steps back and looks at the structure of the StateGraph itself from Module 1. It asks whether every node still needs to exist and whether some can be merged or run in parallel or moved earlier so that a request needs fewer LLM round trips in total.

Graphs grow the same way any codebase grows. Each new feature adds a node and nobody goes back to check whether the old shape still makes sense. A periodic structural review is a separate optimization pass with its own rules. Every LLM call you remove saves its full latency and its full cost. That is usually a bigger win than shaving tokens off a call that still has to happen.

![Graph Optimization fewer nodes fewer LLM round trips the structure itself streamlined](../images/graph-optimization/1786095282111-710481224.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A document intake graph had grown over a year of feature additions. It had four sequential nodes and each one made its own LLM call to pull one field from the same input text: the title then the author then the date and then a summary. Each call took about a second so the user waited four seconds before anything else could run. A review showed that one call using Module 19's structured output with a schema covering all four fields returned the same values. Four round trips became one and nothing the user saw changed.

### 1.2 The business problem

> 💡 **The business problem**
> 
> LLM calls are the slowest and most expensive steps in almost every graph. A graph that has grown node by node often makes more round trips than the work needs. The user pays for that in waiting time. The company pays for it in tokens because every extra call resends the system prompt and the input text.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Caching and prompt trimming only make each call cheaper. Graph optimization removes calls altogether. It merges nodes that read the same input and deletes routing that never branches. It runs independent nodes in parallel and puts cheap checks in front of expensive ones. The result is the same output with fewer steps.

---

## 2. Core Concepts

### 2.1 Merging sequential extraction nodes

When several nodes read the same input and each extracts one piece of information they can usually become a single node. Module 19's structured output lets one call return every field as a typed object. The saving is direct. N calls become one and the input text is sent once instead of N times.

### 2.2 Removing genuinely unnecessary routing

A Module 5 conditional edge whose router returns the same answer for almost every request is a routing decision that does no work. Module 21's tracing data shows how often each branch is really taken. If a branch has not fired in weeks then replace the conditional edge with a plain Module 4 edge. If the router itself calls an LLM to decide then removing it also removes a full round trip.

### 2.3 Reordering for early termination

Put cheap deterministic checks such as input length or file type or a required field before any expensive LLM node. A conditional edge after the check can send bad input straight to a rejection node. Every request that fails the check then costs zero model calls instead of one or more.

### 2.4 Reviewing with real usage data

Module 21's traces tell you which nodes run on real traffic and how long each one takes and how many tokens it uses. Base every structural change on that data. A node that looks redundant in the code may be the one that catches a rare but costly failure.

### 2.5 Running independent nodes in parallel

Two nodes that do not depend on each other's output do not need to run one after the other. Adding an edge from the same parent to both makes LangGraph run them in the same step as in Module 14. This does not reduce the number of calls. Latency drops from the sum of both nodes to the slower of the two.

| Structural change | What it saves | Main risk |
|---|---|---|
| Merging extraction nodes with Module 19 structured output | N calls become 1 and the input is sent once | Harder to see which field failed |
| Replacing a router that always picks the same branch with a plain edge | One routing step or one LLM call | The rare branch stops being handled |
| Running independent nodes in parallel (Module 14) | Latency becomes the slowest node instead of the sum | No fewer calls so cost stays the same |
| Moving cheap checks before expensive LLM calls | No model call for invalid input | Checks that are too strict reject good input |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow optimizing a graph's structure**
> 
> - Pull Module 21's traces for a representative week and list every node with its call count and average latency and token use.
> - Find sequential nodes that read the same input and could share one Module 19 structured call.
> - Find conditional edges whose router almost always returns the same branch.
> - Find independent nodes that run one after another and could fan out in parallel.
> - Move cheap validation before expensive LLM calls.
> - Change one thing at a time and rerun Module 26's test suite before the next change.

### 3.2 Reading the structure of a compiled graph

Every compiled graph exposes get_graph(). Calling draw_mermaid() on it returns a Mermaid diagram of nodes and edges and draw_mermaid_png() renders it as an image. Put this next to the trace data. The diagram shows what could run and the traces show what really runs.

![Four sequential LLM nodes making four round trips merged into two nodes making two round trips](../images/graph-optimization/1786095284198-857276232.png)

---

## 4. Architecture & System Design

### 4.1 A leaner graph same outcome

The goal is the same end result with fewer structural steps. The user should not be able to tell that anything changed apart from speed. That is why the before and after graphs must produce the same output on the same test inputs before you ship the leaner one.

### 4.2 What to measure before and after

Measure four numbers per request on the same test inputs: LLM calls and total tokens and end to end latency and output quality from Module 26's tests. A good structural change lowers the first three and leaves the fourth unchanged. If quality drops then the change is not an optimization.

| Metric | Where it comes from | Expected change |
|---|---|---|
| LLM calls per request | Module 21 traces or a call counter | Down |
| Tokens per request | Usage metadata on each model response | Down when merging |
| End to end latency | Traces or a timer around invoke | Down |
| Output quality | Module 26 regression tests | Unchanged |

---

## 5. Examples

### 5.1 A simple example

Two nodes each pull one field from an invoice. Merging them into one structured extraction halves the model calls. The fake model below counts calls so the script runs without an API key.

```python
from typing import TypedDict
from pydantic import BaseModel
from langgraph.graph import StateGraph, START, END

class FakeStructuredModel:
    def __init__(self):
        self.calls = 0

    def extract(self, schema: type[BaseModel], text: str) -> BaseModel:
        self.calls += 1
        fields = dict(line.split(": ", 1) for line in text.splitlines())
        return schema(**{name: fields[name] for name in schema.model_fields})

class InvoiceNo(BaseModel):
    invoice_no: str

class Amount(BaseModel):
    amount: str

class InvoiceFields(BaseModel):
    invoice_no: str
    amount: str

class State(TypedDict, total=False):
    text: str
    invoice_no: str
    amount: str

model = FakeStructuredModel()

def get_invoice_no(state: State) -> dict:
    return {"invoice_no": model.extract(InvoiceNo, state["text"]).invoice_no}

def get_amount(state: State) -> dict:
    return {"amount": model.extract(Amount, state["text"]).amount}

def get_both(state: State) -> dict:
    return model.extract(InvoiceFields, state["text"]).model_dump()

before = StateGraph(State)
before.add_node("get_invoice_no", get_invoice_no)
before.add_node("get_amount", get_amount)
before.add_edge(START, "get_invoice_no")
before.add_edge("get_invoice_no", "get_amount")
before.add_edge("get_amount", END)
before = before.compile()

after = StateGraph(State)
after.add_node("get_both", get_both)
after.add_edge(START, "get_both")
after.add_edge("get_both", END)
after = after.compile()

text = "invoice_no: INV-2041\namount: Rs 18,500"
for name, graph in [("before", before), ("after", after)]:
    model.calls = 0
    result = graph.invoke({"text": text})
    print(name, result["invoice_no"], result["amount"], "model calls:", model.calls)
```

Output:

```text
before INV-2041 Rs 18,500 model calls: 2
after INV-2041 Rs 18,500 model calls: 1
```

### 5.2 A slightly bigger example

A validation node placed before an expensive summarisation node. A conditional edge sends empty or very short text to a rejection node so only valid input ever reaches the LLM.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

llm_calls = 0

def fake_summarise(text: str) -> str:
    global llm_calls
    llm_calls += 1
    return text[:40] + "..."

class State(TypedDict, total=False):
    text: str
    valid: bool
    summary: str

def validate(state: State) -> dict:
    words = len(state["text"].split())
    return {"valid": 20 <= words <= 5000}

def summarise(state: State) -> dict:
    return {"summary": fake_summarise(state["text"])}

def reject(state: State) -> dict:
    return {"summary": "Rejected: text must be 20 to 5000 words"}

def after_validate(state: State) -> str:
    return "summarise" if state["valid"] else "reject"

builder = StateGraph(State)
builder.add_node("validate", validate)
builder.add_node("summarise", summarise)
builder.add_node("reject", reject)
builder.add_edge(START, "validate")
builder.add_conditional_edges("validate", after_validate, ["summarise", "reject"])
builder.add_edge("summarise", END)
builder.add_edge("reject", END)
graph = builder.compile()

inputs = [
    "hi",
    "",
    "The monsoon session of Parliament discussed the new data protection rules " * 3,
]
for text in inputs:
    print(graph.invoke({"text": text})["summary"])
print("LLM calls:", llm_calls, "of", len(inputs), "requests")
```

Output:

```text
Rejected: text must be 20 to 5000 words
Rejected: text must be 20 to 5000 words
The monsoon session of Parliament discus...
LLM calls: 1 of 3 requests
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A document processing pipeline used tracing data to find three sequential nodes that each made a separate LLM call to check a different property of the same document. Merging them into one Module 19 structured extraction removed two round trips per document. Those calls were the slowest steps in the pipeline so average latency per document fell by more than half. The team kept the old graph behind a flag for a week and compared outputs on live traffic before deleting it.

---

## 6. Code Implementation

This is the production version of the merged node from the real-life example. One Module 19 structured call replaces four extraction nodes. It needs an OpenAI API key to run.

```python
from typing import TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END

class DocumentInfo(BaseModel):
    title: str = Field(description="Document title")
    author: str = Field(description="Person or team that wrote it")
    date: str = Field(description="Date in YYYY-MM-DD format")
    summary: str = Field(description="One sentence summary")

class State(TypedDict, total=False):
    document_text: str
    title: str
    author: str
    date: str
    summary: str

model = ChatOpenAI(model="gpt-4o-mini", temperature=0)
structured_model = model.with_structured_output(DocumentInfo)

def extract_all_fields(state: State) -> dict:
    result = structured_model.invoke(
        "Extract the title, author, date and a one sentence summary from this document.\n\n"
        + state["document_text"]
    )
    return result.model_dump()

builder = StateGraph(State)
builder.add_node("extract_all_fields", extract_all_fields)
builder.add_edge(START, "extract_all_fields")
builder.add_edge("extract_all_fields", END)
graph = builder.compile()
```

---

## 7. Libraries & Ecosystem

- LangSmith tracing from Module 21 gives call counts and latency per node. That is the data every structural decision should rest on.
- with_structured_output from Module 19 is the main tool for merging several extraction nodes into one call.
- graph.get_graph().draw_mermaid() and draw_mermaid_png() on a compiled graph draw its structure. This makes redundant nodes and dead branches easy to spot.
- Module 14's fan out with several edges from one node lets independent nodes run in the same step without any extra code.
- Module 26's tests are the safety net that proves the leaner graph still produces the same output.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Removes whole LLM round trips. That saves both latency and cost unlike optimizations that only make a call smaller.
- A smaller graph is easier to read and test and debug.
- Decisions rest on Module 21's real usage data rather than guesses.
- Moving cheap checks forward means invalid requests cost no model calls at all.

### 8.2 Limitations

- Merging nodes that were separate for a reason such as independent error handling from Module 20 loses that isolation.
- One big structured call can be less accurate than several focused calls when the fields need different reasoning. Measure quality as well as speed.
- Parallel execution cuts latency but not cost since the number of calls stays the same.
- A structural change is riskier than a prompt change and needs the full Module 26 test suite.

### 8.3 Alternatives to consider

Sometimes the slow part is not the number of nodes. It is the time it takes to start up expensive resources such as tool clients or an embedding model. The next and final topic in this module is Lazy Loading and it deals with that.

---

## 9. Best Practices

- Base structural changes on Module 21's tracing data and not on what the code looks like.
- Change one thing at a time and rerun Module 26's full test suite after each change.
- Compare outputs of the old and new graph on the same inputs before switching traffic over.
- Keep separation that exists for a reason such as isolated Module 20 error handling or a human approval step.
- Prefer parallel fan out when nodes are independent but need different prompts. Prefer merging when they read the same input for related fields.

---

## 10. Real Company Usage

Anthropic's guide Building effective agents (December 2024) advises starting with the simplest setup that works and adding steps only when they clearly improve results. A structural review is the same idea applied after the fact. You remove the steps that no longer earn their place.

The LLMCompiler paper by Kim and others (2023) plans independent tool calls up front and runs them in parallel instead of one after another. It reported lower latency and cost than a sequential ReAct style loop and LangGraph has a tutorial that rebuilds it. The same principle applies to any graph with independent steps.

OpenAI and Anthropic and Google all support schema based structured output in their APIs. That is what makes merging several extraction calls into one practical. Teams that do this keep regression tests around the merged node because a schema change now affects every field at once.

---

## 11. Hands-on Project

Here is a runnable comparison of a graph with four sequential extraction nodes and the same graph merged into one node. A fake structured model adds 0.3 seconds per call to stand in for network latency and counts the calls. That way it runs without an API key. Swap the fake for ChatOpenAI with with_structured_output as in section 6 to try it for real.

```python
import time
from typing import TypedDict
from pydantic import BaseModel, create_model
from langgraph.graph import StateGraph, START, END

LATENCY = 0.3

class FakeStructuredModel:
    def __init__(self):
        self.calls = 0

    def extract(self, schema: type[BaseModel], text: str) -> BaseModel:
        self.calls += 1
        time.sleep(LATENCY)
        fields = dict(line.split(": ", 1) for line in text.splitlines())
        return schema(**{name: fields[name] for name in schema.model_fields})

class DocumentInfo(BaseModel):
    title: str
    author: str
    date: str
    summary: str

class State(TypedDict, total=False):
    document_text: str
    title: str
    author: str
    date: str
    summary: str

model = FakeStructuredModel()
FIELDS = ["title", "author", "date", "summary"]

def make_single_field_node(field: str):
    schema = create_model(f"{field.title()}Only", **{field: (str, ...)})
    def node(state: State) -> dict:
        return {field: getattr(model.extract(schema, state["document_text"]), field)}
    return node

def build_unoptimized():
    builder = StateGraph(State)
    previous = START
    for field in FIELDS:
        builder.add_node(f"extract_{field}", make_single_field_node(field))
        builder.add_edge(previous, f"extract_{field}")
        previous = f"extract_{field}"
    builder.add_edge(previous, END)
    return builder.compile()

def extract_all_fields(state: State) -> dict:
    return model.extract(DocumentInfo, state["document_text"]).model_dump()

def build_optimized():
    builder = StateGraph(State)
    builder.add_node("extract_all_fields", extract_all_fields)
    builder.add_edge(START, "extract_all_fields")
    builder.add_edge("extract_all_fields", END)
    return builder.compile()

document_text = (
    "title: Q3 Report\n"
    "author: Finance Team\n"
    "date: 2026-10-01\n"
    "summary: Revenue grew 18 percent on strong UPI volumes"
)

results = {}
for name, graph in [("unoptimized", build_unoptimized()), ("optimized", build_optimized())]:
    model.calls = 0
    start = time.perf_counter()
    result = graph.invoke({"document_text": document_text})
    elapsed = time.perf_counter() - start
    nodes = [n for n in graph.get_graph().nodes if not n.startswith("__")]
    results[name] = {k: result[k] for k in FIELDS}
    print(f"{name}: nodes={len(nodes)} model_calls={model.calls} time={elapsed:.1f}s")

print("Same output:", results["unoptimized"] == results["optimized"])
print(results["optimized"])
```

Output:

```text
unoptimized: nodes=4 model_calls=4 time=1.2s
optimized: nodes=1 model_calls=1 time=0.3s
Same output: True
{'title': 'Q3 Report', 'author': 'Finance Team', 'date': '2026-10-01', 'summary': 'Revenue grew 18 percent on strong UPI volumes'}
```

Both graphs return the same four fields. The optimized graph has one node instead of four. It makes one model call instead of four and finishes in about a quarter of the time. With a real model the saving has the same shape: one round trip and one copy of the input text instead of four.

---

## 12. Production Tips & Debugging

- Review Module 21's traces every few months and look for nodes that read the same input or routers that never branch.
- After merging extraction nodes log which fields come back empty so you still know which part failed.
- Run old and new graphs side by side on a sample of real traffic before deleting the old one.
- If a merged call starts returning worse values for one field then split that field back out rather than tuning a giant prompt.
- Put the draw_mermaid() output in code review so structural changes are visible to everyone.

> **Common mistake**
> 
> Merging nodes that were kept separate on purpose. For example each extraction step may have had its own Module 20 retry and error message. After the merge one failure takes down all fields and the logs no longer say which field caused it.

---

## 13. Summary

Graph optimization reviews the structure of the graph from Module 1. It merges nodes that read the same input and removes routing that never branches. It runs independent nodes in parallel and puts cheap checks before expensive calls. Together these cut the number of LLM round trips a request needs.

- Every structural decision should rest on Module 21's tracing data.
- Merging saves calls and cost while parallel execution saves latency only.
- Structural changes carry more risk than earlier optimizations in this module. Rerun Module 26's suite and compare outputs before switching.
- The final topic in this module is Lazy Loading. It looks at a different cost: expensive resources that are set up before anyone needs them.

