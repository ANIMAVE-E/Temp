# Merge Results

*AI Engineer › LangGraph › Parallel Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/merge-results

Fan-In covered when a combining node runs. Merge Results is about what happens inside it. This is the logic that turns several separate parallel results into one clear and useful output.

It builds on the Reducers topic from Module 2. There the question was how one key collects updates. Here the question is wider. How should several different branches' information come together so the final answer makes sense?

![Branch results arriving deciding how they should combine separate fields a list or a computed aggregate](../images/merge-results/1786087780958-903530180.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's fan-in node first joined the raw text of three parallel branches into one long string. Readers found the result disjointed and hard to scan. The team changed the merge logic to compute an overall score and a short structured summary while keeping each branch's detail underneath. The same data suddenly became readable.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Dumping several parallel results together gives an output that is complete but not helpful. Merging carelessly can also lose data. Two branches writing the same key without a reducer even fail with an InvalidUpdateError.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Deliberate merge logic turns separate parallel results into one coherent output. It also decides which branch details to keep for debugging and for users who want the specifics.

---

## 2. Core Concepts

### 2.1 Separate fields no merging needed

The simplest case is when each branch writes to its own key. The fan-in node reads each key directly. No reducer is needed because no two branches touch the same key.

### 2.2 A shared list using a reducer

When branches add items to one shared collection the key needs a reducer. operator.add joins lists. A custom reducer function can do more. It can merge dictionaries or drop duplicates or keep only the best item. The reducer receives the current value and one update and returns the new value.

### 2.3 A computed aggregate

The richest case is when the fan-in node computes something new from all the branch results. Examples are an average a weighted score a vote or an LLM written summary of all the findings.

### 2.4 Order and choosing a strategy

Pick the strategy from what the final output must represent. Also remember that a list built by a reducer is not ordered by which branch finished first. Do not let your merge logic depend on list order. Sort the items or key them by source when order matters.

| Merge Strategy | Where The Logic Lives | Best Fit |
|---|---|---|
| Separate keys | Nowhere. Each branch owns a key | Each result stays distinct |
| Shared key with a reducer | The reducer function on the state key | Branches add items to one collection |
| Computed aggregate | Inside the fan-in node | Results together must produce something new |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow designing merge logic**
> 
> - Decide what the combined output needs to represent.
> - For distinct independent results give each branch its own key.
> - For a shared collection add a reducer such as operator.add or a custom merge function.
> - For a new combined result write the combining logic inside the fan-in node.
> - Keep the raw branch results in state when someone may need to inspect them.

![Merge strategy separate fields with no conflict a shared list with a reducer appending or a computed aggregate with custom logic](../images/merge-results/1786087783529-35744152.png)

---

## 4. Architecture & System Design

### 4.1 Merge logic belongs in the fan-in node

Simple accumulation belongs in reducers because they run automatically every time a branch writes. Logic that needs all results at once such as an average or a final summary belongs in the fan-in node. That node runs after every branch has finished so it can safely read the full set.

---

## 5. Examples

### 5.1 A simple example

Three flight lookups each write to their own key. The fan-in node only reads them. No merging logic is needed.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    pnr: str
    flight_status: str
    seat: str
    baggage: str

def get_status(state: State) -> dict:
    return {"flight_status": "On time"}

def get_seat(state: State) -> dict:
    return {"seat": "14C"}

def get_baggage(state: State) -> dict:
    return {"baggage": "15 kg check-in"}

def show_card(state: State) -> dict:
    print(f"PNR {state['pnr']} | {state['flight_status']} | seat {state['seat']} | {state['baggage']}")
    return {}

builder = StateGraph(State)
builder.add_node("show_card", show_card)
for name, fn in [("get_status", get_status), ("get_seat", get_seat), ("get_baggage", get_baggage)]:
    builder.add_node(name, fn)
    builder.add_edge(START, name)
builder.add_edge(["get_status", "get_seat", "get_baggage"], "show_card")
builder.add_edge("show_card", END)

graph = builder.compile()
graph.invoke({"pnr": "X7K2QP", "flight_status": "", "seat": "", "baggage": ""})
```

Output:

```text
PNR X7K2QP | On time | seat 14C | 15 kg check-in
```

### 5.2 A slightly bigger example

Three sources are read through a Send fan-out. Each returns findings grouped by topic. A custom reducer merges the dictionaries and drops duplicate findings so the report shows each point once.

```python
from typing import TypedDict, Annotated
from langgraph.graph import StateGraph, START, END
from langgraph.types import Send

def merge_findings(current: dict, update: dict) -> dict:
    merged = {k: list(v) for k, v in current.items()}
    for topic, items in update.items():
        existing = merged.setdefault(topic, [])
        for item in items:
            if item not in existing:
                existing.append(item)
    return merged

class State(TypedDict):
    sources: list
    findings: Annotated[dict, merge_findings]

SOURCE_DATA = {
    "blog": {"pricing": ["free tier exists"], "speed": ["fast cold start"]},
    "docs": {"pricing": ["free tier exists", "paid plan per seat"]},
    "forum": {"speed": ["fast cold start"], "support": ["slow email replies"]},
}

def read_source(task: dict) -> dict:
    return {"findings": SOURCE_DATA[task["source"]]}

def fan_out(state: State) -> list[Send]:
    return [Send("read_source", {"source": s}) for s in state["sources"]]

def report(state: State) -> dict:
    for topic in sorted(state["findings"]):
        print(topic, "->", state["findings"][topic])
    return {}

builder = StateGraph(State)
builder.add_node("read_source", read_source)
builder.add_node("report", report)
builder.add_conditional_edges(START, fan_out, ["read_source"])
builder.add_edge("read_source", "report")
builder.add_edge("report", END)

graph = builder.compile()
graph.invoke({"sources": ["blog", "docs", "forum"], "findings": {}})
```

Output:

```text
pricing -> ['free tier exists', 'paid plan per seat']
speed -> ['fast cold start']
support -> ['slow email replies']
```

The blog and the forum both reported a fast cold start but it appears once. The reducer copies the current lists before changing them so it never mutates state in place.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A brand monitoring agent can fan out to gather sentiment from several sources in parallel. The fan-in node then computes one weighted score instead of listing each source separately. The weights reflect how much the team trusts each source. The per source scores stay in state so an analyst can see why the overall score moved.

---

## 6. Code Implementation

A fan-in node computes a weighted aggregate from three parallel sentiment scores on a 0 to 1 scale. The weights add up to 1 so the result stays on the same scale.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    twitter_sentiment: float
    reddit_sentiment: float
    news_sentiment: float
    overall_sentiment: str

def check_twitter(state: State) -> dict:
    return {"twitter_sentiment": 0.7}

def check_reddit(state: State) -> dict:
    return {"reddit_sentiment": 0.4}

def check_news(state: State) -> dict:
    return {"news_sentiment": 0.6}

def compute_aggregate(state: State) -> dict:
    weighted = (state["twitter_sentiment"] * 0.3 + state["reddit_sentiment"] * 0.3 + state["news_sentiment"] * 0.4)
    label = "positive" if weighted > 0.5 else "negative"
    return {"overall_sentiment": f"{label} ({weighted:.2f})"}

builder = StateGraph(State)
builder.add_node("check_twitter", check_twitter)
builder.add_node("check_reddit", check_reddit)
builder.add_node("check_news", check_news)
builder.add_node("compute_aggregate", compute_aggregate)
builder.add_edge(START, "check_twitter")
builder.add_edge(START, "check_reddit")
builder.add_edge(START, "check_news")
builder.add_edge("check_twitter", "compute_aggregate")
builder.add_edge("check_reddit", "compute_aggregate")
builder.add_edge("check_news", "compute_aggregate")
builder.add_edge("compute_aggregate", END)

graph = builder.compile()
result = graph.invoke({
    "twitter_sentiment": 0.0, "reddit_sentiment": 0.0, "news_sentiment": 0.0, "overall_sentiment": "",
})
print(result["overall_sentiment"])
```

Output:

```text
positive (0.57)
```

The math is 0.7 x 0.3 plus 0.4 x 0.3 plus 0.6 x 0.4 which gives 0.21 plus 0.12 plus 0.24 or 0.57. That is above the 0.5 threshold so the label is positive.

---

## 7. Libraries & Ecosystem

- operator.add and custom reducer functions from Module 2 handle the shared key strategy.
- Plain Python handles computed aggregates such as sums averages and weighted formulas.
- An LLM call inside the fan-in node can write a summary when the branch results are text.
- add_edge with a list of branch ends from Fan-In makes sure the merge node sees every result.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Produces one coherent output instead of a raw dump of separate results.
- Covers everything from simple separate keys to computed aggregates.
- Reuses reducers you already know from Module 2 for the shared collection case.

### 8.2 Limitations

- A computed aggregate needs careful design and its weights or thresholds need testing.
- Careless merge logic can hide or lose useful detail from individual branches.
- A custom reducer that mutates the current value in place can cause confusing bugs. Always return a new value.

### 8.3 Alternatives to consider

When one branch's result is clearly the answer you may not need a merge at all. A router can pick one branch instead. For running many independent jobs inside a single node such as a batch of API calls Concurrent Tasks the next topic covers that pattern.

---

## 9. Best Practices

- Choose the merge strategy from what the output must represent and not from habit.
- Keep each branch's raw result available even when you also compute an aggregate.
- Write reducers as pure functions that return a new value.
- Test merge logic with varied branch results including missing and extreme values.

---

## 10. Real Company Usage

Research and multi source aggregation agents spend real design effort on merge logic. A badly combined result wastes the value of gathering information in parallel.

Scoring and ranking systems built from several parallel signals treat the aggregation formula as business logic with its own unit tests.

Keeping individual branch detail next to a computed aggregate is common. It lets downstream users drill into specifics when the summary is not enough.

---

## 11. Hands-on Project

Here is a working graph combining three parallel checks with a merge strategy that preserves individual detail alongside a computed summary.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    grammar_score: int
    clarity_score: int
    originality_score: int
    detailed_scores: str
    overall_grade: str

def check_grammar(state: State) -> dict:
    return {"grammar_score": 8}

def check_clarity(state: State) -> dict:
    return {"clarity_score": 7}

def check_originality(state: State) -> dict:
    return {"originality_score": 9}

def finalize_grade(state: State) -> dict:
    scores = [state["grammar_score"], state["clarity_score"], state["originality_score"]]
    average = sum(scores) / len(scores)
    detail = f"grammar={state['grammar_score']}, clarity={state['clarity_score']}, originality={state['originality_score']}"
    grade = "A" if average >= 8 else "B" if average >= 6 else "C"
    return {"detailed_scores": detail, "overall_grade": f"Grade {grade} (average {average:.1f})"}

builder = StateGraph(State)
builder.add_node("check_grammar", check_grammar)
builder.add_node("check_clarity", check_clarity)
builder.add_node("check_originality", check_originality)
builder.add_node("finalize_grade", finalize_grade)
builder.add_edge(START, "check_grammar")
builder.add_edge(START, "check_clarity")
builder.add_edge(START, "check_originality")
builder.add_edge("check_grammar", "finalize_grade")
builder.add_edge("check_clarity", "finalize_grade")
builder.add_edge("check_originality", "finalize_grade")
builder.add_edge("finalize_grade", END)

graph = builder.compile()
result = graph.invoke({
    "grammar_score": 0, "clarity_score": 0, "originality_score": 0,
    "detailed_scores": "", "overall_grade": "",
})
print(result["detailed_scores"])
print(result["overall_grade"])
```

Output:

```text
grammar=8, clarity=7, originality=9
Grade A (average 8.0)
```

The merge logic keeps every individual score in detailed_scores and also computes an overall grade. The average of 8 7 and 9 is 8.0 which meets the A threshold.

---

## 12. Production Tips & Debugging

- Design merge logic around what the combined output must communicate.
- Keep branch detail next to any aggregate for debugging.
- If a merged list looks shuffled between runs sort it or key it by source instead of relying on order.
- Test merge logic with edge cases such as an empty branch result or a score of zero.

> **Common mistake**
> 
> Defaulting to raw string joining or list dumping in the fan-in node when the use case needs a computed result like an average or a weighted score. The output is complete but the reader has to do the merging in their head.

---

## 13. Summary

Merge Results is the design of how parallel results combine. The options range from separate keys to reducers on a shared key to an aggregate computed in the fan-in node.

- Choose the strategy from what the combined output must represent.
- Reducers accumulate and the fan-in node computes things that need the full set.
- Keep individual branch detail next to any summary.
- The next topic Concurrent Tasks covers running many independent jobs at once inside a single node.

