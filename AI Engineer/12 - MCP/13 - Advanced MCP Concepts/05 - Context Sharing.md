# Context Sharing in MCP

*AI Engineer › MCP › Advanced MCP Concepts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/context-sharing

The previous lesson covered tool composition combining simple tools into complex ones. This lesson covers context sharing the practice of passing shared state across multiple tools so they can build on each other's work.

![A shared context store that both tool A and tool B can read from and write to](../images/context-sharing/1785831814126-876077313.png)

*This is exactly what context sharing does: it gives multiple tools a common place to read and write state so they can coordinate without directly calling each other.*

---

## 1. Introduction

### 1.1 What is it?

Context sharing means giving several tools access to a common piece of state for one conversation so a later tool can use what an earlier tool found. In MCP it shows up in two places. Inside one server the tools can share a store keyed by a conversation id. Across servers the host is the only party that sees every result so it decides what to pass from one server to another.

### 1.2 Why does it exist?

Tools that work on the same task constantly need each other's findings. A lookup tool finds a customer id and a billing tool needs that id a minute later. Without shared context the model has to carry every value forward in its own arguments. That costs tokens and the model may copy an id wrongly or ask the user again.

### 1.3 Why should you learn it?

Once an agent uses many tools in one conversation context sharing decides whether those tools feel like one assistant or like strangers. It is also where many real security bugs live because a badly scoped store can leak one user's data into another user's conversation.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A shared project whiteboard lets every team member see and add to the same notes instead of each person keeping private disconnected notes. Context sharing gives tools this same kind of shared whiteboard.

### 2.2 Business problem

> 💡 **Business problem**
> 
> If a search tool finds a customer's account ID but a follow-up tool has no way to access it the user has to repeat information unnecessarily context sharing solves this by letting the second tool read what the first tool found.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Tool composition and server chaining covered earlier connect tools directly through their inputs and outputs context sharing offers a looser alternative where tools coordinate through shared state instead.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Shared context store | A common place where tools read and write conversation state such as a dictionary or Redis |
| Conversation id | The key that ties stored values to one conversation and keeps different users apart |
| Session scope | Context that lives only as long as one conversation and is cleared or expires afterwards |
| Context key | A named slot such as crm.customer_id where the prefix shows which tool owns it |
| TTL | A time to live after which a stored value expires even if nobody clears it |
| Host mediated sharing | The host passes a result from one server into a call on another because servers cannot see each other |

### 3.2 Fundamental principles

MCP keeps servers isolated by design. A server sees only the requests sent to it and never the full conversation or the data of other servers. So context sharing has two layers. Within one server you can share freely as long as everything is keyed by conversation. Between servers sharing is always explicit through the host or through a store both sides are deliberately given.

![Each tool having its own isolated state compared with tools sharing a common context](../images/context-sharing/1785831816095-343509886.png)

*This comparison is exactly why context sharing matters: it turns a set of disconnected tools into a coordinated group working from the same information.*

### 3.3 Important components

- The shared context store covered in this lesson as the common place tools read and write to.
- Context keys covered here as the named slots tools use to store specific pieces of information.
- Session scoping covered here as what keeps shared context isolated between different sessions.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A session begins and a shared context is created for it.
> - One tool writes a value into the shared context.
> - A later tool in the same session reads that same value.
> - The shared context is cleared or discarded once the session ends.

### 4.2 Internal processing

When a conversation starts the host picks an id for it. Each tool call carries that id either as an argument or in metadata the host adds. The server uses the id to find the right slot in its store. One tool writes a namespaced key and a later tool reads it. When the conversation ends the host clears the slot and a TTL removes anything left behind.

![A session starting a shared context being created one tool writing a value and another tool reading it later](../images/context-sharing/1785831817661-763133461.png)

*This flow is exactly the standard context sharing pattern letting tools coordinate through common state rather than direct calls.*

### 4.3 Data flow

Session scoped context disappears when the conversation ends. A global store that keeps values across conversations is much riskier. It grows without limit and it can hand one user's data to the next caller. Long term memory across conversations is a separate feature with its own consent and storage rules which a later module covers.

![Session-scoped context being cleared when the session ends compared with global shared context persisting across sessions](../images/context-sharing/1785831819208-918763935.png)

*This distinction matters because global shared context that persists across sessions can leak information between unrelated sessions if not handled very carefully.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A client's session connects to a shared context store that multiple tools can read from and write to during that session.

![A client's session connected to a shared context store used by multiple tools](../images/context-sharing/1785831820772-410506041.png)

*This end-to-end view is exactly how context sharing fits within the broader advanced MCP architecture covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers federated MCP systems which connect servers owned by separate organisations.
- This builds on the Shared Context and Session State lessons in the Context Management module and applies them across several tools.
- It is a looser alternative to tool composition from the previous lesson because tools coordinate through stored state instead of direct inputs and outputs.

### 5.3 Scalability considerations

With one server process a dictionary works. Remote MCP servers usually run as several replicas behind a load balancer so two calls from the same conversation can land on different machines. The store then has to move out of process into something like Redis with the conversation id as part of every key and a TTL on every entry.

### 5.4 Where it fits in production

Production AI agents use session-scoped shared context so tools within one conversation can build on each other's findings safely.

---

## 6. Examples

### 6.1 Beginner example

A search tool stores a customer id in a shared context object and a billing tool reads it without the id being passed as an argument.

```python
class SharedContext:
    def __init__(self):
        self._data = {}

    def set(self, key, value):
        self._data[key] = value

    def get(self, key):
        return self._data.get(key)


def search_tool(context, query):
    context.set("customer_id", "cust-123")
    return f"found customer for query '{query}'"


def billing_tool(context):
    customer_id = context.get("customer_id")
    if customer_id is None:
        raise ValueError("No customer_id found in shared context")
    return f"billing info for {customer_id}"


session_context = SharedContext()
print(search_tool(session_context, "recent orders"))
print(billing_tool(session_context))
```

Output:

```text
found customer for query 'recent orders'
billing info for cust-123
```

### 6.2 Intermediate example

Two investigation tools add findings under their own namespaced keys and a summary tool reads both lists. Both tools also write a plain status key and the second write silently replaces the first. That is the collision bug namespacing prevents.

```python
from collections import defaultdict

context = defaultdict(list)


def logs_tool(ctx):
    ctx["logs.findings"].append("payment-service returned 502 at 10:41")
    ctx["status"] = "logs checked"


def metrics_tool(ctx):
    ctx["metrics.findings"].append("p99 latency jumped from 300 ms to 2.1 s at 10:40")
    ctx["status"] = "metrics checked"


def summary_tool(ctx):
    findings = ctx["logs.findings"] + ctx["metrics.findings"]
    lines = [f"{i}. {f}" for i, f in enumerate(findings, start=1)]
    return "\n".join(lines) + f"\nstatus key now says: {ctx['status']}"


logs_tool(context)
metrics_tool(context)
print(summary_tool(context))
```

Output:

```text
1. payment-service returned 502 at 10:41
2. p99 latency jumped from 300 ms to 2.1 s at 10:40
status key now says: metrics checked
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production AI assistant shares a session-scoped context across its search calculation and reporting tools so a value found early in the conversation is automatically available to tools used later.

---

## 7. Code Implementation

### 7.1 Complete implementation

The server below uses the MCP Python SDK 2.x. Both tools take a conversation_id that the host supplies. A ContextStore keeps namespaced values per conversation with a TTL. The run shows two conversations using the same server without seeing each other's data and shows that clearing a conversation removes its context.

```python
import asyncio
import time

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

CUSTOMERS = {"riya@example.com": "cust-123", "arjun@example.com": "cust-456"}
INVOICES = {"cust-123": ["INV-9 Rs 4999 unpaid"], "cust-456": ["INV-7 Rs 1299 paid"]}


class ContextStore:
    def __init__(self, ttl_seconds: float):
        self.ttl = ttl_seconds
        self.data = {}

    def set(self, conversation_id, key, value):
        self.data.setdefault(conversation_id, {})[key] = (value, time.monotonic())

    def get(self, conversation_id, key):
        value, stored_at = self.data.get(conversation_id, {}).get(key, (None, 0.0))
        if value is not None and time.monotonic() - stored_at > self.ttl:
            del self.data[conversation_id][key]
            return None
        return value

    def clear(self, conversation_id):
        self.data.pop(conversation_id, None)


store = ContextStore(ttl_seconds=900)
app = MCPServer("support")


@app.tool()
def find_customer(conversation_id: str, email: str) -> str:
    """Look up a customer by email and remember the id for this conversation."""
    customer_id = CUSTOMERS.get(email)
    if customer_id is None:
        raise ToolError(f"no customer with email {email}")
    store.set(conversation_id, "crm.customer_id", customer_id)
    return f"found {customer_id}"


@app.tool()
def list_invoices(conversation_id: str) -> list[str]:
    """List invoices for the customer found earlier in this conversation."""
    customer_id = store.get(conversation_id, "crm.customer_id")
    if customer_id is None:
        raise ToolError("no customer in context yet so call find_customer first")
    return INVOICES[customer_id]


async def call(client, name, args):
    result = await client.call_tool(name, args)
    return ("ERROR " if result.is_error else "") + result.content[0].text


async def main():
    async with Client(app) as client:
        print(await call(client, "find_customer", {"conversation_id": "chat-riya", "email": "riya@example.com"}))
        print(await call(client, "list_invoices", {"conversation_id": "chat-arjun"}))
        print(await call(client, "find_customer", {"conversation_id": "chat-arjun", "email": "arjun@example.com"}))
        print(await call(client, "list_invoices", {"conversation_id": "chat-riya"}))
        print(await call(client, "list_invoices", {"conversation_id": "chat-arjun"}))
        store.clear("chat-riya")
        print(await call(client, "list_invoices", {"conversation_id": "chat-riya"}))


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
found cust-123
ERROR Error executing tool list_invoices: no customer in context yet so call find_customer first
found cust-456
INV-9 Rs 4999 unpaid
INV-7 Rs 1299 paid
ERROR Error executing tool list_invoices: no customer in context yet so call find_customer first
```

### 7.2 Code explanation

- ContextStore keeps one dictionary per conversation id and stores the time of each write so values expire after the TTL.
- find_customer writes the namespaced key crm.customer_id for the caller's conversation only.
- list_invoices reads that key and raises ToolError with a clear next step when the context is empty.
- chat-arjun cannot read the customer found in chat-riya which is the isolation you need in a multi user server.
- The id is passed explicitly so the pattern keeps working when requests from one conversation reach different replicas once the store is moved to Redis.

### 7.3 Best coding practices

- Key every stored value by conversation id and never by tool alone.
- Prefix keys with the owning tool or domain such as crm. or billing. to avoid collisions.
- Set a TTL on every entry and clear the conversation when it ends.
- Do not rely on a long lived connection to hold state since remote servers run on many replicas and connections drop.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- A Python dictionary for a single process during development.
- Redis or Valkey with key expiry for context shared across server replicas.
- LangGraph state and checkpointers when the agent itself is a graph whose nodes share state.

### 8.2 Frameworks

Agent frameworks already ship a context object. The OpenAI Agents SDK passes a run context to every tool. Google ADK keeps session state with key prefixes. LangGraph passes one typed state through every node.

### 8.3 Tools

Redis Insight or redis-cli show the keys stored for a conversation. LangSmith and similar tracing tools show which tool read or wrote each value at each step.

### 8.4 When to use each

Use a dictionary for one process. Use Redis with TTLs once the server runs on more than one replica. Use the framework's own state object when the agent is built on that framework and keep MCP servers stateless where you can.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Context sharing lets tools build on each other's work without tight direct coupling.
- It avoids asking a user to repeat information a previous tool already gathered.

### 9.2 Drawbacks

- Shared context can introduce subtle bugs if one tool overwrites a value another tool still needs.
- Poorly scoped shared context risks leaking information between unrelated sessions.

### 9.3 Trade-offs

Context sharing trades some direct coupling between tools for looser more flexible coordination through shared state.

### 9.4 Common mistakes

- Scoping shared context too broadly letting it persist across unrelated sessions.
- Two tools using the same context key for different purposes silently corrupting each other's data.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice scopes shared context strictly to a single session clearing it once that session ends.

### 10.2 Optimization techniques

Namespace context keys clearly so tools built by different teams do not accidentally collide on the same key.

### 10.3 Performance recommendations

Keep shared context small and focused avoiding storing large amounts of data that tools rarely actually need.

---

## 11. Real Company Usage

### 11.1 Google

Google's Agent Development Kit stores session state as key value pairs and uses key prefixes such as user: and app: and temp: to control whether a value belongs to one user or the whole app or only the current turn.

### 11.2 OpenAI

The OpenAI Agents SDK passes a run context object to every tool and hook in a run. This local context is shared by the tools but is not sent to the model.

### 11.3 LangChain

LangGraph from LangChain passes one typed state object through every node of an agent graph. Reducers decide how values from different nodes are merged such as appending to a shared list of messages.

### 11.4 The MCP specification

The MCP architecture documents state that servers should not be able to read the whole conversation or see into other servers. The host holds the full context and decides what each server receives.

### 11.5 Amazon

Amazon Bedrock Agents accept session attributes in the session state of a request so values set by the application stay available to the agent and its action groups for the whole session.

### 11.6 Microsoft

Microsoft's Bot Framework SDK separates conversation state from user state so data for one conversation does not leak into another.

### 11.7 Production architecture

A typical production system scopes shared context to a session clears it afterward and uses clear namespaced keys to avoid collisions.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small shared context object used by two different tools within one simulated session.

### 12.2 Step-by-step implementation

1. Implement a simple shared context class with get and set methods.
2. Implement one tool that writes a value into the context.
3. Implement a second tool that reads that value.
4. Test that clearing the context between sessions prevents old data from leaking forward.

### 12.3 Production-ready approach

A production-ready approach scopes shared context tightly to a session uses clear namespaced keys and clears context reliably when a session ends.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is one tool overwriting a shared context key that another tool still expects to hold its original value.

### 13.2 Debugging techniques

When investigating unexpected tool behavior inspect the shared context at each step to see exactly what value each tool actually read.

### 13.3 Monitoring

Track shared context size per session since unexpectedly large context can signal a leak or a bug accumulating stale data.

### 13.4 Logging

Log context reads and writes during debugging to trace exactly how shared state changed over a session.

### 13.5 Security

Never let shared context persist or leak across different users' sessions since that could expose one user's data to another.

### 13.6 Cost optimization

Clearing shared context promptly at session end avoids unnecessary memory growth across many concurrent sessions.

---

## 14. Summary

### 14.1 Key takeaways

- Context sharing lets multiple tools coordinate through a common session-scoped store.
- It avoids repeating information a previous tool already gathered.
- Shared context should always be scoped to a single session and cleared afterward.

### 14.2 Important points to remember

- Use clear namespaced context keys to avoid collisions between tools.
- Never let shared context leak across unrelated sessions or users.
- The next lesson covers federated MCP systems connecting servers across organizations.

### 14.3 Quick revision

Context sharing gives multiple tools a common session-scoped store to coordinate through avoiding repeated work and tight coupling. The next lesson covers federated MCP systems connecting servers across organizations.

