# MCP Notifications

*AI Engineer › MCP › MCP Communication Protocol* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/notifications

The previous lesson covered response messages. This lesson covers notifications in full technical depth the third and final message type expanding on the brief introduction back in Module 2.

![A server sending a fire and forget notification with no reply expected](../images/notifications/1785824647258-611380317.png)

*This diagram shows a notification a message with no expected reply.*

---

## 1. Introduction

### 1.1 What is it?

A notification is a JSON-RPC message with a jsonrpc field a method and optional params but critically no id field at all. Because it has no id the receiver must never send a response to it.

### 1.2 Why does it exist?

Notifications exist for one-way events like a tool list changing where the sender does not need or want a reply back.

### 1.3 Why should you learn it?

Understanding notifications well is essential for building dynamic MCP servers and clients that react to changing conditions like tools appearing or disappearing at runtime.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A fire alarm broadcasts an alert to everyone in a building without waiting for or expecting a reply from each person. A notification works the same way broadcasting an event without expecting or waiting for any reply.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A server whose available tools change at runtime needs a way to tell connected clients about this change without forcing them to poll repeatedly. A notification solves this by letting the server proactively announce the change.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without notifications keeping a client's view of a server's state up to date would require constant inefficient polling instead of an efficient event-driven update.

---

## 3. Core Concepts

### 3.1 Key terminology

| Field | Rule |
|---|---|
| jsonrpc | Must always be exactly the string 2.0 |
| method | The name of the event being announced |
| params | Optional data describing the event |
| id | Never present this is what makes it a notification |

### 3.2 Fundamental principles

A notification includes a jsonrpc field a method name and optional params but critically has no id field at all.

![A notification with jsonrpc fixed at 2.0 method as the event name params as optional event data and no id field at all](../images/notifications/1785822400360-50879504.png)

*This missing id field is exactly what distinguishes a notification from a request since a response can only ever be matched back using an id that a notification simply does not have.*

### 3.3 Important components

- The missing id field covered in this lesson as the single defining characteristic of a notification.
- Common notification events covered here as real examples used throughout MCP.
- The fire and forget delivery model covered here as how notifications actually behave on the wire.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - An event occurs such as a server's available tools changing.
> - The server constructs a notification message with the relevant method name and event data.
> - The server sends this notification without an id and without waiting for any reply.
> - The client receives and processes the notification updating its internal state as needed with no response sent back.

### 4.2 Internal processing

Common MCP notifications include notifications/tools/list_changed when the tool list changes notifications/resources/updated when a subscribed resource changes and notifications/progress for updates during a long request. Others include notifications/cancelled to stop an in-flight request and notifications/message for log messages. Every MCP notification method starts with the notifications/ prefix.

![tools list changed resources updated and progress as common notifications](../images/notifications/1785822401873-983485236.png)

*These are exactly the kinds of real events MCP notifications are built to handle letting a client stay reactive to server-side changes without constant polling.*

### 4.3 Data flow

Notifications can flow in either direction. A server sends events such as tools/list_changed progress and log messages to the client. A client sends events such as notifications/cancelled and notifications/roots/list_changed to the server and in the handshake-based protocol versions it sends notifications/initialized right after the initialize exchange. Either way no reply is ever expected.

![A server sending a fire and forget notification to a client and a client sending a fire and forget notification to a server](../images/notifications/1785822403468-992169028.png)

*This bidirectional fire and forget flow is exactly what makes notifications suited for lightweight one-way event announcements in either direction.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A request has an id and expects a response while a notification has no id and expects no response at all.

![A request having an id and expecting a response compared with a notification having no id and expecting no response](../images/notifications/1785822405519-237081793.png)

*This clear distinction first introduced back in Module 2 is exactly what determines when to use each message type: a definite answer needed use a request a one-way event use a notification.*

### 5.2 Component interaction

- The next lesson covers message ids examining generation and uniqueness in full technical depth.
- This connects directly to dynamic resources covered in Module 6 MCP Resources whose changes reach subscribed clients as notifications/resources/updated.
- It also connects to event handling covered later in this module examining how a client processes incoming notifications.

### 5.3 Scalability considerations

Notifications scale efficiently for frequent events since they avoid a full request-response round trip for each one. A server should only send list_changed notifications for a feature when it declared listChanged support for that feature during capability negotiation.

### 5.4 Where it fits in production

Production MCP systems rely on notifications for keeping clients reactive to changing server-side state without constant wasteful polling.

---

## 6. Examples

### 6.1 Beginner example

A simple tools list changed notification sent when a server dynamically adds a new tool.

```json
{
  "jsonrpc": "2.0",
  "method": "notifications/tools/list_changed"
}
```

There is no id and no params. The client reacts by sending its own tools/list request to fetch the new list.

### 6.2 Intermediate example

A series of progress notifications sent during a long-running tool call keeping the client informed of ongoing status.

```json
{
  "jsonrpc": "2.0",
  "method": "notifications/progress",
  "params": {
    "progressToken": "report-1",
    "progress": 2,
    "total": 5,
    "message": "2 of 5 pages done"
  }
}
```

The progressToken links this update to the request that asked for progress. The client put that token in the request's _meta field and the server repeats it in every progress notification. The progress value must go up with each notification.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production file processing tool sends progress notifications throughout a long-running operation letting the host application display live progress to the user without needing to poll the server repeatedly.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable illustration that builds two notifications and uses the official SDK's message parser to show how a message without an id is recognised as a notification.

```python
from mcp.types import jsonrpc_message_adapter


def build_notification(method, params=None):
    notification = {"jsonrpc": "2.0", "method": method}
    if params is not None:
        notification["params"] = params
    return notification


messages = [
    build_notification("notifications/tools/list_changed"),
    build_notification("notifications/progress", {
        "progressToken": "report-1",
        "progress": 2,
        "total": 5,
        "message": "2 of 5 pages done",
    }),
    {"jsonrpc": "2.0", "id": 9, "method": "tools/list"},
]

for message in messages:
    parsed = jsonrpc_message_adapter.validate_python(message)
    reply = "reply expected" if "id" in message else "no reply"
    print(f"{message['method']} -> {type(parsed).__name__} ({reply})")

# Output:
# notifications/tools/list_changed -> JSONRPCNotification (no reply)
# notifications/progress -> JSONRPCNotification (no reply)
# tools/list -> JSONRPCRequest (reply expected)

```

In real code you rarely build notifications by hand. With the Python SDK 2.x a tool reports progress through its context object and the client receives every notifications/progress message in a callback.

```python
import asyncio
from mcp.server import MCPServer
from mcp.server.mcpserver import Context
from mcp.client import Client

mcp = MCPServer("report-server")


@mcp.tool()
async def build_report(pages: int, ctx: Context) -> str:
    for page in range(1, pages + 1):
        await ctx.report_progress(page, pages, f"page {page} done")
    return f"report with {pages} pages ready"


async def on_progress(progress, total, message):
    print(f"progress {progress}/{total}: {message}")


async def main():
    async with Client(mcp) as client:
        result = await client.call_tool("build_report", {"pages": 3}, progress_callback=on_progress)
        print(result.content[0].text)


asyncio.run(main())

# Output:
# progress 1/3: page 1 done
# progress 2/3: page 2 done
# progress 3/3: page 3 done
# report with 3 pages ready

```

### 7.2 Code explanation

- build_notification never adds an id field which matches the exact definition of a notification.
- jsonrpc_message_adapter is the SDK's parser for any incoming message. It classifies the two messages without an id as JSONRPCNotification and the one with an id as JSONRPCRequest.
- In the SDK version ctx.report_progress sends notifications/progress and the client's progress_callback runs once for each one while the tools/call request is still waiting for its response.

### 7.3 Best coding practices

- Use notifications specifically for one-way events where a reply genuinely is not needed.
- Never expect or wait for a response to a notification since a compliant implementation will never send one.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs providing built-in support for sending and handling standard notification types.
- General JSON-RPC libraries implementing this exact same notification concept for non-MCP use cases too.

### 8.2 Frameworks

In the Python SDK 2.x MCPServer (the new name of FastMCP) gives tools a context with ctx.report_progress for progress updates and ctx.notify_tools_changed to announce that the tool list changed. You call these yourself when something changes instead of building the JSON by hand.

### 8.3 Tools

MCP Inspector displays incoming notifications separately from request-response traffic making them easy to observe during testing.

### 8.4 When to use each

Use a request when you need a definite answer and a notification when you simply need to announce an event with no reply required.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Notifications avoid unnecessary round trip overhead for one-way events.
- They let a client stay reactive to server-side changes without constant wasteful polling.

### 9.2 Drawbacks

- Because no reply is expected the sender has no built-in way to confirm a notification was actually received.
- Overusing notifications for things that really need a definite response can lead to confusing unreliable behavior.

### 9.3 Trade-offs

Notifications trade delivery confirmation for lower overhead appropriate specifically for events where a missed message is not critical.

### 9.4 Common mistakes

- Accidentally including an id field on what should be a notification turning it into a request by mistake.
- Relying on a notification for something that actually needs guaranteed delivery or a confirmed reply.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice reserves notifications specifically for one-way events where no reply is genuinely needed.

### 10.2 Optimization techniques

Use notifications for frequent low-stakes updates like progress reporting to avoid the overhead of full request-response cycles.

### 10.3 Performance recommendations

Avoid sending excessively frequent notifications since even a lightweight one-way message still consumes some bandwidth and processing.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic created MCP in November 2024 and its hosts such as Claude Desktop and Claude Code connect to many MCP servers. A server that adds tools at runtime tells these clients through notifications/tools/list_changed.

### 11.2 OpenAI

The OpenAI Agents SDK connects agents to MCP servers and can cache the tool list to avoid repeated tools/list calls. A cached list is exactly where a list_changed notification or a manual cache reset matters.

### 11.3 Google

Google co-maintains the official Go SDK for MCP which supports sending and receiving notifications such as progress and list changes on both the client and server side.

### 11.4 Microsoft

Microsoft co-maintains the official C# SDK and GitHub Copilot in VS Code can use MCP servers in agent mode. Both rely on the same notification messages described here to learn about server-side changes.

### 11.5 Amazon

AWS Labs publishes open source MCP servers for AWS services on GitHub. Any long-running operation in such a server can report status through notifications/progress when the client supplied a progressToken.

### 11.6 Block

Block built its open source agent Goose around MCP extensions. Extensions can push events like log messages to Goose as notifications without waiting for any reply.

### 11.7 Production architecture

A typical production system uses notifications for frequent low-stakes event announcements reserving requests for anything needing a definite confirmed outcome.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server that sends a notification when its tool list dynamically changes and a client that reacts to it correctly.

### 12.2 Step-by-step implementation

1. Build a server that starts with one tool and adds a second one later.
2. Declare listChanged support for tools and send notifications/tools/list_changed when the second tool appears.
3. Write a client that listens for this notification and sends a fresh tools/list request in response.
4. Confirm the client's view of available tools stays correctly up to date.

### 12.3 Production-ready approach

A production-ready approach uses notifications specifically for genuine one-way events never for anything where a confirmed reliable reply actually matters.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a client that never listens for or handles a relevant notification silently missing important server-side updates.

### 13.2 Debugging techniques

When a client's state seems stale check whether it is correctly listening for and handling the relevant notification types.

### 13.3 Monitoring

Track notification volume by type giving visibility into how frequently different kinds of events actually occur in production.

### 13.4 Logging

Log every notification sent and received making it easier to trace event-driven behavior across a system.

### 13.5 Security

Validate notification params just as carefully as request params since a malicious or malformed notification can still cause problems.

### 13.6 Cost optimization

Prefer notifications over polling for frequent updates since polling wastes resources on repeated often unnecessary requests.

---

## 14. Summary

### 14.1 Key takeaways

- A notification has no id field meaning it expects no reply at all.
- Notifications are used for one-way events like a changed tool list or ongoing progress.
- They avoid the overhead of a full request-response cycle for frequent low-stakes updates.

### 14.2 Important points to remember

- Notifications can flow in either direction from server to client or client to server.
- Reserve notifications for events where a missed message is not critical.
- The next lesson covers message ids examining generation and uniqueness in full technical depth.

### 14.3 Quick revision

A notification has no id field and expects no reply making it well suited for one-way events like a changed tool list or ongoing progress updates. The next lesson covers message ids examining generation and uniqueness in full technical depth.

