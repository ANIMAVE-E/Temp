# State Management in MCP

*AI Engineer › Orchestration Frameworks › Orchestration Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/state-management

The previous lesson covered session management: tracking many connections at once. This lesson narrows in on state management: exactly what data gets tracked during a session, who owns each piece, and how to store it reliably.

![State made up of connection application and conversation state](../images/state-management/1785824636034-859835833.png)

*This diagram shows the three kinds of state tracked across a session.*

---

## 1. Introduction

### 1.1 What is it?

State management is how a system tracks and stores data that builds up over time, such as whether a connection is alive, what a tool has saved for a user, and the conversation history.

### 1.2 Why does it exist?

State management exists because most useful AI interactions are not isolated events. A user adds an item, then asks for a total, then changes an address, and each step depends on what happened before.

### 1.3 Why should you learn it?

Choosing the right state storage approach directly affects whether a system can survive a restart scale across multiple servers and behave predictably.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A shopping cart at an online store remembers what you added even as you browse different pages. State management works similarly letting an MCP session remember relevant data as a conversation or task progresses across multiple requests.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI application that forgets everything between requests would need the user to repeat context constantly a frustrating experience. State management solves this by tracking relevant data across a session's full lifetime.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Choosing where and how to store session state directly determines whether a system can scale recover from restarts and stay correct under real-world conditions.

---

## 3. Core Concepts

### 3.1 Key terminology

| State Type | What It Tracks | Who Owns It |
|---|---|---|
| Connection state | Whether the connection is alive, the agreed protocol version and capabilities | The MCP SDK on both client and server |
| Application state | Data your tools create or change, such as a cart, a draft or an open ticket | The MCP server and the database behind it |
| Conversation state | The chat messages and tool results the model has seen | The host application, not the MCP server |

### 3.2 Fundamental principles

State comes in three main kinds: connection state application state and conversation state each tracking a different aspect of an ongoing session.

Ownership matters more than the labels. An MCP server never receives the chat history. It only sees the arguments of each request it gets. So if a tool needs earlier context, either the model must pass it in as an argument or the server must have stored it itself under a key such as a user id or a cart id. Keeping conversation state in the host and application state in the server is what lets one server serve many different hosts.

![State made up of connection state whether active application state accumulated data and conversation state message history](../images/state-management/1785801734377-104809911.png)

*These three kinds of state are exactly what a well-built system needs to track together to behave correctly across a session's full lifetime.*

### 3.3 Important components

- Connection state covered in this lesson as the most basic kind of tracked state.
- Application state covered here as data specific to what the application is actually doing.
- Conversation state covered here as the accumulated message history.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A session begins and its initial state is empty or minimal.
> - As requests are processed relevant data accumulates into the session's state.
> - Later requests in the same session can read and build on this accumulated state.
> - When the session ends its state is either discarded or persisted depending on the application's needs.

### 4.2 Internal processing

State can be stored in memory in a database or in a distributed cache each option suited to different scale and reliability needs.

![In-memory database and distributed cache as state storage options](../images/state-management/1785801735851-259308138.png)

*These storage choices are exactly what determines how a system behaves under restarts scale and multi-server deployments.*

### 4.3 Data flow

A stateless server has no memory between requests while a stateful server remembers context across requests. MCP has been moving towards stateless servers. The Python SDK can run Streamable HTTP in a stateless mode, and the 2026-07-28 protocol revision makes every request self contained with no protocol level session at all. In a stateless design any state a tool needs lives in a database or comes in through the tool's arguments, for example a cart_id the previous tool call returned.

![A stateless server with no memory between requests compared with a stateful server remembering context across requests](../images/state-management/1785801737361-729228959.png)

*This distinction is exactly what determines how much context an application can rely on being available automatically from one request to the next.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In-memory state gets lost if the server restarts unless it has been explicitly persisted somewhere durable.

![In-memory state being lost when the server restarts unless it was persisted](../images/state-management/1785801738891-980287553.png)

*This risk is exactly why production systems handling important state typically persist it to a database or durable cache rather than relying purely on in-memory storage.*

### 5.2 Component interaction

- The next lesson covers request-response flow examining the dispatcher's behavior in more technical depth closely tied to how state gets read and updated.
- This connects directly to context persistence covered in Module 9 examining state management specifically for conversation context.
- It also connects to long-running sessions covered in Module 9 examining state management challenges over extended session lifetimes.

### 5.3 Scalability considerations

In memory state lives inside one process, so a second server instance cannot see it and a load balancer may send the next request to the wrong instance. A shared database or distributed cache lets any instance read and write the same state, which is what makes horizontal scaling and stateless servers possible.

### 5.4 Where it fits in production

Production systems typically choose durable state storage for anything that must survive a restart or be shared across multiple server instances.

---

## 6. Examples

### 6.1 Beginner example

The smallest useful state store is a dictionary keyed by a session or user id. Each key gets its own counter, so two sessions never mix.

```python
counts = {}


def record_search(session_id: str) -> int:
    counts[session_id] = counts.get(session_id, 0) + 1
    return counts[session_id]


print(record_search("s1"))
print(record_search("s1"))
print(record_search("s2"))
print(counts)
```

```text
1
2
1
{'s1': 2, 's2': 1}
```

### 6.2 Intermediate example

The most common state bug in a shared server is a global variable that is not keyed by user. Here user B's request overwrites user A's data, and then the fixed version keys the state properly.

```python
last_city = None


def set_city_buggy(city: str) -> None:
    global last_city
    last_city = city


def weather_buggy() -> str:
    return f"Weather for {last_city}"


set_city_buggy("Pune")
set_city_buggy("Indore")
print("buggy, user A sees:", weather_buggy())

cities: dict[str, str] = {}


def set_city(user: str, city: str) -> None:
    cities[user] = city


def weather(user: str) -> str:
    return f"Weather for {cities.get(user, 'unknown city')}"


set_city("user-a", "Pune")
set_city("user-b", "Indore")
print("fixed, user A sees:", weather("user-a"))
print("fixed, user B sees:", weather("user-b"))
```

```text
buggy, user A sees: Weather for Indore
fixed, user A sees: Weather for Pune
fixed, user B sees: Weather for Indore
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A grocery ordering assistant keeps each user's cart in a database row keyed by user id. When the team deploys a new version and the MCP server restarts, users carry on with the same cart. The chat history itself stays in the host app, which only passes the cart id to the server's tools.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete MCP server whose tools keep a cart. The same server code runs with two stores. The in memory store loses everything when the server restarts. The SQLite store survives a restart because the data lives in a file. Each call to make_server stands for a fresh server process, and Client(server) connects in process so you can run it without any network.

```python
import asyncio
import os
import sqlite3
import tempfile
from contextlib import closing

from mcp import Client
from mcp.server.mcpserver import MCPServer


class MemoryStore:
    def __init__(self) -> None:
        self.carts: dict[str, list[str]] = {}

    def add(self, cart_id: str, item: str) -> None:
        self.carts.setdefault(cart_id, []).append(item)

    def items(self, cart_id: str) -> list[str]:
        return self.carts.get(cart_id, [])


class SqliteStore:
    def __init__(self, path: str) -> None:
        self.path = path
        with closing(sqlite3.connect(self.path)) as db, db:
            db.execute("CREATE TABLE IF NOT EXISTS cart (cart_id TEXT, item TEXT)")

    def add(self, cart_id: str, item: str) -> None:
        with closing(sqlite3.connect(self.path)) as db, db:
            db.execute("INSERT INTO cart VALUES (?, ?)", (cart_id, item))

    def items(self, cart_id: str) -> list[str]:
        with closing(sqlite3.connect(self.path)) as db:
            rows = db.execute("SELECT item FROM cart WHERE cart_id = ?", (cart_id,))
            return [row[0] for row in rows]


def make_server(store) -> MCPServer:
    server = MCPServer("cart")

    @server.tool()
    def add_item(cart_id: str, item: str) -> list[str]:
        """Add an item to a cart and return the whole cart."""
        store.add(cart_id, item)
        return store.items(cart_id)

    @server.tool()
    def show_cart(cart_id: str) -> list[str]:
        """Return the items in a cart."""
        return store.items(cart_id)

    return server


async def call(server: MCPServer, tool: str, args: dict) -> list[str]:
    async with Client(server) as client:
        result = await client.call_tool(tool, args)
        return result.structured_content["result"]


async def main() -> None:
    memory = MemoryStore()
    await call(make_server(memory), "add_item", {"cart_id": "asha", "item": "rice"})
    await call(make_server(memory), "add_item", {"cart_id": "asha", "item": "dal"})
    print("memory, same process:", await call(make_server(memory), "show_cart", {"cart_id": "asha"}))
    print("memory, after restart:", await call(make_server(MemoryStore()), "show_cart", {"cart_id": "asha"}))

    path = os.path.join(tempfile.mkdtemp(), "carts.db")
    await call(make_server(SqliteStore(path)), "add_item", {"cart_id": "asha", "item": "rice"})
    await call(make_server(SqliteStore(path)), "add_item", {"cart_id": "asha", "item": "dal"})
    print("sqlite, after restart:", await call(make_server(SqliteStore(path)), "show_cart", {"cart_id": "asha"}))
    print("sqlite, other user:", await call(make_server(SqliteStore(path)), "show_cart", {"cart_id": "ravi"}))


asyncio.run(main())
```

```text
memory, same process: ['rice', 'dal']
memory, after restart: []
sqlite, after restart: ['rice', 'dal']
sqlite, other user: []
```

### 7.2 Code explanation

- MemoryStore and SqliteStore have the same add and items methods, so the tools do not care which one they get.
- SqliteStore opens a short lived connection for each operation. MCPServer runs plain def tools in a worker thread and a sqlite3 connection cannot be shared across threads by default.
- Every row is keyed by cart_id, so asha's cart and ravi's cart never mix.
- The in memory cart is empty after a restart while the SQLite cart still holds rice and dal. That difference is the whole argument for persisting important state.

### 7.3 Best coding practices

- Use in-memory state for short-lived non-critical data and persisted state for anything that must survive a restart.
- Keep state updates scoped clearly to the correct session avoiding accidental cross-session data mixing.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Standard database drivers commonly used for persisting session state durably.
- Distributed cache libraries like Redis clients useful for shared state across multiple server instances.

### 8.2 Frameworks

Agent frameworks like LangGraph handle conversation and workflow state with checkpointers. A checkpointer saves the graph state after every step under a thread id, and SQLite or Postgres checkpointers make that state survive restarts.

### 8.3 Tools

Database and cache monitoring tools help track how session state grows and whether it is being cleaned up properly.

### 8.4 When to use each

Use in-memory state for simple short-lived sessions and a database or distributed cache once durability or multi-server scaling matters.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Well-managed state lets a session build meaningfully on earlier requests instead of starting fresh every time.
- Persisted state survives restarts and can be shared across multiple server instances.

### 9.2 Drawbacks

- In-memory state is lost on restart limiting its use for anything critical.
- Persisted state adds latency and infrastructure complexity compared to simple in-memory storage.

### 9.3 Trade-offs

State storage choice trades speed and simplicity in-memory against durability and scalability persisted storage based on what the application actually needs.

### 9.4 Common mistakes

- Storing critical state only in memory losing it unexpectedly on a routine server restart.
- Letting state accumulate indefinitely without any cleanup eventually consuming excessive memory or storage.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice persists any state that must survive a restart or be shared across multiple server instances.

### 10.2 Optimization techniques

Cache frequently accessed state in memory while still persisting it durably balancing speed and reliability.

### 10.3 Performance recommendations

Batch state updates where possible rather than writing to a durable store on every single small change.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini API is stateless per call. The chat helpers in its SDK keep the message history on the client side and send it again with each request.

### 11.2 OpenAI

OpenAI's Responses API can store conversation state on OpenAI's side, so a request can point to an earlier response with previous_response_id instead of resending the whole history.

### 11.3 Meta

Meta has not published how its assistants store session state. The general pattern is the same one this lesson teaches: short lived data in memory and anything important in durable storage.

### 11.4 Netflix

Netflix has not published MCP specific details. Any internal AI tool that must survive routine deployments would persist its important state outside the server process.

### 11.5 Amazon

Amazon Bedrock AgentCore offers a managed memory service for agents that stores short term and long term memory outside the agent process.

### 11.6 Microsoft

Azure OpenAI offers the same Responses API with stored conversation state, so Microsoft customers can choose server side or client side history.

### 11.7 Production architecture

A typical production system uses a mix of in-memory caching for speed and a durable backing store for anything that must survive a restart.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a session that accumulates state across several requests then persist that state so it survives a simulated restart.

### 12.2 Step-by-step implementation

1. Track a piece of application state accumulating across several requests in memory.
2. Add persistence writing that same state to a durable store.
3. Simulate a restart by clearing in-memory state.
4. Confirm the persisted state can be reloaded correctly after the simulated restart.

### 12.3 Production-ready approach

A production-ready approach identifies which state genuinely needs to survive a restart and persists only that keeping the rest efficiently in memory.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is critical state stored only in memory and silently lost at the next routine deployment. Another is a module level variable shared by every client, which leaks one user's data into another user's answers, as shown in example 6.2.

### 13.2 Debugging techniques

When state seems to disappear unexpectedly check whether it was actually persisted or only ever held in memory.

### 13.3 Monitoring

Track state storage size over time watching for unexpected unbounded growth that could indicate missing cleanup.

### 13.4 Logging

Log significant state changes making it easier to trace exactly how a session's data evolved over time.

### 13.5 Security

Ensure persisted state is properly access-controlled since it may contain sensitive conversation or application data.

### 13.6 Cost optimization

Persist only the state that genuinely needs durability avoiding unnecessary database writes for purely ephemeral data.

---

## 14. Summary

### 14.1 Key takeaways

- State management tracks connection application and conversation state across a session's lifetime.
- State can be stored in memory in a database or in a distributed cache each with different trade-offs.
- In-memory state is lost on restart unless explicitly persisted.

### 14.2 Important points to remember

- Choose state storage based on whether durability and multi-server scaling actually matter for that data.
- Clean up accumulated state to avoid unbounded growth over time.
- The next lesson covers request-response flow the dispatcher's behavior in more technical depth.

### 14.3 Quick revision

State management tracks connection application and conversation state across a session's lifetime choosing between in-memory database or distributed cache storage based on durability needs. The next lesson covers request-response flow examining the dispatcher's behavior in much greater technical depth.

