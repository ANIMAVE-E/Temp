# Fan-In

*AI Engineer › LangGraph › Parallel Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/fan-in

Fan-Out covered spreading one node's completion into several parallel branches. Fan-in is the other half. The parallel branches come back together into one shared node that combines their results.

You already used fan-in in the Parallel Edge examples of Module 4 whenever several nodes pointed at the same next step. This topic looks at that meeting point closely. When exactly the fan-in node runs depends on how you write the edges and getting it wrong can make the combining node run early or twice.

![Branch one two and three all finishing one shared next node running once every branch completes](../images/fan-in/1786087718302-909398835.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team building a market research report ran three data gathering nodes in parallel. A combining node then had to wait for all three before writing the report. When every branch was one node long LangGraph handled this on its own. When one branch grew to two nodes the report started running twice. The fix was a single add_edge call with a list of all the branch ends.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A node that combines results from several parallel branches must not run with only some of the results ready. If it does it produces an incomplete answer or does the expensive combining work twice.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Fan-in makes a shared node run once after every incoming parallel branch has finished. That way the combining step always works on complete data.

---

## 2. Core Concepts

### 2.1 Multiple edges converging on one node

There are two ways to write a fan-in. The first is one add_edge call from each branch to the same node. The second is a single add_edge call whose source is a list of node names such as builder.add_edge(["a", "b"], "combine"). The list form tells LangGraph to wait until every node in the list has finished.

### 2.2 When LangGraph waits on its own and when it does not

LangGraph runs a graph in supersteps. All nodes that are ready run together in one superstep and the next superstep starts only when they are all done. So if every branch is exactly one node long the separate edge style works fine because all branches finish in the same superstep. If one branch is longer the separate edges make the fan-in node run as soon as the short branch finishes and again when the long branch finishes. Use the list form whenever branches can have different lengths.

### 2.3 Reading combined results in the fan-in node

Updates from all the nodes in one superstep are applied together at the end of that superstep using each key's reducer from Module 2. So when the fan-in node runs it sees every branch's update. If two branches write the same key in the same superstep that key needs a reducer such as operator.add or LangGraph raises InvalidUpdateError.

### 2.4 A slow branch delays the entire fan-in

Because fan-in waits for every branch the time from fan-out to fan-in is roughly the time of the slowest branch. This is the same arithmetic from the Parallel Nodes topic. Three branches of 0.3 0.1 and 0.5 seconds take about 0.5 seconds in total and not 0.9.

| Stage | Behaviour | How You Wire It |
|---|---|---|
| Fan-out | One node splits into several parallel branches | Several add_edge calls or Send |
| Fan-in with equal branches | The shared node runs once in the next superstep | One add_edge per branch is enough |
| Fan-in with unequal branches | The shared node must wait for the longest branch | add_edge([list of branch ends], node) |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building a fan-in**
> 
> - Run several parallel branches from a fan-out as in the previous topic.
> - Check whether every branch has the same number of nodes.
> - If yes connect each branch end to the shared node with add_edge. If not use one add_edge call with a list of all branch ends.
> - Give a reducer to any key that more than one branch writes.
> - Inside the fan-in node read the combined results from state.

![A fan-in node waiting for every incoming branch to complete](../images/fan-in/1786087720177-573696046.png)

---

## 4. Architecture & System Design

### 4.1 The full fan-out to fan-in shape

A complete parallel pattern spreads work out through fan-out and brings it back through fan-in to one combining step. Keep branches independent of each other. A branch should never read a value that another branch in the same superstep is still producing because it will only see the old value.

---

## 5. Examples

### 5.1 A simple example

Three vendor quote branches converge into one node that picks the cheapest quote. The print inside pick_cheapest proves it runs once and sees all three quotes.

```python
from typing import TypedDict, Annotated
import operator
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    quotes: Annotated[list, operator.add]
    best: str

def ask_vendor_a(state: State) -> dict:
    return {"quotes": [("Vendor A", 5400)]}

def ask_vendor_b(state: State) -> dict:
    return {"quotes": [("Vendor B", 4950)]}

def ask_vendor_c(state: State) -> dict:
    return {"quotes": [("Vendor C", 5120)]}

def pick_cheapest(state: State) -> dict:
    print("pick_cheapest sees", len(state["quotes"]), "quotes")
    name, price = min(state["quotes"], key=lambda q: q[1])
    return {"best": f"{name} at Rs {price}"}

builder = StateGraph(State)
builder.add_node("pick_cheapest", pick_cheapest)
for name, fn in [("ask_vendor_a", ask_vendor_a), ("ask_vendor_b", ask_vendor_b), ("ask_vendor_c", ask_vendor_c)]:
    builder.add_node(name, fn)
    builder.add_edge(START, name)
    builder.add_edge(name, "pick_cheapest")
builder.add_edge("pick_cheapest", END)

graph = builder.compile()
result = graph.invoke({"quotes": [], "best": ""})
print(result["best"])
```

Output:

```text
pick_cheapest sees 3 quotes
Vendor B at Rs 4950
```

### 5.2 A slightly bigger example

Here one branch is two nodes long. The same graph is built twice. First with separate edges into write_report and then with the list form. Watch how many times write_report runs.

```python
from typing import TypedDict, Annotated
import operator
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    notes: Annotated[list, operator.add]
    report_runs: Annotated[list, operator.add]

def fetch_prices(state: State) -> dict:
    return {"notes": ["prices fetched"]}

def fetch_reviews(state: State) -> dict:
    return {"notes": ["reviews fetched"]}

def summarise_reviews(state: State) -> dict:
    return {"notes": ["reviews summarised"]}

def write_report(state: State) -> dict:
    return {"report_runs": [f"report saw {len(state['notes'])} notes"]}

def build(wait_for_all: bool):
    builder = StateGraph(State)
    builder.add_node("fetch_prices", fetch_prices)
    builder.add_node("fetch_reviews", fetch_reviews)
    builder.add_node("summarise_reviews", summarise_reviews)
    builder.add_node("write_report", write_report)
    builder.add_edge(START, "fetch_prices")
    builder.add_edge(START, "fetch_reviews")
    builder.add_edge("fetch_reviews", "summarise_reviews")
    if wait_for_all:
        builder.add_edge(["fetch_prices", "summarise_reviews"], "write_report")
    else:
        builder.add_edge("fetch_prices", "write_report")
        builder.add_edge("summarise_reviews", "write_report")
    builder.add_edge("write_report", END)
    return builder.compile()

for wait in [False, True]:
    result = build(wait).invoke({"notes": [], "report_runs": []})
    print("wait_for_all =", wait, "->", result["report_runs"])
```

Output:

```text
wait_for_all = False -> ['report saw 2 notes', 'report saw 3 notes']
wait_for_all = True -> ['report saw 3 notes']
```

With separate edges write_report ran twice. The first run saw only two notes because the review summary was not ready yet. With the list form it ran once with all three notes.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A due diligence agent can fan out to check a company's financial records legal filings and news mentions in parallel. It then fans in to one risk scoring node. If the legal branch has an extra step such as fetching and then parsing court records the fan-in must use the list form so the risk score is never computed on partial data.

---

## 6. Code Implementation

Three parallel checks with different sleep times fan into one combining node. The timer shows the total is close to the slowest branch.

```python
import time
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    financial_check: str
    legal_check: str
    news_check: str
    risk_summary: str

def check_financials(state: State) -> dict:
    time.sleep(0.3)
    return {"financial_check": "clean"}

def check_legal(state: State) -> dict:
    time.sleep(0.1)
    return {"legal_check": "no issues"}

def check_news(state: State) -> dict:
    time.sleep(0.5)
    return {"news_check": "neutral coverage"}

def combine_risk_assessment(state: State) -> dict:
    return {"risk_summary": f"{state['financial_check']}, {state['legal_check']}, {state['news_check']}"}

builder = StateGraph(State)
builder.add_node("check_financials", check_financials)
builder.add_node("check_legal", check_legal)
builder.add_node("check_news", check_news)
builder.add_node("combine_risk_assessment", combine_risk_assessment)
builder.add_edge(START, "check_financials")
builder.add_edge(START, "check_legal")
builder.add_edge(START, "check_news")
builder.add_edge("check_financials", "combine_risk_assessment")
builder.add_edge("check_legal", "combine_risk_assessment")
builder.add_edge("check_news", "combine_risk_assessment")
builder.add_edge("combine_risk_assessment", END)

graph = builder.compile()
start = time.perf_counter()
result = graph.invoke({"financial_check": "", "legal_check": "", "news_check": "", "risk_summary": ""})
print(result["risk_summary"])
print(f"took about {time.perf_counter() - start:.1f} seconds")
```

Output:

```text
clean, no issues, neutral coverage
took about 0.5 seconds
```

---

## 7. Libraries & Ecosystem

- LangGraph StateGraph runs ready nodes together in supersteps which is what makes fan-in work.
- add_edge with a list of source nodes creates a join that waits for all of them.
- Reducers from Module 2 such as operator.add combine updates when several branches write the same key.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- The combining node gets complete data from every parallel branch.
- No manual locks or counters are needed. A list edge or equal length branches are enough.
- The combining logic stays simple because it reads already merged state.

### 8.2 Limitations

- Total time is set by the slowest branch.
- If any branch raises an error the whole superstep fails and the fan-in node never runs.
- A branch that hangs on a slow API call holds up the fan-in until it returns so put timeouts on external calls.

### 8.3 Alternatives to consider

This topic is about when the combining node runs. Merge Results the next topic covers how to combine the branch results well once they arrive.

---

## 9. Best Practices

- Give each parallel branch its own key where possible or a reducer where branches share a key.
- Use add_edge with a list whenever branches can have different lengths.
- Put timeouts and error handling on branches that call external services.
- Keep the fan-in node focused on combining and do not add unrelated work to it.

---

## 10. Real Company Usage

Any agent that gathers several independent pieces of information before a decision uses fan-in so the decision is made on complete data. Research assistants travel planners and due diligence tools all follow this shape.

Teams running parallel pipelines in production pay close attention to failure handling because one failed branch stops the fan-in step.

Fan-out and fan-in together are often called map-reduce and the LangGraph documentation uses this name for the pattern.

---

## 11. Hands-on Project

Here is a working fan-out and fan-in pipeline gathering three independent pieces of candidate information before generating one combined evaluation.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    candidate_name: str
    technical_score: int
    communication_score: int
    culture_fit_score: int
    final_evaluation: str

def assess_technical(state: State) -> dict:
    return {"technical_score": 8}

def assess_communication(state: State) -> dict:
    return {"communication_score": 7}

def assess_culture_fit(state: State) -> dict:
    return {"culture_fit_score": 9}

def combine_evaluation(state: State) -> dict:
    total = state["technical_score"] + state["communication_score"] + state["culture_fit_score"]
    average = total / 3
    return {"final_evaluation": f"{state['candidate_name']}: average score {average:.1f}/10"}

builder = StateGraph(State)
builder.add_node("assess_technical", assess_technical)
builder.add_node("assess_communication", assess_communication)
builder.add_node("assess_culture_fit", assess_culture_fit)
builder.add_node("combine_evaluation", combine_evaluation)
builder.add_edge(START, "assess_technical")
builder.add_edge(START, "assess_communication")
builder.add_edge(START, "assess_culture_fit")
builder.add_edge("assess_technical", "combine_evaluation")
builder.add_edge("assess_communication", "combine_evaluation")
builder.add_edge("assess_culture_fit", "combine_evaluation")
builder.add_edge("combine_evaluation", END)

graph = builder.compile()
result = graph.invoke({
    "candidate_name": "Priya Sharma",
    "technical_score": 0, "communication_score": 0, "culture_fit_score": 0,
    "final_evaluation": "",
})
print(result["final_evaluation"])
```

Output:

```text
Priya Sharma: average score 8.0/10
```

combine_evaluation runs once after all three assessment branches finish. It sees every score because all three updates were applied at the end of the same superstep. The average of 8 7 and 9 is 8.0.

---

## 12. Production Tips & Debugging

- If a fan-in node runs twice or sees partial data check whether the branches have different lengths and switch to add_edge with a list.
- Stream with stream_mode set to updates to see which nodes ran in each superstep.
- Wrap risky external calls inside each branch with error handling from Module 3 so one failure does not sink the whole step.
- Keep the fan-in node simple and focused on combining.

> **Common mistake**
> 
> Connecting branches of different lengths to the fan-in node with separate add_edge calls. The fan-in node then runs once per finishing branch. The first run works on partial data and may call a model or write to a database too early. Use add_edge with a list of the branch ends instead.

---

## 13. Summary

Fan-in brings several parallel branches back into one shared node. With equal length branches separate edges work. With unequal branches use add_edge with a list so the node waits for all of them.

- Updates from one superstep are applied together using each key's reducer.
- The fan-out to fan-in time is set by the slowest branch.
- The next topic Merge Results covers how to combine the results once they converge.

