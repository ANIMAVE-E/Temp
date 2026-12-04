# Message IDs

*AI Engineer › MCP › MCP Communication Protocol* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/message-ids

The previous lesson covered notifications the message type without an id. This lesson goes deep on message ids themselves examining exactly how they get generated and why uniqueness matters so much.

![A request with id 1 matched by id to a response with id 1](../images/message-ids/1785824648811-143617992.png)

*This diagram shows how message ids match a request to its response.*

---

## 1. Introduction

### 1.1 What is it?

A message id is an identifier that links a request to its matching response. In MCP it is a string or an integer and the sender must never reuse it within the same session.

### 1.2 Why does it exist?

Ids exist because MCP allows multiple concurrent requests and without a unique identifier a client could not reliably tell which response belongs to which request.

### 1.3 Why should you learn it?

Getting id generation wrong is a subtle but serious bug source causing responses to silently get matched to the wrong request so understanding it well matters.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A coat check ticket has a unique number so you get back exactly your own coat not someone else's. A message id works the same way ensuring a client gets back exactly the response matching its own specific request.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI application making several tool calls concurrently needs absolute certainty that each result gets matched to the correct originating call. A reliable id generation strategy is what makes this certainty possible.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A subtle id collision bug can cause a request to silently receive the wrong response producing confusing hard-to-diagnose incorrect behavior.

---

## 3. Core Concepts

### 3.1 Key terminology

| Concept | Meaning |
|---|---|
| Uniqueness | A sender must never use the same request id twice in one session even after the first response has arrived |
| Scope | Ids are unique per sender within one session. The client's ids and the server's ids are tracked separately |
| Generation strategy | The method used to produce new non-colliding ids such as a counter or a UUID |

### 3.2 Fundamental principles

A valid MCP request id is a string or an integer. Plain JSON-RPC tolerates a null id but MCP forbids it on requests. Fractional numbers are allowed by JSON-RPC but should be avoided since they can lose precision.

![Number and string as valid id types with null reserved and best avoided](../images/message-ids/1785822485397-221197890.png)

*These are the valid request id types in MCP. Integers from a simple counter are the most common choice in practice while null is never allowed on a request.*

### 3.3 Important components

- Valid id types covered in this lesson as numbers or strings.
- Id generation strategies covered here as the common approaches used in practice.
- Id scope covered here as the fact that uniqueness only needs to hold per connection.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Before sending a new request the client generates a new id guaranteed not to collide with any other currently pending request.
> - The client tracks this id alongside a callback or promise waiting for the matching response.
> - When a response arrives the client looks up the pending request by its id.
> - Once matched the client resolves that specific pending request and removes it from tracking.

### 4.2 Internal processing

Common id generation strategies include a simple monotonic counter a UUID or a timestamp-based scheme each with different trade-offs.

![A monotonic counter a UUID and timestamp based as common id generation strategies](../images/message-ids/1785822486915-128825430.png)

*A monotonic counter is exactly the simplest and most common choice in practice since it is fast to generate and easy to reason about within a single connection.*

### 4.3 Data flow

Ids only need to be unique within one session and for one sender. Client A's ids and client B's ids can safely overlap because they belong to different sessions. Inside one session the server can also send its own requests such as sampling/createMessage and its ids may overlap the client's because each side matches responses only against the requests it sent itself.

![Client A ids and client B ids being scoped independently per connection](../images/message-ids/1785822488669-670366133.png)

*This per-session and per-sender scoping is why a simple session-local counter works well without any coordination across connections.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

If two requests from the same sender share an id a response can get matched to the wrong request entirely. The id is also how other messages point at a request. A notifications/cancelled message names the request to stop through its requestId field and a progress update is tied to its request through a progressToken.

![Two concurrent requests reusing the same id causing a response to be matched to the wrong request](../images/message-ids/1785822490212-741453315.png)

*This collision risk is exactly why a reliable collision-free id generation strategy is not just a nice-to-have but a genuine correctness requirement.*

### 5.2 Component interaction

- The next lesson covers error responses examining MCP-specific failure scenarios built on the response structure already covered.
- This connects directly to request messages covered earlier in this module that introduced the id field as part of a request's anatomy.
- It also connects to batching covered later in this module where several ids travel inside one array. Batching existed only in the 2025-03-26 revision of MCP.

### 5.3 Scalability considerations

A well-designed id generation strategy stays reliable even under high concurrent request volume with no risk of collision as usage scales up.

### 5.4 Where it fits in production

Every production MCP client relies on a correct id generation strategy for the correctness of every single concurrent request it makes.

---

## 6. Examples

### 6.1 Beginner example

Three consecutive requests from a counter-based client and the responses that answer them. The responses can arrive in any order because the id carries the matching.

```text
client -> server  {"jsonrpc": "2.0", "id": 1, "method": "tools/list"}
client -> server  {"jsonrpc": "2.0", "id": 2, "method": "resources/list"}
client -> server  {"jsonrpc": "2.0", "id": 3, "method": "prompts/list"}
server -> client  {"jsonrpc": "2.0", "id": 2, "result": {"resources": []}}
server -> client  {"jsonrpc": "2.0", "id": 1, "result": {"tools": []}}
server -> client  {"jsonrpc": "2.0", "id": 3, "result": {"prompts": []}}
```

### 6.2 Intermediate example

A thread-safe counter correctly generating unique ids even when multiple requests are constructed concurrently.

The same id also lets the client cancel a slow request. If request 4 is taking too long the client sends this notification and the server should stop work on it and not send a response:

```json
{
  "jsonrpc": "2.0",
  "method": "notifications/cancelled",
  "params": {"requestId": 4, "reason": "User pressed stop"}
}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production MCP client library uses an atomic thread-safe counter for id generation guaranteeing correctness even when an application makes many concurrent tool calls from different parts of its codebase simultaneously.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable illustration of a thread-safe id generator tested under concurrent use plus a small pending-request table that matches a response by id.

```python
import threading
from concurrent.futures import ThreadPoolExecutor


class IdGenerator:
    def __init__(self):
        self._counter = 0
        self._lock = threading.Lock()

    def next_id(self):
        with self._lock:
            self._counter += 1
            return self._counter


id_gen = IdGenerator()

with ThreadPoolExecutor(max_workers=8) as pool:
    ids = list(pool.map(lambda _: id_gen.next_id(), range(10_000)))
print("ids generated:", len(ids))
print("unique ids:", len(set(ids)))

pending = {}
for method in ("tools/list", "resources/list"):
    pending[id_gen.next_id()] = method

response = {"jsonrpc": "2.0", "id": 10002, "result": {"resources": []}}
print("response", response["id"], "answers", pending.pop(response["id"]))
print("still pending:", pending)

# Output:
# ids generated: 10000
# unique ids: 10000
# response 10002 answers resources/list
# still pending: {10001: 'tools/list'}

```

### 7.2 Code explanation

- The lock ensures that even when eight threads call next_id together no two calls ever receive the same value. The test proves it by generating 10000 ids and finding 10000 unique ones.
- The pending dictionary maps each outgoing id to its request. When the response with id 10002 arrives the client pops that entry and the other request stays pending.
- Because the counter only goes up no id is ever reused in the session which is exactly what MCP requires.

### 7.3 Best coding practices

- Use a thread-safe or otherwise concurrency-safe id generation strategy for any client that may make concurrent requests.
- Never reuse an id within a session even after its response has been received and processed.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs handling id generation correctly and safely by default.
- UUID generation libraries an alternative strategy for id generation in more distributed scenarios.

### 8.2 Frameworks

Most frameworks abstract id generation entirely so developers rarely need to implement this logic themselves.

### 8.3 Tools

MCP Inspector displays request and response ids directly useful for confirming correct matching during manual testing.

### 8.4 When to use each

Rely on the SDK's built-in id generation for almost all cases implementing custom logic only when building a low-level client from scratch.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reliable id generation is what makes concurrent request handling correct and predictable.
- A simple monotonic counter is efficient and easy to reason about within a single connection.

### 9.2 Drawbacks

- A naive non-thread-safe counter can produce collisions under concurrent access.
- UUIDs while collision-resistant add unnecessary overhead compared to a simple counter for most use cases.

### 9.3 Trade-offs

A simple counter trades some theoretical collision resistance present in a UUID for much better performance and simplicity in the common single-connection case.

### 9.4 Common mistakes

- Using a non-thread-safe counter in a concurrent context risking subtle id collisions.
- Reusing an id after its response has arrived. MCP forbids reuse within a session even though plain JSON-RPC only needs ids to be unique among pending requests.
- Sending a request with a null id which MCP does not allow.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses a simple session-scoped thread-safe counter for id generation in almost all MCP client implementations.

### 10.2 Optimization techniques

Avoid the overhead of full UUID generation when a simple counter is sufficient for the connection's scope.

### 10.3 Performance recommendations

Keep id generation fast and lock contention minimal since it happens on the critical path of every single request.

---

## 11. Real Company Usage

### 11.1 Anthropic

Anthropic created MCP in November 2024 and maintains the official Python and TypeScript SDKs. Their session classes keep a table of pending requests keyed by id which is the same idea as the pending dictionary in this lesson.

### 11.2 OpenAI

The OpenAI Agents SDK connects agents to MCP servers through these official client sessions so id generation and response matching happen inside the SDK rather than in agent code.

### 11.3 Google

Google co-maintains the official Go SDK for MCP. Like every SDK it assigns each outgoing request a fresh id and matches incoming responses against its own pending requests.

### 11.4 Microsoft

Microsoft co-maintains the official C# SDK and GitHub Copilot in VS Code can call many MCP tools in one session. Correct id matching is what keeps those concurrent results apart.

### 11.5 Amazon

AWS Labs publishes open source MCP servers for AWS services on GitHub. A server like this echoes each request's id back unchanged in its response which is all the client needs for matching.

### 11.6 Block

Block built its open source agent Goose around MCP extensions. Goose can have requests in flight to several extensions at once and each session matches its own ids independently.

### 11.7 Production architecture

Every production MCP client relies on a correct collision-free id generation strategy as a foundational correctness requirement.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a thread-safe id generator and confirm it never produces a collision under concurrent access.

### 12.2 Step-by-step implementation

1. Build a simple non-thread-safe counter and deliberately trigger a collision under concurrent access.
2. Fix the implementation using a lock to make it thread-safe.
3. Confirm no collisions occur even with many concurrent id requests.
4. Use the fixed generator inside a simple client sending several concurrent requests.

### 12.3 Production-ready approach

A production-ready approach always uses a concurrency-safe id generation strategy verified explicitly under realistic concurrent load.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a non-thread-safe id generator producing duplicate ids under concurrent load causing responses to be matched incorrectly.

### 13.2 Debugging techniques

When responses seem mismatched check whether the client's id generation strategy is actually safe under concurrent request construction.

### 13.3 Monitoring

Track the number of currently pending unmatched requests watching for unexpected growth that could indicate a matching bug.

### 13.4 Logging

Log every generated id alongside its request making it possible to audit for accidental collisions after the fact.

### 13.5 Security

Ids are not typically security-sensitive but predictable id sequences should not be relied upon for anything requiring true unpredictability.

### 13.6 Cost optimization

A lightweight counter-based id strategy avoids the unnecessary overhead of more complex generation schemes like full UUIDs.

---

## 14. Summary

### 14.1 Key takeaways

- A message id is a string or an integer that is never null and never reused by the same sender within a session.
- A simple thread-safe monotonic counter is the most common and efficient generation strategy.
- Ids are scoped per sender within one session so client and server ids can overlap safely.

### 14.2 Important points to remember

- A collision in id generation causes a response to be matched to the wrong request a subtle and serious bug.
- Rely on the SDK's built-in id generation for almost all real development.
- The next lesson covers error responses examining MCP-specific failure scenarios.

### 14.3 Quick revision

A message id is a string or an integer that one sender never reuses within a session and a simple thread-safe counter is the most common way to generate it. The same id also lets other messages such as notifications/cancelled refer to a request. The next lesson covers error responses examining MCP-specific failure scenarios built on the response structure already covered.

