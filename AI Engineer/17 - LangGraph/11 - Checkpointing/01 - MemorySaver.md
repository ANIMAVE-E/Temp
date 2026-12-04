# MemorySaver

*AI Engineer › LangGraph › Checkpointing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/memorysaver

Module 10 introduced checkpointers briefly always using MemorySaver LangGraph's simplest checkpointer. In current LangGraph the class is called InMemorySaver and MemorySaver is kept as an alias of the same class so both imports work. This module covers checkpointing in full depth starting here with exactly what this saver is and where its limits are.

InMemorySaver stores every checkpoint in the running Python process's memory using nested dictionaries. Values are still serialized into bytes exactly like a database saver would do which makes it a faithful stand-in during tests. It is extremely fast and needs zero setup but it is deliberately not meant for anything beyond development and testing.

![MemorySaver storing checkpoints in process memory fast and simple but not durable](../images/memorysaver/1786086167453-926679157.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer building and iterating on a new agent used MemorySaver throughout early development appreciating how it needed zero setup no database no connection string just one line of code. This let them focus entirely on graph logic first before ever thinking about production persistence.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Setting up a real database just to test basic conversational memory during early development adds unnecessary friction when the goal is simply iterating quickly on graph logic.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> MemorySaver provides a zero-setup way to test and develop with checkpointed memory deliberately trading durability for simplicity during development.

---

## 2. Core Concepts

### 2.1 A plain in-memory store under the hood

InMemorySaver keeps checkpoints in three dictionaries: storage for checkpoints keyed by thread_id writes for pending writes from nodes and blobs for channel values. No external system is involved at all.

### 2.2 Zero configuration needed

Constructing an InMemorySaver takes no required arguments. There is no connection string and no credentials and no context manager. It is ready to use immediately and it supports both invoke and ainvoke.

### 2.3 Scoped to the process's lifetime

Every checkpoint MemorySaver holds exists only as long as the Python process stays running. A restart a crash or a redeploy wipes it completely.

### 2.4 Perfect for development wrong for production

MemorySaver's speed and zero setup make it ideal for local development and automated testing and exactly why it should never be the checkpointer choice for a real production deployment.

### 2.5 Memory keeps growing until the process ends

Every invoke adds new checkpoints and InMemorySaver never removes old ones by itself. A long-running dev server or notebook can slowly use a lot of RAM. Call checkpointer.delete_thread(thread_id) to drop one thread or simply create a fresh saver. In tests a new saver per test keeps every test isolated.

| Property | InMemorySaver |
|---|---|
| Setup needed | None just construct it directly |
| Speed | Very fast no external I/O |
| Durability | None lost on process restart |
| Shared across servers | No each process has its own copy |
| Async support | Yes invoke and ainvoke both work |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using MemorySaver**
> 
> - Import InMemorySaver from langgraph.checkpoint.memory (MemorySaver also works).
> - Construct it with no arguments.
> - Pass it to compile as the checkpointer.
> - Pass a thread_id in config exactly as covered in Module 6's Chat History topic.

![Constructing MemorySaver one line no arguments needed](../images/memorysaver/1786086169579-294637148.png)

---

## 4. Architecture & System Design

### 4.1 The checkpoint lifecycle with MemorySaver

While the process runs checkpoints stay available and usable. The moment that process exits every one of them disappears completely with nothing recoverable.

![Process running checkpoints available process exiting everything gone](../images/memorysaver/1786086171267-545084736.png)

---

## 5. Examples

### 5.1 A simple example

Two invoke calls on the same thread where the second question depends on the first. Section 6 has the full code.

### 5.2 A slightly bigger example

A graph whose reply only counts messages so it runs without any API key. It shows memory working within one saver and disappearing with a fresh saver. Section 11 has the full code.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team's automated test suite for their LangGraph agent used MemorySaver exclusively since tests needed to run fast and independently with each test getting a fresh isolated checkpointer instance with no shared state between test runs.

---

## 6. Code Implementation

A minimal chat graph using InMemorySaver. The second call asks a question that can only be answered from the first call so it proves the checkpoint is being used.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver

model = ChatOpenAI(model="gpt-4o-mini")

class State(TypedDict):
    messages: Annotated[list, add_messages]

def call_model(state: State) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(State)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)

checkpointer = InMemorySaver()
graph = builder.compile(checkpointer=checkpointer)

config = {"configurable": {"thread_id": "dev-thread"}}
graph.invoke({"messages": [HumanMessage(content="Hi, my name is Priya")]}, config=config)
result = graph.invoke({"messages": [HumanMessage(content="What is my name?")]}, config=config)
print(result["messages"][-1].content)
```

---

## 7. Libraries & Ecosystem

- langgraph.checkpoint.memory.InMemorySaver the class covered in this topic with MemorySaver as an alias.
- A thread_id in config from Module 6 scoping checkpoints to a specific conversation.
- checkpointer.delete_thread for clearing one conversation's checkpoints.
- SQLite and Postgres checkpointers the next two topics in this module for genuine durability. On LangSmith Deployment a managed Postgres checkpointer is attached for you so you do not pass one at all.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Zero setup no external dependency ready to use with a single line of code.
- Very fast since there is no network or disk I/O involved in reading or writing a checkpoint.
- Ideal for automated testing where isolated disposable state per test run is actually desirable.

### 8.2 Limitations

- Zero durability every checkpoint is lost the moment the process restarts or crashes.
- Not shareable across multiple server instances since it lives only in one process's memory.
- RAM use grows with every checkpoint until the thread is deleted or the process ends.

### 8.3 Alternatives to consider

For any deployment needing checkpoints to survive a restart SQLite Checkpointer the next topic in this module is the simplest durable alternative.

---

## 9. Best Practices

- Use MemorySaver freely during local development and in automated tests.
- Never deploy MemorySaver to any environment where losing conversation memory on restart would be unacceptable.
- Switch to a durable checkpointer before any real user-facing deployment without exception.

---

## 10. Real Company Usage

MemorySaver is the universal default for local development and CI test suites across LangGraph teams valued specifically for its zero setup and speed.

Teams commonly configure their graph-building code to select the checkpointer based on environment MemorySaver locally a durable backend in staging and production.

Accidentally shipping MemorySaver to production is a commonly cited early mistake among teams new to LangGraph usually caught quickly once conversation memory is observed disappearing after a routine deploy.

---

## 11. Hands-on Project

Here is a working example that needs no API key. The reply node just reports how many messages it can see. It shows the saver working within one instance then shows a fresh instance holding nothing and finally clears a thread with delete_thread.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage, AIMessage
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.memory import InMemorySaver

class State(TypedDict):
    messages: Annotated[list, add_messages]

def reply(state: State) -> dict:
    count = len(state["messages"])
    return {"messages": [AIMessage(content=f"I have {count} message(s) in memory for this thread")]}

def build_graph(checkpointer):
    builder = StateGraph(State)
    builder.add_node("reply", reply)
    builder.add_edge(START, "reply")
    builder.add_edge("reply", END)
    return builder.compile(checkpointer=checkpointer)

config = {"configurable": {"thread_id": "test-thread"}}

saver = InMemorySaver()
graph_one = build_graph(saver)
graph_one.invoke({"messages": [HumanMessage(content="Remember I like tea")]}, config=config)
result = graph_one.invoke({"messages": [HumanMessage(content="What do I like?")]}, config=config)
print("Same saver:", result["messages"][-1].content)
print("Checkpoints held in RAM:", len(list(saver.list(config))))

graph_two = build_graph(InMemorySaver())
snapshot = graph_two.get_state(config)
print("Fresh saver has state:", bool(snapshot.values))

saver.delete_thread("test-thread")
print("After delete_thread:", bool(graph_one.get_state(config).values))
```

Run this script and you get four lines: Same saver: I have 3 message(s) in memory for this thread then Checkpoints held in RAM: 6 then Fresh saver has state: False then After delete_thread: False. Two invokes saved three checkpoints each. A fresh InMemorySaver had nothing for the same thread_id which is exactly what happens after a real restart.

---

## 12. Production Tips & Debugging

- If conversation memory disappears after a deploy check whether MemorySaver was accidentally left in place instead of a durable backend.
- Use environment-based configuration to select the checkpointer avoiding a hardcoded MemorySaver that accidentally ships to production.
- Trust MemorySaver fully for tests specifically wanting isolated disposable state per run.

> **Common mistake**
> 
> Using MemorySaver throughout development and then deploying the exact same code to production without ever swapping it for a durable checkpointer discovering the mistake only when users report losing their conversation history after a routine restart.

---

## 13. Summary

MemorySaver stores checkpoints in the running process's memory zero setup very fast but with zero durability across a restart.

- It is ideal for local development and automated testing never for a production deployment.
- Switching to a durable checkpointer is purely a construction-time change. The graph code and thread_id handling stay the same.
- The next topic SQLite Checkpointer covers the simplest genuinely durable option.

