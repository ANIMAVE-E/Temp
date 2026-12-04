# Graph Composition

*AI Engineer › LangGraph › Subgraphs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/graph-composition

Nested Graphs showed how to use one subgraph as a node. Reusable Graphs showed how to design a subgraph that can be shared. Graph Composition is the bigger picture. You plan a whole system as several subgraphs and decide how they connect.

This is architecture work. It uses the same edge patterns you already know from Modules 4 5 and 14. These are sequential parallel and conditional. The difference is that each piece is now a whole subgraph instead of a single node.

![Several focused subgraphs composed together deliberately into one coherent larger system](../images/graph-composition/1786088148465-265487219.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team designing a hiring agent first drew the system as four subgraphs. These were resume screening interview scheduling reference checks and offer generation. They ran in sequence with a conditional branch after screening that sent rejected candidates straight to a polite rejection mail. The diagram made the architecture clear before anyone wrote a node.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Writing individual nodes for a large system without first planning how its major pieces connect leads to an architecture that is hard to navigate and hard to change later.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Graph composition applies the sequential parallel and conditional patterns to whole subgraphs. The top level graph then reads like the real business process.

---

## 2. Core Concepts

### 2.1 Sequential composition

The simplest composition is subgraph A then subgraph B then subgraph C. Each is added with add_node and connected with normal edges from Module 4. Each subgraph reads what the previous one wrote to the shared state.

### 2.2 Parallel composition

Independent subgraphs can run at the same time using the fan-out and fan-in patterns from Module 14. There is one important catch. A subgraph added directly as a node returns its whole state as its update. If two parallel subgraphs share keys such as text they both write those keys in the same step and LangGraph raises InvalidUpdateError. Give each parallel subgraph an output schema with only the keys it produces. You do this with StateGraph(InputState, output_schema=OutputState).

### 2.3 Conditional composition

A router function decides which subgraph to run based on state. This is Conditional Routing from Module 5 applied to subgraphs. add_conditional_edges returns the name of a subgraph node instead of a plain node.

### 2.4 Designing top-down before building bottom-up

Sketch the subgraph level architecture first and write node logic after. A box and arrow diagram of five subgraphs is easy to discuss with the team. Fifty nodes are not.

| Composition Style | Mirrors This Pattern From | Watch Out For |
|---|---|---|
| Sequential | Module 4 Normal Edge | Later subgraphs depending on keys an earlier one never wrote |
| Parallel | Module 14 Fan-Out and Fan-In | Shared keys written by two subgraphs in the same step |
| Conditional | Module 5 Conditional Routing | A router that never returns one of the subgraph names |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow composing a system from subgraphs**
> 
> - List the major stages of the real business process.
> - Design each stage as its own focused subgraph that can be tested alone.
> - Decide how the subgraphs connect. Sequential parallel or conditional.
> - For parallel subgraphs set an output schema so each returns only its own keys.
> - Build the outer graph and wire the subgraphs like any other nodes.

![Composition styles sequential parallel and conditional applied at the subgraph level](../images/graph-composition/1786088150899-192331605.png)

---

## 4. Architecture & System Design

### 4.1 Architecture as a first-class design activity

Treat the subgraph level design as a real architecture step. Each subgraph boundary is a contract that says which keys come in and which go out. Narrow input and output schemas make those contracts explicit and stop subgraphs from overwriting each other's data.

---

## 5. Examples

### 5.1 A simple example

Conditional composition. A router sends small insurance claims to a one node quick claims subgraph and big claims to a two node investigation subgraph.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class ClaimState(TypedDict):
    amount: int
    decision: str

def auto_approve(state: ClaimState) -> dict:
    return {"decision": f"auto approved Rs {state['amount']}"}

quick_builder = StateGraph(ClaimState)
quick_builder.add_node("auto_approve", auto_approve)
quick_builder.add_edge(START, "auto_approve")
quick_builder.add_edge("auto_approve", END)
quick_claims = quick_builder.compile()

def collect_documents(state: ClaimState) -> dict:
    return {"decision": "documents requested"}

def assign_investigator(state: ClaimState) -> dict:
    return {"decision": state["decision"] + " and investigator assigned"}

deep_builder = StateGraph(ClaimState)
deep_builder.add_node("collect_documents", collect_documents)
deep_builder.add_node("assign_investigator", assign_investigator)
deep_builder.add_edge(START, "collect_documents")
deep_builder.add_edge("collect_documents", "assign_investigator")
deep_builder.add_edge("assign_investigator", END)
investigation = deep_builder.compile()

def route_claim(state: ClaimState) -> str:
    return "quick_claims" if state["amount"] <= 25000 else "investigation"

outer = StateGraph(ClaimState)
outer.add_node("quick_claims", quick_claims)
outer.add_node("investigation", investigation)
outer.add_conditional_edges(START, route_claim, ["quick_claims", "investigation"])
outer.add_edge("quick_claims", END)
outer.add_edge("investigation", END)
graph = outer.compile()

for amount in [12000, 180000]:
    print(amount, "->", graph.invoke({"amount": amount, "decision": ""})["decision"])
```

Output:

```text
12000 -> auto approved Rs 12000
180000 -> documents requested and investigator assigned
```

### 5.2 A slightly bigger example

Why parallel composition needs care. Two tiny subgraphs share the full State and run in parallel. Each one returns every key including text so the outer graph rejects the update. The hands-on project shows the fix.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.errors import InvalidUpdateError

class State(TypedDict):
    text: str
    word_count: int
    has_link: bool

def count_words(state: State) -> dict:
    return {"word_count": len(state["text"].split())}

def find_link(state: State) -> dict:
    return {"has_link": "http" in state["text"]}

def single_node_graph(name, fn):
    builder = StateGraph(State)
    builder.add_node(name, fn)
    builder.add_edge(START, name)
    builder.add_edge(name, END)
    return builder.compile()

outer = StateGraph(State)
outer.add_node("counter", single_node_graph("count_words", count_words))
outer.add_node("linker", single_node_graph("find_link", find_link))
outer.add_edge(START, "counter")
outer.add_edge(START, "linker")
outer.add_edge(["counter", "linker"], END)
graph = outer.compile()

try:
    graph.invoke({"text": "see http://x.in now", "word_count": 0, "has_link": False})
except InvalidUpdateError as error:
    print("InvalidUpdateError:", str(error).splitlines()[0])
```

Output:

```text
InvalidUpdateError: At key 'text': Can receive only one value per step. Use an Annotated key to handle multiple values.
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An insurance claims system could compose a document intake subgraph followed by a router. The router picks a simple claims subgraph or a complex investigation subgraph. The investigation subgraph itself runs three verification subgraphs in parallel. The layers mirror how the claims team really works.

---

## 6. Code Implementation

Two subgraphs composed in sequence. Extraction writes extracted_data and scoring reads it.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    application_text: str
    extracted_data: str
    risk_score: int

def extract_fields(state: State) -> dict:
    return {"extracted_data": f"parsed: {state['application_text'][:20]}"}

extraction_builder = StateGraph(State)
extraction_builder.add_node("extract_fields", extract_fields)
extraction_builder.add_edge(START, "extract_fields")
extraction_builder.add_edge("extract_fields", END)
extraction_subgraph = extraction_builder.compile()

def compute_risk(state: State) -> dict:
    return {"risk_score": len(state["extracted_data"]) % 10}

scoring_builder = StateGraph(State)
scoring_builder.add_node("compute_risk", compute_risk)
scoring_builder.add_edge(START, "compute_risk")
scoring_builder.add_edge("compute_risk", END)
scoring_subgraph = scoring_builder.compile()

outer_builder = StateGraph(State)
outer_builder.add_node("extraction", extraction_subgraph)
outer_builder.add_node("scoring", scoring_subgraph)
outer_builder.add_edge(START, "extraction")
outer_builder.add_edge("extraction", "scoring")
outer_builder.add_edge("scoring", END)

graph = outer_builder.compile()
result = graph.invoke({"application_text": "Requesting coverage for a small business", "extracted_data": "", "risk_score": 0})
print(result)
```

Output:

```text
{'application_text': 'Requesting coverage for a small business', 'extracted_data': 'parsed: Requesting coverage ', 'risk_score': 8}
```

The risk score is a toy formula. The extracted string is 28 characters long and 28 mod 10 is 8. A real scoring subgraph would use rules or a model.

---

## 7. Libraries & Ecosystem

- LangGraph StateGraph builds both the subgraphs and the outer graph.
- The output_schema argument of StateGraph limits which keys a subgraph returns to its parent.
- Edge patterns from Modules 4 and 14 connect subgraphs in sequence or in parallel.
- Router functions from Module 5 pick which subgraph runs.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- The architecture mirrors the real business process.
- No new mechanism is needed. Patterns from Modules 4 5 and 14 all apply.
- A large system's overall shape is clear at a glance.

### 8.2 Limitations

- Needs real upfront design thinking.
- Too many tiny subgraphs add indirection instead of clarity.
- Parallel subgraphs need narrow output schemas or reducers to avoid key collisions.

### 8.3 Alternatives to consider

A small system may be clearer as one flat graph. For how the outer graph relates to and controls its nested pieces see Parent Graph the next topic in this module.

---

## 9. Best Practices

- Sketch the subgraph level composition before writing node logic.
- Match boundaries to real stages of the process.
- Give parallel subgraphs output schemas with only the keys they produce.
- Avoid splitting into many tiny subgraphs.

---

## 10. Real Company Usage

Teams building large LangGraph systems often sketch the subgraph composition before writing code. LangGraph's own supervisor and hierarchical agent examples are built this way with each team of agents as a subgraph.

Composition boundaries often follow team ownership. Each team owns one or a few subgraphs inside the bigger system.

Planning top down this way is a sign that a system has grown past the prototype stage.

---

## 11. Hands-on Project

Here is a system that runs two subgraphs in parallel and feeds both into a final report subgraph. The sentiment and topic subgraphs each have their own input schema and an output schema with only the key they produce.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    text: str
    sentiment_score: int
    topic_label: str
    final_report: str

class SentimentState(TypedDict):
    text: str
    sentiment_score: int

class SentimentOutput(TypedDict):
    sentiment_score: int

def analyze_sentiment(state: SentimentState) -> dict:
    positive_words = {"great", "good", "helpful", "quick"}
    hits = sum(word in positive_words for word in state["text"].lower().split())
    return {"sentiment_score": min(10, 5 + 2 * hits)}

sentiment_builder = StateGraph(SentimentState, output_schema=SentimentOutput)
sentiment_builder.add_node("analyze_sentiment", analyze_sentiment)
sentiment_builder.add_edge(START, "analyze_sentiment")
sentiment_builder.add_edge("analyze_sentiment", END)
sentiment_subgraph = sentiment_builder.compile()

class TopicState(TypedDict):
    text: str
    topic_label: str

class TopicOutput(TypedDict):
    topic_label: str

def classify_topic(state: TopicState) -> dict:
    label = "customer service" if "support" in state["text"].lower() else "general"
    return {"topic_label": label}

topic_builder = StateGraph(TopicState, output_schema=TopicOutput)
topic_builder.add_node("classify_topic", classify_topic)
topic_builder.add_edge(START, "classify_topic")
topic_builder.add_edge("classify_topic", END)
topic_subgraph = topic_builder.compile()

def generate_report(state: State) -> dict:
    return {"final_report": f"Topic: {state['topic_label']}, Sentiment: {state['sentiment_score']}/10"}

report_builder = StateGraph(State)
report_builder.add_node("generate_report", generate_report)
report_builder.add_edge(START, "generate_report")
report_builder.add_edge("generate_report", END)
report_subgraph = report_builder.compile()

outer_builder = StateGraph(State)
outer_builder.add_node("sentiment", sentiment_subgraph)
outer_builder.add_node("topic", topic_subgraph)
outer_builder.add_node("report", report_subgraph)
outer_builder.add_edge(START, "sentiment")
outer_builder.add_edge(START, "topic")
outer_builder.add_edge(["sentiment", "topic"], "report")
outer_builder.add_edge("report", END)

graph = outer_builder.compile()
result = graph.invoke({"text": "Great support experience today", "sentiment_score": 0, "topic_label": "", "final_report": ""})
print(result["final_report"])
```

Output:

```text
Topic: customer service, Sentiment: 7/10
```

The sentiment and topic subgraphs ran in parallel. Each returned only its own key so there was no collision. The text has one positive word so the score is 5 plus 2 which is 7. The word support makes the topic customer service.

---

## 12. Production Tips & Debugging

- Sketch the composition on paper or in a diagram before writing code.
- Keep boundaries aligned with real stages of the process.
- If parallel subgraphs raise InvalidUpdateError check which keys each returns and add an output schema.
- Review the composition as the system grows and merge subgraphs that no longer earn their place.

> **Common mistake**
> 
> Running subgraphs in parallel when they all use the full shared state. Each returns every key so the outer graph receives several values for the same key in one step and fails. Narrow output schemas fix this.

---

## 13. Summary

Graph composition plans a system as subgraphs connected in sequence in parallel or by a router. These are the same patterns as earlier modules applied to whole subgraphs.

- Design the composition top down before writing node logic.
- Give parallel subgraphs narrow output schemas so they do not overwrite each other.
- The next topic Parent Graph covers how an outer graph relates to and controls its nested subgraphs.

