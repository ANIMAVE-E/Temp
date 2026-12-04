# SQLite Checkpointer

*AI Engineer › LangGraph › Checkpointing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/sqlite-checkpointer

MemorySaver covered the fast zero-setup non-durable option. SqliteSaver is the simplest genuinely durable checkpointer writing every checkpoint to a local SQLite database file instead of process memory surviving a restart with no separate database server needed at all.

This was already used briefly in Module 10's Persistent Memory topic. Here it gets a proper treatment because it is the natural first step up from InMemorySaver for any deployment that needs real durability without running a database server. Note that SqliteSaver is not part of the core langgraph package. Install it with pip install langgraph-checkpoint-sqlite.

![SqliteSaver writing checkpoints to a local file surviving a restart no server needed](../images/sqlite-checkpointer/1786086228906-51944548.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A small team running their agent on a single internal server needed conversation memory to survive routine restarts but did not want the operational burden of running a separate Postgres database just for that. SqliteSaver fit perfectly a single file on disk no extra infrastructure genuinely durable across restarts.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Setting up and maintaining a full database server just for a small single-server deployment's conversation memory can be more operational overhead than the situation genuinely requires.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> SqliteSaver provides genuine durability with almost none of the operational overhead a full database server requires ideal for a smaller single-server deployment.

---

## 2. Core Concepts

### 2.1 A single database file

SqliteSaver stores every checkpoint in one local SQLite file a lightweight embedded database needing no separate server process at all.

### 2.2 Constructing with from_conn_string

SqliteSaver.from_conn_string takes a file path and is a context manager so you use it in a with block. It opens the file and creates the checkpoint tables on first use and closes the connection when the block ends. For a long-running server you can instead build the connection yourself with sqlite3.connect(path, check_same_thread=False) and pass it to SqliteSaver(conn). The special path :memory: gives a throwaway database that is handy in tests.

### 2.3 Genuine durability across restarts

Since checkpoints live in an actual file on disk not process memory they survive a process restart exactly the guarantee MemorySaver could never provide.

### 2.4 Single-server limitation

A SQLite file is tied to one machine's filesystem and SQLite allows only one writer at a time. Several app servers cannot share one file over the network safely. That makes it a poor fit for a deployment running multiple server instances that must share the same checkpoints.

### 2.5 Sync and async versions

SqliteSaver works with invoke and stream. If your graph runs with ainvoke or astream for example inside a FastAPI endpoint use AsyncSqliteSaver from langgraph.checkpoint.sqlite.aio instead. It has the same from_conn_string method used with async with and it relies on the aiosqlite library.

| Property | SqliteSaver |
|---|---|
| Install | pip install langgraph-checkpoint-sqlite |
| Setup needed | A local file path no separate server |
| Durability | Survives a process restart |
| Concurrent writers | One at a time |
| Multi-server support | Not well suited to it |
| Async version | AsyncSqliteSaver |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using SqliteSaver**
> 
> - Install langgraph-checkpoint-sqlite and import SqliteSaver from langgraph.checkpoint.sqlite.
> - Open it with with SqliteSaver.from_conn_string(path) as checkpointer.
> - Pass the checkpointer to compile exactly like InMemorySaver.
> - Use thread_id in config exactly as before. No other code changes are needed.

![from_conn_string a single.db file path](../images/sqlite-checkpointer/1786086230853-430531414.png)

---

## 4. Architecture & System Design

### 4.1 When SqliteSaver is the right fit

SqliteSaver fits well for single-server low-to-medium traffic deployments the exact scale where a full database server would be unnecessary overhead.

![The right fit for SqliteSaver single-server low-to-medium traffic deployments](../images/sqlite-checkpointer/1786086232484-658869004.png)

---

## 5. Examples

### 5.1 A simple example

A chat graph that checks how many messages are already saved for its thread. Run it twice and the second run sees the first run's messages. The full code is in section 6.

### 5.2 A slightly bigger example

Building the saver from your own sqlite3 connection which suits a server that keeps one saver open for its whole life.

```python
import sqlite3
from langgraph.checkpoint.sqlite import SqliteSaver

conn = sqlite3.connect("helpdesk_memory.db", check_same_thread=False)
checkpointer = SqliteSaver(conn)
print(type(checkpointer).__name__, "ready")
conn.close()
```

It prints SqliteSaver ready. check_same_thread=False is needed because web servers call the saver from different threads. SqliteSaver guards its own access with a lock so this is safe.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A small internal helpdesk bot running on one company server used SqliteSaver giving the team genuine restart durability for employee conversations without needing to provision or maintain a separate database server for what was a modest-traffic internal tool.

---

## 6. Code Implementation

A chat graph using SqliteSaver. Run the script once and it prints Messages already saved for this thread: 0 and tells the model the laptop model. Run it again as a brand new process and it prints 2 and asks which laptop was mentioned. The model can answer because the first run's messages were loaded from helpdesk_memory.db.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.sqlite import SqliteSaver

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

with SqliteSaver.from_conn_string("helpdesk_memory.db") as checkpointer:
    graph = builder.compile(checkpointer=checkpointer)
    config = {"configurable": {"thread_id": "employee-102"}}
    saved = graph.get_state(config).values.get("messages", [])
    print("Messages already saved for this thread:", len(saved))
    question = "My laptop model is a ThinkPad X1" if not saved else "Which laptop model did I tell you about?"
    result = graph.invoke({"messages": [HumanMessage(content=question)]}, config=config)
    print(result["messages"][-1].content)
```

---

## 7. Libraries & Ecosystem

- langgraph.checkpoint.sqlite.SqliteSaver from the langgraph-checkpoint-sqlite package the class covered in this topic.
- langgraph.checkpoint.sqlite.aio.AsyncSqliteSaver for async graphs built on aiosqlite.
- Python's built-in sqlite3 module the storage engine underneath so no database server is needed.
- A local file path the only configuration needed beyond the standard checkpointer interface.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuine durability across a process restart with minimal setup just a file path.
- No separate database server to provision monitor or maintain.
- Shares the exact same checkpointer interface as MemorySaver an easy upgrade path.

### 8.2 Limitations

- Not well suited to a multi-server deployment needing shared concurrent access to the same checkpoints.
- Only one write can happen at a time so throughput drops under heavy concurrent load compared with a client-server database.

### 8.3 Alternatives to consider

For a deployment genuinely needing multi-server concurrent access and production-grade scale PostgreSQL Checkpointer the next topic in this module is the right choice instead.

---

## 9. Best Practices

- Use SqliteSaver for a single-server deployment where full database infrastructure would be unnecessary overhead.
- Back up the SQLite file regularly exactly like any other important persistent data.
- Move to a client-server database once genuine multi-server or high-concurrency needs arise.

---

## 10. Real Company Usage

Small teams and internal tools with modest traffic commonly choose SqliteSaver specifically to avoid the operational overhead of a full database server they do not genuinely need.

Teams migrating from MemorySaver during their first move toward production durability frequently choose SqliteSaver as the simplest lowest-friction first step.

SQLite file backup and monitoring while simpler than a full database server is still treated as a genuine production responsibility not an afterthought.

---

## 11. Hands-on Project

Here is a working example that needs no API key. Two threads are written through one SqliteSaver which is then closed. A second SqliteSaver opened on the same file stands in for a restarted server. The reply node simply repeats the first message of the thread so you can see which history was loaded.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage, AIMessage
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.sqlite import SqliteSaver

class State(TypedDict):
    messages: Annotated[list, add_messages]

def reply(state: State) -> dict:
    first = state["messages"][0].content
    return {"messages": [AIMessage(content=f"Your first message was: {first}")]}

builder = StateGraph(State)
builder.add_node("reply", reply)
builder.add_edge(START, "reply")
builder.add_edge("reply", END)

config_a = {"configurable": {"thread_id": "employee-a"}}
config_b = {"configurable": {"thread_id": "employee-b"}}

with SqliteSaver.from_conn_string("shared_memory.db") as checkpointer:
    graph = builder.compile(checkpointer=checkpointer)
    graph.invoke({"messages": [HumanMessage(content="I use a Mac")]}, config=config_a)
    graph.invoke({"messages": [HumanMessage(content="I use a Windows laptop")]}, config=config_b)

with SqliteSaver.from_conn_string("shared_memory.db") as checkpointer:
    graph = builder.compile(checkpointer=checkpointer)
    result_a = graph.invoke({"messages": [HumanMessage(content="What device did I mention?")]}, config=config_a)
    result_b = graph.invoke({"messages": [HumanMessage(content="What device did I mention?")]}, config=config_b)
    print("Employee A:", result_a["messages"][-1].content)
    print("Employee B:", result_b["messages"][-1].content)
    print("Messages saved for A:", len(graph.get_state(config_a).values["messages"]))
```

Run this script and you get Employee A: Your first message was: I use a Mac then Employee B: Your first message was: I use a Windows laptop then Messages saved for A: 4. Both threads shared one SQLite file but stayed isolated and their history survived closing and reopening the database.

---

## 12. Production Tips & Debugging

- Back up the SQLite database file on a regular schedule treating it with the same care as any other production data store.
- Monitor the file's size over time especially for a genuinely long-running high-volume deployment.
- Move to PostgreSQL Checkpointer proactively once multi-server deployment or higher concurrency needs become clear.

> **Common mistake**
> 
> Deploying SqliteSaver across multiple concurrent server instances expecting them to share checkpoints reliably when a single SQLite file is genuinely best suited to one server accessing it at a time.

---

## 13. Summary

SqliteSaver provides genuine restart durability through a single local database file with minimal setup and no separate server needed.

- It fits single-server low-to-medium traffic deployments particularly well.
- It shares the exact same interface as MemorySaver an easy upgrade path from development to a durable deployment.
- The next topic PostgreSQL Checkpointer covers the production-scale option for multi-server high-concurrency deployments.

