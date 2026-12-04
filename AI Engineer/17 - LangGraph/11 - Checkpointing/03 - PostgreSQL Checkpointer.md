# PostgreSQL Checkpointer

*AI Engineer › LangGraph › Checkpointing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/postgresql-checkpointer

SQLite Checkpointer covered a single-server low-overhead durable option. PostgresSaver is the production-scale step up backed by a real full-featured database server built specifically to handle multiple concurrent server instances safely sharing the exact same checkpoints.

This is the standard choice for a LangGraph agent deployed behind a multi-instance production web service which is exactly where SQLite's single-file single-server nature becomes a real constraint. It is also what LangGraph's own docs recommend for production. Install it with pip install langgraph-checkpoint-postgres "psycopg[binary,pool]".

![PostgresSaver a real database server multiple servers sharing checkpoints safely](../images/postgresql-checkpointer/1786086288420-920855776.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A company's agent initially running on SqliteSaver needed to scale to multiple server instances behind a load balancer to handle growing traffic. SQLite could not safely support this multi-server access pattern. Migrating to PostgresSaver let every server instance share the exact same checkpoint data reliably.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A genuinely production-scale deployment running multiple server instances for reliability and load handling needs every instance to share the same conversation checkpoints something a single SQLite file cannot safely support.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> PostgresSaver provides the reliable concurrent multi-server access that a genuinely production-scale LangGraph deployment needs for its checkpoint storage.

---

## 2. Core Concepts

### 2.1 A real full-featured database server

Unlike SQLite's embedded single-file approach PostgreSQL runs as its own server process designed from the ground up for concurrent multi-client access.

### 2.2 Connection pooling for concurrent access

PostgresSaver.from_conn_string opens a single connection which is fine for scripts and simple workers. A web server handling many requests at once should create a psycopg_pool.ConnectionPool and pass it to PostgresSaver(pool). The pool's connections must be opened with autocommit=True prepare_threshold=0 and row_factory=dict_row because the saver relies on these settings.

### 2.3 Constructing with a connection string

PostgresSaver.from_conn_string takes a standard Postgres connection string pointing to your database server and is used in a with block so the connection is closed at the end. For async graphs use AsyncPostgresSaver from langgraph.checkpoint.postgres.aio with async with.

### 2.4 Setup running migrations once

PostgresSaver needs its setup method called before first use. setup creates the checkpoint tables and runs any pending schema migrations recorded in a checkpoint_migrations table. It is idempotent so calling it again on an up-to-date database does nothing harmful. Many teams still run it from a deploy or migration step so the app user does not need permission to create tables.

| Property | PostgresSaver |
|---|---|
| Install | pip install langgraph-checkpoint-postgres plus psycopg |
| Setup needed | A running Postgres server plus a setup call |
| Connections | One per from_conn_string or a shared ConnectionPool |
| Multi-server support | Built for exactly this use case |
| Async version | AsyncPostgresSaver |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using PostgresSaver**
> 
> - Install langgraph-checkpoint-postgres and import PostgresSaver from langgraph.checkpoint.postgres.
> - Open it with from_conn_string for a script or build it from a ConnectionPool for a server.
> - Call checkpointer.setup to create or migrate the tables.
> - Pass the checkpointer to compile and use the same database from every server instance.

![Many concurrent requests a connection pool handling them](../images/postgresql-checkpointer/1786086290558-82909326.png)

---

## 4. Architecture & System Design

### 4.1 SQLite versus PostgreSQL at scale

SQLite fits one server accessing one file while PostgreSQL fits many servers safely sharing one central database exactly the difference in scale these two checkpointers address.

![SQLite one server and one file versus PostgreSQL many servers sharing one database](../images/postgresql-checkpointer/1786086292255-154818994.png)

---

## 5. Examples

### 5.1 A simple example

A chat graph using PostgresSaver.from_conn_string and calling setup before first use. Section 6 has the full code.

### 5.2 A slightly bigger example

Two simulated server instances sharing one connection pool and one Postgres database. Section 11 has the full code.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A customer-facing support platform deployed across five load-balanced server instances used a shared PostgresSaver-backed database so a customer's conversation stayed consistent no matter which specific server instance happened to handle their next request.

---

## 6. Code Implementation

A graph using PostgresSaver including the required one-time table setup.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.postgres import PostgresSaver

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

DB_URI = "postgresql://user:password@localhost:5432/agent_db"

with PostgresSaver.from_conn_string(DB_URI) as checkpointer:
    checkpointer.setup()
    graph = builder.compile(checkpointer=checkpointer)
    config = {"configurable": {"thread_id": "customer-501"}}
    result = graph.invoke({"messages": [HumanMessage(content="My account number is ACC-9981")]}, config=config)
    print(result["messages"][-1].content)
```

Replace DB_URI with your own server. A quick way to get one locally is docker run -p 5432:5432 -e POSTGRES_PASSWORD=password postgres then create the agent_db database.

---

## 7. Libraries & Ecosystem

- langgraph.checkpoint.postgres.PostgresSaver and AsyncPostgresSaver from the langgraph-checkpoint-postgres package.
- psycopg version 3 the driver PostgresSaver is built on. The older psycopg2 is not supported.
- psycopg_pool.ConnectionPool for sharing connections across concurrent requests.
- A running PostgreSQL server whether self-hosted or a managed service like Amazon RDS or Google Cloud SQL.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Reliable safe concurrent access across any number of server instances.
- Built on mature production-proven database technology used across the entire software industry.
- Scales to genuine production traffic in a way SQLite cannot.

### 8.2 Limitations

- Requires provisioning and maintaining a real database server real operational overhead.
- More setup than MemorySaver or SqliteSaver including the one-time table creation step.

### 8.3 Alternatives to consider

For a deployment specifically prioritizing very fast checkpoint reads and writes over relational database features Redis Checkpointer the next topic in this module is a genuinely different alternative worth considering.

---

## 9. Best Practices

- Run setup from a deploy or migration step or at startup. It is safe to call repeatedly and it also applies new migrations after you upgrade the package.
- Use a managed Postgres service in production where possible reducing operational burden.
- Monitor connection pool usage especially under genuinely high concurrent traffic.

---

## 10. Real Company Usage

PostgresSaver is the standard most common choice for genuinely production-scale LangGraph deployments running multiple server instances behind a load balancer.

Teams commonly use a managed Postgres offering from a cloud provider reducing the operational burden of running and maintaining the database server themselves.

Database performance monitoring connection pool sizing and backup strategy are all treated as standard expected production concerns once PostgresSaver is adopted.

---

## 11. Hands-on Project

Here is a working example that needs no API key. Two separately built graphs stand in for two server instances. Both use one ConnectionPool and one Postgres database. The reply node repeats the first message in the thread so you can see what history each instance loaded.

```python
from typing import TypedDict, Annotated
from langgraph.graph.message import add_messages
from langchain_core.messages import HumanMessage, AIMessage
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.postgres import PostgresSaver
from psycopg_pool import ConnectionPool
from psycopg.rows import dict_row

class State(TypedDict):
    messages: Annotated[list, add_messages]

def reply(state: State) -> dict:
    first = state["messages"][0].content
    return {"messages": [AIMessage(content=f"Your first message was: {first}")]}

def build_graph(checkpointer):
    builder = StateGraph(State)
    builder.add_node("reply", reply)
    builder.add_edge(START, "reply")
    builder.add_edge("reply", END)
    return builder.compile(checkpointer=checkpointer)

DB_URI = "postgresql://user:password@localhost:5432/agent_db"
config = {"configurable": {"thread_id": "shared-session-1"}}
connection_kwargs = {"autocommit": True, "prepare_threshold": 0, "row_factory": dict_row}

with ConnectionPool(conninfo=DB_URI, max_size=10, kwargs=connection_kwargs) as pool:
    PostgresSaver(pool).setup()

    server_one = build_graph(PostgresSaver(pool))
    server_one.invoke({"messages": [HumanMessage(content="I need help with order ORD-772")]}, config=config)

    server_two = build_graph(PostgresSaver(pool))
    result = server_two.invoke({"messages": [HumanMessage(content="What order did I just mention?")]}, config=config)
    print(result["messages"][-1].content)
    print("Messages in the shared thread:", len(server_two.get_state(config).values["messages"]))
```

Run this script against an empty Postgres database and it prints Your first message was: I need help with order ORD-772 then Messages in the shared thread: 4. The second instance was built as a completely separate graph object yet it loaded the first instance's history from Postgres. That is the shared consistent state a multi-server deployment needs.

---

## 12. Production Tips & Debugging

- Call checkpointer.setup after every upgrade of langgraph-checkpoint-postgres so new schema migrations are applied before traffic arrives.
- Use a ConnectionPool with autocommit=True prepare_threshold=0 and row_factory=dict_row and size it for expected concurrent traffic.
- Use a managed Postgres service where possible reducing the operational burden of database maintenance and backups.

> **Common mistake**
> 
> Deploying a multi-server LangGraph application with SqliteSaver instead of PostgresSaver causing each server instance to have its own disconnected view of conversation state so a user's follow-up message routed to a different server instance appears to have no memory of their earlier messages.

---

## 13. Summary

PostgresSaver provides reliable concurrent checkpoint access across multiple server instances the standard choice for genuinely production-scale LangGraph deployments.

- It requires a real Postgres server and a one-time table setup step.
- It scales to production traffic in a way SQLite genuinely cannot.
- The next topic Redis Checkpointer covers a different speed-focused durable alternative.

