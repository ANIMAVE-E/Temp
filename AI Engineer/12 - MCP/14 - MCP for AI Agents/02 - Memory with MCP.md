# Memory with MCP

*AI Engineer › MCP › MCP for AI Agents* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/memory-with-mcp

The previous lesson covered tool calling with MCP where an agent discovers tools on a server and calls them. This lesson uses the same mechanism for something every useful assistant needs: memory. You will build a memory MCP server that stores facts about a user in SQLite and lets the agent recall them in a later session.

![An agent storing a fact through a memory tool into a memory server](../images/memory-with-mcp/1785832446275-562665145.png)

*This is exactly what memory with MCP does: it gives an agent a durable place to store and later retrieve information rather than losing everything once a conversation ends.*

---

## 1. Introduction

### 1.1 What is it?

Memory with MCP means putting an agent's long-term memory behind an MCP server. The server exposes tools such as remember recall and forget and often a resource that returns everything stored about one user. The model decides when to call these tools. The server decides how the facts are stored and who may read them.

The model itself does not remember anything between API calls. Each request is stateless and the only memory it has is the text inside its context window. Memory with MCP is therefore an engineering pattern around the model and not a feature inside it.

### 1.2 Why does it exist?

A context window is limited and it is thrown away when the conversation ends. If a user told the assistant on Monday that they are vegetarian and live in Pune the assistant has no way to know that on Friday unless the fact was written somewhere durable. Putting that store behind MCP means any MCP host can use the same memory: a desktop chat app an IDE agent or your own Python agent.

### 1.3 Why should you learn it?

Personalised assistants coding agents that follow project conventions and support bots that remember past tickets all need memory beyond one chat. As an AI engineer you will be asked to design what gets stored and how it is scoped per user and how stale facts are updated. Getting these wrong leads to agents that leak one user's data to another or act on outdated information.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A good family doctor in Indore keeps a file for every patient. Each visit she writes down allergies and ongoing medicines. At the next visit she opens the file before talking to you. She does not read every file in the clinic and she never shows your file to another patient. A memory MCP server is that patient file for an agent: written selectively and read at the start of a new session and always scoped to one person.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery support assistant asks the same customer for their dietary preference and preferred language in every chat. Customers get annoyed and the average chat gets longer. With a memory server the assistant saves `diet = vegetarian` and `language = Hindi` once and recalls them at the start of every later chat. The business also needs a forget tool because users can ask for their data to be deleted.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The Context Management module covered context persistence and session state inside one MCP session. Context sharing in the Advanced MCP Concepts module moved state between servers in the same task. Memory goes one step further: it survives after the session closes and is read back days or weeks later by a completely new session.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Memory tool | An MCP tool such as remember or recall that the model calls to write or read a stored fact |
| Memory resource | An MCP resource such as memory://priya that the host reads to load a user's facts into the prompt |
| Short-term memory | The messages in the current conversation which live in the context window and vanish when it ends |
| Long-term memory | Facts stored outside the model in a database so they survive across sessions |
| Memory scope | The owner of a fact such as one user or one project which decides who may read it |
| Stale fact | A stored fact that was true once but is no longer true such as an old city after a move |

### 3.2 Fundamental principles

A stateless agent starts every session from zero. An agent with a memory server starts each session by loading what it already knows about the user. Three principles keep that memory useful.

- Write selectively. Store stable facts and explicit preferences. Do not store every message.
- Overwrite instead of append when a fact changes. A key such as city should hold one current value.
- Scope every fact to an owner. A recall for one user must never return another user's facts.

![A stateless agent forgetting every session compared with an agent with memory recalling past sessions](../images/memory-with-mcp/1785832449499-445825802.png)

*This comparison is exactly why memory matters: it is the difference between an agent that repeats itself and one that genuinely builds on past interactions.*

### 3.3 Important components

- The memory server: an MCP server that owns the storage and exposes memory tools and resources.
- The storage backend: SQLite or Postgres for key value facts and a vector store when facts must be found by meaning.
- The host or agent loop: decides when to load memory into the prompt and passes tool calls from the model to the server.
- The write policy: the rule in the system prompt or in code that says which facts are worth remembering.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The host connects to the memory server and lists its tools and resources.
> - At the start of a session the host reads the user's memory resource or the model calls recall and the facts go into the context.
> - During the chat the user says something worth keeping. The model calls remember with a key and a value.
> - The server writes the fact to the database together with the user id and a timestamp.
> - Days later a new session repeats step 2 and the agent already knows the fact.

### 4.2 Internal processing

Every memory call is an ordinary MCP tools/call request. The model produces a tool call such as remember with arguments user_id key and value. The host sends it to the server over stdio or Streamable HTTP. The server validates the arguments against the tool's input schema and runs the function and returns a result that the host adds back into the conversation.

![An agent learning something worth remembering storing it via a memory tool and a later session retrieving the same fact](../images/memory-with-mcp/1785832451221-485544278.png)

*This flow is exactly the standard memory pattern letting information persist beyond the boundaries of a single conversation.*

### 4.3 Data flow

Short-term memory is just the message list that the host sends with each model call. Long-term memory lives in the server's database. The bridge between them is a recall at the start of a session and a remember whenever a durable fact appears.

![Short-term memory scoped to one conversation compared with long-term memory persisting across sessions](../images/memory-with-mcp/1785832452942-422435210.png)

*This distinction matters because different facts deserve different scopes a temporary detail does not need to persist forever but a genuine preference usually should.*

Not every fact deserves long-term storage. A table like this one is a useful write policy to put in the system prompt.

| What the user said | Store it? | Why |
|---|---|---|
| I am vegetarian | Yes as diet | Stable preference that changes future answers |
| I moved from Pune to Bengaluru | Yes overwrite city | The old value is now stale |
| Show me today's offers | No | A one time request with no future value |
| My OTP is 482913 | Never | A secret that must not be persisted |

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The agent talks to an MCP client inside the host. The client is connected to a memory server and usually to other servers as well. The memory server owns a database table keyed by user id and fact key.

![An agent calling a memory MCP server that stores and retrieves facts by key letting the agent recall them on demand](../images/memory-with-mcp/1785832454489-357352173.png)

*This end-to-end view is exactly how memory with MCP fits within the broader MCP for AI agents architecture covered throughout this module.*

### 5.2 Component interaction

- Tool calling with MCP from the previous lesson is the transport for every memory read and write.
- Resources from the MCP Resources module give the host a way to load all of a user's facts without asking the model to call a tool.
- Context persistence and memory management in the Context Management module covered state inside a session. This lesson extends that state across sessions.
- The next lesson covers RAG with MCP where the retrieval server searches documents instead of personal facts. Large memory stores often use the same vector search.

### 5.3 Scalability considerations

A few dozen facts per user fit easily in a key value table and can be loaded whole into the prompt. Once a user has hundreds of facts or long notes you cannot send them all. At that point store an embedding next to each fact and let recall return only the top few matches for the current question. Index the table on user id so recall stays fast as the number of users grows.

### 5.4 Where it fits in production

In production the memory server is usually a remote Streamable HTTP server shared by many hosts. Authentication tells the server which user is calling. The user id should come from that authenticated identity and not from an argument the model fills in. Otherwise a prompt injection could make the model ask for another user's memory.

---

## 6. Examples

### 6.1 Beginner example

The smallest memory server has two tools. The client below opens two separate connections to show that a fact saved in the first session is still there in the second. The dictionary only lives as long as the Python process so this is not durable yet. The code uses the MCP Python SDK 2.x where the server class is MCPServer and an in process Client can connect to it directly for testing.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("memory")
facts: dict[str, str] = {}


@mcp.tool()
def remember(key: str, value: str) -> str:
    """Save one fact the user wants the assistant to keep."""
    facts[key] = value
    return f"saved {key}"


@mcp.tool()
def recall(key: str) -> str:
    """Return a saved fact or say that nothing is stored."""
    return facts.get(key, "nothing stored")


async def main():
    async with Client(mcp) as client:
        await client.call_tool("remember", {"key": "diet", "value": "vegetarian"})
    async with Client(mcp) as client:
        result = await client.call_tool("recall", {"key": "diet"})
        print("second session:", result.content[0].text)
        result = await client.call_tool("recall", {"key": "budget"})
        print("unknown key:", result.content[0].text)


asyncio.run(main())
```

```text
second session: vegetarian
unknown key: nothing stored
```

### 6.2 Intermediate example

Real memory needs three more things: a durable database and a user scope and a way to update a fact. Section 7 adds all three. It also exposes a resource template memory://{user_id} so a host can read a user's whole profile in one request and put it in the system prompt. Tools are chosen by the model while resources are read by the application. Many hosts load the profile resource at session start and keep remember and forget as tools for the model.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The official MCP reference servers include a Knowledge Graph Memory server. It stores entities such as a person or a project and relations between them and observations attached to each entity. Tools such as create_entities add_observations search_nodes and delete_entities let a host like Claude Desktop build up a picture of the user over many chats. It writes everything to a local file so you can open it and see exactly what the agent remembers.

---

## 7. Code Implementation

### 7.1 Complete implementation

This server stores facts in SQLite with the user id and an updated_at timestamp. The demo writes facts on Monday in one session and reads them back on Friday in a new session. It also updates a stale city and forgets a fact and checks that Arjun cannot see Priya's data.

```python
import asyncio
import json
import sqlite3
import time

from mcp import Client
from mcp.server.mcpserver import MCPServer

DB_PATH = "agent_memory.db"
mcp = MCPServer("memory")


def connect() -> sqlite3.Connection:
    conn = sqlite3.connect(DB_PATH)
    conn.execute(
        "CREATE TABLE IF NOT EXISTS memories ("
        "user_id TEXT NOT NULL, key TEXT NOT NULL, value TEXT NOT NULL, "
        "updated_at REAL NOT NULL, PRIMARY KEY (user_id, key))"
    )
    return conn


@mcp.tool()
def remember(user_id: str, key: str, value: str) -> str:
    """Store a durable fact about the user. Saving the same key again overwrites the old value."""
    with connect() as conn:
        conn.execute(
            "INSERT INTO memories VALUES (?, ?, ?, ?) "
            "ON CONFLICT(user_id, key) DO UPDATE SET "
            "value = excluded.value, updated_at = excluded.updated_at",
            (user_id, key, value, time.time()),
        )
    return f"saved {key}"


@mcp.tool()
def recall(user_id: str, query: str = "") -> dict[str, str]:
    """Return the user's stored facts whose key or value contains the query text."""
    pattern = f"%{query}%"
    with connect() as conn:
        rows = conn.execute(
            "SELECT key, value FROM memories WHERE user_id = ? "
            "AND (key LIKE ? OR value LIKE ?) ORDER BY key",
            (user_id, pattern, pattern),
        ).fetchall()
    return dict(rows)


@mcp.tool()
def forget(user_id: str, key: str) -> str:
    """Delete one stored fact when the user asks the assistant to forget it."""
    with connect() as conn:
        count = conn.execute(
            "DELETE FROM memories WHERE user_id = ? AND key = ?", (user_id, key)
        ).rowcount
    return f"deleted {count} fact(s)"


@mcp.resource("memory://{user_id}")
def memory_profile(user_id: str) -> str:
    """All facts for one user as JSON so the host can load them into the prompt."""
    return json.dumps(recall(user_id))


async def text(client: Client, tool: str, args: dict) -> str:
    result = await client.call_tool(tool, args)
    return result.content[0].text


async def facts(client: Client, user_id: str, query: str = "") -> dict:
    result = await client.call_tool("recall", {"user_id": user_id, "query": query})
    return result.structured_content


async def main():
    async with Client(mcp) as monday:
        await text(monday, "remember", {"user_id": "priya", "key": "city", "value": "Pune"})
        await text(monday, "remember", {"user_id": "priya", "key": "language", "value": "Python"})
        await text(monday, "remember", {"user_id": "arjun", "key": "city", "value": "Chennai"})

    async with Client(mcp) as friday:
        print("priya city:", await facts(friday, "priya", "city"))
        await text(friday, "remember", {"user_id": "priya", "key": "city", "value": "Bengaluru"})
        print("after move:", await facts(friday, "priya", "city"))
        print(await text(friday, "forget", {"user_id": "priya", "key": "language"}))
        profile = await friday.read_resource("memory://priya")
        print("profile resource:", profile.contents[0].text)
        print("arjun sees:", await facts(friday, "arjun"))


if __name__ == "__main__":
    asyncio.run(main())
```

```text
priya city: {'city': 'Pune'}
after move: {'city': 'Bengaluru'}
deleted 1 fact(s)
profile resource: {"city": "Bengaluru"}
arjun sees: {'city': 'Chennai'}
```

### 7.2 Code explanation

- The primary key (user_id, key) means one user has one value per key. The ON CONFLICT clause turns a second remember into an update so a move from Pune to Bengaluru replaces the old city instead of keeping both.
- updated_at records when each fact was last written. Section 12 uses it to prune facts that are too old.
- recall returns a dict so the SDK sends it as structured content. The client reads it from result.structured_content as a Python dict.
- The docstrings become the tool descriptions the model sees. Clear descriptions such as overwrite the old value help the model pick the right tool.
- memory_profile is a resource template. A host reads memory://priya once at session start instead of waiting for the model to call recall.
- Each async with Client block is a separate MCP session. The facts survive between them because they live in agent_memory.db and not in the session.

### 7.3 Best coding practices

- Take the user id from the authenticated connection in production. In this demo it is a tool argument only to keep the code short.
- Use stable snake_case keys such as city and diet so updates overwrite instead of creating near duplicates like City and home_city.
- Always give users a forget path. Data protection laws such as India's DPDP Act 2023 give people the right to have their personal data erased.
- Never store secrets such as passwords or OTPs or card numbers even if the user types them into the chat.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCP Python SDK: MCPServer and Client used in this lesson.
- SQLite or Postgres: simple durable key value facts with transactions.
- Chroma or FAISS or pgvector: embeddings when recall must work by meaning such as finding food preferences for a question about dinner.
- Mem0 and Letta: open source memory layers that extract facts from conversations and decide what to add update or delete.

### 8.2 Frameworks

LangGraph separates short-term memory which is the checkpointed thread state from long-term memory which is a store organised by namespaces such as a tuple of user id and memories. You can back that store with your MCP memory server or use the framework's own store and keep MCP for other tools.

### 8.3 Tools

MCP Inspector lets you call remember and recall by hand and see the exact JSON going over the wire. A plain SQL client on the database answers the most common debugging question: what does the agent actually have stored for this user?

### 8.4 When to use each

| Need | Good choice |
|---|---|
| A few named facts per user | Key value table in SQLite or Postgres |
| Hundreds of free text notes per user | Vector store with a user id filter |
| Relationships between people and projects | Knowledge graph memory such as the MCP reference server |
| Automatic extraction of facts from chats | A memory layer such as Mem0 behind your MCP server |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Users do not repeat themselves and the agent feels consistent across sessions.
- The memory is outside the model so you can inspect edit and delete it like any other data.
- Because it is an MCP server the same memory works across different hosts and models.

### 9.2 Drawbacks

- The model decides when to write so it can miss important facts or store trivial ones.
- Stored text is read back into the prompt which makes memory a target for prompt injection. A malicious web page could trick the agent into saving an instruction that affects every later session.
- Loading memory adds tokens and an extra round trip to every session.

### 9.3 Trade-offs

Loading the full profile at session start is simple and reliable but costs tokens on every chat. Letting the model call recall only when needed saves tokens but sometimes the model does not call it. Many teams load a short profile of the most important facts and let the model recall the rest.

### 9.4 Common mistakes

- Appending a new row for every change so the agent sees both Pune and Bengaluru and picks the wrong one.
- Trusting a user_id that the model supplies which lets one user read another user's memory.
- Saving raw conversation logs as memory which grows without limit and buries the useful facts.

---

## 10. Best Practices

### 10.1 Industry standards

Consumer assistants that have memory show users what is stored and let them delete it or turn memory off. Follow the same rule in your own products. Treat memory as personal data with the same retention and deletion rules as any other user data.

### 10.2 Optimization techniques

Write a clear write policy in the system prompt with examples of what to store. Merge related facts under one key. Run a periodic job that removes facts not updated for a long time or asks the model to consolidate many small notes into a short summary.

### 10.3 Performance recommendations

Index on user id and key. Keep the profile resource small so it fits cheaply in every prompt. Move to vector search only when the number of facts per user makes loading them all too expensive.

---

## 11. Real Company Usage

### 11.1 OpenAI ChatGPT

ChatGPT has a Memory feature that saves details users share and uses them in later chats. Users can view and delete saved memories in settings or switch memory off. It is a good example of the inspect and forget controls described in this lesson.

### 11.2 Anthropic Claude

The Claude API offers a memory tool where the model reads and writes files in a memories directory and your application implements the storage. This keeps the data on your side which is the same design choice as running your own memory MCP server.

### 11.3 Google Gemini

The Gemini app lets users save information about themselves and can use details from past chats when the user allows it. Users can review and remove what has been saved.

### 11.4 Microsoft Copilot

Microsoft added memory to Copilot so it can remember preferences and details users share. Users can see what is remembered and ask Copilot to forget it.

### 11.5 The MCP reference memory server

The modelcontextprotocol servers repository on GitHub includes the Knowledge Graph Memory server described in section 6.3. It is the quickest way to give a desktop MCP host persistent memory and its source is a useful reference for tool design.

### 11.6 Open source memory layers

Projects such as Mem0 and Letta which began as the MemGPT research project focus only on agent memory. They handle fact extraction and deduplication and ranking. Several of them can be run behind an MCP server so any MCP host can use them.

### 11.7 Production architecture

A typical production setup has a remote memory MCP server behind OAuth. The server takes the user id from the access token and stores facts in Postgres with an embedding column. The host loads a short profile at session start and logs every write. A nightly job prunes old facts and processes deletion requests.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the section 7 server into a memory service for a support assistant. It should survive restarts and keep users separate and update stale facts and drop facts that have not been touched for 30 days.

### 12.2 Step-by-step implementation

1. Start from mem_full.py and run it twice. Check that the second run prints the same output because remember overwrites instead of duplicating.
2. Add a third user and confirm with recall that each user sees only their own facts.
3. Add a prune function that deletes rows whose updated_at is older than a cut off and expose it as an admin only job and not as a tool for the model.
4. Open agent_memory.db in a SQL client and check the rows match what the demo printed.

Here is the pruning step tested on an in memory database with three facts of different ages.

```python
import sqlite3
import time

DAY = 24 * 60 * 60


def prune(conn: sqlite3.Connection, max_age_days: int, now: float) -> int:
    cutoff = now - max_age_days * DAY
    return conn.execute("DELETE FROM memories WHERE updated_at < ?", (cutoff,)).rowcount


conn = sqlite3.connect(":memory:")
conn.execute("CREATE TABLE memories (user_id TEXT, key TEXT, value TEXT, updated_at REAL)")
now = time.time()
conn.executemany(
    "INSERT INTO memories VALUES (?, ?, ?, ?)",
    [
        ("priya", "city", "Bengaluru", now - 2 * DAY),
        ("priya", "current_task", "fixing login bug", now - 40 * DAY),
        ("priya", "diet", "vegetarian", now - 10 * DAY),
    ],
)
print("pruned:", prune(conn, max_age_days=30, now=now))
print("left:", [row[0] for row in conn.execute("SELECT key FROM memories ORDER BY key")])
```

```text
pruned: 1
left: ['city', 'diet']
```

### 12.3 Production-ready approach

For production move to Postgres and run the server over Streamable HTTP with authentication. Read the user id from the token. Add an embedding column for semantic recall. Log every write with the session id. Add a user facing page that lists stored facts with a delete button.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a stale fact that was never overwritten because the model saved the new value under a different key such as home_city instead of city. The agent then sees two cities. Fix it with a fixed list of allowed keys in the tool description or by normalising keys on the server.

### 13.2 Debugging techniques

When the agent acts on wrong information query the memory table for that user and sort by updated_at. Then check the logs to find which session wrote the bad value. If memory looks right but the agent still ignores it check whether the profile was actually loaded into the prompt.

### 13.3 Monitoring

Track the number of facts per user and the write rate per session. A sudden jump in writes usually means the write policy is too loose. A profile that keeps growing means pruning is not running.

### 13.4 Logging

Log every remember and forget with user id and key and session id and time. Avoid logging the values of sensitive facts in plain text.

### 13.5 Security

Scope every query by the authenticated user id. Treat recalled text as untrusted input because it may contain injected instructions. Reject writes that look like secrets. Encrypt the database at rest because it holds personal data.

### 13.6 Cost optimization

Every recalled fact costs input tokens on every request that includes it. Keep the profile short and prune facts nobody uses. Retrieve only the top matches when memory is large.

---

## 14. Summary

### 14.1 Key takeaways

- Models are stateless. Memory with MCP puts long-term facts in an MCP server outside the model.
- Expose remember recall and forget as tools and a per user profile as a resource.
- Store facts with an owner and a timestamp and overwrite them when they change.

### 14.2 Important points to remember

- Take the user id from authentication and never from a model supplied argument in production.
- Treat stored memory as personal data with a forget path and as untrusted text when it is read back.
- The next lesson covers RAG with MCP where a retrieval server searches documents to ground answers.

### 14.3 Quick revision

A memory MCP server stores durable facts per user so a new session can recall what an earlier one learned. Write selectively and overwrite stale facts and scope by authenticated user and let users delete their data. The next lesson covers RAG with MCP.

