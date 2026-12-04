# Shared Context

*AI Engineer › MCP › Context Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/shared-context

The previous lesson covered session state private to one session. This lesson covers shared context examining information that needs to be visible across multiple different sessions at once not confined to just one.

![A shared context store with session 1 and session 2 both reading and writing to it](../images/shared-context/1785828109465-590033538.png)

*Shared context is exactly this: a common store that multiple different sessions can read from and write to unlike the private session state covered in the previous lesson.*

---

## 1. Introduction

### 1.1 What is it?

Shared context is information kept in one common place that many sessions or agents can read and sometimes write. Session state from the previous lesson belongs to one session. Shared context belongs to a group such as a team or a project or all users of an app.

In MCP a clean way to provide shared context is a server that many hosts connect to. The server keeps the shared data in its own store and exposes it as resources that clients read and as tools that clients call to add or change it. Each host still decides what to pass to its own model.

### 1.2 Why does it exist?

Some facts are not about one conversation. A refund policy or a team's coding rules or the findings of a research team apply to everyone working on that thing. Copying them into every session wastes effort and goes out of date. One shared copy stays consistent.

### 1.3 Why should you learn it?

Multi user products and multi agent systems both depend on shared context. You need to decide what is shared and with whom and how updates reach everyone. Getting the scope wrong either leaves agents blind to each other or leaks one team's data to another.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A shared team whiteboard is visible to everyone in the room unlike a personal notebook only one person can see. Shared context works the same way giving multiple sessions access to the same common information.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team of AI agents working on related tasks needs some way to see what other agents have already discovered rather than each one working from a completely private isolated context.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without shared context coordinating multiple sessions or agents around common information would require constantly re-communicating it through other less direct means.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Shared context | Information stored in a common location accessible across multiple sessions |
| Private session state | Information confined to just one specific session |
| Namespace | A label such as a team or project name that groups shared data and limits who sees it |
| Concurrent access | Multiple sessions reading and writing the same shared context at once |
| Provenance | A record of who wrote a piece of shared data and when |

### 3.2 Fundamental principles

Session state is private to one session while shared context is visible across multiple sessions a fundamental distinction in how each gets used.

![Session state as private to one session compared with shared context as visible across sessions](../images/shared-context/1785828111335-431520579.png)

*This contrast is exactly what separates the private session state covered in the previous lesson from the shared context this lesson covers.*

### 3.3 Important components

- The shared store. A database or cache or an MCP server that owns the data.
- Namespaces. Every entry belongs to a scope such as a project so readers only see what is meant for them.
- Provenance. Each write records its author so agents and humans can judge how far to trust it.
- Concurrent access. Two writers at once can clash. The next lesson covers how to keep data consistent.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A team or system identifies information that genuinely needs to be visible across multiple sessions.
> - This information gets stored in a shared common location rather than any single session's private state.
> - Any session needing this information reads from the shared store.
> - Updates to the shared store become visible to every session accessing it subject to synchronization considerations covered in the next lesson.

### 4.2 Internal processing

Common shared context use cases include a team knowledge base multi-user collaboration and cross-agent coordination.

![Team knowledge base multi-user collaboration and cross-agent coordination as shared context use cases](../images/shared-context/1785828112831-417609045.png)

*These are exactly the kinds of scenarios where shared context provides genuine value beyond what private session state alone could offer.*

### 4.3 Data flow

When session 1 and session 2 both write to the same shared record concurrently a conflict can occur without proper coordination.

![Session 1 writing and session 2 writing to the same shared record causing a conflict without coordination](../images/shared-context/1785828114293-10256770.png)

*This risk is exactly why shared context needs careful synchronization the specific subject the next lesson covers in depth.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A shared context store lets session 1 and session 2 both access consistent up to date data rather than each maintaining an isolated private copy.

![Session 1 and session 2 both accessing a shared context store seeing consistent up to date data](../images/shared-context/1785828115946-400815136.png)

*This end-to-end view is exactly how shared context fits within a system supporting multiple concurrent sessions or collaborating agents.*

### 5.2 Component interaction

- The next lesson covers context synchronization examining how to keep this shared data consistent under concurrent access.
- This builds on session state from the previous lesson which is private to one session.
- Module 13 covers context sharing between MCP servers and Module 14 covers multi agent collaboration where shared context is central.

### 5.3 Scalability considerations

A shared context store needs to handle concurrent access efficiently as the number of sessions or agents accessing it grows.

### 5.4 Where it fits in production

Production systems with multiple users or multiple cooperating agents commonly rely on shared context for coordination.

---

## 6. Examples

### 6.1 Beginner example

Two support chats each have their own private order but read the same shared policy. One change to the shared policy reaches both chats at once.

```python
shared = {"refund_window_days": 7, "support_hours": "9 AM to 9 PM IST"}

sessions = {
    "chat-asha": {"order": "#A101"},
    "chat-ravi": {"order": "#B220"},
}

for session_id, private in sessions.items():
    print(f"{session_id}: order {private['order']} | refunds within {shared['refund_window_days']} days")

shared["refund_window_days"] = 10
print("after one update to shared context:")
for session_id, private in sessions.items():
    print(f"{session_id}: order {private['order']} | refunds within {shared['refund_window_days']} days")
```

```text
chat-asha: order #A101 | refunds within 7 days
chat-ravi: order #B220 | refunds within 7 days
after one update to shared context:
chat-asha: order #A101 | refunds within 10 days
chat-ravi: order #B220 | refunds within 10 days
```

### 6.2 Intermediate example

A shared store for agents should group data by namespace and record who wrote each entry. Here the planner agent and the HR agent both write a key called budget but in different namespaces so the booking agent only sees the trip planner's value.

```python
class SharedContextStore:
    def __init__(self) -> None:
        self._data: dict[tuple[str, str], dict] = {}

    def write(self, namespace: str, key: str, value: str, author: str) -> None:
        self._data[(namespace, key)] = {"value": value, "author": author}

    def read(self, namespace: str, key: str) -> dict | None:
        return self._data.get((namespace, key))

    def keys(self, namespace: str) -> list[str]:
        return sorted(k for ns, k in self._data if ns == namespace)


store = SharedContextStore()
store.write("trip-planner", "budget", "25000 rupees", author="planner-agent")
store.write("trip-planner", "dates", "20 to 23 December", author="planner-agent")
store.write("hr-bot", "budget", "confidential", author="hr-agent")

print("booking agent sees keys:", store.keys("trip-planner"))
print("budget for booking:", store.read("trip-planner", "budget"))
print("hr-bot keys:", store.keys("hr-bot"))
```

```text
booking agent sees keys: ['budget', 'dates']
budget for booking: {'value': '25000 rupees', 'author': 'planner-agent'}
hr-bot keys: ['budget']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team of AI agents working together on a research task writes their individual findings to a shared context store letting each agent build on discoveries made by the others rather than duplicating work.

---

## 7. Code Implementation

### 7.1 Complete implementation

Now shared context through MCP. One research board server is opened by two clients that stand for two agents. They add findings through a tool and read a project's board through a resource template.

```python
import asyncio
from collections import defaultdict

from mcp import Client
from mcp.server.mcpserver import MCPServer

board = MCPServer("research-board")
findings: dict[str, list[str]] = defaultdict(list)


@board.tool()
def add_finding(project: str, author: str, text: str) -> str:
    """Add a finding to a project's shared board"""
    findings[project].append(f"{author}: {text}")
    return f"findings on {project}: {len(findings[project])}"


@board.resource("board://{project}")
def read_board(project: str) -> str:
    """All findings shared on a project's board"""
    return "\n".join(findings[project]) or "empty"


async def main() -> None:
    async with Client(board) as searcher, Client(board) as analyst:
        print(await text(searcher.call_tool("add_finding", {"project": "ev-market", "author": "searcher", "text": "Found three reports on EV two wheeler sales"})))
        print(await text(searcher.call_tool("add_finding", {"project": "hiring", "author": "searcher", "text": "Unrelated note"})))
        print(await text(analyst.call_tool("add_finding", {"project": "ev-market", "author": "analyst", "text": "Charging points are the bottleneck"})))
        board_view = await analyst.read_resource("board://ev-market")
        print("--- analyst reads board://ev-market")
        print(board_view.contents[0].text)


async def text(call) -> str:
    result = await call
    return result.content[0].text


asyncio.run(main())
```

```text
findings on ev-market: 1
findings on hiring: 1
findings on ev-market: 2
--- analyst reads board://ev-market
searcher: Found three reports on EV two wheeler sales
analyst: Charging points are the bottleneck
```

### 7.2 Code explanation

- One MCPServer instance holds the findings dictionary. Both clients talk to the same server so both see the same data.
- add_finding is a tool because it changes data. board://{project} is a resource template because it only reads data.
- The project name works as a namespace. The hiring note never shows up on the ev-market board.
- Each finding starts with its author so the analyst can see who found what.
- In production the dictionary would be a database and each client would connect over HTTP with its own credentials.

### 7.3 Best coding practices

- Share only what truly needs to be shared. Keep everything else in private session state.
- Group shared data by namespace and check the caller's access to that namespace.
- Record who wrote each entry and when.
- Plan for concurrent writes from the start. The next lesson shows how.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Redis and PostgreSQL clients are common choices for a shared store that many server processes can reach.
- LangGraph has a Store interface for memory shared across threads. Data is saved under namespaces such as a user id.
- The MCP SDKs let you expose shared data as resources and tools that any connected client can use.

### 8.2 Frameworks

LangGraph shares data across threads through its Store with namespaces. AutoGen group chats give every agent in the group the same message thread. Google's Agent Development Kit scopes session state keys with prefixes so a key can belong to one session or one user or the whole app.

### 8.3 Tools

Database and cache monitoring tools help track how shared context grows and is accessed across sessions.

### 8.4 When to use each

Use shared context when information genuinely needs cross-session visibility and private session state otherwise.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Shared context enables genuine coordination between multiple sessions or agents.
- It avoids the need to re-communicate common information through less direct means.

### 9.2 Drawbacks

- Concurrent access to shared context introduces coordination challenges not present in private session state.
- Overusing shared context for information that does not genuinely need cross-session visibility adds unnecessary complexity.

### 9.3 Trade-offs

Shared context trades some added coordination complexity for genuine cross-session collaboration and consistency.

### 9.4 Common mistakes

- Using shared context for information that is actually only relevant to one session adding unnecessary complexity.
- Ignoring concurrent access risks leading to inconsistent or conflicting shared data.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reserves shared context specifically for information that genuinely needs cross-session or cross-agent visibility.

### 10.2 Optimization techniques

Keep shared context focused and well-organized avoiding an unstructured growing catch-all of loosely related data.

### 10.3 Performance recommendations

Use an efficient concurrent-access-friendly storage backend for shared context accessed by many sessions at once.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Projects let a team keep shared files and instructions in one project. Every chat inside that project can use the same knowledge.

### 11.2 OpenAI

In the OpenAI platform one vector store can be attached to many requests through the file search tool. Many conversations then search the same shared documents.

### 11.3 Google

Google's Agent Development Kit treats state keys that start with app: as shared by all users and sessions of an app. Keys that start with user: are shared across one user's sessions.

### 11.4 Amazon

A knowledge base in Amazon Bedrock can be attached to more than one agent. Each agent then answers from the same shared documents.

### 11.5 Microsoft

AutoGen from Microsoft runs group chats where several agents take turns on one shared message thread. Each agent reads what the others wrote.

### 11.6 LangChain

LangGraph's Store saves long term memory under namespaces. Any thread for the same user or team can read it while thread state stays private.

### 11.7 Production architecture

A typical production system keeps shared context in a database behind a service or an MCP server. It splits the data by namespace and checks access on every read and write. It records who changed what.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a shared context store accessed by two independent sessions confirming updates from one are visible to the other.

### 12.2 Step-by-step implementation

1. Build an MCPServer with an add_finding tool and a board resource template keyed by project.
2. Open two in memory clients to the same server and give each a different author name.
3. Have the first client add findings to two different projects.
4. Have the second client add a finding and then read one project's board.
5. Confirm it sees both authors for that project and nothing from the other project.

### 12.3 Production-ready approach

A production-ready approach uses shared context deliberately only for information genuinely needing cross-session visibility backed by a storage layer that handles concurrent access safely.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a race condition where two sessions writing to shared context concurrently produce an inconsistent or lost update.

### 13.2 Debugging techniques

When shared context seems inconsistent check whether concurrent writes are being properly coordinated covered further in the next lesson.

### 13.3 Monitoring

Track read and write volume on shared context useful for understanding how heavily it is actually being used across sessions.

### 13.4 Logging

Log every write to shared context including which session made it making cross-session issues easier to trace.

### 13.5 Security

Apply access control to shared context ensuring only appropriately authorized sessions can read or write specific shared data.

### 13.6 Cost optimization

Shared context avoids the redundant cost of separately re-computing or re-communicating the same information across multiple sessions.

---

## 14. Summary

### 14.1 Key takeaways

- Shared context is information visible across multiple sessions unlike private session state.
- It enables genuine coordination for multi-user or multi-agent systems.
- Concurrent access to shared context introduces coordination challenges that need careful handling.

### 14.2 Important points to remember

- Use shared context specifically for information that genuinely needs cross-session visibility.
- Plan for concurrent access from the start rather than as an afterthought.
- The next lesson covers context synchronization keeping shared data consistent.

### 14.3 Quick revision

Shared context stores information visible across multiple sessions enabling genuine coordination for multi-user or multi-agent systems but requiring careful handling of concurrent access. The next lesson covers context synchronization keeping shared data consistent.

