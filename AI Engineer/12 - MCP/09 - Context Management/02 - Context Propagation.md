# Context Propagation

*AI Engineer › MCP › Context Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/context-propagation

The previous lesson covered the context window the hard limit every session must respect. This lesson covers context propagation examining how information actually gets carried forward and shared across a session especially one involving multiple servers.

![Turn 1 context being carried forward into turn 2 context](../images/context-propagation/1785827837512-645018733.png)

*Context propagation is exactly this: carrying relevant information forward from one turn or one server interaction to the next.*

---

## 1. Introduction

### 1.1 What is it?

Context propagation is how the right information moves forward from one turn to the next and from one MCP server to another during a session. In MCP the host does this work. The host owns the conversation. Each client inside the host talks to one server. Nothing moves between servers unless the host moves it.

There are two directions to think about. Across turns the host keeps the conversation history and sends it to the model each time so the model remembers what was said. Across servers the host or the model takes a value from one server's result and passes it as an argument to another server's tool.

### 1.2 Why does it exist?

Models are stateless between API calls. If the host does not send earlier messages again the model has no memory of them. Servers are also isolated from each other on purpose. So without deliberate propagation every turn and every server starts from zero.

### 1.3 Why should you learn it?

The MCP architecture states a clear design rule. Servers should not be able to read the whole conversation or see into other servers. The full history stays with the host. When you build a host that connects many servers as covered in Module 3 you must decide exactly which piece of context each server gets. Getting this wrong either breaks features or leaks private data.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A relay race depends on each runner successfully passing the baton to the next carrying forward the team's progress. Context propagation carries forward a session's accumulated information in a similar way from one turn or component to the next.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery support app connects a CRM server and an orders server. The customer gives a phone number in the chat. The CRM server turns it into a customer id. The orders server needs that id to find the late order. If the host does not pass the id forward the agent asks the customer for details they already gave. If the host forwards the whole chat including the phone number the orders server receives personal data it never needed.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without deliberate propagation a multi-server system risks each server's interactions feeling isolated rather than part of one coherent session.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Propagation | Moving relevant context forward across turns or from one server to another |
| Conversation history | The list of earlier messages the host sends to the model on every call |
| Server isolation | The MCP rule that a server sees only what the host sends it and never other servers' data |
| Explicit argument | A tool parameter the server declares in its input schema. The only reliable way to hand a server a value |
| Session metadata | Information about the session itself such as the user id or a trace id |

### 3.2 Fundamental principles

In a multi-server system context needs to reach both server A and server B consistently even though each is accessed through its own separate client.

![A host with client A connecting to server A and client B connecting to server B with context needing to reach both consistently](../images/context-propagation/1785827839382-853983204.png)

*This cross-server consistency challenge is exactly what makes propagation a genuinely important design concern in the multi-server architecture first covered in Module 3.*

### 3.3 Important components

- Turn-to-turn propagation covered in this lesson as the basic form of carrying context forward.
- Cross-server propagation covered here as a more complex challenge in multi-server systems.
- Propagation mechanisms covered here as the concrete techniques used to carry context forward.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The host keeps the conversation history and a small record of facts learned so far.
> - On each turn it sends the history to the model together with the tool list from every connected server.
> - The model picks a tool and fills its arguments using facts from the history such as an id returned by another server.
> - The host checks the call and sends only those arguments to the target server.
> - The result comes back to the host which adds it to the history so later turns and other servers can use it.

### 4.2 Internal processing

Without proper propagation server B might miss context that was only ever shared with server A leading to inconsistent behavior across the session.

![Context not propagated causing server B to miss earlier context resulting in inconsistent behavior](../images/context-propagation/1785827841037-216421280.png)

*This inconsistency is exactly the risk that deliberate context propagation is designed to prevent in a multi-server system.*

### 4.3 Data flow

Common propagation mechanisms are conversation history and explicit tool arguments and resources that the host attaches to the model input and session metadata. MCP requests also carry an optional _meta field for protocol level data such as a progress token. Business data belongs in declared arguments not in _meta.

![Conversation history explicit resource attachment and session metadata as propagation mechanisms](../images/context-propagation/1785827842672-246404865.png)

*These are exactly the concrete techniques a host uses to carry relevant context forward consistently throughout a session.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A host assembles and propagates context to multiple clients ensuring every connected server has access to the relevant consistent context it needs.

![A host assembling and propagating context to client 1 and client 2](../images/context-propagation/1785827844199-893445125.png)

*This end-to-end view is exactly how a host manages consistent context propagation across a multi-server system.*

### 5.2 Component interaction

- The next lesson covers context persistence examining how context can survive beyond a single session.
- This connects directly to multi-server architecture covered in Module 3 where propagation becomes especially important.
- It also connects to shared context covered later in this module examining context shared across multiple concurrent sessions.

### 5.3 Scalability considerations

History grows with every turn. Sending all of it to the model costs tokens on every call. Sending all of it to every server also costs bandwidth and leaks data. So large hosts keep the full record but send the model a trimmed or compressed view as covered in context compression and send each server only its declared arguments.

### 5.4 Where it fits in production

Any production system connecting to more than one server relies on deliberate context propagation to feel coherent rather than fragmented.

---

## 6. Examples

### 6.1 Beginner example

Turn to turn propagation is just the history list. The host appends each message and sends the whole list on the next call. Here the model can only understand book the cheapest one because the earlier messages travel with it.

```python
history = [{"role": "system", "content": "You are a helpful travel assistant."}]


def user_turn(text: str, reply: str) -> None:
    history.append({"role": "user", "content": text})
    history.append({"role": "assistant", "content": reply})


user_turn("I want to fly from Pune to Delhi on 12 December.", "Morning or evening?")
user_turn("Evening please.", "There are three evening flights.")
history.append({"role": "user", "content": "Book the cheapest one."})

for message in history:
    print(f"{message['role']:9} | {message['content']}")
print("messages sent to the model:", len(history))
```

```text
system    | You are a helpful travel assistant.
user      | I want to fly from Pune to Delhi on 12 December.
assistant | Morning or evening?
user      | Evening please.
assistant | There are three evening flights.
user      | Book the cheapest one.
messages sent to the model: 6
```

### 6.2 Intermediate example

A common mistake is to stuff the whole session context into every tool call. The server below declares only customer_id. The extra session_context key is dropped before the tool runs so the tool never sees it. The data still crossed the wire to a server that had no need for it.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

orders = MCPServer("orders")


@orders.tool()
def list_orders(customer_id: str) -> str:
    """List recent orders for a customer"""
    return f"orders for {customer_id}: #A101 #A107"


async def main() -> None:
    async with Client(orders) as client:
        tools = await client.list_tools()
        print("declared inputs:", list(tools.tools[0].input_schema["properties"]))
        result = await client.call_tool(
            "list_orders",
            {"customer_id": "C-42", "session_context": ["User is angry about a late delivery"]},
        )
        print(result.content[0].text)


asyncio.run(main())
```

```text
declared inputs: ['customer_id']
orders for C-42: #A101 #A107
```

So hidden extra keys are both useless and risky. If a server truly needs a piece of context it should declare it as a parameter and the host should send only that.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production coding assistant propagates the currently discussed file and recent conversation context consistently across its file system version control and search servers keeping the entire session feeling coherent.

---

## 7. Code Implementation

### 7.1 Complete implementation

This host connects two in memory MCP servers. It keeps a private record of facts. Each call states which facts it needs and the host maps them to the tool's declared parameters. In a real host the model chooses the tool and its arguments. Here plain code stands in for the model so the file runs without an API key.

```python
import asyncio
from contextlib import AsyncExitStack

from mcp import Client
from mcp.server.mcpserver import MCPServer

crm = MCPServer("crm")
orders = MCPServer("orders")


@crm.tool()
def find_customer(phone: str) -> str:
    """Find a customer id from a phone number"""
    print(f"  [crm received] phone={phone}")
    return {"98200 12345": "C-42"}.get(phone, "unknown")


@orders.tool()
def latest_order(customer_id: str) -> str:
    """Return the latest order for a customer id"""
    print(f"  [orders received] customer_id={customer_id}")
    return f"#A107 for {customer_id}: out for delivery"


class Host:
    def __init__(self) -> None:
        self.facts: dict[str, str] = {}
        self.history: list[str] = []
        self.clients: dict[str, Client] = {}

    async def call(self, server: str, tool: str, needs: dict[str, str]) -> str:
        args = {param: self.facts[fact] for param, fact in needs.items()}
        result = await self.clients[server].call_tool(tool, args)
        text = result.content[0].text
        self.history.append(f"{server}.{tool} -> {text}")
        return text


async def main() -> None:
    host = Host()
    async with AsyncExitStack() as stack:
        host.clients["crm"] = await stack.enter_async_context(Client(crm))
        host.clients["orders"] = await stack.enter_async_context(Client(orders))

        host.facts["phone"] = "98200 12345"
        host.facts["mood"] = "upset about a late delivery"

        host.facts["customer_id"] = await host.call("crm", "find_customer", {"phone": "phone"})
        await host.call("orders", "latest_order", {"customer_id": "customer_id"})

    print("host history:")
    for line in host.history:
        print(" ", line)
    print("facts kept only by the host:", sorted(host.facts))


asyncio.run(main())
```

```text
  [crm received] phone=98200 12345
  [orders received] customer_id=C-42
host history:
  crm.find_customer -> C-42
  orders.latest_order -> #A107 for C-42: out for delivery
facts kept only by the host: ['customer_id', 'mood', 'phone']
```

### 7.2 Code explanation

- host.facts is the host's private record. The customer's phone number and mood never leave it except where a tool asks for them.
- call() builds arguments only from the facts that a tool needs. The CRM server gets the phone number. The orders server gets only the customer id.
- The CRM result is stored as a new fact and then propagated to the orders server. This is cross server propagation in its simplest form.
- host.history is the record the host would send back to the model on the next turn.
- Client(server) connects to an MCPServer in memory. It is part of version 2 of the MCP Python SDK and is handy for tests.

### 7.3 Best coding practices

- Keep one record of history and facts at the host. Servers should not keep their own copy of the conversation.
- Pass context to a server only through parameters it declares in its input schema.
- Store useful results such as ids as facts so later tools on other servers can use them.
- Never forward personal data to a server that does not need it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Agent frameworks like LangGraph providing built-in state management that supports context propagation across multiple tools.
- The official MCP SDKs providing the underlying message structures context propagates through.

### 8.2 Frameworks

LangGraph passes a typed state object from node to node so every step sees the fields it needs. The OpenAI Agents SDK and similar frameworks keep the run's message history and hand it to each agent turn.

### 8.3 Tools

OpenTelemetry tracing shows each model call and tool call in one trace. That makes it easy to see which values reached which server.

### 8.4 When to use each

Maintain centralized context propagation for any host connecting to more than one server and simpler single-client tracking otherwise.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Proper propagation keeps a multi-server session feeling coherent rather than fragmented.
- A centralized context record simplifies reasoning about what information is actually available at any point.

### 9.2 Drawbacks

- Propagating unnecessary context to every server adds avoidable overhead.
- A centralized context record can grow large needing the management techniques covered elsewhere in this module.

### 9.3 Trade-offs

Propagation trades some added overhead for a much more coherent consistent multi-server session experience.

### 9.4 Common mistakes

- Letting each client track its own separate context causing inconsistency across servers.
- Propagating irrelevant context to a server that has no actual need for it.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice maintains one centralized shared context record at the host level propagating only relevant pieces to each connected server.

### 10.2 Optimization techniques

Propagate selectively sending only the context genuinely relevant to a specific server rather than the entire session record indiscriminately.

### 10.3 Performance recommendations

Keep propagated context reasonably sized since it adds directly to the payload size of every request it accompanies.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic created MCP and the architecture page of the MCP specification says the full conversation stays with the host and each server connection stays isolated. Cross server flows are controlled by the host. This lesson's design follows that rule.

### 11.2 OpenAI

The OpenAI Responses API can carry a conversation forward with previous_response_id so the platform propagates earlier turns for you instead of the app resending them.

### 11.3 Google

The chat helper in the Google Gen AI SDK keeps the message history and sends it with every new message. That is turn to turn propagation handled by the library.

### 11.4 Amazon

Amazon Bedrock Agents accept session attributes and prompt session attributes. Apps use them to pass values such as a user id forward across the turns of a session.

### 11.5 Microsoft

Azure Monitor and other OpenTelemetry based tools use the W3C Trace Context standard to propagate a trace id across services. It is the same idea applied to request identity.

### 11.6 LangChain

LangGraph checkpoints a graph's state per thread id. Each new invoke on the same thread continues from the propagated state.

### 11.7 Production architecture

A typical production host keeps the full history and a fact record in one place. It sends the model a trimmed view and sends each server only its declared arguments. Traces record what went where.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a host that propagates shared context consistently across two connected servers.

### 12.2 Step-by-step implementation

1. Build two MCPServer instances each with one tool that declares exactly the parameters it needs.
2. Build a host class with a history list and a facts dictionary.
3. Connect both servers with the in memory Client and an AsyncExitStack.
4. Call the first server and store its result as a fact.
5. Propagate that fact to the second server as a declared argument.
6. Print what each server received and confirm no extra personal data reached either one.

### 12.3 Production-ready approach

A production-ready approach maintains one centralized context record and propagates only relevant appropriately sized pieces to each connected server.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is context being discussed with one server but never propagated to another causing inconsistent confusing behavior across a session.

### 13.2 Debugging techniques

When behavior seems inconsistent across servers check whether relevant context was actually propagated to all of them consistently.

### 13.3 Monitoring

Track how much context gets propagated per request watching for it growing unexpectedly large over a session.

### 13.4 Logging

Log exactly what context gets propagated with every request making inconsistency issues much easier to trace.

### 13.5 Security

Be careful not to propagate sensitive context to a server that should not have access to it covered further in context security later in this module.

### 13.6 Cost optimization

Propagate only genuinely relevant context to each server avoiding the added cost of unnecessary payload size.

---

## 14. Summary

### 14.1 Key takeaways

- Context propagation moves relevant information across turns and between servers.
- In MCP the host owns the conversation. Servers are isolated and see only what the host sends.
- Across turns the host resends history. Across servers it passes values as declared tool arguments.

### 14.2 Important points to remember

- Keep one history and fact record at the host.
- Send each server only the parameters it declares. Undeclared extra keys are ignored and only leak data.
- The next lesson covers context persistence examining how context can survive beyond a single session.

### 14.3 Quick revision

Context propagation carries relevant information forward across turns and consistently across multiple connected servers using mechanisms like conversation history and session metadata. The next lesson covers context persistence examining how context can survive beyond a single session.

