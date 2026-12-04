# Dynamic Resources

*AI Engineer › MCP › MCP Resources* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/dynamic-resources

The previous lesson covered static resources fixed content that rarely changes. This lesson covers dynamic resources the opposite case where content gets computed fresh every single time it is read.

![A file://log.txt resource whose content is computed fresh on each read](../images/dynamic-resources/1785825817369-813638845.png)

*A dynamic resource builds its content at the moment it is read.*

---

## 1. Introduction

### 1.1 What is it?

A dynamic resource is one whose content is computed fresh on each read reflecting current potentially changing state rather than a fixed value.

### 1.2 Why does it exist?

Dynamic resources exist for data that genuinely changes over time like a live log file or current system status where a static fixed value would quickly become stale and incorrect.

### 1.3 Why should you learn it?

A lot of the data an AI model needs is live: open tickets today's orders the tail of a log or the current state of a deployment. Knowing how to serve such data correctly and cheaply is a core skill for building a useful MCP server.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A live weather report is generated fresh every time you check it unlike a printed almanac with fixed historical data. A dynamic resource works like the live weather report generating fresh content on every single read.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI application checking a system's current status needs genuinely current data not a fixed snapshot from when the server first started making a dynamic resource essential here.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Serving stale fixed content for data that actually changes would give an AI model an inaccurate picture of the current state of the world.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Dynamic resource | A resource whose content is computed fresh on each read |
| Live computation | Generating a resource's content at the moment it is requested |
| Freshness | How up to date a resource's content is relative to the underlying data |

### 3.2 Fundamental principles

When a client reads a dynamic resource the server runs its underlying function live generating fresh content for that specific read.

![A client sending a read request the server running a function live and fresh content being returned](../images/dynamic-resources/1785825063180-333622127.png)

*Read request then the function runs then fresh content comes back.*

### 3.3 Important components

- Live computation covered in this lesson as the defining property of a dynamic resource.
- Common dynamic resource examples covered here as real practical use cases.
- The performance cost covered here as a trade-off dynamic resources introduce.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A server registers a resource backed by a function instead of a fixed value.
> - A client sends a resources/read request for that URI.
> - The server runs the function at that moment. It may query a database read a file or call another service.
> - The fresh content is returned to the client.
> - If the client asked to be told about changes the server can later send a notifications/resources/updated message so the client knows to read again.

### 4.2 Internal processing

Common dynamic resource examples include a current log tail live system status and current file contents each reflecting state that genuinely changes over time.

![Current log tail live system status and current file contents as dynamic resource examples](../images/dynamic-resources/1785825064805-624626051.png)

*Log tails live status and current file contents are common dynamic resources.*

### 4.3 Data flow

A static resource requires no per-read computation while a dynamic resource requires real computation on every single read a meaningful performance difference.

![A static resource with no per-read computation compared with a dynamic resource requiring real computation every read](../images/dynamic-resources/1785825066306-906075380.png)

*Static content costs nothing per read. Dynamic content costs work on every read.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dynamic resource on the server typically pulls from a live backend data source like a database or a running process to produce its fresh content on each read.

![A host connecting through a client to a server exposing a dynamic resource backed by a live backend data source](../images/dynamic-resources/1785825067853-442142133.png)

*A dynamic resource usually pulls from a live backend such as a database.*

### 5.2 Component interaction

- The previous lesson covered static resources the contrasting simpler pattern.
- The next lesson covers resource templates which add placeholders to the URI so one function can serve a whole family of resources.
- Resource versioning later in this module looks at how changing content can be tracked over time.

### 5.3 Scalability considerations

Every read of a dynamic resource costs real work on the server. If many clients read the same resource often a short time based cache in front of the expensive call keeps load under control. The complete example in section 7 does exactly that.

### 5.4 Where it fits in production

Most production resources exposing genuinely live data like current status or recent activity are implemented as dynamic resources.

---

## 6. Examples

### 6.1 Beginner example

A kitchen display server with a resource that builds the list of pending orders on every read. The script adds an order between two reads.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("kitchen")

pending_orders = ["masala dosa", "filter coffee"]


@mcp.resource("kitchen://orders/pending")
def pending() -> str:
    """Orders the kitchen has not started yet, built fresh on every read"""
    return f"{len(pending_orders)} pending: " + ", ".join(pending_orders)


async def main():
    async with Client(mcp) as client:
        result = await client.read_resource("kitchen://orders/pending")
        print(result.contents[0].text)

        pending_orders.append("idli vada")

        result = await client.read_resource("kitchen://orders/pending")
        print(result.contents[0].text)


asyncio.run(main())
```

```text
2 pending: masala dosa, filter coffee
3 pending: masala dosa, filter coffee, idli vada
```

The second read shows three orders because the function ran again and saw the updated list.

### 6.2 Intermediate example

A resource that returns the last three lines of a log file. The file is read from disk on every request so new log lines appear on the next read.

```python
import asyncio
import tempfile
from pathlib import Path

from mcp import Client
from mcp.server.mcpserver import MCPServer

LOG_FILE = Path(tempfile.mkdtemp()) / "app.log"
LOG_FILE.write_text("10:00:01 INFO server started\n10:00:05 INFO payment 501 ok\n")

mcp = MCPServer("log-server")


@mcp.resource("logs://app/tail", mime_type="text/plain")
def log_tail() -> str:
    """Last 3 lines of the application log, read from disk on every request"""
    lines = LOG_FILE.read_text().splitlines()
    return "\n".join(lines[-3:])


async def main():
    async with Client(mcp) as client:
        first = await client.read_resource("logs://app/tail")
        print(first.contents[0].text)
        print("---")

        with LOG_FILE.open("a") as f:
            f.write("10:00:09 ERROR payment 502 timed out\n")
            f.write("10:00:12 INFO payment 503 ok\n")

        second = await client.read_resource("logs://app/tail")
        print(second.contents[0].text)


asyncio.run(main())
```

```text
10:00:01 INFO server started
10:00:05 INFO payment 501 ok
---
10:00:05 INFO payment 501 ok
10:00:09 ERROR payment 502 timed out
10:00:12 INFO payment 503 ok
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production monitoring server exposes a dynamic resource returning current system health metrics giving a connected AI model an always up to date view of the system's actual current state.

---

## 7. Code Implementation

### 7.1 Complete implementation

A production style dynamic resource for a payments team. The handler is async because the real data would come from a database or an HTTP call. Results are cached for two seconds so a burst of reads hits the backend once. A tool that changes the queue clears the cache and calls ctx.notify_resource_updated so listening clients know to read again.

```python
import asyncio
import json
import time

from mcp import Client
from mcp.server.mcpserver import Context, MCPServer

mcp = MCPServer("ops-status")

QUEUE = {"pending": 3, "failed": 0}
CACHE_SECONDS = 2.0
_cache = {"value": None, "at": 0.0}
backend_calls = 0


async def fetch_queue_stats() -> dict:
    """Stand in for a slow database or HTTP call."""
    global backend_calls
    backend_calls += 1
    await asyncio.sleep(0.05)
    return dict(QUEUE)


@mcp.resource("status://payments/queue", mime_type="application/json")
async def payment_queue() -> str:
    """Live payment queue stats, cached for at most 2 seconds"""
    now = time.monotonic()
    if _cache["value"] is None or now - _cache["at"] > CACHE_SECONDS:
        stats = await fetch_queue_stats()
        stats["checked_at"] = time.strftime("%H:%M:%S")
        _cache["value"] = json.dumps(stats)
        _cache["at"] = now
    return _cache["value"]


@mcp.tool()
async def mark_failed(count: int, ctx: Context) -> str:
    """Move payments from pending to failed and tell clients the queue changed."""
    QUEUE["pending"] -= count
    QUEUE["failed"] += count
    _cache["value"] = None
    await ctx.notify_resource_updated("status://payments/queue")
    return "queue updated"


async def main():
    async with Client(mcp) as client:
        for _ in range(3):
            await client.read_resource("status://payments/queue")
        print("backend calls after 3 quick reads:", backend_calls)

        async with client.listen(resource_subscriptions=["status://payments/queue"]) as sub:
            await client.call_tool("mark_failed", {"count": 2})
            async for event in sub:
                print("change event for:", event.uri)
                break

        result = await client.read_resource("status://payments/queue")
        data = json.loads(result.contents[0].text)
        print("pending:", data["pending"], "failed:", data["failed"])
        print("backend calls now:", backend_calls)


if __name__ == "__main__":
    asyncio.run(main())
```

```text
backend calls after 3 quick reads: 1
change event for: status://payments/queue
pending: 1 failed: 2
backend calls now: 2
```

### 7.2 Code explanation

- payment_queue is an async resource handler. The SDK awaits it on every read.
- The two second cache means three quick reads caused only one backend call. Tune the window to how fresh the data must be.
- mark_failed changes data so it is a tool. It clears the cache and calls ctx.notify_resource_updated with the URI.
- client.listen opens a stream of change events in SDK 2 and the protocol version it uses (2026-07-28). Older protocol versions used a resources/subscribe request instead. In both cases the server sends a resource updated notification and the client reads the resource again.

### 7.3 Best coding practices

- Use a dynamic resource whenever the data changes and freshness matters.
- Make slow handlers async and put a short cache in front of expensive backends.
- Send a resource updated notification whenever you know the data changed instead of making clients poll.
- Keep the handler free of side effects. Reading must never change the data.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCPServer in the official Python SDK (called FastMCP in SDK 1.x). Any function registered with @mcp.resource() runs on every read and can be sync or async.
- Database drivers and HTTP clients such as asyncpg or httpx used inside the handler to fetch live data.

### 8.2 Frameworks

To a client a dynamic resource looks exactly like a static one. Hosts decide when to read it again. Some read it once when the user attaches it and others refresh it when the server sends a change notification.

### 8.3 Tools

MCP Inspector can confirm a resource is genuinely dynamic by reading it multiple times and observing changing results.

### 8.4 When to use each

Use a dynamic resource whenever content needs to reflect current changing state and a static resource for genuinely fixed data.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Dynamic resources always reflect current up to date state.
- They let a server expose genuinely live data as easily accessible context.

### 9.2 Drawbacks

- Dynamic resources require real computation on every read adding latency compared to a static resource.
- A slow or expensive computation inside a dynamic resource can noticeably delay a read request.

### 9.3 Trade-offs

Dynamic resources trade the efficiency of static content for the accuracy of always up to date current data.

### 9.4 Common mistakes

- Making a resource unnecessarily dynamic when its underlying data genuinely never changes.
- Putting slow or expensive computation directly inside a dynamic resource causing every read to be noticeably slow.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses dynamic resources specifically for data that genuinely changes reserving static resources for genuinely fixed content.

### 10.2 Optimization techniques

Consider lightweight caching with a short expiry for a dynamic resource that is read frequently but does not need to be perfectly real-time.

### 10.3 Performance recommendations

Keep the work inside a dynamic resource fast. The client waits for the handler to finish so a slow query delays the whole turn. Make I/O bound handlers async so one slow read does not block other requests.

---

## 11. Real Company Usage

### 11.1 GitHub MCP server

GitHub's official MCP server serves repository file contents through resource templates. The content is fetched from GitHub at read time so it always reflects the requested branch or commit.

### 11.2 Postgres reference server

The archived Postgres reference server built each table schema resource by querying the database when it was read so schema changes showed up without a restart.

### 11.3 Everything reference server

The Everything test server supports subscriptions and sends update notifications for its sample resources on a timer. Client developers use it to test change handling.

### 11.4 VS Code

VS Code can add MCP resources as chat context. When a server sends change notifications the client can refresh what it holds instead of keeping a stale copy.

### 11.5 MCP Inspector

MCP Inspector lets you read a resource repeatedly and see server notifications. That makes it easy to confirm a resource is really dynamic.

### 11.6 Production architecture

A typical production server carefully identifies which resources genuinely need to be dynamic balancing freshness against the added computational cost.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server exposing a dynamic resource and confirm its content changes across multiple reads.

### 12.2 Step-by-step implementation

1. Define a dynamic resource returning the current timestamp.
2. Read this resource multiple times with a short delay between each read through MCP Inspector.
3. Confirm each read returns a different up to date value.
4. Compare this behavior directly against the static resource built in the previous lesson.

### 12.3 Production-ready approach

A production-ready approach carefully weighs freshness needs against computational cost using caching where appropriate for frequently read dynamic resources.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a slow computation inside a dynamic resource causing every read to noticeably delay the AI model's response.

### 13.2 Debugging techniques

When a resource read is unexpectedly slow check whether its underlying computation is doing more work than necessary on every single call.

### 13.3 Monitoring

Track read latency specifically for dynamic resources since it directly reflects the cost of their underlying live computation.

### 13.4 Logging

Log the computation time for dynamic resource reads making it easier to spot ones that have become unexpectedly slow.

### 13.5 Security

A dynamic handler talks to live systems so give it only the permissions it needs. Use a read only database user and never build a query from client supplied text. Templates covered next add client supplied values to the URI and need even stricter validation.

### 13.6 Cost optimization

Cache dynamic resource results briefly where appropriate balancing freshness needs against the cost of repeated computation.

---

## 14. Summary

### 14.1 Key takeaways

- A dynamic resource computes its content fresh on every single read.
- It is well suited to genuinely changing data like live status or current file contents.
- Dynamic resources trade some computational cost for always up to date accuracy.

### 14.2 Important points to remember

- Keep computation inside a dynamic resource fast since it runs on the critical path of every read.
- Use static resources instead for genuinely fixed data to avoid unnecessary overhead.
- The next lesson covers resource templates generating many related URIs dynamically.

### 14.3 Quick revision

A dynamic resource computes its content fresh on every read well suited to genuinely changing data at the cost of real computation on each request. The next lesson covers resource templates generating many related URIs dynamically.

