# Session State

*AI Engineer › MCP › Context Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/session-state

The previous lesson covered context compression which shrinks what the model reads. This lesson covers session state. That is everything an application tracks about one active session: the connection status and the agreed protocol details and the context gathered so far.

![Session state made up of connection status negotiated capabilities and accumulated context](../images/session-state/1785828019268-616017470.png)

*Session state is exactly this: the full picture of connection status capabilities and context being tracked for one active session.*

---

## 1. Introduction

### 1.1 What is it?

Session state is the complete tracked picture of one active session. On the host side that usually means three things for each connected server. Is the connection up. Which protocol version and capabilities were agreed. What context has been gathered from it so far.

Servers can have session state too such as a shopping cart or a half finished form. That state belongs to the application. It should be keyed by an id the application controls such as a cart id or a user id.

### 1.2 Why does it exist?

Session state gives the application one source of truth. When a tool call fails the host can check whether the server is still connected. When a feature is missing it can check whether the server declared that capability. When the user asks a follow up it knows what context already exists.

### 1.3 Why should you learn it?

How the protocol itself handles sessions has changed. In protocol versions 2024-11-05 to 2025-11-25 the client and server run an initialize handshake that agrees the protocol version and capabilities. Over Streamable HTTP the server may also hand out an Mcp-Session-Id header that the client sends on later requests. The 2026-07-28 revision removed that handshake and the session header. Each request now carries what the server needs to know and clients can learn a server's capabilities through server/discover.

So you should not rely on the protocol to hold your application's state. Track connection details at the host and keep business state under your own ids. This ties together session lifecycle and capabilities from Module 2 and session management from Module 3.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hotel front desk keeps one complete file per guest tracking their room check-in status and any special requests rather than scattering this information across separate disconnected records. Session state gives an application this same unified picture for each active session.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Without a unified session state an application might check connection status in one place capabilities in another and context somewhere else entirely making it hard to reason about a session's overall condition.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A clear unified session state makes it much easier to build reliable features like reconnection covered in Module 5 and context management covered throughout this module.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Session state | The complete tracked picture of one active session |
| Connection status | Whether the connection to a server is connecting or active or closed |
| Protocol version | The MCP specification revision both sides agreed to use such as 2025-11-25 or 2026-07-28 |
| Server capabilities | The features a server declares such as tools or resources or prompts |
| Mcp-Session-Id | An HTTP header used by Streamable HTTP in handshake era protocol versions to tie requests to one session |
| Application state | Business data such as a cart that the server keeps under its own ids |

### 3.2 Fundamental principles

Session state covering connection and capability details is distinct from but closely related to context that is specifically what the AI model actually sees.

![Session state as connection and capability details compared with context as what the AI model actually sees](../images/session-state/1785828021181-92278668.png)

*This distinction is exactly what separates session state the full operational picture from context the specific subset the AI model reasons over.*

### 3.3 Important components

- Connection status covered in this lesson as part of a session's tracked state.
- Negotiated capabilities covered here as another key part of that tracked state.
- Accumulated context covered here as the piece connecting session state to the rest of this module.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The host starts a connection and records the status as connecting.
> - Once the client is ready the host records the agreed protocol version and the server's capabilities.
> - Every result that matters is added to the session's context list.
> - Business data such as a cart is stored by the server under an id the application chooses.
> - When the connection ends the host records it as closed and frees anything tied to it.

### 4.2 Internal processing

This builds directly on the session lifecycle states connect active and closed first introduced back in Module 2.

![Connect active and closed as the session lifecycle states](../images/session-state/1785828023039-21676965.png)

*This lifecycle already covered in Module 2 is exactly one part of the fuller session state picture this lesson now covers in more depth.*

### 4.3 Data flow

A host connected to several servers keeps one state record per server. One record might show an active connection on protocol 2026-07-28 while another shows a server that closed after a crash. The host can then retry or reconnect the failed one without touching the others.

![A session state tracker with session 1 active on v2025 and session 2 closed](../images/session-state/1785828024677-43534291.png)

*This kind of tracking is exactly what a system managing multiple concurrent sessions needs building on the session management concepts first covered in Module 3.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A host's session state manager tracks both the underlying client connections and what ultimately reaches the AI model as context.

![A host session state manager connected to the AI model and to client connections](../images/session-state/1785828026391-331531209.png)

*This end-to-end view is exactly how session state ties together the connection layer and the context layer within one host application.*

### 5.2 Component interaction

- The next lesson covers shared context examining information visible across multiple sessions.
- This connects directly to session lifecycle covered in Module 2 and session management covered in Module 3 both of which this lesson builds on.
- It also connects to capabilities covered in Module 2 since negotiated capabilities are a core part of session state.

### 5.3 Scalability considerations

A system tracking session state for many concurrent sessions needs an efficient data structure to avoid slow lookups as the number of active sessions grows.

### 5.4 Where it fits in production

Every production MCP application maintains session state even if implicitly to reason correctly about its active connections and context.

---

## 6. Examples

### 6.1 Beginner example

A small dataclass is enough to hold the state of one session and to enforce simple rules. Here context cannot be added after the session is closed.

```python
from dataclasses import dataclass, field


@dataclass
class SessionState:
    session_id: str
    status: str = "connecting"
    context: list[str] = field(default_factory=list)

    def mark_active(self) -> None:
        self.status = "active"

    def add_context(self, item: str) -> None:
        if self.status != "active":
            raise RuntimeError(f"cannot add context while {self.status}")
        self.context.append(item)

    def close(self) -> None:
        self.status = "closed"


state = SessionState("chat-7")
state.mark_active()
state.add_context("User asked about order #A107")
state.close()
print(state)
try:
    state.add_context("late message")
except RuntimeError as error:
    print("blocked:", error)
```

```text
SessionState(session_id='chat-7', status='closed', context=['User asked about order #A107'])
blocked: cannot add context while closed
```

### 6.2 Intermediate example

Server side state should be keyed by an application id rather than by the connection. This cart server keeps a separate cart for each cart_id. All calls here share one connection yet the carts stay apart.

```python
import asyncio
from collections import defaultdict

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("cart")
carts: dict[str, list[str]] = defaultdict(list)


@mcp.tool()
def add_item(cart_id: str, item: str) -> str:
    """Add an item to a shopping cart"""
    carts[cart_id].append(item)
    return f"{cart_id}: {', '.join(carts[cart_id])}"


async def main() -> None:
    async with Client(mcp) as client:
        for cart_id, item in [("riya", "atta 5kg"), ("arjun", "milk 1L"), ("riya", "toor dal 1kg")]:
            result = await client.call_tool("add_item", {"cart_id": cart_id, "item": item})
            print(result.content[0].text)


asyncio.run(main())
```

```text
riya: atta 5kg
arjun: milk 1L
riya: atta 5kg, toor dal 1kg
```

A plain dictionary is lost on restart. Combine this with the database approach from context persistence for anything that must last.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production host maintains a session state object per active user tracking connection health negotiated capabilities and accumulated conversation context all in one clear queryable place.

---

## 7. Code Implementation

### 7.1 Complete implementation

This host builds a state record from real connection data. It connects to the same in memory server twice. The default mode uses the 2026-07-28 protocol. The legacy mode forces the older initialize handshake.

```python
import asyncio
from dataclasses import dataclass, field

from mcp import Client
from mcp.server.mcpserver import MCPServer

orders = MCPServer("orders")


@orders.tool()
def order_status(order_id: str) -> str:
    """Return the delivery status of an order"""
    return f"{order_id} is out for delivery"


@dataclass
class ServerSessionState:
    server: str
    status: str = "connecting"
    protocol_version: str | None = None
    capabilities: list[str] = field(default_factory=list)
    context: list[str] = field(default_factory=list)


def capability_names(caps) -> list[str]:
    return [name for name in ("tools", "resources", "prompts", "logging", "completions") if getattr(caps, name)]


async def track(mode: str) -> ServerSessionState:
    state = ServerSessionState(server=f"orders ({mode})")
    async with Client(orders, mode=mode) as client:
        state.status = "active"
        state.protocol_version = client.protocol_version
        state.capabilities = capability_names(client.server_capabilities)
        result = await client.call_tool("order_status", {"order_id": "#A107"})
        state.context.append(result.content[0].text)
    state.status = "closed"
    return state


async def main() -> None:
    for mode in ("auto", "legacy"):
        state = await track(mode)
        print(state.server)
        print("  status:", state.status)
        print("  protocol:", state.protocol_version)
        print("  capabilities:", state.capabilities)
        print("  context:", state.context)


asyncio.run(main())
```

```text
orders (auto)
  status: closed
  protocol: 2026-07-28
  capabilities: ['tools', 'resources', 'prompts']
  context: ['#A107 is out for delivery']
orders (legacy)
  status: closed
  protocol: 2025-11-25
  capabilities: ['tools', 'resources', 'prompts']
  context: ['#A107 is out for delivery']
```

### 7.2 Code explanation

- ServerSessionState holds status and protocol version and capabilities and context for one server connection.
- client.protocol_version and client.server_capabilities come from the MCP Python SDK 2.x Client after it connects.
- mode='legacy' forces the initialize handshake. That is how the SDK talks to servers that only support older protocol versions.
- The status moves from connecting to active to closed and is updated at each step so the record always matches reality.

### 7.3 Best coding practices

- Keep session state in one clearly defined object rather than scattering related fields across the codebase.
- Update session state consistently at every relevant point in the session's lifecycle.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs keep the protocol details of each connection. In the Python SDK 2.x the Client exposes protocol_version and server_info and server_capabilities.
- The OpenAI Agents SDK has session classes such as SQLiteSession that store a conversation's items under a session id.
- LangGraph keeps graph state per thread_id through its checkpointers.

### 8.2 Frameworks

Host frameworks commonly expose a unified session object combining connection capability and context details.

### 8.3 Tools

MCP Inspector shows the server's declared capabilities and lets you connect and disconnect by hand. Use it to see what your host's state record should contain.

### 8.4 When to use each

Maintain a unified session state object for any application managing more than a single trivial connection.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A unified session state gives one clear authoritative source of truth for a session's full condition.
- It simplifies building features like reconnection and context management that depend on this full picture.

### 9.2 Drawbacks

- Tracking session state adds some bookkeeping overhead compared to a stateless design.
- A poorly designed session state object can become an unwieldy catch-all if not organized carefully.

### 9.3 Trade-offs

Maintaining unified session state trades some added complexity for a much clearer more reliable picture of a session's overall condition.

### 9.4 Common mistakes

- Scattering related session information across the codebase instead of one unified state object.
- Failing to update session state consistently at every relevant lifecycle transition.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice maintains one clearly defined session state object per active session combining connection capability and context tracking.

### 10.2 Optimization techniques

Keep session state lookups efficient especially for a system tracking many concurrent sessions.

### 10.3 Performance recommendations

Update session state incrementally as events occur rather than reconstructing it entirely on every single access.

---

## 11. Real Company Usage

### 11.1 Anthropic

MCP Inspector from the MCP project shows a connected server's info and capabilities and lists its tools and resources and prompts. This is the same data a host's session state record holds.

### 11.2 OpenAI

The OpenAI Agents SDK provides session objects that keep conversation history per session id so each run of an agent continues the right conversation.

### 11.3 Google

In Google's Agent Development Kit each Session has an id and a list of events and a state dictionary. Agents read and write that state during a conversation.

### 11.4 Amazon

Amazon Bedrock Agents take a session id with each call plus session attributes that stay attached to that session across turns.

### 11.5 Microsoft

VS Code lists each configured MCP server with its current state and lets you start or stop or restart it. That is connection status tracked per server.

### 11.6 LangChain

LangGraph stores state per thread so you can inspect the current state of any conversation with get_state.

### 11.7 Production architecture

A typical production host keeps one state record per server connection and one per user conversation. Business state such as carts lives in a database keyed by application ids.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a unified session state tracker managing connection status capabilities and context for multiple concurrent sessions.

### 12.2 Step-by-step implementation

1. Write a dataclass with status and protocol version and capabilities and a context list.
2. Connect to two in memory MCP servers and fill one record for each from the Client properties.
3. Call a tool on each and store the results in the matching record.
4. Close one connection and confirm only its record changes to closed.
5. Add an application keyed store such as carts and confirm two cart ids stay separate.

### 12.3 Production-ready approach

A production-ready approach maintains one clearly defined consistently updated session state object per active session avoiding scattered disconnected tracking.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is session state becoming inconsistent because different parts of the codebase update different disconnected pieces of it independently.

### 13.2 Debugging techniques

When a session behaves unexpectedly review its full unified state object first rather than checking scattered disconnected fields individually.

### 13.3 Monitoring

Track the number of active sessions and their overall state distribution useful for understanding system load and health.

### 13.4 Logging

Log every session state transition making it easy to reconstruct exactly what happened to a session over its lifetime.

### 13.5 Security

Ensure session state is properly isolated between different users preventing one session's state from leaking into another's.

### 13.6 Cost optimization

Efficient session state tracking avoids unnecessary overhead especially important for a system managing many concurrent sessions.

---

## 14. Summary

### 14.1 Key takeaways

- Session state is the full picture of one session: connection status and protocol version and capabilities and context.
- Older MCP versions agree these in an initialize handshake. The 2026-07-28 revision dropped protocol sessions and sends what is needed with each request.
- Keep business state under application ids so it works across reconnects and protocol versions.

### 14.2 Important points to remember

- Keep session state in one clearly defined object avoiding scattered disconnected tracking.
- Update it consistently at every relevant lifecycle transition.
- The next lesson covers shared context examining information visible across sessions.

### 14.3 Quick revision

Session state is the tracked picture of one session combining connection status and the agreed protocol version and capabilities and the context gathered. Track it at the host and keep business state under your own ids. The next lesson covers shared context examining information visible across multiple sessions.

