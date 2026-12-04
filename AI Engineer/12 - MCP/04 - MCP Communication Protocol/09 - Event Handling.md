# Event Handling in MCP

*AI Engineer › MCP › MCP Communication Protocol* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/event-handling

The previous lesson covered streaming sending data incrementally through progress notifications. This lesson covers event handling examining exactly how a client processes every incoming message whether a response or a notification.

![An incoming message being checked as a response or a notification](../images/event-handling/1785824654677-683394761.png)

*This diagram shows how a client dispatches an incoming message.*

---

## 1. Introduction

### 1.1 What is it?

Event handling is how an MCP client processes every incoming message. A message can be a response that resolves one of its pending requests or a notification that goes to a registered handler or a request sent by the server such as ping roots/list sampling/createMessage or elicitation/create that the client must answer.

### 1.2 Why does it exist?

A client needs one reliable mechanism for every kind of incoming message whether it completes a request announces an independent event or asks the client to do something.

### 1.3 Why should you learn it?

Understanding event handling well is essential for building a robust client especially one dealing with streaming progress updates and dynamic notifications.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A mail sorting facility routes each incoming letter differently depending on its type a bill goes to accounting a personal letter goes to the recipient. A client's event handling works similarly routing each incoming message differently depending on whether it is a response or a notification.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI application receiving both tool call responses and progress notifications concurrently needs a reliable way to correctly process both without confusing one for the other.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without correct event handling a client could accidentally treat a notification as an unmatched response or silently drop an important event it should have reacted to.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Message dispatch | Deciding whether an incoming message is a response a notification or a request from the server |
| Event handler | A function registered to react to a specific notification type |
| Request handler | A function that answers a specific server request such as roots/list or sampling/createMessage |
| Handler registry | The collection of registered handlers keyed by method name |

### 3.2 Fundamental principles

For every incoming message a client first looks at two fields. A message with a method and an id is a request it must answer. A message with a method but no id is a notification. A message with an id but no method is a response that resolves a pending request.

![An incoming message being checked as a response resolving a pending request by id or a notification routed to a registered event handler](../images/event-handling/1785822986138-783795473.png)

*This dispatch decision is exactly the first step every client needs to make correctly for every single incoming message.*

### 3.3 Important components

- Message dispatch covered in this lesson as the first step in processing any incoming message.
- The handler registry covered here as where a client tracks its registered event handlers.
- Event ordering covered here as a correctness property that affects predictable client behavior.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A message arrives from the transport and the client checks whether it has a method field.
> - If it has a method and an id it is a request from the server. The client runs the matching request handler and sends back a result or a -32601 Method not found error.
> - If it has a method but no id it is a notification. The client looks up its method in the handler registry and calls the handler or ignores it safely if none is registered.
> - If it has no method it is a response. The client resolves the pending request with the same id and removes it from tracking.

### 4.2 Internal processing

A client maintains a handler registry mapping specific notification types like tools list changed or progress to the functions that should react to them.

![A tools list changed handler a progress handler and a resources updated handler as an event handler registry](../images/event-handling/1785822987882-773323204.png)

*This registry is exactly what lets a client cleanly separate its reaction logic for each distinct kind of notification rather than one large tangled conditional block.*

### 4.3 Data flow

A well-built client processes events in the order they arrive ensuring the client's internal state stays predictable and consistent over time.

![Events arriving and being processed in the order received resulting in predictable consistent client state](../images/event-handling/1785822989583-894743312.png)

*Processing events in arrival order keeps client state predictable. The transports covered in Module 5 deliver the messages of one stream in order which makes this possible.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A notification for an event type with no registered handler should be safely ignored never causing the client to crash.

![A notification for an unregistered event having no handler found and it should be ignored safely not causing a crash](../images/event-handling/1785822991137-658163611.png)

*This graceful handling of unregistered event types is exactly what keeps a client robust as MCP and its set of possible notification types continues to evolve over time.*

### 5.2 Component interaction

- The next lesson covers protocol versioning examining how MCP itself evolves over time closing out this module.
- This connects directly to notifications covered earlier in this module the message type event handlers process.
- It also connects to dynamic resources covered in Module 6 MCP Resources whose changes reach subscribed clients as notifications/resources/updated.

### 5.3 Scalability considerations

A well-designed handler registry scales cleanly to support many different notification types without the dispatch logic itself growing more complex.

### 5.4 Where it fits in production

Every production MCP client relies on correct event handling to process both its own request responses and any independent server notifications reliably.

---

## 6. Examples

### 6.1 Beginner example

Three incoming messages and how a client classifies each one.

```text
{"jsonrpc": "2.0", "id": 5, "result": {"tools": []}}          -> response: resolve pending request 5
{"jsonrpc": "2.0", "method": "notifications/tools/list_changed"} -> notification: call its handler
{"jsonrpc": "2.0", "id": 1, "method": "ping"}                   -> request: reply {"jsonrpc": "2.0", "id": 1, "result": {}}
```

The ping request uses id 1 even though the client may also have a request 1 of its own. That is fine because the server's ids and the client's ids are separate and this message has a method so it is not a response.

### 6.2 Intermediate example

A server asking the client to run its model through sampling/createMessage. The client must handle this as a request and reply with the same id.

```json
{
  "jsonrpc": "2.0",
  "id": 7,
  "method": "sampling/createMessage",
  "params": {
    "messages": [{"role": "user", "content": {"type": "text", "text": "Summarise this log in one line"}}],
    "maxTokens": 100
  }
}
```

A client that declared the sampling capability passes this to a registered handler which usually asks the user for approval and then calls the model. A client without a handler for the method replies with a -32601 error instead of staying silent.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production AI application registers separate handlers for progress notifications and resource update notifications keeping its reaction logic for each cleanly separated and independently testable.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable illustration of a dispatcher that handles all three kinds of incoming message.

```python
class MessageDispatcher:
    def __init__(self):
        self.pending_requests = {}
        self.notification_handlers = {}
        self.request_handlers = {}
        self.outbox = []

    def on_notification(self, method, handler):
        self.notification_handlers[method] = handler

    def on_request(self, method, handler):
        self.request_handlers[method] = handler

    def dispatch(self, message):
        if "method" in message and "id" in message:
            handler = self.request_handlers.get(message["method"])
            if handler is None:
                error = {"code": -32601, "message": "Method not found"}
                self.outbox.append({"jsonrpc": "2.0", "id": message["id"], "error": error})
            else:
                result = handler(message.get("params", {}))
                self.outbox.append({"jsonrpc": "2.0", "id": message["id"], "result": result})
        elif "method" in message:
            handler = self.notification_handlers.get(message["method"])
            if handler:
                handler(message.get("params", {}))
        else:
            callback = self.pending_requests.pop(message.get("id"), None)
            if callback:
                callback(message)


dispatcher = MessageDispatcher()
dispatcher.pending_requests[1] = lambda m: print("response for request 1:", m["result"])
dispatcher.on_notification("notifications/progress", lambda p: print("progress:", p["progress"], "of", p["total"]))
dispatcher.on_request("ping", lambda p: {})

incoming = [
    {"jsonrpc": "2.0", "method": "notifications/progress", "params": {"progressToken": "t1", "progress": 1, "total": 2}},
    {"jsonrpc": "2.0", "id": 1, "result": {"tools": []}},
    {"jsonrpc": "2.0", "id": 1, "method": "ping"},
    {"jsonrpc": "2.0", "id": 2, "method": "roots/list"},
    {"jsonrpc": "2.0", "method": "notifications/something_new"},
]
for message in incoming:
    dispatcher.dispatch(message)

for reply in dispatcher.outbox:
    print("reply sent:", reply)

# Output:
# progress: 1 of 2
# response for request 1: {'tools': []}
# reply sent: {'jsonrpc': '2.0', 'id': 1, 'result': {}}
# reply sent: {'jsonrpc': '2.0', 'id': 2, 'error': {'code': -32601, 'message': 'Method not found'}}

```

### 7.2 Code explanation

- dispatch checks the method field first. With an id it is a server request and without one it is a notification. Only a message with no method is treated as a response.
- Server requests always get a reply: ping returns an empty result and the unregistered roots/list gets a -32601 error.
- The unknown notifications/something_new is ignored safely and the ping with id 1 does not disturb the client's own pending request 1.

### 7.3 Best coding practices

- Always handle the case of an unregistered notification type gracefully never letting it crash the client.
- Keep each event handler focused on one specific notification type for clarity and testability.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs providing built-in event dispatch and handler registration mechanisms.
- General event emitter libraries a common pattern reused for implementing custom event handling.

### 8.2 Frameworks

In the Python SDK 2.x you register handlers when you create the client: sampling_callback elicitation_callback and list_roots_callback answer server requests while message_handler sees incoming notifications. A progress_callback can also be passed to each call_tool.

### 8.3 Tools

MCP Inspector displays incoming notifications separately from responses useful for confirming correct event dispatch behavior.

### 8.4 When to use each

Rely on the SDK's built-in event handling for most development implementing a custom dispatcher only when building a low-level client from scratch.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Correct event handling keeps response resolution and notification processing cleanly separated.
- A handler registry scales cleanly as more notification types get introduced over time.

### 9.2 Drawbacks

- Building a custom event dispatcher adds implementation complexity compared to relying on the SDK.
- Poorly ordered event processing can lead to inconsistent hard-to-reason-about client state.

### 9.3 Trade-offs

A structured event handling system trades some upfront implementation effort for much more reliable predictable client behavior.

### 9.4 Common mistakes

- Letting an unregistered notification type crash the client instead of being safely ignored.
- Treating every message with an id as a response which drops server requests such as ping and leaves the server waiting.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice cleanly separates response resolution from notification handling never mixing the two dispatch paths.

### 10.2 Optimization techniques

Keep the handler registry lookup fast since it runs on every single incoming notification.

### 10.3 Performance recommendations

Process events in the order they arrive to maintain predictable client state avoiding unnecessary reordering complexity.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic created MCP in November 2024 and its official Python and TypeScript SDKs contain exactly this kind of dispatcher. A host built on them registers its own handlers for server requests such as roots/list.

### 11.2 OpenAI

The OpenAI Agents SDK connects agents to MCP servers using standard client sessions which route responses and notifications and answer server requests like ping automatically.

### 11.3 Google

Google co-maintains the official Go SDK for MCP whose client lets you register handlers for notifications and for server requests such as sampling.

### 11.4 Microsoft

Microsoft co-maintains the official C# SDK and GitHub Copilot in VS Code can use MCP servers in agent mode. Every one of these clients must route list changed notifications and server requests to the right handler.

### 11.5 Amazon

AWS Labs publishes open source MCP servers for AWS services on GitHub. Any client that talks to them needs correct dispatch so progress updates and responses never get mixed up.

### 11.6 Block

Block built its open source agent Goose around MCP extensions. Goose has to dispatch messages from many extension servers at once with one handler registry per session.

### 11.7 Production architecture

Every production MCP client relies on correct robust event handling to process the full mix of responses and notifications it receives.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a client with a full event dispatcher handling both responses and multiple notification types.

### 12.2 Step-by-step implementation

1. Build a dispatcher that classifies messages by their method and id fields.
2. Register handlers for two notification types and one server request such as ping.
3. Send a mix of responses notifications and server requests and confirm each is routed correctly and every request gets a reply.
4. Send a notification for an unregistered type and confirm it is safely ignored.

### 12.3 Production-ready approach

A production-ready approach handles every message type correctly and gracefully never crashing on an unexpected or unregistered notification type.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a dispatcher that checks only for an id. A server request like ping also has an id so it gets treated as a response for an unknown request and is never answered. The server then times out the connection.

### 13.2 Debugging techniques

When events seem to be processed incorrectly verify that the dispatcher checks the method field before using the id.

### 13.3 Monitoring

Track notification volume by type giving visibility into which events are occurring most frequently in production.

### 13.4 Logging

Log every dispatch decision response resolution or notification routing making event-related debugging much easier.

### 13.5 Security

Validate notification params before invoking a handler since a malformed or malicious notification should not be able to crash a handler.

### 13.6 Cost optimization

An efficient handler registry lookup avoids unnecessary processing overhead on every incoming notification.

---

## 14. Summary

### 14.1 Key takeaways

- Event handling sorts every incoming message into a response a notification or a request from the server using the method and id fields.
- A handler registry keeps notification and request logic cleanly organised by method.
- Unregistered notifications are safely ignored while unregistered requests get a -32601 error reply.

### 14.2 Important points to remember

- Process events in the order they arrive to keep client state predictable.
- Rely on the SDK's built-in event handling for most development.
- The next lesson covers protocol versioning how MCP itself evolves over time closing out this module.

### 14.3 Quick revision

Event handling sorts every incoming message into a response that resolves a pending request a notification routed to a registered handler or a server request that must be answered. Unregistered notifications are ignored safely. The next lesson covers protocol versioning how MCP itself evolves over time closing out this module.

