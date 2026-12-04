# Reducers

*AI Engineer › LangGraph › State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/reducers

State merge explained that a field with Annotated and a reducer uses that reducer's logic instead of plain replace. This topic covers reducers themselves properly what they are how to write one and the most common built-in reducer operator.add.

A reducer is genuinely just a plain function taking the old value and the new value returning the combined result. LangGraph calls it automatically whenever that field appears in a node's returned dict.

![A reducer function combining an old value and a new value into one combined value](../images/reducers/1786063791293-827976544.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A chatbot graph needed the full conversation history to keep growing across nodes and not get replaced with just the latest message. Adding Annotated with a reducer to the messages field made every returned message list get appended to the existing history automatically. operator.add works for a plain list and add_messages is the chat specific version.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Plain replace loses accumulated data. A growing conversation history or a running list of log entries cannot use the default merge rule without losing everything but the latest addition.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Reducers let specific fields accumulate values across nodes solving exactly the problem plain replace cannot handle.

---

## 2. Core Concepts

### 2.1 A reducer takes old and new returns combined

A reducer function's signature is simple: two arguments the current value and the incoming value and one return value the merged result.

### 2.2 operator.add is the most common built-in reducer

Python's built-in operator.add function used as a reducer concatenates two lists together exactly what a growing message history needs.

### 2.3 Attaching a reducer with Annotated

A field's type is written as Annotated[list, operator.add]. The first item is the normal type and the second is the reducer. LangGraph reads that second item and calls it whenever this field is updated.

### 2.4 Writing a custom reducer

Any plain function matching the old-value new-value combined-result signature works as a reducer not just operator.add. This lets you define entirely custom combination logic.

| Reducer | Combination Behavior |
|---|---|
| No reducer (default) | New value replaces old value |
| operator.add | Lists are concatenated |
| Custom function | Whatever logic you define |

### 2.5 add_messages the reducer built for chat

For chat history LangGraph ships its own reducer add_messages in langgraph.graph.message. It appends new messages like operator.add but it also matches messages by id so a message with an existing id replaces the old one instead of being duplicated. It converts plain dicts into message objects and it can delete a message when you return RemoveMessage with that id. The prebuilt MessagesState uses it.

```python
from typing import Annotated, TypedDict
from langchain_core.messages import AIMessage, HumanMessage
from langgraph.graph import StateGraph, START, END
from langgraph.graph.message import add_messages

class State(TypedDict):
    messages: Annotated[list, add_messages]

def reply(state: State) -> dict:
    return {"messages": [AIMessage(content="Your refund is on the way", id="m2")]}

builder = StateGraph(State)
builder.add_node("reply", reply)
builder.add_edge(START, "reply")
builder.add_edge("reply", END)

graph = builder.compile()
result = graph.invoke({"messages": [HumanMessage(content="Where is my refund?", id="m1")]})
for message in result["messages"]:
    print(type(message).__name__, "|", message.content)
```

Expected output:

```text
HumanMessage | Where is my refund?
AIMessage | Your refund is on the way
```

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using a reducer**
> 
> - Import operator or write your own combining function.
> - Wrap the field's type as Annotated[type, reducer_function].
> - A node returns just the new value for that field like a single new message.
> - LangGraph calls the reducer with the old value and new value storing the combined result.

![Annotated with operator.add causing returned lists to concatenate instead of replace](../images/reducers/1786063793435-68000272.png)

---

## 4. Architecture & System Design

### 4.1 Writing a custom reducer function

A custom reducer is just a plain Python function taking the old and new values as arguments and returning whatever combined result makes sense for that specific field.

![A plain Python function taking old and new values returning the combined result](../images/reducers/1786063795011-127740250.png)

---

## 5. Examples

### 5.1 A simple example

The code in section 6 is the simple example. A messages list uses operator.add so the greet node and the respond node each add one line and neither erases the other. Section 11 shows a second shape where a custom reducer sums numbers instead of joining lists.

### 5.2 A slightly bigger example

Reducers matter most when nodes run in parallel. Here two research nodes start together from START and both write to findings in the same step. Without a reducer LangGraph would raise InvalidUpdateError. With operator.add both lists are joined and a summarise node then reads the combined list.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    topic: str
    findings: Annotated[list[str], operator.add]

def web_agent(state: State) -> dict:
    return {"findings": [f"web: 3 articles on {state['topic']}"]}

def paper_agent(state: State) -> dict:
    return {"findings": [f"papers: 2 studies on {state['topic']}"]}

def summarise(state: State) -> dict:
    return {"findings": [f"summary: {len(state['findings'])} sources merged"]}

builder = StateGraph(State)
builder.add_node("web_agent", web_agent)
builder.add_node("paper_agent", paper_agent)
builder.add_node("summarise", summarise)
builder.add_edge(START, "web_agent")
builder.add_edge(START, "paper_agent")
builder.add_edge(["web_agent", "paper_agent"], "summarise")
builder.add_edge("summarise", END)

graph = builder.compile()
for item in graph.invoke({"topic": "UPI fraud"})["findings"]:
    print(item)
```

Expected output:

```text
papers: 2 studies on UPI fraud
web: 3 articles on UPI fraud
summary: 2 sources merged
```

Notice that findings was never passed to invoke. A reducer field starts from an empty default which is an empty list here so the first write simply becomes the value. Also do not rely on the order of items written by parallel nodes. It is stable for a given graph but it is not the order you drew the edges in.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A multi-agent research graph had several agent nodes each contributing findings to a shared list. Using operator.add as the reducer on that findings field let every agent's contribution survive building a complete combined list by the time the graph finished.

---

## 6. Code Implementation

A messages field using operator.add so two nodes can each contribute without erasing the other.

```python
import operator
from typing import TypedDict, Annotated
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    query: str
    messages: Annotated[list, operator.add]

def greet(state: State) -> dict:
    return {"messages": ["Hello, how can I help?"]}

def respond(state: State) -> dict:
    return {"messages": [f"Looking into: {state['query']}"]}

builder = StateGraph(State)
builder.add_node("greet", greet)
builder.add_node("respond", respond)
builder.add_edge(START, "greet")
builder.add_edge("greet", "respond")
builder.add_edge("respond", END)

graph = builder.compile()
result = graph.invoke({"query": "refund status", "messages": []})
print(result["messages"])
```

Expected output:

```text
['Hello, how can I help?', 'Looking into: refund status']
```

---

## 7. Libraries & Ecosystem

- operator the standard library module providing operator.add the most common built-in reducer.
- typing.Annotated the mechanism attaching a reducer function to a specific field type.
- LangGraph StateGraph calling the reducer automatically during every merge step.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Lets a field accumulate values across nodes solving exactly what plain replace cannot.
- operator.add covers the common list-appending case with zero custom code.
- A custom reducer supports genuinely any combination logic a field needs.

### 8.2 Limitations

- A reducer field with operator.add never shrinks. Removing items needs a custom reducer or add_messages with RemoveMessage or an Overwrite update.
- Overusing reducers on fields that should really just replace adds unnecessary complexity.
- A reducer also runs on the value you pass to invoke and on every value a node returns so returning the whole list again duplicates it.

### 8.3 Alternatives to consider

For a field that genuinely represents just the latest single value skip the reducer entirely and rely on plain replace covered in the earlier State Updates topic.

---

## 9. Best Practices

- Reach for operator.add first for any growing list field like message history.
- Write a custom reducer only when the combination logic is genuinely more than simple concatenation.
- Keep reducer usage limited to fields that truly need to accumulate not every field by default.

---

## 10. Real Company Usage

Conversational LangGraph applications usually keep history in a messages field with the add_messages reducer often through the prebuilt MessagesState. Plain operator.add is common for simpler lists such as logs or findings.

Multi-agent systems commonly use reducers to combine findings or results contributed by several different agent nodes into one shared list.

Scoring and voting graphs use small custom reducers such as summing numbers or keeping the maximum value when several checks each contribute a score.

---

## 11. Hands-on Project

Here is a working graph with a custom reducer summing scores contributed by two different nodes.

```python
from typing import TypedDict, Annotated
from langgraph.graph import StateGraph, START, END

def add_scores(old: int, new: int) -> int:
    return old + new

class State(TypedDict):
    text: str
    score: Annotated[int, add_scores]

def length_check(state: State) -> dict:
    return {"score": len(state["text"])}

def keyword_check(state: State) -> dict:
    bonus = 10 if "urgent" in state["text"].lower() else 0
    return {"score": bonus}

builder = StateGraph(State)
builder.add_node("length_check", length_check)
builder.add_node("keyword_check", keyword_check)
builder.add_edge(START, "length_check")
builder.add_edge("length_check", "keyword_check")
builder.add_edge("keyword_check", END)

graph = builder.compile()
result = graph.invoke({"text": "This is urgent, please respond", "score": 0})
print(result["score"])
```

Expected output:

```text
40
```

Run this script and check the printed score. The text has 30 characters so length_check returns 30 and keyword_check returns a bonus of 10 for urgent. The add_scores reducer adds them to reach 40 instead of the second value replacing the first.

---

## 12. Production Tips & Debugging

- If a reducer-backed field grows unexpectedly check every node returning to that field since each contributes rather than replaces.
- Test a custom reducer function directly outside the graph with a few sample old and new values before wiring it in.
- Remember the value passed to invoke is also sent through the reducer. If you leave the key out the field starts from its empty default such as an empty list or 0.

> **Common mistake**
> 
> Returning a single item instead of a list for an operator.add list field. operator.add on a list needs another list so a bare string fails with a TypeError. Always wrap the new value in a list.

```python
import operator
from typing import Annotated, TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    messages: Annotated[list, operator.add]

def bad_node(state: State) -> dict:
    return {"messages": "Hello"}

builder = StateGraph(State)
builder.add_node("bad_node", bad_node)
builder.add_edge(START, "bad_node")
builder.add_edge("bad_node", END)

try:
    builder.compile().invoke({"messages": []})
except TypeError as error:
    print(error)
```

Expected output:

```text
can only concatenate list (not "str") to list
```

---

## 13. Summary

A reducer is a function combining a field's old and new value used instead of plain replace for fields that need to accumulate.

- operator.add is the common built-in choice for growing list fields like message history.
- A custom reducer supports any combination logic a field genuinely needs.
- The next topic Append vs Replace looks more closely at choosing the right merge behavior for a given field.

