# Dynamic Prompts

*AI Engineer › MCP › MCP Prompts* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/dynamic-prompts

The previous lesson covered prompt templates and their fixed structure. This lesson covers dynamic prompts examining how a template can pull in live current data at the exact moment it gets triggered.

![A prompt being triggered pulling live data at request time producing a message that reflects current state](../images/dynamic-prompts/1785827090054-839383979.png)

*A dynamic prompt is exactly this: content generated live at the moment of triggering rather than purely from fixed text.*

---

## 1. Introduction

### 1.1 What is it?

A dynamic prompt is a template whose content is computed when the client calls prompts/get. The handler can read live data such as a database query result or a log or the current date and put it into the messages it returns.

### 1.2 Why does it exist?

Dynamic prompts exist because some genuinely useful templates need to reflect current changing state not just fixed unchanging text.

### 1.3 Why should you learn it?

Many of the most useful prompts are dynamic. A status report or a summary of open tickets is only worth asking for if it reflects what is true right now.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A daily briefing document pulls in the actual current weather and news rather than reusing yesterday's content. A dynamic prompt works the same way pulling in genuinely current data every time it gets triggered.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A status report prompt template that always shows the same fixed numbers would quickly become useless since a status report is only valuable if it reflects the system's actual current state.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A purely static template cannot represent genuinely time-sensitive or state-dependent information limiting what kinds of prompts are practical without this dynamic capability.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Dynamic prompt | A template that pulls live data at the moment it is requested |
| Data source | Where a dynamic prompt pulls its live content from such as a database or an API |
| Freshness | How current the data in the returned messages is |
| Embedded resource | A message content block that carries a resource such as a file inside a prompt message |

### 3.2 Fundamental principles

A static template contains only fixed text while a dynamic prompt pulls in live data producing different content depending on when it gets triggered.

![A static template with fixed text only compared with a dynamic prompt pulling live data](../images/dynamic-prompts/1785827091920-11423374.png)

*This distinction is exactly what separates the basic template covered in the previous lesson from the dynamic capability this lesson adds on top.*

### 3.3 Important components

- The prompt handler which runs on every prompts/get call and builds the messages.
- Data sources such as databases and logs and APIs that the handler reads from.
- Freshness rules which decide whether the handler reads live every time or uses a short cache.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A user picks a prompt in the host and provides its arguments.
> - The client sends prompts/get to the server.
> - The server's prompt handler queries a live data source.
> - The fresh data is combined with the template's fixed wording.
> - The server returns the messages and the host adds them to the conversation so the model works from current state.

### 4.2 Internal processing

Common data sources include a database query and the current date and a recent activity log. A prompt can also return an embedded resource content block so a file or a record travels inside the message with its own URI.

![Database query current timestamp and recent activity log as dynamic prompt data sources](../images/dynamic-prompts/1785827093525-127192969.png)

*These are exactly the kinds of live sources a dynamic prompt commonly pulls from to produce genuinely current useful content.*

### 4.3 Data flow

A prompt called at 9 AM reflects that morning's state while the same prompt called at 5 PM reflects the state as of that afternoon instead.

![A prompt called at 9 AM reflecting 9 AM state and a prompt called at 5 PM reflecting 5 PM state](../images/dynamic-prompts/1785827095063-83547975.png)

*This freshness is exactly the value a dynamic prompt adds something a purely static template could never provide.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dynamic prompt handler on the server pulls from a live backend data source as part of generating its content.

![A host connecting through a client to a server dynamic prompt handler pulling from a live backend data source](../images/dynamic-prompts/1785827096673-935149771.png)

*This end-to-end view is exactly how a dynamic prompt fits within the broader architecture connecting all the way through to genuinely live changing data.*

### 5.2 Component interaction

- The next lesson covers prompt parameters which examine how to design inputs users reliably get right.
- This connects to dynamic resources covered in Module 6 which compute their content live in the same way.
- It also connects to prompt discovery later in this module. A server whose set of prompts changes at runtime can send notifications/prompts/list_changed so clients fetch the list again.

### 5.3 Scalability considerations

A dynamic prompt pulling from a slow data source adds that delay to every request. If many users run the same prompt a short cache of a few seconds or minutes can remove most of the load without making the data feel stale.

### 5.4 Where it fits in production

Production prompt libraries commonly include dynamic prompts specifically for status reports current summaries and other genuinely time-sensitive requests.

---

## 6. Examples

### 6.1 Beginner example

A plan_my_day prompt that includes today's date. The date is computed on each request so the message is different every day.

```python
import asyncio
from datetime import date

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("Planner Server")


@mcp.prompt()
def plan_my_day(focus: str) -> str:
    """Plan the rest of today around one focus area"""
    today = date.today()
    return f"Today is {today:%A %d %B %Y}. Plan my remaining working hours around: {focus}."


async def main() -> None:
    async with Client(mcp) as client:
        result = await client.get_prompt("plan_my_day", {"focus": "finishing the MCP lesson"})
        print(result.messages[0].content.text)


if __name__ == "__main__":
    asyncio.run(main())

```

Run on 30 November 2026 it printed the following. Your output shows the date you run it on.

```text
Today is Monday 30 November 2026. Plan my remaining working hours around: finishing the MCP lesson.
```

### 6.2 Intermediate example

A daily_status prompt that reads the latest rows from an activity table. Section 7 shows it in full and proves that the content changes when the data changes.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An on call team uses a status_report prompt that reads the last hour of deploys and alerts at the moment it is requested. The engineer gets a summary of what is true now instead of what was true when someone last updated a document.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable dynamic prompt with MCP Python SDK 2.x. It reads from an in-memory SQLite table. The script requests it once then adds a new row and requests it again.

```python
import asyncio
import sqlite3

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("Status Server")

db = sqlite3.connect(":memory:", check_same_thread=False)
db.execute("CREATE TABLE activity (at TEXT, event TEXT)")
db.executemany(
    "INSERT INTO activity VALUES (?, ?)",
    [("2026-11-30 09:10", "Deploy v2.4 to production"), ("2026-11-30 09:40", "Error rate rose to 2%")],
)


def fetch_recent_activity(limit: int = 5) -> list[tuple[str, str]]:
    rows = db.execute("SELECT at, event FROM activity ORDER BY at DESC LIMIT ?", (limit,))
    return list(reversed(rows.fetchall()))


@mcp.prompt()
def daily_status(team: str) -> str:
    """Ask for a status summary built from the latest activity log"""
    rows = fetch_recent_activity()
    activity = "\n".join(f"- {at} {event}" for at, event in rows)
    return f"Write a short status update for the {team} team using only this activity log:\n{activity}"


async def main() -> None:
    async with Client(mcp) as client:
        first = await client.get_prompt("daily_status", {"team": "payments"})
        print(first.messages[0].content.text)
        print("---")
        db.execute("INSERT INTO activity VALUES ('2026-11-30 10:05', 'Rolled back to v2.3')")
        second = await client.get_prompt("daily_status", {"team": "payments"})
        print(second.messages[0].content.text)


if __name__ == "__main__":
    asyncio.run(main())

```

Output:

```text
Write a short status update for the payments team using only this activity log:
- 2026-11-30 09:10 Deploy v2.4 to production
- 2026-11-30 09:40 Error rate rose to 2%
---
Write a short status update for the payments team using only this activity log:
- 2026-11-30 09:10 Deploy v2.4 to production
- 2026-11-30 09:40 Error rate rose to 2%
- 2026-11-30 10:05 Rolled back to v2.3
```

### 7.2 Code explanation

- fetch_recent_activity runs a real query each time so the prompt always reflects the table as it is now.
- The second request shows the new row without any change to the prompt code. That is what makes the prompt dynamic.
- check_same_thread=False is needed because the SDK runs plain def handlers in a worker thread. A real server would use a connection pool or an async driver instead.
- The fixed wording stays the same and only the activity list changes.

### 7.3 Best coding practices

- Only make a prompt dynamic when its content needs to reflect changing state.
- Keep the data fetch fast since it adds directly to the time before the user sees anything.
- Limit how much live data you include. Five recent rows help the model while five thousand waste tokens.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The MCP Python SDK's @mcp.prompt() decorator which runs your function on every request so any computed content is dynamic. Async functions are supported for I/O heavy fetches.
- Database drivers and HTTP clients used inside the handler to read live data.
- The official TypeScript SDK where the prompt callback can also be async.

### 8.2 Frameworks

Host applications treat static and dynamic prompts the same way since freshness is a server side detail. The client just sends prompts/get and shows the returned messages.

### 8.3 Tools

MCP Inspector can confirm a prompt is genuinely dynamic by triggering it multiple times and observing changing results.

### 8.4 When to use each

Use a dynamic prompt whenever content needs to reflect current changing state and a purely static template for genuinely fixed unchanging text.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Dynamic prompts always reflect current up to date state.
- They let a prompt library cover genuinely time-sensitive or state-dependent request types.

### 9.2 Drawbacks

- Dynamic prompts add real latency from their underlying data fetch on every trigger.
- A slow or unreliable data source directly affects how reliably the prompt itself performs.

### 9.3 Trade-offs

Dynamic prompts trade some added latency and complexity for genuinely current accurate content.

### 9.4 Common mistakes

- Making a prompt unnecessarily dynamic when its content genuinely never changes.
- Using a slow unreliable data source that makes the prompt itself feel sluggish or unreliable.

---

## 10. Best Practices

### 10.1 Industry standards

Use dynamic prompts for time sensitive or state dependent requests such as status reports and ticket summaries. Keep everything else static because static prompts are faster and easier to test.

### 10.2 Optimization techniques

Cache underlying data briefly where safe to do so balancing freshness needs against the cost of repeated queries.

### 10.3 Performance recommendations

Keep the data fetch inside a dynamic prompt as fast as possible since it adds directly to the user-perceived latency of triggering it.

---

## 11. Real Company Usage

### 11.1 Official reference servers

The everything reference server in the MCP GitHub organisation shows prompts whose handlers build messages from their arguments and can embed resources. It is a good place to see the message shapes a dynamic prompt can return.

### 11.2 Database servers

Database MCP servers can offer prompts that read the current table schema at request time and ask the model to analyse it. The prompt stays correct even after the schema changes.

### 11.3 Issue trackers

An issue tracker server can expose a triage prompt that loads the open issues assigned to the user at the moment it is requested. This is a common pattern rather than a feature of one product.

### 11.4 On call teams

On call teams can build a handover prompt that pulls the last shift's alerts and deploys so the next engineer gets a live summary.

### 11.5 Cloud consoles

A server that wraps a cloud provider's API can offer a cost review prompt that reads this month's spend at request time. The live numbers are what make the request useful.

### 11.6 Code editors

Inside an editor a prompt can read the current branch and the failing test output and ask the model to explain the failure. The repository state changes every minute so the prompt must be dynamic.

### 11.7 Production architecture

A typical production prompt library marks which prompts are dynamic and gives each one a time budget and a cache policy. Static prompts need neither.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a dynamic prompt that pulls in live data and confirm its content changes across multiple triggers.

### 12.2 Step-by-step implementation

1. Create a small SQLite table with a few activity rows.
2. Write a prompt that reads the latest rows and puts them in the message.
3. Request the prompt through MCP Inspector or a Python client.
4. Insert a new row and request it again. Confirm the new row appears.
5. Add a 30 second cache and confirm a third request inside that window shows the cached rows.

### 12.3 Production-ready approach

A production-ready approach weighs freshness against latency. It uses a short cache for prompts many users call and sets a timeout on the data fetch so a slow backend cannot hang the prompt.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is caching a dynamic prompt's output forever by computing the data at import time. For example writing today = date.today() at module level freezes the date at server start.

### 13.2 Debugging techniques

When a prompt feels slow time the data fetch separately from the template formatting. The fetch is almost always the bottleneck.

### 13.3 Monitoring

Track generation latency specifically for dynamic prompts since it directly reflects the cost of their underlying data fetch.

### 13.4 Logging

Log the data fetch time for every dynamic prompt trigger making it easier to spot ones that have become unexpectedly slow.

### 13.5 Security

Validate any arguments used in the data fetch. Use parameterised queries as in the example and never build SQL from raw argument text. Also check that the user is allowed to see the data the prompt pulls in.

### 13.6 Cost optimization

Cache dynamic prompt data briefly where appropriate balancing freshness needs against the cost of repeated fetches.

---

## 14. Summary

### 14.1 Key takeaways

- A dynamic prompt computes its content on every prompts/get call.
- It suits time sensitive or state dependent request types.
- It trades some latency for current and accurate content.

### 14.2 Important points to remember

- Keep the underlying data fetch fast since it adds directly to the prompt's generation time.
- Use a purely static template instead for genuinely fixed unchanging text.
- The next lesson covers prompt parameters designing inputs users reliably get right.

### 14.3 Quick revision

A dynamic prompt pulls in live data at the moment it is requested. It suits time sensitive or state dependent requests at the cost of some added latency. The next lesson covers prompt parameters and how to design inputs users reliably get right.

