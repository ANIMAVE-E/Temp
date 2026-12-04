# Persistent Memory

*AI Engineer › LangGraph › Memory* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/persistent-memory

Every memory example in this module so far used InMemorySaver (also called MemorySaver) and InMemoryStore. Both carry the same warning. Everything is lost when the process restarts. Persistent memory means using a database backend so short-term and long-term memory survive restarts and redeploys.

This is not a new concept. It is the production version of what this module already covered. The checkpointer and store work the same way. What changes is the class you construct and pass to compile.

![An in-memory store a process restart everything gone](../images/persistent-memory/1786085773761-830383753.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's chatbot passed every test and then lost every user's conversation history on the first routine deploy. InMemorySaver had been left in place from development. They switched to a Postgres checkpointer and conversations now survive every deploy.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A product that forgets every conversation and preference on each restart or deploy feels broken to users. It also breaks features such as human review and resume that depend on saved checkpoints.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> A database-backed checkpointer and store make memory reliable across restarts and across several server instances. That is what production agents need.

---

## 2. Core Concepts

### 2.1 The interface stays the same

The checkpointer and store interfaces are the same whether the data sits in memory or in a database. invoke with a thread_id and runtime.store.get and put all work exactly as in the earlier topics.

### 2.2 SQLite for simple deployments

The langgraph-checkpoint-sqlite package gives SqliteSaver for checkpoints and SqliteStore for long-term memory. Both write to a single file. This suits local tools and demos and small single-server apps.

### 2.3 Postgres for production scale

The langgraph-checkpoint-postgres package gives PostgresSaver and PostgresStore. Postgres handles many connections at once and works when several app servers share the same memory. Call setup() once on each before first use so the tables are created.

### 2.4 Swapping the backend not the logic

Moving from InMemorySaver to a durable backend only changes how the checkpointer and store are built. The graph and every node stay the same. Async apps such as a FastAPI server use the async versions AsyncSqliteSaver and AsyncPostgresSaver with ainvoke.

| Backend | Package | Best Fit |
|---|---|---|
| InMemorySaver and InMemoryStore | langgraph | Development and tests only |
| SqliteSaver and SqliteStore | langgraph-checkpoint-sqlite | Local apps and single-server deployments |
| PostgresSaver and PostgresStore | langgraph-checkpoint-postgres | Production with real traffic and several servers |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow moving to persistent memory**
> 
> - Pick a backend that matches your deployment. SQLite for one server or Postgres for production.
> - Install its package and construct the checkpointer and store with from_conn_string.
> - Call setup() once so the tables exist.
> - Pass them to compile exactly as before.
> - Test that a thread and a stored fact are still there after a real restart.

![A durable database-backed store a process restart memory surviving intact](../images/persistent-memory/1786085777291-885064874.png)

---

## 4. Architecture & System Design

### 4.1 Choosing between SQLite and Postgres

SQLite keeps everything in one local file so it suits a single server. Postgres is the choice when traffic grows or when more than one app server must read the same threads.

![Durable backend options SQLite for simple deployments Postgres for production scale](../images/persistent-memory/1786085780959-270744020.png)

---

## 5. Examples

### 5.1 A simple example

A SQLite checkpointer used by two separate with blocks. Each block opens a fresh connection which is the same as a restart from the graph's point of view. The node recalls the city from saved state with no model. Run it with langgraph-checkpoint-sqlite installed.

```python
import os
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.sqlite import SqliteSaver

def recall_city(state: MessagesState) -> dict:
    said = [m.content for m in state["messages"] if m.type == "human" and m.content.startswith("My city is")]
    reply = f"You told me: {said[-1]}" if said else "Noted"
    return {"messages": [AIMessage(content=reply)]}

def build_graph(checkpointer):
    builder = StateGraph(MessagesState)
    builder.add_node("reply", recall_city)
    builder.add_edge(START, "reply")
    builder.add_edge("reply", END)
    return builder.compile(checkpointer=checkpointer)

if os.path.exists("memory_demo.db"):
    os.remove("memory_demo.db")
config = {"configurable": {"thread_id": "user-asha-chat"}}

with SqliteSaver.from_conn_string("memory_demo.db") as saver:
    build_graph(saver).invoke({"messages": [("human", "My city is Pune")]}, config)
print("First process finished and closed its connection")

with SqliteSaver.from_conn_string("memory_demo.db") as saver:
    graph = build_graph(saver)
    result = graph.invoke({"messages": [("human", "Which city did I mention?")]}, config)
    print("Second process:", result["messages"][-1].content)
    print("Messages in thread:", len(graph.get_state(config).values["messages"]))

```

```text
First process finished and closed its connection
Second process: You told me: My city is Pune
Messages in thread: 4
```

### 5.2 A slightly bigger example

Long-term memory survives a restart in the same way with SqliteStore. For production the same graph uses PostgresSaver and PostgresStore. The Postgres code below needs a running database and a DATABASE_URL environment variable.

```python
from langgraph.store.sqlite import SqliteStore

with SqliteStore.from_conn_string("memory_demo.db") as store:
    store.setup()
    store.put(("users", "user-asha", "preferences"), "language", {"value": "Marathi"})

with SqliteStore.from_conn_string("memory_demo.db") as store:
    item = store.get(("users", "user-asha", "preferences"), "language")
    print("After restart:", item.value)

```

```text
After restart: {'value': 'Marathi'}
```

```python
import os
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.postgres import PostgresSaver
from langgraph.store.postgres import PostgresStore

DB_URI = os.environ["DATABASE_URL"]

def count_messages(state: MessagesState) -> dict:
    return {"messages": [AIMessage(content=f"This thread now has {len(state['messages'])} message(s)")]}

builder = StateGraph(MessagesState)
builder.add_node("count", count_messages)
builder.add_edge(START, "count")
builder.add_edge("count", END)

with PostgresSaver.from_conn_string(DB_URI) as checkpointer, PostgresStore.from_conn_string(DB_URI) as store:
    checkpointer.setup()
    store.setup()
    graph = builder.compile(checkpointer=checkpointer, store=store)
    result = graph.invoke({"messages": [("human", "Hi")]}, {"configurable": {"thread_id": "t-1"}})
    print(result["messages"][-1].content)

```

On the first run against an empty database this prints This thread now has 1 message(s). Each later run on thread t-1 shows two more messages because the thread is saved in Postgres.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A support platform could run an internal tool on SQLite and its customer-facing app on Postgres. Both would share the same graph and node code and differ only in how the checkpointer and store are built.

---

## 6. Code Implementation

A graph with a SQLite checkpointer that keeps the conversation after the script ends. This code needs an OPENAI_API_KEY and the langgraph-checkpoint-sqlite package.

```python
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.sqlite import SqliteSaver

model = ChatOpenAI(model="gpt-4o-mini")

def call_model(state: MessagesState) -> dict:
    response = model.invoke(state["messages"])
    return {"messages": [response]}

builder = StateGraph(MessagesState)
builder.add_node("call_model", call_model)
builder.add_edge(START, "call_model")
builder.add_edge("call_model", END)

with SqliteSaver.from_conn_string("conversations.db") as checkpointer:
    graph = builder.compile(checkpointer=checkpointer)
    config = {"configurable": {"thread_id": "durable-thread-1"}}
    result = graph.invoke({"messages": [("human", "Remember that my order number is ORD-5521")]}, config)
    print(result["messages"][-1].content)

```

The script prints a reply such as Got it. Your order number is ORD-5521. The file conversations.db keeps the full thread after the process exits. Run the script again with a question about the order number and the model will still know it.

---

## 7. Libraries & Ecosystem

- SqliteSaver and SqliteStore from the langgraph-checkpoint-sqlite package. Import them from langgraph.checkpoint.sqlite and langgraph.store.sqlite.
- PostgresSaver and PostgresStore from the langgraph-checkpoint-postgres package. Import them from langgraph.checkpoint.postgres and langgraph.store.postgres.
- AsyncSqliteSaver and AsyncPostgresSaver for async graphs.
- Other community backends such as Redis and MongoDB which Module 22 Persistence covers.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Conversations and preferences survive restarts and deploys.
- The code change is small because the interface is the same.
- Several servers can share memory when it lives in Postgres.

### 8.2 Limitations

- Adds a database to provision and monitor and back up.
- SQLite is a single file and is not suited to many servers writing at once.
- Checkpoints pile up over time so old threads need a cleanup or retention plan.

### 8.3 Alternatives to consider

For what a checkpointer saves and when see Memory Checkpointing the next topic and Module 11 Checkpointing which covers SQLite and Postgres and Redis checkpointers in depth.

---

## 9. Best Practices

- Never ship InMemorySaver or InMemoryStore to production.
- Call setup() on Postgres checkpointers and stores before first use.
- Use SQLite for one server and Postgres once you need scale or several servers.
- Test that memory survives a real process restart before going live.

---

## 10. Real Company Usage

Production LangGraph agents use a durable checkpointer and store. The LangGraph docs describe the in-memory versions as meant for development and testing.

Many teams start with SQLite for a prototype and move to Postgres when traffic or the number of servers grows.

Conversation memory is treated like any other important production data with backups and monitoring and a retention policy.

---

## 11. Hands-on Project

Here is a full test of persistent memory with a real model. A SQLite checkpointer keeps the thread and a SQLite store keeps the user's language preference in the same file. The second with block is a fresh start. This code needs an OPENAI_API_KEY and the langgraph-checkpoint-sqlite package.

```python
import os
from dataclasses import dataclass
from langchain_core.messages import SystemMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.sqlite import SqliteSaver
from langgraph.store.sqlite import SqliteStore
from langgraph.runtime import Runtime

DB = "agent_memory.db"
model = ChatOpenAI(model="gpt-4o-mini")

@dataclass
class UserContext:
    user_id: str

def call_model(state: MessagesState, runtime: Runtime[UserContext]) -> dict:
    namespace = ("users", runtime.context.user_id, "preferences")
    last = state["messages"][-1].content
    if last.lower().startswith("reply in "):
        runtime.store.put(namespace, "language", {"value": last[9:].strip(". ")})
    saved = runtime.store.get(namespace, "language")
    rule = f"Always reply in {saved.value['value']}." if saved else "Reply in English."
    response = model.invoke([SystemMessage(content=rule)] + state["messages"])
    return {"messages": [response]}

def build_graph(checkpointer, store):
    builder = StateGraph(MessagesState, context_schema=UserContext)
    builder.add_node("call_model", call_model)
    builder.add_edge(START, "call_model")
    builder.add_edge("call_model", END)
    return builder.compile(checkpointer=checkpointer, store=store)

if os.path.exists(DB):
    os.remove(DB)
user = UserContext(user_id="user-asha")

with SqliteSaver.from_conn_string(DB) as saver, SqliteStore.from_conn_string(DB) as store:
    store.setup()
    graph = build_graph(saver, store)
    graph.invoke({"messages": [("human", "My city is Pune")]}, {"configurable": {"thread_id": "chat-1"}}, context=user)
    graph.invoke({"messages": [("human", "Reply in Hindi")]}, {"configurable": {"thread_id": "chat-1"}}, context=user)

with SqliteSaver.from_conn_string(DB) as saver, SqliteStore.from_conn_string(DB) as store:
    graph = build_graph(saver, store)
    same_thread = graph.invoke({"messages": [("human", "Which city did I mention?")]}, {"configurable": {"thread_id": "chat-1"}}, context=user)
    new_thread = graph.invoke({"messages": [("human", "Say hello")]}, {"configurable": {"thread_id": "chat-2"}}, context=user)
    print("chat-1 after restart:", same_thread["messages"][-1].content)
    print("chat-2 new thread:", new_thread["messages"][-1].content)

```

```text
chat-1 after restart: आपने पुणे शहर का ज़िक्र किया था।
chat-2 new thread: नमस्ते! आज मैं आपकी क्या मदद कर सकता हूँ?
```

This is a typical run and the wording will vary. After the restart chat-1 still knew the city because the thread came back from the checkpointer. chat-2 is a brand new thread so it has no messages from chat-1 but it still replied in Hindi because that preference came from the store. Both kinds of memory survived the restart.

---

## 12. Production Tips & Debugging

- Test persistence across a separate process or connection not only inside one running script.
- Back up and monitor the database like any other critical production data.
- Move from SQLite to Postgres before you run several app servers.

> **Common mistake**
> 
> Leaving InMemorySaver or InMemoryStore in a production deploy because local tests passed. A single long-running local process hides the problem until the first restart. Another common slip is forgetting setup() on a new Postgres database so the first call fails because the tables do not exist.

---

## 13. Summary

Persistent memory swaps the in-memory checkpointer and store for database-backed ones so conversation and preference memory survive restarts.

- The interface stays the same. Use SQLite for simple deployments and Postgres for production.
- Test that memory survives a real restart before going live.
- The next topic Memory Checkpointing looks closely at exactly what gets saved and when.

