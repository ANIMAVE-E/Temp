# PostgreSQL

*AI Engineer › LangGraph › Persistence* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/postgresql

The SQLite topic kept checkpoints and application data together for a small deployment. PostgreSQL does the same job at production scale. Module 11 used PostgresSaver for checkpoints. Here we add your own business tables to that same PostgreSQL database.

A mature LangGraph application usually keeps user accounts and thread ownership and ticket details next to the LangGraph checkpoint tables. One database means one backup plan and one monitoring setup and one set of credentials to manage.

![One PostgreSQL database holding both LangGraph checkpoints and your application's own business tables](../images/postgresql/1786091693207-492002496.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Imagine a support platform for an Indian bank's credit card team. It runs PostgresSaver exactly as in Module 11. The product team now wants every chat linked to a customer and a priority level. Instead of starting a second database they create an app schema in the same PostgreSQL server. The operations team keeps managing one database with one backup schedule.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Two separate production databases double the work. You need two backup jobs and two sets of alerts and two connection pools and two upgrade plans. Worse a restore of one database can leave it out of sync with the other.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> PostgreSQL handles many app servers and many concurrent writers which SQLite cannot. Putting checkpoints and business tables in one PostgreSQL database gives you that scale while keeping operations simple.

---

## 2. Core Concepts

### 2.1 One database cleanly separated schemas

PostgresSaver.setup() creates four tables called checkpoints and checkpoint_blobs and checkpoint_writes and checkpoint_migrations. They land in the default schema which is usually public. Put your own tables in a separate schema such as app. Then app.threads can never clash with a LangGraph table name and a quick look at the schema tells you who owns what.

### 2.2 Shared connection pooling

A psycopg_pool ConnectionPool can serve both PostgresSaver and your own queries. PostgresSaver expects connections with autocommit=True and row_factory=dict_row. The LangGraph docs also set prepare_threshold=0 which avoids prepared statement errors behind poolers like PgBouncer. PostgresSaver.from_conn_string sets these for you. When you build the pool yourself you must pass them in kwargs.

### 2.3 Unified backup and monitoring

One database means one pg_dump schedule or one managed backup policy on Amazon RDS or Cloud SQL or Azure Database for PostgreSQL. A point in time restore brings back checkpoints and business data from the same moment so they stay consistent.

### 2.4 Foreign keys between your own tables

Foreign keys work between your own tables. For example app.ticket_priority can reference app.threads so a priority row can never exist for an unknown thread. Do not add a foreign key to the LangGraph checkpoints table. Its primary key is thread_id plus checkpoint_ns plus checkpoint_id so thread_id alone is not unique. Your ownership row is also created before the first checkpoint exists. Make app.threads the parent table and let LangGraph's tables stay independent.

| Approach | Operational cost | Consistency |
|---|---|---|
| Two separate databases | Two backups and two pools and two sets of alerts | Restores can leave the two out of sync |
| One database with an app schema | One backup and one pool and one set of alerts | Checkpoints and business data restore together |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow combining checkpoints and application data in PostgreSQL**
> 
> - Provision one PostgreSQL database as in Module 11.
> - Call PostgresSaver setup() once to create or migrate the LangGraph tables.
> - Create an app schema and your own tables inside it. Link them with foreign keys to your own app.threads table.
> - Use one connection pool with autocommit=True and row_factory=dict_row for both the checkpointer and your queries.
> - Check thread ownership in app.threads before every graph call.

![One connection pool serving both checkpointing and application queries](../images/postgresql/1786091695426-817446007.png)

---

## 4. Architecture & System Design

### 4.1 Referential integrity where it fits

The app.threads table is the parent of every business table. Rows in app.ticket_priority or app.feedback reference it with a foreign key and ON DELETE CASCADE. Deleting a thread then cleans up all its business rows in one statement. For the checkpoints of that thread call checkpointer.delete_thread(thread_id) in the same cleanup job.

### 4.2 Migrations for both sides

LangGraph tracks its own schema version in checkpoint_migrations and setup() applies any pending changes. Your app schema needs its own migration tool such as Alembic. Keeping the two in separate schemas means neither tool tries to manage the other's tables.

---

## 5. Examples

### 5.1 A simple example

This example runs PostgresSaver setup and creates an app.threads table in the same database. It then lists every table so you can see both sides. It needs the langgraph-checkpoint-postgres and psycopg packages and a running PostgreSQL server.

```python
import psycopg
from langgraph.checkpoint.postgres import PostgresSaver

DB_URI = "postgresql://postgres:postgres@localhost:5432/agent_db"

with PostgresSaver.from_conn_string(DB_URI) as checkpointer:
    checkpointer.setup()

with psycopg.connect(DB_URI) as conn:
    conn.execute("CREATE SCHEMA IF NOT EXISTS app")
    conn.execute("""
        CREATE TABLE IF NOT EXISTS app.threads (
            thread_id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            created_at TIMESTAMPTZ DEFAULT now()
        )
    """)
    conn.commit()

    rows = conn.execute("""
        SELECT table_schema, table_name FROM information_schema.tables
        WHERE table_schema IN ('public', 'app')
        ORDER BY table_schema, table_name
    """).fetchall()
    for schema, table in rows:
        print(f"{schema}.{table}")
```

Output:

```text
app.threads
public.checkpoint_blobs
public.checkpoint_migrations
public.checkpoint_writes
public.checkpoints
```

### 5.2 A slightly bigger example

Here one ConnectionPool serves both the checkpointer and the application queries. Note the three connection settings in kwargs. Without autocommit=True and dict_row PostgresSaver will not work on pooled connections.

```python
from typing import TypedDict
from psycopg.rows import dict_row
from psycopg_pool import ConnectionPool
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.postgres import PostgresSaver

DB_URI = "postgresql://postgres:postgres@localhost:5432/agent_db"

pool = ConnectionPool(
    conninfo=DB_URI,
    max_size=10,
    kwargs={"autocommit": True, "prepare_threshold": 0, "row_factory": dict_row},
    open=True,
)

checkpointer = PostgresSaver(pool)
checkpointer.setup()

class State(TypedDict):
    count: int

def bump(state: State) -> dict:
    return {"count": state["count"] + 1}

builder = StateGraph(State)
builder.add_node("bump", bump)
builder.add_edge(START, "bump")
builder.add_edge("bump", END)
graph = builder.compile(checkpointer=checkpointer)

with pool.connection() as conn:
    conn.execute("CREATE SCHEMA IF NOT EXISTS app")
    conn.execute(
        "CREATE TABLE IF NOT EXISTS app.threads (thread_id TEXT PRIMARY KEY, user_id TEXT NOT NULL)"
    )
    conn.execute(
        "INSERT INTO app.threads VALUES (%s, %s) ON CONFLICT DO NOTHING", ("pool-demo-1", "user-7")
    )

result = graph.invoke({"count": 0}, {"configurable": {"thread_id": "pool-demo-1"}})
print("Graph result:", result)

with pool.connection() as conn:
    owner = conn.execute(
        "SELECT user_id FROM app.threads WHERE thread_id = %s", ("pool-demo-1",)
    ).fetchone()
    saved = conn.execute(
        "SELECT count(*) AS n FROM checkpoints WHERE thread_id = %s", ("pool-demo-1",)
    ).fetchone()
    print("Owner:", owner["user_id"])
    print("Checkpoints saved for this thread:", saved["n"])

pool.close()
```

Output on a fresh database:

```text
Graph result: {'count': 1}
Owner: user-7
Checkpoints saved for this thread: 3
```

Three checkpoints are saved for one short run. One holds the input and one is taken before the bump node and one after it. Running the script again adds more checkpoints to the same thread.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A support platform with thousands of daily chats runs on a managed PostgreSQL instance. The public schema holds the LangGraph checkpoint tables. The app schema holds threads and customers and agent assignments and ticket priority. Six app servers share the database through a connection pool. A nightly job deletes threads older than 90 days from app.threads and calls delete_thread for each one so checkpoints do not grow forever.

---

## 6. Code Implementation

The smallest version of the idea. Run PostgresSaver setup and then create and query your own ownership table in the same database.

```python
from langgraph.checkpoint.postgres import PostgresSaver
import psycopg

DB_URI = "postgresql://user:password@localhost:5432/agent_db"

with PostgresSaver.from_conn_string(DB_URI) as checkpointer:
    checkpointer.setup()

with psycopg.connect(DB_URI) as conn:
    conn.execute("""
        CREATE TABLE IF NOT EXISTS thread_ownership (
            thread_id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            created_at TIMESTAMP DEFAULT now()
        )
    """)
    conn.execute(
        "INSERT INTO thread_ownership (thread_id, user_id) VALUES (%s, %s) ON CONFLICT DO NOTHING",
        ("prod-thread-1", "user-501"),
    )
    conn.commit()

    row = conn.execute(
        "SELECT user_id FROM thread_ownership WHERE thread_id = %s", ("prod-thread-1",)
    ).fetchone()
    print("Verified owner:", row[0])
```

Output:

```text
Verified owner: user-501
```

ON CONFLICT DO NOTHING makes the insert safe to run again. Use %s placeholders for values. psycopg sends them separately from the SQL so user input cannot change the query.

---

## 7. Libraries & Ecosystem

- langgraph-checkpoint-postgres which provides PostgresSaver and AsyncPostgresSaver from Module 11.
- psycopg version 3 as the PostgreSQL driver. PostgresSaver is built on it.
- psycopg_pool for ConnectionPool and AsyncConnectionPool shared by the checkpointer and your code.
- SQLAlchemy and Alembic for models and migrations of your own app schema.
- Managed services such as Amazon RDS and Cloud SQL and Azure Database for PostgreSQL and Supabase and Neon.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Handles many app servers and concurrent writers unlike SQLite.
- One backup and one monitoring setup for checkpoints and business data.
- Foreign keys and transactions keep your business tables consistent.
- Mature managed hosting is available on every major cloud.

### 8.2 Limitations

- You must run or pay for a database server.
- Checkpoint tables grow with every step so you need a cleanup job.
- Very heavy checkpoint traffic can compete with business queries. At that point some teams move checkpoints to a separate database.

### 8.3 Alternatives to consider

If you care most about very fast reads and writes and can accept less relational structure look at Redis which is the next topic in this module.

---

## 9. Best Practices

- Keep LangGraph tables in public and your own tables in an app schema.
- Call setup() at deploy time and not on every request.
- Use a connection pool with autocommit=True and row_factory=dict_row and prepare_threshold=0.
- Link business tables to your own app.threads table and never to the checkpoints table.
- Delete old threads with delete_thread as part of a retention job.

---

## 10. Real Company Usage

PostgresSaver is the checkpointer LangChain recommends for production self hosted LangGraph apps. LangGraph Platform itself stores its threads and checkpoints in PostgreSQL.

Teams that already run PostgreSQL for their main product usually add the LangGraph tables to existing infrastructure instead of adopting a new database. Their existing backup and monitoring and access control then cover the agent too.

Managed PostgreSQL on AWS and Google Cloud and Azure is common in Indian startups and enterprises. That makes this pattern easy to adopt.

---

## 11. Hands-on Project

This project builds an app schema with a threads table and a ticket_priority table linked by a foreign key. It shows the database rejecting a priority for an unknown thread. Then a handle_request function checks ownership with one JOIN and runs the graph only for the real owner.

```python
from typing import TypedDict, Annotated
import psycopg
from psycopg import errors
from langchain_core.messages import HumanMessage
from langgraph.graph import StateGraph, START, END
from langgraph.graph.message import add_messages
from langgraph.checkpoint.postgres import PostgresSaver

DB_URI = "postgresql://postgres:postgres@localhost:5432/agent_db"

class State(TypedDict):
    messages: Annotated[list, add_messages]

def echo_node(state: State) -> dict:
    return {"messages": [("ai", f"Handling: {state['messages'][-1].content}")]}

builder = StateGraph(State)
builder.add_node("echo_node", echo_node)
builder.add_edge(START, "echo_node")
builder.add_edge("echo_node", END)

with psycopg.connect(DB_URI) as conn:
    conn.execute("CREATE SCHEMA IF NOT EXISTS app")
    conn.execute("""
        CREATE TABLE IF NOT EXISTS app.threads (
            thread_id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            created_at TIMESTAMPTZ DEFAULT now()
        )
    """)
    conn.execute("""
        CREATE TABLE IF NOT EXISTS app.ticket_priority (
            thread_id TEXT PRIMARY KEY REFERENCES app.threads (thread_id) ON DELETE CASCADE,
            priority TEXT NOT NULL CHECK (priority IN ('low', 'normal', 'urgent'))
        )
    """)
    conn.execute(
        "INSERT INTO app.threads (thread_id, user_id) VALUES (%s, %s) ON CONFLICT DO NOTHING",
        ("support-conv-901", "user-501"),
    )
    conn.execute(
        "INSERT INTO app.ticket_priority VALUES (%s, %s) ON CONFLICT DO NOTHING",
        ("support-conv-901", "urgent"),
    )
    conn.commit()

    try:
        conn.execute("INSERT INTO app.ticket_priority VALUES (%s, %s)", ("no-such-thread", "low"))
        conn.commit()
    except errors.ForeignKeyViolation:
        conn.rollback()
        print("Rejected: priority for a thread that does not exist")

def handle_request(user_id: str, thread_id: str, text: str, graph) -> str:
    with psycopg.connect(DB_URI) as conn:
        row = conn.execute(
            """SELECT t.user_id, p.priority FROM app.threads t
               LEFT JOIN app.ticket_priority p ON p.thread_id = t.thread_id
               WHERE t.thread_id = %s""",
            (thread_id,),
        ).fetchone()
    if row is None or row[0] != user_id:
        return f"Blocked: {user_id} cannot use {thread_id}"
    config = {"configurable": {"thread_id": thread_id}}
    result = graph.invoke({"messages": [HumanMessage(content=text)]}, config=config)
    return f"[{row[1]}] {result['messages'][-1].content}"

with PostgresSaver.from_conn_string(DB_URI) as checkpointer:
    checkpointer.setup()
    graph = builder.compile(checkpointer=checkpointer)
    print(handle_request("user-501", "support-conv-901", "I need help urgently", graph))
    print(handle_request("user-999", "support-conv-901", "Let me in", graph))
```

Output on a fresh database:

```text
Rejected: priority for a thread that does not exist
[urgent] Handling: I need help urgently
Blocked: user-999 cannot use support-conv-901
```

The foreign key did its job before any graph ran. The real owner got a reply tagged with the ticket priority while the other user was blocked. The checkpoint for support-conv-901 and its business rows now live in the same database and are backed up together.

---

## 12. Production Tips & Debugging

- If you see errors about tuple indices or missing keys from PostgresSaver your pool is missing row_factory=dict_row.
- If checkpoints seem to vanish check autocommit=True. Without it writes sit in an open transaction.
- prepared statement already exists errors behind PgBouncer go away with prepare_threshold=0.
- Watch pool usage in metrics. A long graph run holds a connection only while it reads or writes a checkpoint but your own slow queries can starve it.
- Back up and restore the whole database as one unit.

> **Common mistake**
> 
> Adding a foreign key from your business table to checkpoints.thread_id. PostgreSQL will refuse it because thread_id is not unique in that table. Even if it worked it would break because your ownership row is written before the first checkpoint exists. Reference your own app.threads table instead.

---

## 13. Summary

One PostgreSQL database can hold LangGraph checkpoints and your own business data. It scales to many app servers and keeps operations simple.

- PostgresSaver owns its four tables in public. Your tables live in an app schema.
- Share one pool with autocommit=True and dict_row and prepare_threshold=0.
- Use foreign keys between your own tables and never to the checkpoints table.
- The next topic Redis covers a different storage approach that puts raw speed first.

