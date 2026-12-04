# Child Graph

*AI Engineer › LangGraph › Subgraphs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/child-graph

Parent Graph covered the outer graph's job. Child Graph looks at the same run from inside the subgraph. It answers two questions. What can a subgraph safely expect the parent to provide? And what must the subgraph own and declare itself?

A good child graph is self-contained in its logic. That is the reusable graph goal from earlier in this module. At the same time it trusts the parent for shared run context like the checkpointer and the thread.

![A subgraph trusting the parent for shared context focusing purely on its own declared job](../images/child-graph/1786088323816-715930361.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer building a new subgraph added a checkpointer to it out of habit. The parent graph already had one. Now nobody on the team was sure where the subgraph's progress was being saved. Removing the extra setup made the subgraph shorter and made the parent the single place that owns persistence.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A subgraph author who does not know what the parent provides makes one of two mistakes. They repeat setup the parent already gives them. Or they assume something is provided when it is not. A common example is assuming a key exists in state when the parent never sends it.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Knowing exactly what a subgraph can expect from its parent and what it must own itself keeps subgraph design clean. It also makes the subgraph easy to test on its own and easy to reuse in another parent.

---

## 2. Core Concepts

### 2.1 Trust the parent for shared execution context

A child graph should not set up its own checkpointer or thread_id. The parent provides both as covered in the previous topic. Config values and the store also reach the child's nodes automatically. The one exception is a child that must remember its own state across calls. Such a child is compiled with checkpointer=True which still uses the parent's checkpointer.

### 2.2 Own its own state schema completely

A child graph defines its own state schema with only the fields it needs. If its keys overlap with the parent's keys you can add the compiled child straight into the parent as a node. If the schemas are different you call the child from inside a parent node function and map the fields in and out. Section 4.2 shows both.

### 2.3 Own its own internal node and edge logic

Every node and edge and routing decision inside a subgraph belongs to the subgraph. The parent never sees them as separate nodes. To the parent the whole child is one node that takes state in and returns updates.

### 2.4 A clean minimal interface to the outside

A good child graph exposes a small clear set of input and output fields. Document them as in the Reusable Graphs topic. In LangGraph 1.x you can also declare input_schema and output_schema on StateGraph so the child only accepts and returns the fields you list.

### 2.5 Sending control back to the parent

Sometimes a child decides where the parent should go next. A node inside the child can return Command(graph=Command.PARENT, goto="node_name", update={...}). LangGraph then jumps to that node in the parent and applies the update to the parent's state. Use this sparingly because it ties the child to node names in one specific parent.

| A Subgraph Should Trust the Parent For | A Subgraph Should Own Itself |
|---|---|
| Checkpointer and persistence | Its own state schema and input and output fields |
| thread_id | Its own internal nodes and edges |
| Config and context values like user_id | Its own routing decisions inside the subgraph |
| The store | Tests that run it on its own |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow designing a clean child graph**
> 
> - Define the subgraph's own state schema with only the fields it needs.
> - Build its internal nodes and edges without referring to any parent.
> - Compile it with no checkpointer.
> - Test it on its own by calling invoke on the compiled child.
> - Plug it into a parent as a node if the keys match or call it from a wrapper node if they do not.

![A child graph's own state a clear minimal self-contained schema](../images/child-graph/1786088326448-871995885.png)

---

## 4. Architecture & System Design

### 4.1 Independence within a shared context

A child graph is independent in its logic. It still runs inside the shared context that the parent provides. The boundary between them is just the state keys that flow in and out.

### 4.2 Two ways to plug a child into a parent

If the child and the parent share state keys you add the compiled child with add_node and LangGraph passes the shared keys in and out. If the schemas are different you write a small parent node that builds the child's input and reads its output. The example below uses the second way. The child is a two step sentiment graph with its own review and words fields. The parent is a support ticket graph that knows nothing about those fields.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class SentimentState(TypedDict):
    review: str
    words: list[str]
    sentiment: str

POSITIVE = {"great", "good", "excellent", "love"}

def tokenize(state: SentimentState) -> dict:
    return {"words": state["review"].lower().replace(".", "").split()}

def classify(state: SentimentState) -> dict:
    hits = [w for w in state["words"] if w in POSITIVE]
    return {"sentiment": "positive" if hits else "neutral or negative"}

child_builder = StateGraph(SentimentState)
child_builder.add_node("tokenize", tokenize)
child_builder.add_node("classify", classify)
child_builder.add_edge(START, "tokenize")
child_builder.add_edge("tokenize", "classify")
child_builder.add_edge("classify", END)
sentiment_child = child_builder.compile()

print("Child alone:", sentiment_child.invoke({"review": "I love it", "words": [], "sentiment": ""})["sentiment"])

class TicketState(TypedDict):
    ticket_id: str
    message: str
    priority: str

def run_sentiment(state: TicketState) -> dict:
    out = sentiment_child.invoke({"review": state["message"], "words": [], "sentiment": ""})
    return {"priority": "normal" if out["sentiment"] == "positive" else "high"}

parent_builder = StateGraph(TicketState)
parent_builder.add_node("run_sentiment", run_sentiment)
parent_builder.add_edge(START, "run_sentiment")
parent_builder.add_edge("run_sentiment", END)
support_graph = parent_builder.compile()

print(support_graph.invoke({"ticket_id": "T-101", "message": "Refund still not received", "priority": ""}))
print(support_graph.invoke({"ticket_id": "T-102", "message": "Great support today.", "priority": ""}))

```

Output:

```python
Child alone: positive
{'ticket_id': 'T-101', 'message': 'Refund still not received', 'priority': 'high'}
{'ticket_id': 'T-102', 'message': 'Great support today.', 'priority': 'normal'}
```

The child was tested on its own first. Then the parent's run_sentiment node mapped message into review and turned the child's sentiment into a priority. The child's words field never appears in the parent's state.

---

## 5. Examples

### 5.1 A simple example

A sentiment subgraph with no checkpointer and no reference to any parent setting. It runs inside a parent and also on its own. The first code block in section 6 shows it.

### 5.2 A slightly bigger example

The same subgraph is used inside two parents. One parent has a checkpointer and one does not. The child needs no change for either. The hands-on project in section 11 builds this.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A support platform builds one sentiment subgraph. The ticket triage agent uses it to set priority. The feedback summary agent uses it to group reviews. The escalation agent uses it to spot angry customers. Each agent has its own parent graph and its own checkpointer. The subgraph stays the same because it only depends on its own state keys.

---

## 6. Code Implementation

A self-contained child graph. It has no checkpointer and reads no config. It is added straight into a parent because both use the same SentimentState.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class SentimentState(TypedDict):
    text: str
    sentiment: str

def classify_sentiment(state: SentimentState) -> dict:
    positive_words = {"great", "good", "excellent", "love"}
    words = state["text"].lower().split()
    is_positive = any(word in positive_words for word in words)
    return {"sentiment": "positive" if is_positive else "neutral or negative"}

# A cleanly self-contained child graph, no checkpointer, no external config assumed
sentiment_builder = StateGraph(SentimentState)
sentiment_builder.add_node("classify_sentiment", classify_sentiment)
sentiment_builder.add_edge(START, "classify_sentiment")
sentiment_builder.add_edge("classify_sentiment", END)
sentiment_subgraph = sentiment_builder.compile()

# Used directly, with no special setup, inside any parent
parent_builder = StateGraph(SentimentState)
parent_builder.add_node("sentiment_check", sentiment_subgraph)
parent_builder.add_edge(START, "sentiment_check")
parent_builder.add_edge("sentiment_check", END)

graph = parent_builder.compile()
result = graph.invoke({"text": "This is a great product", "sentiment": ""})
print(result["sentiment"])
```

Output:

```python
positive
```

The classifier splits the text into words before matching. Matching substrings would wrongly count words like glove as love. A real project would call an LLM or a trained model here but the graph shape stays the same.

Next a child that hands control back to the parent with Command.PARENT. The child checks the language and tells the parent which node to run next.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.types import Command

class State(TypedDict):
    text: str
    route: str

def check_language(state: State) -> Command:
    if state["text"].isascii():
        return Command(graph=Command.PARENT, goto="answer", update={"route": "english"})
    return Command(graph=Command.PARENT, goto="translate", update={"route": "needs translation"})

child = StateGraph(State)
child.add_node("check_language", check_language)
child.add_edge(START, "check_language")
child.add_edge("check_language", END)
language_child = child.compile()

def translate(state: State) -> dict:
    return {"text": "[translated] " + state["text"]}

def answer(state: State) -> dict:
    return {"text": "Answered: " + state["text"]}

parent = StateGraph(State)
parent.add_node("language_check", language_child)
parent.add_node("translate", translate)
parent.add_node("answer", answer)
parent.add_edge(START, "language_check")
parent.add_edge("translate", "answer")
parent.add_edge("answer", END)
graph = parent.compile()

print(graph.invoke({"text": "Where is my order", "route": ""}))
print(graph.invoke({"text": "मेरा ऑर्डर कहाँ है", "route": ""}))

```

Output:

```python
{'text': 'Answered: Where is my order', 'route': 'english'}
{'text': 'Answered: [translated] मेरा ऑर्डर कहाँ है', 'route': 'needs translation'}
```

The parent has no edge out of language_check. The child's Command decides the next parent node. If you also add a fixed edge out of language_check then two parent nodes run in the same step and both try to write text. LangGraph then raises InvalidUpdateError.

---

## 7. Libraries & Ecosystem

- StateGraph with input_schema and output_schema to give a child a narrow public interface.
- Command(graph=Command.PARENT, goto=...) to let a child route the parent's next step.
- checkpointer=True on a child that must keep its own memory across calls in the same thread.
- The Reusable Graphs schema guidance from earlier in this module and the Parent Graph propagation rules from the previous topic.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A self-contained child graph is easy to test and understand and reuse across parents.
- No repeated or conflicting setup between parent and child.
- The boundary between orchestration and focused work stays clear.

### 8.2 Limitations

- A child that needs its own memory across calls has to opt in with checkpointer=True. Forgetting this means it starts fresh every time.
- A child with a different schema needs a wrapper node in each parent that maps fields in and out.
- Using Command.PARENT ties the child to node names in a specific parent and makes it less reusable.

### 8.3 Alternatives to consider

For the exact rules on how state keys flow between a parent and its child graphs see Shared State Between Graphs the final topic in this module.

---

## 9. Best Practices

- Do not compile a child graph with its own checkpointer instance. Let the parent own persistence.
- Keep a child's state schema small and document which keys it reads and writes.
- Test every child on its own with invoke before plugging it into a parent.
- Prefer returning state updates over Command.PARENT unless the child truly must decide the parent's next node.

---

## 10. Real Company Usage

The LangGraph documentation shows both patterns from this lesson. It adds a subgraph directly as a node when parent and child share state keys. It calls the subgraph from a node function when the schemas differ. Teams use the same split in their own projects.

Multi-agent systems built on LangGraph often make each agent a child graph. The prebuilt supervisor and swarm style patterns use Command.PARENT style handoffs so an agent can pass control to another agent through the parent.

When a team keeps a shared library of subgraphs the review checklist is simple. Does the child run on its own? Does it list its input and output keys? Does it avoid any setup that the parent should own?

---

## 11. Hands-on Project

Here is the same child graph reused inside two different parents. One parent has a checkpointer and the other has none.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver

class SentimentState(TypedDict):
    text: str
    sentiment: str

def classify_sentiment(state: SentimentState) -> dict:
    positive_words = {"great", "good", "excellent", "love"}
    is_positive = any(w in positive_words for w in state["text"].lower().split())
    return {"sentiment": "positive" if is_positive else "neutral or negative"}

sentiment_builder = StateGraph(SentimentState)
sentiment_builder.add_node("classify_sentiment", classify_sentiment)
sentiment_builder.add_edge(START, "classify_sentiment")
sentiment_builder.add_edge("classify_sentiment", END)
sentiment_subgraph = sentiment_builder.compile()

# Parent one, with a checkpointer
parent_one_builder = StateGraph(SentimentState)
parent_one_builder.add_node("check", sentiment_subgraph)
parent_one_builder.add_edge(START, "check")
parent_one_builder.add_edge("check", END)
parent_one = parent_one_builder.compile(checkpointer=InMemorySaver())

# Parent two, with no checkpointer at all
parent_two_builder = StateGraph(SentimentState)
parent_two_builder.add_node("check", sentiment_subgraph)
parent_two_builder.add_edge(START, "check")
parent_two_builder.add_edge("check", END)
parent_two = parent_two_builder.compile()

result_one = parent_one.invoke({"text": "Excellent service", "sentiment": ""}, config={"configurable": {"thread_id": "t1"}})
result_two = parent_two.invoke({"text": "Excellent service", "sentiment": ""})

print("Parent with checkpointer:", result_one["sentiment"])
print("Parent without checkpointer:", result_two["sentiment"])
```

Output:

```python
Parent with checkpointer: positive
Parent without checkpointer: positive
```

The child did not change at all. It worked with a checkpointer and without one. To take it further add a third parent with a different schema and call the child from a wrapper node as in section 4.2.

---

## 12. Production Tips & Debugging

- Before calling a child reusable check it for any setup that belongs to the parent.
- Run each child on its own and inside at least two parents in your tests.
- When a parent and child fight over a key look for a missing reducer or two writers in the same step. The error message is InvalidUpdateError.

> **Common mistake**
> 
> Compiling a child graph with its own checkpointer instance out of habit. The parent already provides persistence. A second checkpointer only makes it unclear where the child's progress is saved.

---

## 13. Summary

A good child graph trusts the parent for run context and owns its own schema and logic.

- This keeps a subgraph portable across different parent graphs.
- Add it directly as a node when keys match and call it from a wrapper node when they do not.
- Use checkpointer=True only for a child that needs memory across calls and Command.PARENT only when it must route the parent.
- The final topic in this module Shared State Between Graphs covers exactly how state keys flow between parent and child.

