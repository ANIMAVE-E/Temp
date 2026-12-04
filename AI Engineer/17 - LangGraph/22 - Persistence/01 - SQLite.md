# SQLite

*AI Engineer › LangGraph › Persistence* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/sqlite

Module 11 used SqliteSaver to checkpoint graph state. This module looks at persistence more broadly. We start with SQLite again but this time for everything else a real application must store. That means thread_id to user mappings and business records and application settings. LangGraph does not manage any of these for you.

A real LangGraph application is rarely just the graph. It needs its own tables for data that the checkpointer never touches. SQLite is often the simplest place to start because it is already familiar from Module 11 and ships with Python.

![A SQLite file beyond just checkpoints storing business data an application genuinely needs](../images/sqlite/1786091635718-676218827.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> Picture a three person team in Indore building a support bot for a small online shop. They already used SqliteSaver for checkpointing as in Module 11. Then they hit the problem from the Thread IDs topic. Any customer who guessed another thread_id could read someone else's chat. They needed a record of which thread belonged to which customer. Instead of setting up a separate database server they added one small table to the SQLite file they already had.

### 1.2 The business problem

> 💡 **The business problem**
> 
> LangGraph checkpoints store graph state and nothing else. They do not know who your users are or which conversations belong to them or what plan each customer is on. That business data still needs a home and it needs proper queries such as list all chats of this user.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> SQLite gives you a real SQL database in a single file with no server to run. For a single server app it can hold both the LangGraph checkpoints and your own tables. That keeps backups and deployment simple until traffic forces a move to PostgreSQL.

---

## 2. Core Concepts

### 2.1 Beyond checkpointing an application's own tables

SqliteSaver creates and owns two tables called checkpoints and writes. You should never edit those by hand. Everything else is yours. Typical tables are thread_ownership and users and settings and feedback. You create them with normal SQL and query them like any other database.

### 2.2 Reusing the same lightweight database

A small deployment can keep its own tables in the same SQLite file that SqliteSaver uses. One file means one thing to back up and one thing to copy when you move servers. You can also keep two files side by side if you want a clean split. Both choices are fine at small scale.

### 2.3 Standard Python sqlite3 access

Python's built-in sqlite3 module is all you need for your own tables. Always pass values as ? placeholders instead of building SQL strings with f-strings. A thread_id comes from the client and must be treated as untrusted input. Placeholders stop SQL injection.

### 2.4 Concurrency and threads

SQLite allows many readers but only one writer at a time. Two settings matter when a graph runs inside a web server. First pass check_same_thread=False when one connection is shared across threads. By default sqlite3 refuses to use a connection from another thread. Second turn on WAL mode with PRAGMA journal_mode=WAL so readers do not block the writer. For async graphs use AsyncSqliteSaver from langgraph.checkpoint.sqlite.aio which runs on aiosqlite.

### 2.5 Scaling limits still apply

The caution from the Module 11 SQLite Checkpointer topic applies here too. A SQLite file lives on one machine. Two app servers cannot safely share it over a network drive. Once you need more than one server you move both the checkpoints and the business tables to PostgreSQL.

| Data | Who manages it | Where it was covered |
|---|---|---|
| Graph checkpoints (checkpoints and writes tables) | SqliteSaver | Module 11 SQLite Checkpointer |
| Thread ownership and users and settings | Your application code | This topic |
| Moving both to a server database | You | Next topic PostgreSQL |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow using SQLite for application data**
> 
> - List the data your app needs that is not graph state. Thread ownership is almost always on that list.
> - Create those tables with sqlite3 or an ORM such as SQLAlchemy. Add an index on the columns you filter by such as user_id.
> - Before every graph call look up the thread_id and confirm it belongs to the logged in user.
> - Only then call graph.invoke with that thread_id in the config.
> - Move to PostgreSQL which is the next topic once one server and one writer are no longer enough.

![Module 11's SqliteSaver handling graph state and checkpoints versus this topic's application business data in the same lightweight database](../images/sqlite/1786091637994-292375751.png)

---

## 4. Architecture & System Design

### 4.1 One database two kinds of data

Think of the SQLite file as two zones. The checkpointer zone holds the checkpoints and writes tables and only SqliteSaver reads or writes them. The application zone holds your tables and only your code touches them. The thread_id is the link between the two zones. Your table says who owns a thread and the checkpointer stores what happened inside it.

### 4.2 Where the ownership check sits

The ownership check belongs in your request handler before the graph runs. Do not put it inside a graph node. By the time a node runs LangGraph has already loaded the thread's checkpoint so the state of another user is already in memory. Checking first means a wrong user never gets close to that data.

---

## 5. Examples

### 5.1 A simple example

This example stores a few threads with titles and lists the threads of one user. This is the query behind a My conversations sidebar. It uses an in-memory database so it leaves no file behind.

```python
import sqlite3

conn = sqlite3.connect(":memory:")
conn.execute("""
    CREATE TABLE thread_ownership (
        thread_id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        title TEXT,
        created_at TEXT DEFAULT (datetime('now'))
    )
""")
conn.execute("CREATE INDEX idx_owner ON thread_ownership (user_id)")
conn.executemany(
    "INSERT INTO thread_ownership (thread_id, user_id, title) VALUES (?, ?, ?)",
    [
        ("t-101", "user-42", "Refund for order 5531"),
        ("t-102", "user-42", "Change delivery address"),
        ("t-201", "user-99", "Coupon not applied"),
    ],
)
conn.commit()

rows = conn.execute(
    "SELECT thread_id, title FROM thread_ownership WHERE user_id = ? ORDER BY thread_id",
    ("user-42",),
).fetchall()
for thread_id, title in rows:
    print(thread_id, "->", title)
```

Output:

```text
t-101 -> Refund for order 5531
t-102 -> Change delivery address
```

### 5.2 A slightly bigger example

Here one SQLite file holds both kinds of data. We open a connection with check_same_thread=False and WAL mode and hand the same connection to SqliteSaver. After one graph run the file contains our thread_ownership table next to the checkpoints and writes tables that SqliteSaver created. It needs the langgraph-checkpoint-sqlite package.

```python
import sqlite3
from typing import TypedDict
from langgraph.graph import StateGraph, START, END
from langgraph.checkpoint.sqlite import SqliteSaver

conn = sqlite3.connect("shop_bot.db", check_same_thread=False)
conn.execute("PRAGMA journal_mode=WAL")
conn.execute("""
    CREATE TABLE IF NOT EXISTS thread_ownership (
        thread_id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL
    )
""")
conn.execute("INSERT OR IGNORE INTO thread_ownership VALUES (?, ?)", ("order-help-1", "user-42"))
conn.commit()

class State(TypedDict):
    count: int

def bump(state: State) -> dict:
    return {"count": state["count"] + 1}

builder = StateGraph(State)
builder.add_node("bump", bump)
builder.add_edge(START, "bump")
builder.add_edge("bump", END)

checkpointer = SqliteSaver(conn)
graph = builder.compile(checkpointer=checkpointer)
graph.invoke({"count": 0}, {"configurable": {"thread_id": "order-help-1"}})

tables = conn.execute(
    "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name"
).fetchall()
print("Tables in shop_bot.db:", [t[0] for t in tables])
```

Output:

```text
Tables in shop_bot.db: ['checkpoints', 'thread_ownership', 'writes']
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> An internal HR helpdesk bot used by about 200 employees is a good fit for this design. It runs on one small VM. One SQLite file holds the checkpoints plus a users table and a thread_ownership table. A nightly job copies the file to backup storage using the sqlite3 backup API. There is no database server to patch or pay for. The plan says that once the bot is opened to all branches with two app servers the data moves to PostgreSQL.

---

## 6. Code Implementation

A simple SQLite table for thread ownership plus a can_access function. You call this function before invoking the graph.

```python
import sqlite3

conn = sqlite3.connect("app_data.db")
conn.execute("""
    CREATE TABLE IF NOT EXISTS thread_ownership (
        thread_id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        created_at TEXT
    )
""")
conn.execute(
    "INSERT OR IGNORE INTO thread_ownership (thread_id, user_id, created_at) VALUES (?, ?, datetime('now'))",
    ("thread-abc-123", "user-42"),
)
conn.commit()

def can_access(thread_id: str, requesting_user_id: str) -> bool:
    row = conn.execute(
        "SELECT user_id FROM thread_ownership WHERE thread_id = ?", (thread_id,)
    ).fetchone()
    return row is not None and row[0] == requesting_user_id

print("Owner can access:", can_access("thread-abc-123", "user-42"))
print("Another user cannot:", can_access("thread-abc-123", "user-99"))
```

Output:

```text
Owner can access: True
Another user cannot: False
```

INSERT OR IGNORE makes the script safe to run again because the second insert of the same thread_id is skipped instead of raising an error.

---

## 7. Libraries & Ecosystem

- Python's built-in sqlite3 module for your own application tables.
- langgraph-checkpoint-sqlite which provides SqliteSaver and the async AsyncSqliteSaver for graph checkpoints.
- aiosqlite which AsyncSqliteSaver uses under the hood for async graphs.
- SQLAlchemy or SQLModel when your application tables grow and you want models and migrations.
- The sqlite3 command line shell to inspect the file by hand while debugging.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- No database server to install or run or pay for.
- One file holds checkpoints and business data so backups are a single copy.
- Uses technology you already met in the Module 11 checkpointing setup.
- Makes the thread ownership check from the Thread IDs topic easy to enforce with a single indexed query.

### 8.2 Limitations

- Only one writer at a time so heavy write traffic queues up.
- The file lives on one machine and cannot be shared safely by several app servers.
- No built-in user accounts or network access control like a server database has.

### 8.3 Alternatives to consider

When you need several app servers or many concurrent writers move to PostgreSQL which is the next topic. It can hold both the checkpoints through PostgresSaver and your business tables in the same server.

---

## 9. Best Practices

- Use ? placeholders for every value that came from a request.
- Turn on WAL mode and set check_same_thread=False when a web server shares the connection.
- Add an index on user_id in the ownership table so listing a user's threads stays fast.
- Never write to the checkpoints or writes tables yourself. Let SqliteSaver own them.
- Write down the PostgreSQL migration plan before you need it.

---

## 10. Real Company Usage

SQLite is one of the most widely deployed databases in the world. It runs inside every Android and iOS phone and inside browsers. Its own documentation says it works well as the database for low to medium traffic websites. That makes it a sensible choice for internal tools and early stage products.

The usual path is to start on SQLite and move to PostgreSQL when real concurrent traffic or a second server appears. LangGraph supports this path because SqliteSaver and PostgresSaver are used the same way through compile(checkpointer=...).

Whatever the database the thread ownership check stays. It is the database backed version of the security rule from the Module 11 Thread IDs topic.

---

## 11. Hands-on Project

This project combines a SQLite ownership table with SqliteSaver checkpointing. A handle_request function plays the role of your API endpoint. It checks ownership first and only then runs the graph.

```python
import sqlite3
from typing import TypedDict, Annotated
from langchain_core.messages import HumanMessage
from langgraph.graph import StateGraph, START, END
from langgraph.graph.message import add_messages
from langgraph.checkpoint.sqlite import SqliteSaver

app_conn = sqlite3.connect("support_app.db")
app_conn.execute("""
    CREATE TABLE IF NOT EXISTS thread_ownership (
        thread_id TEXT PRIMARY KEY, user_id TEXT NOT NULL
    )
""")
app_conn.execute(
    "INSERT OR IGNORE INTO thread_ownership VALUES (?, ?)", ("support-thread-1", "user-77")
)
app_conn.commit()

class State(TypedDict):
    messages: Annotated[list, add_messages]

def echo_node(state: State) -> dict:
    last = state["messages"][-1].content
    return {"messages": [("ai", f"Received: {last}")]}

builder = StateGraph(State)
builder.add_node("echo_node", echo_node)
builder.add_edge(START, "echo_node")
builder.add_edge("echo_node", END)

def owns_thread(user_id: str, thread_id: str) -> bool:
    row = app_conn.execute(
        "SELECT user_id FROM thread_ownership WHERE thread_id = ?", (thread_id,)
    ).fetchone()
    return row is not None and row[0] == user_id

with SqliteSaver.from_conn_string("checkpoints.db") as checkpointer:
    graph = builder.compile(checkpointer=checkpointer)

    def handle_request(user_id: str, thread_id: str, text: str) -> str:
        if not owns_thread(user_id, thread_id):
            return f"Blocked: {user_id} does not own {thread_id}"
        config = {"configurable": {"thread_id": thread_id}}
        result = graph.invoke({"messages": [HumanMessage(content=text)]}, config=config)
        return f"{result['messages'][-1].content} (messages saved: {len(result['messages'])})"

    print(handle_request("user-77", "support-thread-1", "I need help with my order"))
    print(handle_request("user-77", "support-thread-1", "It is order 5531"))
    print(handle_request("user-99", "support-thread-1", "Show me this chat"))
```

Output on a fresh run:

```text
Received: I need help with my order (messages saved: 2)
Received: It is order 5531 (messages saved: 4)
Blocked: user-99 does not own support-thread-1
```

The second call shows four messages because SqliteSaver loaded the first exchange from checkpoints.db. The third call is blocked before the graph runs so user-99 never sees the chat. If you run the script again the message count keeps growing because the checkpoint file persists. Delete the two .db files to start fresh.

---

## 12. Production Tips & Debugging

- database is locked errors mean two writers collided. Turn on WAL mode and keep write transactions short.
- SQLite objects created in a thread can only be used in that same thread errors mean you shared a connection without check_same_thread=False.
- Keep application data and checkpoint data logically separate even when they share one file.
- Use the sqlite3 backup API or copy the file while no write is running. Copying in the middle of a write can give a broken backup.
- Plan the PostgreSQL migration before scaling makes SQLite a real constraint.

> **Common mistake**
> 
> Trusting a thread_id sent by the client without checking it against your ownership table. That is exactly the risk the Module 11 Thread IDs topic warned about. Any user who guesses or copies another thread_id would load that conversation.

---

## 13. Summary

SQLite can hold your application's own data next to LangGraph checkpoints. It is a good fit for a single server app with modest traffic.

- SqliteSaver owns the checkpoints and writes tables. Your code owns everything else.
- Check thread ownership before every graph call.
- Use placeholders and WAL mode and check_same_thread=False in web apps.
- The next topic PostgreSQL covers the production scale option for both checkpoints and application data.

