# Context Persistence

*AI Engineer › MCP › Context Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/context-persistence

The previous lesson covered context propagation within an active session. This lesson covers context persistence examining how context can survive beyond that single session including a server restart or the user returning later.

![A session ending context written to durable storage and becoming available when the session resumes](../images/context-persistence/1785827930822-108482939.png)

*Context persistence is exactly this: saving context durably so it survives beyond the lifetime of one single active session.*

---

## 1. Introduction

### 1.1 What is it?

Context persistence is saving context to durable storage so it survives a process restart or a deployment and is still there when the user comes back tomorrow. Durable storage means something that lives outside the process memory such as a file or a database.

In an MCP system two parts may persist context. The host usually saves the conversation history because it owns the conversation. A server may save its own data such as notes or a cart or a draft. Both must key that data by something stable such as a user id and a conversation id that the application controls.

### 1.2 Why does it exist?

Process memory disappears when a server restarts or a container is replaced or a laptop goes to sleep. Real conversations often span days. Without persistence every restart wipes out what the user already explained.

### 1.3 Why should you learn it?

A common beginner mistake is to key saved data by the MCP transport's connection or session id. That id belongs to one connection. A reconnect gets a new one. Stdio has none. The 2026-07-28 revision of the MCP specification removed the protocol level session entirely so each request stands alone. Learning to persist by your own stable ids makes your design work across all of these cases.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor's office keeps patient records on file rather than starting from scratch at every single visit. Context persistence gives an AI application this same kind of durable memory across separate sessions.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A user returning to a coding assistant the next day should not need to re-explain everything discussed yesterday and persistence is exactly what avoids this frustrating repetition.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> In-memory context covered back in state management in Module 3 is lost the moment a server restarts making persistence essential for anything expected to outlive one single process lifetime.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Persistence | Storing context durably so it survives beyond a single process or session |
| Durable storage | A storage layer like a file or database that survives a process restart |
| Session resumption | Loading persisted context to continue a previous conversation |
| Stable key | An id your application controls such as user id plus conversation id used to find saved context |
| Retention policy | A rule for how long saved context is kept before it is deleted |

### 3.2 Fundamental principles

Without persistence in-memory context gets entirely lost the moment a session ends or a server restarts.

![In-memory only context being entirely lost when a session ends or a server restarts](../images/context-persistence/1785827932662-943890700.png)

*This total loss is exactly the risk persistence is designed to prevent ensuring valuable context survives beyond one single active process lifetime.*

### 3.3 Important components

- Durable storage covered in this lesson as the underlying mechanism making persistence possible.
- Session resumption covered here as loading persisted context to continue a prior conversation.
- The trade-off between in-memory and persisted context covered here as first introduced back in Module 3.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Each new message or important fact is written to durable storage as soon as it happens under a stable key.
> - If the process restarts the saved rows remain in the database.
> - When the user returns the application looks up their user id and conversation id and loads the rows.
> - The conversation resumes with its history. A scheduled job deletes rows older than the retention period.

### 4.2 Internal processing

Common persistence storage options include a database the file system and a distributed cache each suited to different scale and durability needs.

![Database file system and distributed cache as persistence storage options](../images/context-persistence/1785827934118-437544299.png)

*These are exactly the storage choices first introduced in state management back in Module 3 now applied specifically to conversational context.*

### 4.3 Data flow

When a user returns later the application loads persisted context letting the session resume with its history genuinely intact.

![A user returning later the application loading persisted context and the session resuming with history intact](../images/context-persistence/1785827935618-549937970.png)

*This resumption flow is exactly what makes a persisted conversation feel continuous rather than starting over from nothing.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A host's context manager writes to durable storage ensuring context survives both server restarts and gaps between separate sessions.

![A host context manager writing to durable storage with context surviving restarts and gaps](../images/context-persistence/1785827937181-721979650.png)

*This end-to-end view is exactly how persistence fits within the broader architecture protecting valuable context from being lost unnecessarily.*

### 5.2 Component interaction

- The next lesson covers context compression shrinking context without losing its essential meaning.
- This connects directly to state management covered in Module 3 that introduced durable storage trade-offs at a more general level.
- It also connects to long-running sessions covered later in this module that relies heavily on persistence to work well.

### 5.3 Scalability considerations

With many users the storage layer must handle many small writes at once. Append one row per message instead of rewriting a whole conversation file. Index the table by user id and conversation id so loading history stays fast. Load only the recent part of very long chats and leave the rest for search or summaries.

### 5.4 Where it fits in production

Any production application expecting users to return to an ongoing conversation over time relies on deliberate context persistence.

---

## 6. Examples

### 6.1 Beginner example

The simplest durable store is a JSON file. This version writes to a temporary file first and then swaps it in with os.replace. A crash halfway through a write cannot leave a half written file.

```python
import json
import os
import tempfile
from pathlib import Path

STORE = Path(tempfile.gettempdir()) / "chat_sessions_demo.json"


def save_context(session_id: str, messages: list[dict]) -> None:
    sessions = json.loads(STORE.read_text()) if STORE.exists() else {}
    sessions[session_id] = messages
    tmp = STORE.with_suffix(".tmp")
    tmp.write_text(json.dumps(sessions, ensure_ascii=False))
    os.replace(tmp, STORE)


def load_context(session_id: str) -> list[dict]:
    if not STORE.exists():
        return []
    return json.loads(STORE.read_text()).get(session_id, [])


STORE.unlink(missing_ok=True)
save_context("priya-trip", [{"role": "user", "content": "Plan a 3 day Goa trip under 20000 rupees"}])
print("after restart:", load_context("priya-trip"))
print("unknown session:", load_context("someone-else"))
```

```text
after restart: [{'role': 'user', 'content': 'Plan a 3 day Goa trip under 20000 rupees'}]
unknown session: []
```

This is fine for a demo or a single user tool. Two processes writing the same file at once would still overwrite each other.

### 6.2 Intermediate example

A database fixes that. Here SQLite from the Python standard library stores one row per message keyed by user and conversation. The connection is closed and opened again to act like a restart. A cleanup function applies a 90 day retention policy.

```python
import sqlite3
import tempfile
import time
from pathlib import Path

DB = Path(tempfile.gettempdir()) / "chat_history_demo.db"
DB.unlink(missing_ok=True)


def connect() -> sqlite3.Connection:
    conn = sqlite3.connect(DB)
    conn.execute(
        "CREATE TABLE IF NOT EXISTS messages ("
        " user_id TEXT, conversation_id TEXT, role TEXT, content TEXT, created_at REAL)"
    )
    return conn


def append(conn, user_id, conversation_id, role, content, created_at=None):
    conn.execute(
        "INSERT INTO messages VALUES (?, ?, ?, ?, ?)",
        (user_id, conversation_id, role, content, created_at or time.time()),
    )
    conn.commit()


def history(conn, user_id, conversation_id):
    rows = conn.execute(
        "SELECT role, content FROM messages WHERE user_id = ? AND conversation_id = ? ORDER BY created_at",
        (user_id, conversation_id),
    )
    return [{"role": r, "content": c} for r, c in rows]


def delete_older_than(conn, days):
    cutoff = time.time() - days * 86400
    deleted = conn.execute("DELETE FROM messages WHERE created_at < ?", (cutoff,)).rowcount
    conn.commit()
    return deleted


conn = connect()
append(conn, "u1", "c-goa", "user", "Plan a Goa trip", created_at=time.time() - 100 * 86400)
append(conn, "u1", "c-tax", "user", "Explain the new tax regime")
append(conn, "u1", "c-tax", "assistant", "Sure. Which income range?")
append(conn, "u2", "c-tax", "user", "This belongs to another user")
conn.close()

conn = connect()
print("u1 c-tax:", history(conn, "u1", "c-tax"))
print("deleted old rows:", delete_older_than(conn, days=90))
print("u1 c-goa:", history(conn, "u1", "c-goa"))
```

```text
u1 c-tax: [{'role': 'user', 'content': 'Explain the new tax regime'}, {'role': 'assistant', 'content': 'Sure. Which income range?'}]
deleted old rows: 1
u1 c-goa: []
```

The user u2 also has a conversation called c-tax but u1 never sees it because every query filters by both keys. In production the same schema works on PostgreSQL.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production customer support assistant persists conversation history to a database letting a customer return days later and continue the exact same support conversation without repeating earlier details.

---

## 7. Code Implementation

### 7.1 Complete implementation

Now the same idea inside an MCP server. The notes server saves notes in SQLite under a conversation id that the caller passes. The file builds the server twice to act like a restart and reads the notes back.

```python
import asyncio
import sqlite3
import tempfile
from pathlib import Path

from mcp import Client
from mcp.server.mcpserver import MCPServer

DB = Path(tempfile.gettempdir()) / "notes_server_demo.db"
DB.unlink(missing_ok=True)


def run(sql: str, params: tuple = ()) -> list[tuple]:
    conn = sqlite3.connect(DB)
    try:
        rows = conn.execute(sql, params).fetchall()
        conn.commit()
        return rows
    finally:
        conn.close()


def build_server() -> MCPServer:
    run("CREATE TABLE IF NOT EXISTS notes (conversation_id TEXT, note TEXT)")
    mcp = MCPServer("notes")

    @mcp.tool()
    def remember(conversation_id: str, note: str) -> str:
        """Save a note for a conversation so it survives restarts"""
        run("INSERT INTO notes VALUES (?, ?)", (conversation_id, note))
        return "saved"

    @mcp.tool()
    def recall(conversation_id: str) -> str:
        """Return every note saved for a conversation"""
        rows = run("SELECT note FROM notes WHERE conversation_id = ?", (conversation_id,))
        return "; ".join(r[0] for r in rows) or "nothing saved"

    return mcp


async def main() -> None:
    async with Client(build_server()) as client:
        await client.call_tool("remember", {"conversation_id": "trip-42", "note": "budget 20000 rupees"})
        await client.call_tool("remember", {"conversation_id": "trip-42", "note": "vegetarian food only"})
        print("first run:", (await client.call_tool("recall", {"conversation_id": "trip-42"})).content[0].text)

    async with Client(build_server()) as client:
        print("after restart:", (await client.call_tool("recall", {"conversation_id": "trip-42"})).content[0].text)
        print("other chat:", (await client.call_tool("recall", {"conversation_id": "trip-99"})).content[0].text)


asyncio.run(main())
```

```text
first run: budget 20000 rupees; vegetarian food only
after restart: budget 20000 rupees; vegetarian food only
other chat: nothing saved
```

### 7.2 Code explanation

- run() opens a fresh SQLite connection for each query. MCPServer runs plain def tools in worker threads and a SQLite connection cannot be shared across threads by default.
- The conversation id is a normal tool argument. It is a stable key chosen by the application so it works after a reconnect or a restart.
- build_server() is called twice. The second server starts with empty memory but finds the notes in the database.
- MCPServer and the in memory Client come from version 2 of the MCP Python SDK.

### 7.3 Best coding practices

- Use a real database in production. Files are only for prototypes and single user tools.
- Write each message or fact as soon as it happens instead of only at the end of a session.
- Key saved context by your own user id and conversation id. Never by a transport connection id.
- Set a retention period and delete old rows on a schedule.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Standard database drivers commonly used for persisting conversation context durably.
- Agent frameworks like LangGraph providing built-in checkpointing for persisting and resuming session state.

### 8.2 Frameworks

LangGraph persists graph state through checkpointers. Each thread_id gets its own saved history. The example below uses InMemorySaver which is lost on restart. Swap it for SqliteSaver from langgraph-checkpoint-sqlite or PostgresSaver from langgraph-checkpoint-postgres to make the same code durable.

```python
from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import END, START, MessagesState, StateGraph


def reply(state: MessagesState):
    return {"messages": [("assistant", f"messages so far: {len(state['messages'])}")]}


builder = StateGraph(MessagesState)
builder.add_node("reply", reply)
builder.add_edge(START, "reply")
builder.add_edge("reply", END)
graph = builder.compile(checkpointer=InMemorySaver())

config = {"configurable": {"thread_id": "priya-1"}}
graph.invoke({"messages": [("user", "Hi")]}, config)
result = graph.invoke({"messages": [("user", "Still there?")]}, config)
print(result["messages"][-1].content)
print(graph.invoke({"messages": [("user", "New chat")]}, {"configurable": {"thread_id": "amit-1"}})["messages"][-1].content)
```

```text
messages so far: 3
messages so far: 1
```

### 8.3 Tools

Database dashboards show table size and row counts over time. Watch them to confirm that the retention job is actually deleting old conversations.

### 8.4 When to use each

Use a genuine database for production persistence reserving simple file-based storage for prototyping or testing only.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Persistence lets a conversation feel continuous across separate sessions and server restarts.
- Durable storage protects valuable context from being lost unexpectedly.

### 9.2 Drawbacks

- Persisting context adds latency and infrastructure complexity compared to purely in-memory state.
- Persisted context needs a cleanup or expiration policy to avoid unbounded growth over time.

### 9.3 Trade-offs

Persistence trades some added latency and complexity for a conversation that genuinely survives beyond one single session.

### 9.4 Common mistakes

- Relying only on in-memory state for a conversation expected to span multiple sessions over time.
- Persisting context indefinitely with no cleanup policy leading to unbounded storage growth.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice persists any conversation expected to span more than one session using a genuine database rather than in-memory-only storage.

### 10.2 Optimization techniques

Persist context incrementally throughout a session rather than only at the very end minimizing potential data loss.

### 10.3 Performance recommendations

Balance persistence frequency against overhead avoiding writing to durable storage after every single small change.

---

## 11. Real Company Usage

### 11.1 OpenAI

The OpenAI Conversations API stores the items of a conversation on the platform so an app can continue the same conversation later by its id.

### 11.2 Anthropic

Claude Code saves session transcripts on the developer's machine. The --continue and --resume options load a previous session so work can pick up where it stopped.

### 11.3 Google

Google's Agent Development Kit has session services. The in memory one is for testing while the database and Vertex AI backed ones keep sessions after a restart.

### 11.4 Amazon

Amazon Bedrock AgentCore Memory gives agents a managed store for short term conversation events and longer term extracted memories.

### 11.5 Microsoft

The Bot Framework SDK stores conversation state and user state through pluggable storage such as Azure Blob Storage or Azure Cosmos DB so bots keep context between turns and restarts.

### 11.6 LangChain

LangGraph checkpointers save graph state per thread in SQLite or PostgreSQL. That lets an agent resume a thread after the process restarts.

### 11.7 Production architecture

A typical production system writes each message to a database keyed by user and conversation. It loads recent history on resume. It runs a scheduled job to delete conversations past their retention period.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple conversational application that persists context and successfully resumes across separate program runs.

### 12.2 Step-by-step implementation

1. Create a SQLite table with user id and conversation id and role and content and a timestamp.
2. Write a chat loop that appends every user and assistant message as it happens.
3. Stop the program and start it again.
4. Load the history for the same user and conversation and print it.
5. Add a cleanup function that deletes rows older than a set number of days and test it with an old timestamp.

### 12.3 Production-ready approach

A production-ready approach uses a genuine scalable database for persistence and defines a clear cleanup policy for old inactive sessions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is context stored only in memory silently lost the next time the server restarts for a routine deployment.

### 13.2 Debugging techniques

When a resumed conversation seems to have lost history check whether persistence was actually writing to durable storage correctly.

### 13.3 Monitoring

Track persisted context storage size over time watching for unexpected unbounded growth that could indicate a missing cleanup policy.

### 13.4 Logging

Log every persistence write and load operation making continuity issues across sessions much easier to trace.

### 13.5 Security

Persisted chats often contain personal data. Restrict who can read the table. Encrypt it at rest. Always filter by user id so one user can never load another user's conversation. Indian teams should also check what the Digital Personal Data Protection Act requires for retention and deletion.

### 13.6 Cost optimization

Define a clear cleanup or expiration policy for old inactive persisted sessions avoiding unnecessary long-term storage cost.

---

## 14. Summary

### 14.1 Key takeaways

- Context persistence saves context to durable storage so it survives restarts and gaps between visits.
- The host usually persists conversation history and servers persist their own data.
- Key saved context by stable application ids such as user id and conversation id.
- Session resumption loads persisted context so a conversation continues with its history intact.

### 14.2 Important points to remember

- Use a genuine scalable database in production not simple in-memory or local file storage.
- Define a cleanup policy for old inactive persisted sessions to avoid unbounded growth.
- The next lesson covers context compression shrinking context without losing its essential meaning.

### 14.3 Quick revision

Context persistence stores context durably letting a conversation survive server restarts and resume meaningfully across separate sessions over time. The next lesson covers context compression shrinking context without losing its essential meaning.

