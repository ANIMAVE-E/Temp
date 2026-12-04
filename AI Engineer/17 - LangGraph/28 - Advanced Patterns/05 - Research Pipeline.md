# Research Pipeline

*AI Engineer › LangGraph › Advanced Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/research-pipeline

Planner + Executor in the previous topic handled any multi step task one step at a time. Research Pipeline specialises that idea for research. It combines Module 14's parallel execution with Module 18's retrieval and citation generation and Module 20's error handling. The result is one agent that queries several sources at the same time and tolerates a source that fails and writes an answer where every claim points to its source.

Research benefits from parallelism because sources are usually independent. Querying three sources one after another takes the sum of their latencies. Querying them together takes about as long as the slowest one. Citations matter just as much because a research answer that cannot be checked is hard to trust.

![Research Pipeline parallel search then synthesis a complete research capstone agent](../images/research-pipeline/1786095683952-683732487.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's research agent was an early Planner + Executor that queried a news API and an internal document store and a filings database one after another. Answers took the sum of all three calls and gave no way to tell which claim came from where. When the filings service timed out the whole request failed. They rebuilt it as a Research Pipeline. All three sources were queried in parallel and each source node caught its own errors. The synthesis step numbered every passage and cited them inline. Latency dropped to roughly the slowest source and analysts could click through to each cited passage.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Sequential queries to independent sources waste time. An answer without source attribution cannot be verified. A pipeline where one failing source kills the request is fragile because some source is almost always slow or down.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A Research Pipeline fans out to every source in parallel and keeps going when one fails. It merges the findings and writes one answer that cites each claim. Speed and trust and robustness come from the same structure.

---

## 2. Core Concepts

### 2.1 Fanning out to sources exactly Module 14

Each independent source gets its own branch. With a fixed set of sources you add an edge from START to each source node as in Module 14. When the list of sources is decided at runtime a routing function returns one Send per source and LangGraph runs a copy of the same node for each. Both run in the same superstep so they execute in parallel.

### 2.2 Retrieval per source exactly Module 18

Each source branch runs its own retrieval from Module 18. A vector store branch runs a similarity search over chunks. A news branch calls a search API. Each branch keeps only its top few passages so the synthesis prompt stays small. Every passage keeps its source name and ideally a link or document id.

### 2.3 Synthesizing with citations exactly Module 18

Findings from all branches are merged with a list reducer such as operator.add. The synthesis node numbers the passages and asks the model to answer only from them with a citation number on every claim. This is Module 18's citation generation. A final check confirms that every cited number exists so the model cannot invent a source.

### 2.4 Handling a source that fails

In LangGraph an uncaught exception in one parallel branch fails the whole step. Each source node should therefore catch its own errors and write them to an errors list instead of raising. The synthesis step then works with whatever sources succeeded and can tell the user which ones were missing.

### 2.5 Fixed sources versus a dynamic list

If every request uses the same sources then static edges from START are simplest. If a planner or the user picks the sources per request then return a list of Send objects from a routing function. Each Send carries its own small input such as the question and the source name. The receiving node runs once per Send and all of them write into the same reducer field.

| Fan out style | How | Use when |
|---|---|---|
| Static edges | add_edge(START, node) for each source | The same sources for every request |
| Send | A routing function returns one Send per source | Sources are chosen at runtime |

| Piece | Sourced from |
|---|---|
| Querying sources in parallel | Module 14 fan out and Send |
| Merging findings | Module 2 reducers and Module 14 fan in |
| Retrieval per source | Module 18 retriever node and vector search |
| Cited answer | Module 18 citation generation and Module 19 structured output |
| Tolerating a failed source | Module 20 error handling |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow a complete Research Pipeline**
> 
> - Fan out to every source in parallel with fixed edges or one Send per source.
> - Each source node retrieves its top passages and catches its own errors.
> - A reducer merges findings and errors from all branches.
> - The synthesis node numbers the passages and writes an answer that cites them.
> - A check confirms every citation points to a real passage and the answer lists any sources that failed.

![A question fanned out to several sources results merged then synthesized into a cited answer](../images/research-pipeline/1786095686220-930017494.png)

---

## 4. Architecture & System Design

### 4.1 Fan-out retrieve fan-in synthesize

The structure is fan out then retrieve per source then fan in then synthesize. The source nodes run in one superstep. The synthesis node runs once after all of them finish. State holds the question and the list of sources and the merged findings and errors and the final answer.

---

## 5. Examples

### 5.1 A simple example

Two sources queried in parallel. Each fake source sleeps for half a second yet the whole run takes about half a second because both branches run in the same step. The edge from the list of both nodes to synthesize waits for both.

```python
import time
from operator import add
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict, total=False):
    question: str
    findings: Annotated[list[dict], add]

def search_news(state: State) -> dict:
    time.sleep(0.5)
    return {"findings": [{"source": "news", "text": "The policy rate was left unchanged at the last review."}]}

def search_docs(state: State) -> dict:
    time.sleep(0.5)
    return {"findings": [{"source": "internal_docs", "text": "Our home loan rates are linked to the repo rate."}]}

def synthesize(state: State) -> dict:
    return {}

builder = StateGraph(State)
builder.add_node("news", search_news)
builder.add_node("docs", search_docs)
builder.add_node("synthesize", synthesize)
builder.add_edge(START, "news")
builder.add_edge(START, "docs")
builder.add_edge(["news", "docs"], "synthesize")
builder.add_edge("synthesize", END)
graph = builder.compile()

start = time.perf_counter()
result = graph.invoke({"question": "Will home loan EMIs change?"})
print(f"{len(result['findings'])} findings in {time.perf_counter() - start:.1f}s")
for f in result["findings"]:
    print(f"[{f['source']}] {f['text']}")
```

Output:

```text
2 findings in 0.5s
[internal_docs] Our home loan rates are linked to the repo rate.
[news] The policy rate was left unchanged at the last review.
```

### 5.2 A slightly bigger example

A source that fails. Each source node is wrapped so it catches its own exception and writes it to an errors list. The filings source times out and the pipeline still answers from the news source.

```python
from operator import add
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict, total=False):
    question: str
    findings: Annotated[list[dict], add]
    errors: Annotated[list[str], add]
    answer: str

def safe_source(name: str, fetch):
    def node(state: State) -> dict:
        try:
            return {"findings": [{"source": name, "text": fetch(state["question"])}]}
        except Exception as e:
            return {"errors": [f"{name}: {type(e).__name__}: {e}"]}
    return node

def filings_api(question: str) -> str:
    raise TimeoutError("no response in 10s")

def news_api(question: str) -> str:
    return "Two new quick commerce players entered Pune this quarter."

def synthesize(state: State) -> dict:
    if not state.get("findings"):
        return {"answer": "No source returned results."}
    used = ", ".join(f["source"] for f in state["findings"])
    return {"answer": f"Answer built from: {used}"}

builder = StateGraph(State)
builder.add_node("filings", safe_source("filings", filings_api))
builder.add_node("news", safe_source("news", news_api))
builder.add_node("synthesize", synthesize)
builder.add_edge(START, "filings")
builder.add_edge(START, "news")
builder.add_edge(["filings", "news"], "synthesize")
builder.add_edge("synthesize", END)
graph = builder.compile()

result = graph.invoke({"question": "What changed in the Pune grocery market?"})
print(result["answer"])
print("errors:", result.get("errors"))
```

Output:

```text
Answer built from: news
errors: ['filings: TimeoutError: no response in 10s']
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A market research product queried a news API and an internal document store and a public filings database in parallel for every request. Each passage carried its source and link. The synthesis prompt required a citation on every sentence and a check rejected answers that cited a passage number that did not exist. Requests finished in about the time of the slowest source and a failed source showed up as a note in the answer instead of an error page.

---

## 6. Code Implementation

A Research Pipeline that fans out with Send so the list of sources can change per request. Each source catches its own errors. The synthesizer returns structured output with the answer and the ids it cited and the node checks those ids. Register your search functions in SOURCES. It needs an OpenAI API key to run.

```python
from operator import add
from typing import Annotated, Callable, TypedDict
from pydantic import BaseModel, Field
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.types import Send

class CitedAnswer(BaseModel):
    answer: str = Field(description="Answer with inline citations like [1] or [2]")
    cited_ids: list[int] = Field(description="Ids of every source used")

synthesizer = ChatOpenAI(model="gpt-4o-mini", temperature=0).with_structured_output(CitedAnswer)

SOURCES: dict[str, Callable[[str], list[str]]] = {}

class State(TypedDict, total=False):
    question: str
    sources: list[str]
    findings: Annotated[list[dict], add]
    errors: Annotated[list[str], add]
    answer: str

class SourceTask(TypedDict):
    question: str
    source: str

def fan_out(state: State) -> list[Send]:
    return [Send("search_source", {"question": state["question"], "source": s}) for s in state["sources"]]

def search_source(task: SourceTask) -> dict:
    try:
        passages = SOURCES[task["source"]](task["question"])
        return {"findings": [{"source": task["source"], "text": p} for p in passages[:3]]}
    except Exception as e:
        return {"errors": [f"{task['source']}: {e}"]}

def synthesize(state: State) -> dict:
    findings = state.get("findings", [])
    if not findings:
        return {"answer": "None of the sources returned results."}
    context = "\n".join(f"[{i}] ({f['source']}) {f['text']}" for i, f in enumerate(findings, start=1))
    result = synthesizer.invoke(
        "Answer using only the numbered sources. Cite every claim with its number.\n"
        f"Sources:\n{context}\n\nQuestion: {state['question']}"
    )
    valid = set(range(1, len(findings) + 1))
    if not set(result.cited_ids) <= valid:
        return {"answer": result.answer, "errors": [f"invalid citations: {sorted(set(result.cited_ids) - valid)}"]}
    return {"answer": result.answer}

builder = StateGraph(State)
builder.add_node("search_source", search_source)
builder.add_node("synthesize", synthesize)
builder.add_conditional_edges(START, fan_out, ["search_source"])
builder.add_edge("search_source", "synthesize")
builder.add_edge("synthesize", END)
graph = builder.compile()
```

---

## 7. Libraries & Ecosystem

- Send from langgraph.types for a fan out over a list of sources that is only known at runtime.
- Annotated list fields with operator.add for merging findings and errors from parallel branches.
- Module 18 retrievers such as vector_store.as_retriever() for document sources.
- with_structured_output from Module 19 for an answer plus the list of cited ids.
- Open source research agents such as GPT Researcher and Stanford's STORM and LangChain's open_deep_research to study complete designs.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Latency is close to the slowest source instead of the sum of all sources.
- Every claim can be traced to a numbered passage.
- One failing source reduces coverage instead of failing the request.
- New sources are added by registering a function and not by rewiring the graph.

### 8.2 Limitations

- More parallel sources mean more simultaneous API calls and rate limits from Module 27's discussion still apply.
- The answer is only as good as each source's retrieval. A weak retriever weakens the whole pipeline.
- Citations prove where a sentence came from but not that the model represented the passage correctly.
- Too many passages make the synthesis prompt long and expensive so cap passages per source.

### 8.3 Alternatives to consider

When the task is writing and testing code rather than gathering information the next topic Code Generation Pipeline applies a similar complete structure with tests as the check instead of citations.

---

## 9. Best Practices

- Fan out only to sources that do not depend on each other's results.
- Catch errors inside each source node and record them in state.
- Keep source names and links with every passage and cap passages per source.
- Require a citation on every claim and check that each cited number exists.
- Tell the user which sources failed so they know the answer may be incomplete.

---

## 10. Real Company Usage

Stanford's STORM system (Shao and others 2024) writes Wikipedia style articles by researching a topic from several perspectives and producing a cited report. Its code is open source.

GPT Researcher is an open source agent that runs several research sub queries in parallel and then writes a report with source links. LangChain's open_deep_research project builds a similar flow on LangGraph.

Products such as Perplexity show numbered inline citations next to each part of an answer. That user interface depends on the pipeline keeping a source id with every passage from retrieval all the way to the final answer.

---

## 11. Hands-on Project

Here is a runnable Research Pipeline. It fans out with Send to three sources. Two return sample passages after a short delay and one times out. A fake synthesizer writes a cited answer and the node checks that every citation number points to a real passage. Swap the fake synthesizer for the structured model call in section 6 to use a real LLM.

```python
import re
import time
from operator import add
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import Send

def market_reports(question: str) -> list[str]:
    time.sleep(0.4)
    return ["Online grocery orders in tier 2 cities grew faster than in metros this year."]

def news_archive(question: str) -> list[str]:
    time.sleep(0.4)
    return ["Two quick commerce apps opened dark stores in Indore and Nagpur this quarter."]

def filings_db(question: str) -> list[str]:
    raise TimeoutError("filings service did not respond in 10s")

SOURCES = {"market_reports": market_reports, "news_archive": news_archive, "filings_db": filings_db}

def fake_synthesizer(question: str, findings: list[dict]) -> str:
    return (
        "Demand is shifting to smaller cities [1] "
        "and delivery apps are expanding there with new dark stores [2]."
    )

class State(TypedDict, total=False):
    question: str
    sources: list[str]
    findings: Annotated[list[dict], add]
    errors: Annotated[list[str], add]
    answer: str

def fan_out(state: State) -> list[Send]:
    return [Send("search_source", {"question": state["question"], "source": s}) for s in state["sources"]]

def search_source(task: dict) -> dict:
    try:
        passages = SOURCES[task["source"]](task["question"])
        return {"findings": [{"source": task["source"], "text": p} for p in passages]}
    except Exception as e:
        return {"errors": [f"{task['source']}: {type(e).__name__}"]}

def synthesize(state: State) -> dict:
    findings = state.get("findings", [])
    if not findings:
        return {"answer": "None of the sources returned results."}
    answer = fake_synthesizer(state["question"], findings)
    cited = {int(n) for n in re.findall(r"\[(\d+)\]", answer)}
    missing = cited - set(range(1, len(findings) + 1))
    if missing:
        return {"answer": answer, "errors": [f"answer cites unknown sources {sorted(missing)}"]}
    return {"answer": answer}

builder = StateGraph(State)
builder.add_node("search_source", search_source)
builder.add_node("synthesize", synthesize)
builder.add_conditional_edges(START, fan_out, ["search_source"])
builder.add_edge("search_source", "synthesize")
builder.add_edge("synthesize", END)
graph = builder.compile()

start = time.perf_counter()
result = graph.invoke({
    "question": "How is online grocery changing in smaller Indian cities?",
    "sources": ["market_reports", "news_archive", "filings_db"],
})
print(f"finished in {time.perf_counter() - start:.1f}s")
print("ANSWER:", result["answer"])
print("SOURCES:")
for i, f in enumerate(result["findings"], start=1):
    print(f"  [{i}] {f['source']}: {f['text']}")
print("ERRORS:", result.get("errors", []))
```

Output:

```text
finished in 0.4s
ANSWER: Demand is shifting to smaller cities [1] and delivery apps are expanding there with new dark stores [2].
SOURCES:
  [1] market_reports: Online grocery orders in tier 2 cities grew faster than in metros this year.
  [2] news_archive: Two quick commerce apps opened dark stores in Indore and Nagpur this quarter.
ERRORS: ['filings_db: TimeoutError']
```

The two working sources run in parallel so the whole request takes about the time of one. The filings source fails and is recorded under ERRORS while the answer still comes back with citations [1] and [2] that map to the listed passages.

---

## 12. Production Tips & Debugging

- Test with one source failing on purpose and confirm the answer still arrives.
- Log per source latency so one slow source is easy to spot in Module 21's traces.
- Add a timeout to every source call so a hanging source does not stall the fan in.
- Sample answers and check that cited passages really support the sentences that cite them.
- Deduplicate passages from different sources that say the same thing before synthesis.

> **Common mistake**
> 
> Synthesizing without requiring citations or without checking them. The answer sounds confident but nobody can trace a claim back to a source and the model may cite a source number that does not exist.

---

## 13. Summary

A Research Pipeline queries several sources in parallel with Module 14's fan out. It tolerates failed sources with Module 20's error handling and writes one answer with Module 18's citation generation where every claim is numbered and checked.

- Use fixed edges for a fixed set of sources and Send when the sources change per request.
- Catch errors inside each branch because one uncaught exception fails the whole parallel step.
- Keep source ids with every passage and verify citations before returning the answer.
- The next topic Code Generation Pipeline applies a complete capstone structure to writing and testing code.

