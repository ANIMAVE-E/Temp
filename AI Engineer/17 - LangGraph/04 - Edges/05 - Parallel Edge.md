# Parallel Edge

*AI Engineer › LangGraph › Edges* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/parallel-edge

Loop edges repeat one path. A parallel edge does something different. It runs more than one path from the same node at the same time instead of one after another. Two or more normal edges out of the same source node is all it takes.

This is useful whenever a graph has independent work that does not depend on each other's results like running two separate checks on the same input or calling two unrelated tools simultaneously then combining their results once both finish.

![One node finishing branch one and branch two both running from the same source](../images/parallel-edge/1786064808003-534035335.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A content moderation graph needed to check text for both profanity and spam patterns two completely independent checks. Running them one after another wasted time since neither depended on the other. Parallel edges let both checks run at the same time cutting total latency roughly in half.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Running independent steps strictly one after another wastes time when neither step actually depends on the other's result.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A parallel edge runs independent work simultaneously reducing total graph latency compared to running the same steps in sequence.

---

## 2. Core Concepts

### 2.1 Multiple edges from one source node

Calling add_edge more than once with the same source node and different targets makes all of those targets run in the same step. That is what parallel means in LangGraph.

### 2.2 Fan-out and fan-in

Fan-out is one node branching into several parallel paths. Fan-in is those several paths converging back into one node once all of them finish.

### 2.3 Only truly independent work belongs in parallel branches

Parallel branches must not depend on each other's output. This is not a random race. Each branch sees the state as it was before the step started so it will never see what a sibling branch writes in the same step.

### 2.4 Combining results with a reducer

If two parallel branches write to the same state field that field needs a reducer from the earlier Reducers topic such as operator.add. Without one LangGraph raises InvalidUpdateError. Giving each branch its own field avoids the problem entirely.

| Pattern | Meaning |
|---|---|
| Fan-out | One node branching into multiple parallel paths |
| Fan-in | Multiple paths converging back into one node |

### 2.5 Waiting edges for uneven branches

add_edge(["branch_a", "branch_b"], "combine") is a waiting edge. combine runs only after every listed source has finished. When branches have the same length separate add_edge calls behave the same way. When the lengths differ only the waiting edge guarantees that combine runs once.

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a parallel edge**
> 
> - Identify two or more genuinely independent steps.
> - Add a normal edge from the shared source node to each independent node.
> - Give each parallel node its own field to write to or share a field with a proper reducer.
> - Connect every parallel node to a common next node fanning back in.

LangGraph runs a graph in steps. Every node triggered by the same finished node runs in the same step. During a step each node reads the state as it was at the start of the step. When all of them finish LangGraph applies their updates together and moves on. If any node in the step raises an error none of the updates from that step are applied.

![Multiple add_edge calls from the same source node different targets running in parallel](../images/parallel-edge/1786064811621-886447469.png)

---

## 4. Architecture & System Design

### 4.1 Fanning back into one node

Once both parallel branches finish connecting each to the same next node fans the flow back together before the graph continues.

![Branch one and branch two both feeding into one shared next node fanning back in](../images/parallel-edge/1786064809993-247493267.png)

---

## 5. Examples

### 5.1 A simple example

Two checks running in parallel from START each writing its own field. Look closely at the output. check_cod read delivery_days as unknown because it ran in the same step as check_delivery and saw the state from before that step.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    pincode: str
    delivery_days: str
    cod_available: str

def check_delivery(state: State) -> dict:
    return {"delivery_days": "2 days" if state["pincode"].startswith("4") else "5 days"}

def check_cod(state: State) -> dict:
    return {"cod_available": f"COD yes (delivery seen as {state['delivery_days']})"}

builder = StateGraph(State)
builder.add_node("check_delivery", check_delivery)
builder.add_node("check_cod", check_cod)
builder.add_edge(START, "check_delivery")
builder.add_edge(START, "check_cod")
builder.add_edge("check_delivery", END)
builder.add_edge("check_cod", END)

graph = builder.compile()
print(graph.invoke({"pincode": "411001", "delivery_days": "unknown", "cod_available": ""}))

# Output:
# {'pincode': '411001', 'delivery_days': '2 days', 'cod_available': 'COD yes (delivery seen as unknown)'}
```

### 5.2 A slightly bigger example

Three branches of different lengths. The news branch has two nodes while weather and traffic have one. A single waiting edge with a list of sources makes build_report run exactly once after all three are done. The log field uses a reducer because every node appends to it.

```python
import operator
from typing import TypedDict, Annotated
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    city: str
    weather: str
    traffic: str
    news: str
    report: str
    log: Annotated[list, operator.add]

def fetch_weather(state: State) -> dict:
    return {"weather": f"{state['city']} 31 C", "log": ["weather"]}

def fetch_traffic(state: State) -> dict:
    return {"traffic": "heavy", "log": ["traffic"]}

def fetch_news_headlines(state: State) -> dict:
    return {"news": "metro line opened", "log": ["news step 1"]}

def summarise_news(state: State) -> dict:
    return {"news": state["news"].capitalize(), "log": ["news step 2"]}

def build_report(state: State) -> dict:
    return {"report": f"{state['weather']} | traffic {state['traffic']} | {state['news']}", "log": ["report"]}

builder = StateGraph(State)
for fn in [fetch_weather, fetch_traffic, fetch_news_headlines, summarise_news, build_report]:
    builder.add_node(fn.__name__, fn)
builder.add_edge(START, "fetch_weather")
builder.add_edge(START, "fetch_traffic")
builder.add_edge(START, "fetch_news_headlines")
builder.add_edge("fetch_news_headlines", "summarise_news")
builder.add_edge(["fetch_weather", "fetch_traffic", "summarise_news"], "build_report")
builder.add_edge("build_report", END)

graph = builder.compile()
result = graph.invoke({"city": "Bengaluru", "log": []})
print(result["report"])
print(result["log"])

# Output:
# Bengaluru 31 C | traffic heavy | Metro line opened
# ['news step 1', 'traffic', 'weather', 'news step 2', 'report']
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A candidate evaluation graph ran a skills assessment node and a background check node in parallel since neither depended on the other fanning both results into a final scoring node once both completed.

---

## 6. Code Implementation

Two independent checks running in parallel fanning into a combining node.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str
    has_profanity: bool
    has_spam: bool
    verdict: str

def check_profanity(state: State) -> dict:
    return {"has_profanity": "badword" in state["text"].lower()}

def check_spam(state: State) -> dict:
    return {"has_spam": state["text"].count("http") > 2}

def combine_results(state: State) -> dict:
    if state["has_profanity"] or state["has_spam"]:
        return {"verdict": "flagged"}
    return {"verdict": "approved"}

builder = StateGraph(State)
builder.add_node("check_profanity", check_profanity)
builder.add_node("check_spam", check_spam)
builder.add_node("combine_results", combine_results)
builder.add_edge(START, "check_profanity")
builder.add_edge(START, "check_spam")
builder.add_edge("check_profanity", "combine_results")
builder.add_edge("check_spam", "combine_results")
builder.add_edge("combine_results", END)

graph = builder.compile()
result = graph.invoke({"text": "Check out my site http://a.com http://b.com http://c.com", "has_profanity": False, "has_spam": False, "verdict": ""})
print(result["verdict"])

# Output:
# flagged
```

The text has three links so check_spam sets has_spam to True and the verdict is flagged. Both checks run in the same step and combine_results waits for that step to finish before it runs.

---

## 7. Libraries & Ecosystem

- LangGraph StateGraph running every target of one source in the same step through repeated add_edge calls. Plain sync nodes run on a thread pool so blocking I/O in two branches does overlap.
- operator.add or a custom reducer needed when parallel branches share a state field.
- Async nodes from the earlier Async Node topic often paired with parallel edges for genuine I/O concurrency.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Reduces total graph latency for genuinely independent work.
- Keeps related independent checks logically grouped fanning cleanly back into one place.
- Combines naturally with async nodes for real measurable concurrency benefits.

### 8.2 Limitations

- Only safe for genuinely independent work. Parallel branches must never depend on each other's output.
- Shared fields written by more than one branch in the same step need a reducer. Without one LangGraph raises InvalidUpdateError instead of picking a value.

### 8.3 Alternatives to consider

For work that is independent but variable in count like processing every item in a list the Dynamic Edge topic covered earlier in this module fits that specific shape better than a fixed parallel edge.

---

## 9. Best Practices

- Confirm branches are genuinely independent before making them parallel avoiding subtle ordering bugs.
- Give each parallel branch its own state field where possible avoiding the need for a reducer entirely.
- Pair parallel edges with async nodes when the work involves genuine I/O for real concurrency benefit.

---

## 10. Real Company Usage

Retrieval systems often run a keyword search and a vector search side by side and merge the two result lists. Moderation pipelines run several independent checks on the same message. Both are the fan out and fan in shape from this topic.

When a graph feels slow a common first fix is to look for sequential steps that do not read each other's output and run them in parallel. For LLM or HTTP calls the saving is close to the time of the slower branch instead of the sum of all branches.

Module 14 Parallel Execution later in this course builds on this pattern with topics on fan-out fan-in merge results and async graphs.

---

## 11. Hands-on Project

Here is a working graph running three independent scoring checks in parallel fanning into one final combined score.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str
    length_score: int
    keyword_score: int
    clarity_score: int
    total_score: int

def score_length(state: State) -> dict:
    return {"length_score": min(len(state["text"]) // 10, 10)}

def score_keywords(state: State) -> dict:
    keywords = ["langgraph", "agent", "workflow"]
    count = sum(1 for k in keywords if k in state["text"].lower())
    return {"keyword_score": count * 3}

def score_clarity(state: State) -> dict:
    sentences = state["text"].count(".") + 1
    return {"clarity_score": max(10 - sentences, 0)}

def combine_scores(state: State) -> dict:
    total = state["length_score"] + state["keyword_score"] + state["clarity_score"]
    return {"total_score": total}

builder = StateGraph(State)
builder.add_node("score_length", score_length)
builder.add_node("score_keywords", score_keywords)
builder.add_node("score_clarity", score_clarity)
builder.add_node("combine_scores", combine_scores)
builder.add_edge(START, "score_length")
builder.add_edge(START, "score_keywords")
builder.add_edge(START, "score_clarity")
builder.add_edge("score_length", "combine_scores")
builder.add_edge("score_keywords", "combine_scores")
builder.add_edge("score_clarity", "combine_scores")
builder.add_edge("combine_scores", END)

graph = builder.compile()
result = graph.invoke({
    "text": "LangGraph makes it simple to build a reliable agent workflow.",
    "length_score": 0, "keyword_score": 0, "clarity_score": 0, "total_score": 0,
})
print(result)

# Output:
# {'text': 'LangGraph makes it simple to build a reliable agent workflow.', 'length_score': 6, 'keyword_score': 9, 'clarity_score': 8, 'total_score': 23}
```

Run this script and check the printed result. All three scoring nodes started from START in the same step and each wrote its own field so no reducer was needed. combine_scores ran once because all three branches are one node long and finish in the same step.

---

## 12. Production Tips & Debugging

- Double-check that parallel branches genuinely have no hidden dependency on each other's results before combining them.
- If the run fails with InvalidUpdateError: Can receive only one value per step two branches wrote the same field in the same step. Give each branch its own field or add a reducer to the shared one.
- Benchmark actual latency improvement from parallel edges especially when combined with async nodes doing real I/O.
- If the fan-in node runs more than once check whether the branches have different lengths and switch to a list source add_edge([...], "combine").

> **Common mistake**
> 
> Fanning in with separate add_edge calls when the branches have different lengths. If one branch has two nodes and the other has one then add_edge("a", "combine") plus add_edge("b2", "combine") makes combine run twice. The first time it sees only half the results. Use one waiting edge add_edge(["a", "b2"], "combine") so combine runs once after both are done.

---

## 13. Summary

A parallel edge runs multiple independent branches from the same source node at the same time reducing total graph latency.

- Multiple add_edge calls from one source node is the mechanism no special syntax needed.
- Only use parallel edges for genuinely independent work and use a reducer for any shared field.
- The next topic END Edge covers how each path in a graph finishes by connecting to END.

