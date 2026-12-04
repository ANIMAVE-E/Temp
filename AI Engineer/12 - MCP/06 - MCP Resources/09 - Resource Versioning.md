# Resource Versioning

*AI Engineer › MCP › MCP Resources* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/resource-versioning

The previous lesson covered resource pagination. This lesson covers resource versioning. It looks at how a client can know that a resource's content has changed since it last read it.

![A resource moving through version 1 version 2 and version 3](../images/resource-versioning/1785825833874-449706143.png)

*A resource moving from version 1 to version 2 to version 3.*

---

## 1. Introduction

### 1.1 What is it?

Resource versioning is the practice of tracking changes to a resource's content over time so a client knows when content it read earlier has become stale. MCP does not give resources a version number field. Instead a server tells subscribed clients that a resource has changed and the client reads it again. A resource listing can also carry an optional lastModified timestamp in its annotations and a server is free to add its own version label to the URI or the content.

### 1.2 Why does it exist?

Versioning exists because a host may cache or hold onto previously read resource content and it needs a reliable way to know when that content is no longer current.

### 1.3 Why should you learn it?

Understanding versioning is essential for building a host that reacts correctly to changing data rather than silently acting on stale outdated content.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A software update notification tells you a newer version is available prompting you to refresh rather than keep using the outdated one. Resource versioning gives a client this same kind of signal for resource content.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI coding assistant holding onto a file's content from five minutes ago could give incorrect advice if that file has since been edited unless it has a reliable way to know the content has changed.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a change notification mechanism a host has no way to know its previously read resource content might now be stale other than blindly re-reading everything constantly.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Staleness | Content a client read earlier no longer matches the resource's current state |
| notifications/resources/updated | The message a server sends when a resource the client subscribed to has changed. It carries only the URI and not the new content |
| resources/subscribe | The request a client sent in the 2025 protocol versions to ask for change messages about one URI. It works only when the server advertises the resources.subscribe capability |
| subscriptions/listen | The single request that replaces resources/subscribe from protocol version 2026-07-28. The client lists the URIs it cares about and the response stays open as a stream of change events |
| notifications/resources/list_changed | A different message that says the list of available resources changed. It does not say that the content of any one resource changed |
| lastModified | An optional ISO 8601 timestamp a server can put in a resource's annotations to show when it last changed |

### 3.2 Fundamental principles

Without versioning a host that cached old content has no way of knowing the server's content has since changed and it may act on stale data unknowingly.

![A host caching old content the server content changing and the host remaining unaware and acting on stale data](../images/resource-versioning/1785825835609-366117025.png)

*This exact problem is what resource versioning through change notifications is designed to solve.*

### 3.3 Important components

- Staleness as the core problem versioning solves.
- The change event (notifications/resources/updated) as the signal that a resource changed.
- The subscription (resources/subscribe in older versions and subscriptions/listen from 2026-07-28) as the way a client says which URIs it cares about.
- A client side cache that remembers what was read and decides when to read again.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client reads a resource and keeps the content in its cache.
> - The client subscribes to that URI. On 2025 protocol versions it sends resources/subscribe. On 2026-07-28 it opens one subscriptions/listen stream that lists every URI it cares about.
> - When the content changes the server sends a change event that names the URI.
> - The host marks its cached copy as stale and sends resources/read again to get the current content.

### 4.2 Internal processing

The change event is deliberately small. It names the URI and nothing else. The host must call resources/read again to get the new content. This keeps notifications cheap and means a server never pushes large content that nobody asked for.

![A server content change triggering a resources updated notification prompting the host to re-read the resource](../images/resource-versioning/1785825837097-515877326.png)

*A content change on the server triggers a change event and the host re-reads the resource.*

### 4.3 Data flow

A host subscribes to specific URIs and the server sends events only for those URIs. Before subscribing a client should check the server's capabilities. In the 2025 protocol versions a server that supports this sets resources.subscribe to true during initialization. A server that does not support it will never send change events so the client has to fall back to reading again on a timer.

![A host subscribing to a URI and the server notifying it on change](../images/resource-versioning/1785825838601-822502857.png)

*The host subscribes to a URI and the server notifies it only when that URI changes.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A server tracks resource versions internally and sends change notifications to any client that has subscribed to a given URI.

![A host connecting through a client to a server with resource version tracking sending change notifications to subscribers](../images/resource-versioning/1785825840104-836263120.png)

*Version tracking on the server sends change events to every subscribed client.*

### 5.2 Component interaction

- The next lesson covers resource security examining access control for read-only data.
- This connects directly to notifications covered in Module 4 the underlying message type versioning relies on.
- It also connects to reading resources covered earlier in this module that versioning tells a host when to repeat.

### 5.3 Scalability considerations

Subscription-based change notification scales far better than a host constantly polling every resource just to check if anything changed.

### 5.4 Where it fits in production

Production servers exposing frequently changing resources like live files or database records rely on versioning notifications to keep connected hosts current.

---

## 6. Examples

### 6.1 Beginner example

A tiny notes server with one resource template and one tool that edits a note. The client reads the note and opens a listen stream for its URI. Then it edits the note and re-reads it when the change event arrives. The code uses version 2 of the official Python SDK (pip install mcp) and runs the server in memory so you need only one file.

```python
import anyio
from mcp import Client
from mcp.server.mcpserver import Context, MCPServer

mcp = MCPServer("notes")
NOTES = {"todo": "buy milk"}


@mcp.resource("notes://{name}", mime_type="text/plain")
def read_note(name: str) -> str:
    return NOTES[name]


@mcp.tool()
async def edit_note(name: str, text: str, ctx: Context) -> str:
    """Replace the text of a note."""
    NOTES[name] = text
    await ctx.notify_resource_updated(f"notes://{name}")
    return f"{name} saved"


async def main():
    async with Client(mcp) as client:
        first = await client.read_resource("notes://todo")
        print("first read:", first.contents[0].text)

        async with client.listen(resource_subscriptions=["notes://todo"]) as sub:
            await client.call_tool("edit_note", {"name": "todo", "text": "buy milk and bread"})
            async for event in sub:
                print("changed:", event.uri)
                fresh = await client.read_resource(event.uri)
                print("re-read:", fresh.contents[0].text)
                break


anyio.run(main)
```

```text
first read: buy milk
changed: notes://todo
re-read: buy milk and bread
```

ctx.notify_resource_updated on the server publishes the change event. client.listen with resource_subscriptions opens the subscriptions/listen stream and each event it yields has the uri that changed. The event does not contain the new text. That is why the client calls read_resource again.

### 6.2 Intermediate example

A shop server exposes stock levels for three items. The client caches all three and listens to all three URIs. Two sales happen and the client re-reads only the two resources whose events arrive. The third cached value is left alone.

```python
import anyio
from mcp import Client
from mcp.server.mcpserver import Context, MCPServer

mcp = MCPServer("shop")
STOCK = {"rice": 40, "dal": 25, "oil": 12}


@mcp.resource("stock://{item}", mime_type="text/plain")
def stock(item: str) -> str:
    return f"{item}: {STOCK[item]} bags"


@mcp.tool()
async def sell(item: str, bags: int, ctx: Context) -> str:
    """Record a sale and reduce stock."""
    STOCK[item] -= bags
    await ctx.notify_resource_updated(f"stock://{item}")
    return f"sold {bags} {item}"


async def main():
    uris = [f"stock://{name}" for name in STOCK]
    async with Client(mcp) as client:
        cache = {}
        for uri in uris:
            cache[uri] = (await client.read_resource(uri)).contents[0].text

        async with client.listen(resource_subscriptions=uris) as sub:
            await client.call_tool("sell", {"item": "rice", "bags": 5})
            await client.call_tool("sell", {"item": "oil", "bags": 2})

            reread = 0
            async for event in sub:
                cache[event.uri] = (await client.read_resource(event.uri)).contents[0].text
                reread += 1
                if reread == 2:
                    break

        print(f"re-read {reread} of {len(uris)} resources")
        for uri, text in cache.items():
            print(uri, "->", text)


anyio.run(main)
```

```text
re-read 2 of 3 resources
stock://rice -> rice: 35 bags
stock://dal -> dal: 25 bags
stock://oil -> oil: 10 bags
```

This is the main benefit of change events over polling. With polling the client would read all three resources on every tick even when nothing changed.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A coding assistant subscribes to the currently open file's resource automatically re-reading it whenever the file changes on disk keeping the AI model's context always up to date without unnecessary polling.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete example adds a small client side cache. Each entry keeps the text a short SHA-256 hash of the text and a local version counter. A server may send a change event even when a save wrote the same text again so the cache compares hashes and bumps the version only when the content really changed.

```python
import hashlib

import anyio
from mcp import Client
from mcp.server.mcpserver import Context, MCPServer

mcp = MCPServer("docs")
DOCS = {"policy": "Refunds within 7 days"}


@mcp.resource("docs://{name}", mime_type="text/plain")
def read_doc(name: str) -> str:
    return DOCS[name]


@mcp.tool()
async def save_doc(name: str, text: str, ctx: Context) -> str:
    """Save a document. Every save sends a change event even if the text is the same."""
    DOCS[name] = text
    await ctx.notify_resource_updated(f"docs://{name}")
    return "saved"


class ResourceCache:
    def __init__(self, client):
        self.client = client
        self.entries = {}

    async def load(self, uri):
        result = await self.client.read_resource(uri)
        text = result.contents[0].text
        digest = hashlib.sha256(text.encode()).hexdigest()[:12]
        old = self.entries.get(uri)
        if old and old["hash"] == digest:
            return f"{uri} unchanged, still version {old['version']}"
        version = old["version"] + 1 if old else 1
        self.entries[uri] = {"text": text, "hash": digest, "version": version}
        return f"{uri} is now version {version} ({digest})"


async def main():
    uri = "docs://policy"
    async with Client(mcp) as client:
        cache = ResourceCache(client)
        print(await cache.load(uri))

        async with client.listen(resource_subscriptions=[uri]) as sub:
            for text in ["Refunds within 7 days", "Refunds within 10 days"]:
                await client.call_tool("save_doc", {"name": "policy", "text": text})
                event = await anext(aiter(sub))
                print(await cache.load(event.uri))

        print("cached text:", cache.entries[uri]["text"])


anyio.run(main)
```

```text
docs://policy is now version 1 (cd2c48bac9c1)
docs://policy unchanged, still version 1
docs://policy is now version 2 (4cea487dbf5b)
cached text: Refunds within 10 days
```

### 7.2 Code explanation

- ResourceCache.load reads the resource and hashes its text. The hash acts as the version identity of the content.
- If the new hash equals the cached hash the cache reports unchanged and keeps the old version number. This filters out events that did not change anything.
- The first save wrote the same text so the cache stayed at version 1. The second save changed the text so the cache moved to version 2.
- anext(aiter(sub)) waits for exactly one event. This keeps the demo in step with each save. A real host would keep one loop running over the stream for the whole session.

### 7.3 Best coding practices

- Subscribe only to resources the host genuinely needs to keep current.
- Always re-read a resource after its change event because the event carries only the URI.
- Keep a hash or a lastModified value next to cached content so you can tell a real change from a repeated save.
- Check the server's capabilities first and fall back to timed re-reads when subscriptions are not supported.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK version 2. On the server Context.notify_resource_updated publishes a change event. On the client Client.listen opens a subscriptions/listen stream. Client.subscribe_resource still exists for 2025 era servers but is deprecated.
- The official TypeScript SDK which offers the same subscribe and notify building blocks for Node.js servers and clients.
- Pub-sub systems such as Redis. The Python SDK lets a server plug in its own SubscriptionBus so change events can fan out across several server replicas.

### 8.2 Frameworks

Hosts differ in how much of this they support. Some re-read attached resources when they get a change event and others ignore resource subscriptions completely. Test the host you target before you rely on change events reaching the model.

### 8.3 Tools

MCP Inspector shows the notifications a server sends in its history panel. This makes it easy to check that a change event fires when you edit the underlying data.

### 8.4 When to use each

Subscribe to a resource when its data really changes during a session such as an open file or a live dashboard. Skip subscriptions for static resources such as a fixed README.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Versioning notifications let a host stay current without constant wasteful polling.
- Subscriptions scale efficiently notifying only about resources a client has actually expressed interest in.

### 9.2 Drawbacks

- Not every server supports subscriptions so a client cannot always rely on change events.
- Delivery has no replay. If the stream drops the client must listen again and re-read every resource it cares about because events sent during the gap are lost.
- Managing subscriptions and a cache adds bookkeeping compared to simply reading resources when needed.

### 9.3 Trade-offs

Versioning trades some subscription management complexity for significantly better freshness guarantees without constant polling.

### 9.4 Common mistakes

- Assuming a change event carries the new content instead of treating it as a signal to re-read.
- Confusing notifications/resources/list_changed (the list of resources changed) with a change to one resource's content.
- Subscribing to every discovered resource and flooding the host with events it never uses.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice subscribes selectively only to resources genuinely needed to stay current rather than subscribing to everything by default.

### 10.2 Optimization techniques

Unsubscribe from a resource once it is no longer relevant avoiding unnecessary notification traffic.

### 10.3 Performance recommendations

Rely on subscription-based notifications instead of polling since polling wastes resources checking resources that have not actually changed.

---

## 11. Real Company Usage

### 11.1 The MCP specification

The 2025 versions of the specification define resources/subscribe and resources/unsubscribe plus the notifications/resources/updated message behind the resources.subscribe capability. Protocol version 2026-07-28 replaces the subscribe and unsubscribe pair with one subscriptions/listen request whose response is the stream of events.

### 11.2 The official Python SDK

Version 2 of the Python SDK implements the new model. Client.listen opens the stream and the server side SubscriptionBus can be backed by Redis or another pub-sub system so a change on one replica reaches clients connected to another.

### 11.3 Kubernetes

Kubernetes solves the same problem for cluster objects. Every object carries a resourceVersion and clients use the watch API to receive change events instead of polling. Controllers then fetch or update the current object.

### 11.4 HTTP ETags

The web's answer for clients that must poll is the ETag header. A client sends If-None-Match with the ETag it already has and the server replies 304 Not Modified when nothing changed. A content hash in an MCP client cache plays the same role.

### 11.5 Google Cloud Firestore

Firestore offers realtime listeners. A client attaches a listener to a document and receives a snapshot whenever it changes. This is the same subscribe then react pattern applied to a database.

### 11.6 Git

Git identifies every version of a file by a hash of its content. Two identical contents always get the same hash. The cache in section 7 uses the same idea to decide whether a resource really changed.

### 11.7 Production architecture

A typical production host keeps a cache of resources attached to the conversation and subscribes only to those. It re-reads on each change event and listens again with a full refresh whenever the stream drops.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server that sends a change notification when a resource updates and a client that reacts by re-reading it.

### 12.2 Step-by-step implementation

1. Build a server exposing a resource backed by a file on disk.
2. Watch the file for changes and call notify_resource_updated with the resource URI when it changes.
3. Write a client that reads the resource and opens a listen stream for its URI.
4. Edit the file and confirm the client receives an event and re-reads the updated content.
5. Stop and restart the server and make sure the client listens again and refreshes its cache.

### 12.3 Production-ready approach

A production-ready approach subscribes selectively and always re-reads a resource after its change event. It also handles a dropped stream by listening again and refreshing everything it caches.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a host acting on stale cached content because it never subscribed or because its listen stream dropped silently and was never reopened.

### 13.2 Debugging techniques

When an AI model seems to reason based on outdated information check whether the relevant resource's subscription and re-read logic is actually working.

### 13.3 Monitoring

Track how many URIs each session listens to and how many change events arrive per minute. A sudden drop to zero events often means the stream died.

### 13.4 Logging

Log every subscription notification and subsequent re-read making staleness-related issues much easier to trace.

### 13.5 Security

Ensure a client can only subscribe to resources it is actually authorized to read covered further in resource security in the next lesson.

### 13.6 Cost optimization

Subscription-based notifications avoid the wasted cost of constant polling for resources that rarely actually change.

---

## 14. Summary

### 14.1 Key takeaways

- Resource versioning tracks content changes over time so a host knows when data it read earlier is stale.
- A change event (notifications/resources/updated) names the changed URI. It never carries the new content.
- Clients subscribed with resources/subscribe in the 2025 protocol versions. From 2026-07-28 they use one subscriptions/listen stream.
- Subscriptions scale far better than a host polling every resource.

### 14.2 Important points to remember

- A change event is a signal to re-read and not the new content itself.
- Keep a hash or lastModified value in the cache to spot real changes.
- Events are not replayed so a dropped stream means listen again and refresh.
- The next lesson covers resource security which is access control for read-only data.

### 14.3 Quick revision

Resource versioning tracks content changes over time using subscriptions and change events so a host knows exactly when to re-read stale content. The event names the URI and the client reads it again. The next lesson covers resource security which is access control for read-only data.

