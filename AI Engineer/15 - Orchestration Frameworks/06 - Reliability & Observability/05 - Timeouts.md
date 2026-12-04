# Timeouts in MCP

*AI Engineer › Orchestration Frameworks › Reliability & Observability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/orchestration-frameworks/timeouts

The previous lesson covered reconnection strategies for a lost connection. This lesson covers timeouts: how a client decides that one request has taken too long and should be treated as failed. Timeouts are often the signal that starts a reconnect so the two work together.

![A request sent starting a timer succeeding if the response arrives in time or resulting in a timeout error if the timer expires first](../images/timeouts/1785824036797-555640475.png)

*A timeout is a race between the response and a timer.*

---

## 1. Introduction

### 1.1 What is it?

A timeout is the longest time a client will wait for something before it gives up. In MCP the usual one is the request timeout: how long to wait for the response to a request such as tools/call. There are also lower level timeouts in the transport such as how long an HTTP client waits to connect or between two pieces of a streamed reply.

### 1.2 Why does it exist?

A request can fail in silence. The server may hang inside a tool or the network path may break without an error or a proxy may swallow the reply. Without a timeout the client waits forever and the user sees a spinner that never stops. The MCP specification says implementations should set timeouts on all requests they send for exactly this reason.

### 1.3 Why should you learn it?

Wrong timeouts cause real pain. Too short and slow but healthy tools fail for no reason. Too long and a user waits minutes for something that died long ago. Some defaults are also surprising. The Python SDK sets no request timeout unless you choose one. That makes picking timeouts on purpose an important skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Waiting on hold for customer support you eventually decide enough is enough and hang up rather than waiting forever. A timeout gives a client this same sensible cutoff deciding to stop waiting after a reasonable amount of time.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A finance assistant calls a report tool that sometimes hangs when the warehouse database is locked. With no timeout the chat freezes and the user refreshes the page and starts again. Meanwhile the old call keeps holding a database connection. A 60 second timeout with a clear message and a cancellation sent to the server would have fixed both problems.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a timeout a single unresponsive request can silently block an entire application since the client has no built-in way to know it should stop waiting.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Request timeout | The longest the client waits for the response to one MCP request |
| Timeout error | The error raised when the timer wins. In the Python SDK it is an MCPError with code -32001 (REQUEST_TIMEOUT) |
| Cancellation | A notifications/cancelled message the client sends so the server can stop work nobody is waiting for |
| Timeout budget | A timeout chosen for one kind of operation based on how long it really takes |
| Connect timeout | How long to wait to open a network connection |
| Read timeout | How long to wait between pieces of data on an open connection such as events on an SSE stream |

### 3.2 Fundamental principles

A timeout that is too short fails slow but healthy requests. One that is too long leaves callers waiting for something that has already failed. The right value comes from measuring how long the operation really takes and adding headroom.

![A too short timeout failing legitimate slow requests and a too long timeout leaving callers waiting needlessly](../images/timeouts/1785824044852-505920020.png)

*Too short fails healthy calls. Too long keeps users waiting.*

### 3.3 Important components

- The timeout value for each kind of request.
- The timeout error that tells the caller what happened.
- Cancellation so the server stops wasted work.
- Progress notifications so long jobs can show they are alive.
- Transport timeouts underneath such as HTTP connect and read limits.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client sends a request and starts a timer for it.
> - If the response arrives first the call succeeds normally.
> - If the timer fires first the client stops waiting and raises a timeout error.
> - The client sends notifications/cancelled with the request id so the server can stop the work. Any late response is ignored.
> - The application decides what to do next: show an error or try a fallback or retry later if the call is safe to repeat.

### 4.2 Internal processing

Different operations need different budgets. Listing tools should take well under a second so a few seconds is plenty. A normal tool call may need 10 to 30 seconds. A long job such as building a report needs either a long timeout with progress updates or a design where the tool starts the job and returns at once so the client can check on it later.

![A timeout budget with discovery using a short timeout a simple tool call using a medium timeout and a long-running tool using a long timeout or streaming](../images/timeouts/1785824047216-654265840.png)

*Fast calls get short budgets and long jobs get progress or long budgets.*

### 4.3 Data flow

Layers must agree. If a tool queries a database with a 30 second limit the client timeout for that tool should be a little longer such as 35 seconds. The server can then report a clean database timeout error. If the client gives up first the user only sees a vague client timeout and the server keeps working on a result nobody will read.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a real system timeouts stack up: the host then any proxy or gateway then the MCP server then the database or API behind it. Each outer layer should wait slightly longer than the layer inside it. A proxy with a 60 second idle limit in front of a tool that takes 90 seconds will cut the call however the client is set.

![A client timeout that should exceed a server-side timeout for the same operation](../images/timeouts/1785824054545-860634086.png)

*Each outer layer waits a little longer than the layer it calls.*

### 5.2 Component interaction

- The previous lesson's reconnection strategy often starts when a request or health check times out.
- Progress notifications from Module 4 let a long running tool show it is still working.
- The next lesson covers keep-alive which stops idle connections from being cut by proxies and helps spot dead ones.
- Async tools in Module 7 cover the start the job and check later design for very long work.

### 5.3 Scalability considerations

Every request that waits holds memory and often a connection or a database handle. Requests that wait far too long pile up under load and can exhaust a server. Good timeouts plus cancellation free those resources quickly when something goes wrong.

### 5.4 Where it fits in production

Production clients set timeouts on purpose for every kind of request and log every timeout. Production servers also put timeouts on their own outgoing calls to databases and APIs so a slow backend cannot hang a tool forever.

---

## 6. Examples

### 6.1 Beginner example

A server with one fast tool and one slow tool that takes 5 seconds. It prints a line to stderr if its work is cancelled. Save it as slow_server.py.

```python
import sys

import anyio
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("reports")


@mcp.tool()
async def quick_lookup(city: str) -> str:
    """Return the store count for a city."""
    return f"{city}: 14 stores"


@mcp.tool()
async def monthly_report(month: str) -> str:
    """Build a sales report. This one is slow."""
    try:
        await anyio.sleep(5)
    except anyio.get_cancelled_exc_class():
        print(f"server: monthly_report({month}) was cancelled", file=sys.stderr)
        raise
    return f"Report for {month} is ready"


if __name__ == "__main__":
    mcp.run()
```

The client sets a 30 second default for all requests and a 2 second limit for the slow call:

```python
import asyncio
import sys
import time

from mcp import Client, MCPError, StdioServerParameters

params = StdioServerParameters(command=sys.executable, args=["slow_server.py"])


async def main():
    async with Client(params, read_timeout_seconds=30) as client:
        result = await client.call_tool("quick_lookup", {"city": "Pune"})
        print(result.content[0].text)
        start = time.perf_counter()
        try:
            await client.call_tool("monthly_report", {"month": "2026-10"}, read_timeout_seconds=2)
        except MCPError as exc:
            print(f"gave up after {time.perf_counter() - start:.1f} s: {exc}")
        await asyncio.sleep(0.5)
        result = await client.call_tool("quick_lookup", {"city": "Indore"})
        print("connection still usable:", result.content[0].text)


asyncio.run(main())
```

```text
server: monthly_report(2026-10) was cancelled
Pune: 14 stores
gave up after 2.0 s: Request 'tools/call' timed out
connection still usable: Indore: 14 stores
```

Three things happened. The call failed after exactly 2 seconds with a clear error. The SDK sent notifications/cancelled so the server stopped its work (the server line comes from its stderr and may print before or after the client lines). The connection stayed healthy and the next call worked. A timeout on one request is not a reason to drop the whole connection.

### 6.2 Intermediate example

For long work the better answer is progress updates. This tool reports progress after each quarter and the client prints each update as it arrives. Save it as progress_server.py.

```python
import anyio
from mcp.server.mcpserver import Context, MCPServer

mcp = MCPServer("reports")


@mcp.tool()
async def yearly_report(year: int, ctx: Context) -> str:
    """Build a report one quarter at a time and report progress."""
    for quarter in range(1, 5):
        await anyio.sleep(1)
        await ctx.report_progress(quarter, 4, f"Q{quarter} done")
    return f"Report for {year} is ready"


if __name__ == "__main__":
    mcp.run()
```

```python
import asyncio
import sys

from mcp import Client, StdioServerParameters

params = StdioServerParameters(command=sys.executable, args=["progress_server.py"])


async def on_progress(progress: float, total: float | None, message: str | None) -> None:
    print(f"progress {progress:.0f}/{total:.0f}: {message}")


async def main():
    async with Client(params) as client:
        result = await client.call_tool(
            "yearly_report",
            {"year": 2026},
            read_timeout_seconds=10,
            progress_callback=on_progress,
        )
        print(result.content[0].text)


asyncio.run(main())
```

```text
progress 1/4: Q1 done
progress 2/4: Q2 done
progress 3/4: Q3 done
progress 4/4: Q4 done
Report for 2026 is ready
```

The user sees the job moving instead of a frozen screen. The MCP specification allows a client to reset its timer each time progress arrives but it should still enforce a maximum total time. The TypeScript SDK has options for this (resetTimeoutOnProgress and maxTotalTimeout). In Python you set one budget that covers the whole call as above.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support assistant uses 5 seconds for tools/list and 15 seconds for lookup tools and 120 seconds with progress for a bulk export tool. Its MCP server limits database queries to 10 seconds. When the database slows down users get a clean error from the server within 10 seconds. The client limits only fire when the server itself is stuck.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small timeout policy: a default for all requests plus a budget per tool. It turns a timeout into a clear log line and returns None so the caller can choose a fallback. It uses slow_server.py from section 6.1.

```python
import asyncio
import sys
import time

from mcp import Client, MCPError, StdioServerParameters
from mcp.types import REQUEST_TIMEOUT

DEFAULT_TOOL_TIMEOUT = 15.0
TOOL_TIMEOUTS = {
    "quick_lookup": 5.0,
    "monthly_report": 3.0,
}

params = StdioServerParameters(command=sys.executable, args=["slow_server.py"])


async def call_with_budget(client: Client, tool: str, args: dict):
    budget = TOOL_TIMEOUTS.get(tool, DEFAULT_TOOL_TIMEOUT)
    start = time.perf_counter()
    try:
        result = await client.call_tool(tool, args, read_timeout_seconds=budget)
    except MCPError as exc:
        if exc.code != REQUEST_TIMEOUT:
            raise
        elapsed = time.perf_counter() - start
        print(f"{tool}: timed out after {elapsed:.1f} s (budget {budget:.0f} s)")
        return None
    print(f"{tool}: ok in {time.perf_counter() - start:.2f} s")
    return result


async def main():
    async with Client(params, read_timeout_seconds=DEFAULT_TOOL_TIMEOUT) as client:
        await call_with_budget(client, "quick_lookup", {"city": "Jaipur"})
        await call_with_budget(client, "monthly_report", {"month": "2026-11"})
        await call_with_budget(client, "quick_lookup", {"city": "Surat"})


asyncio.run(main())
```

```text
quick_lookup: ok in 0.03 s
monthly_report: timed out after 3.0 s (budget 3 s)
quick_lookup: ok in 0.00 s
```

The server's stderr also shows server: monthly_report(2026-11) was cancelled. The 3 second budget for monthly_report is deliberately too small to show a failure. In real code budgets come from measured durations.

### 7.2 Code explanation

- read_timeout_seconds on Client sets the default limit for every request on that connection. Passing it to call_tool overrides it for one call. In SDK 2 it is a number of seconds. SDK 1.x took a timedelta.
- Without read_timeout_seconds the Python SDK waits with no limit. Only the HTTP transport has its own defaults (30 seconds for most operations and 300 seconds between SSE events).
- A timeout raises MCPError with code REQUEST_TIMEOUT (-32001). Checking the code is more reliable than reading the message text.
- When the timer fires the SDK sends notifications/cancelled. Cancelling the call yourself with asyncio.wait_for has the same effect in SDK 2.
- Other MCPError codes are raised again because they are real errors and not timeouts.

### 7.3 Best coding practices

- Set an explicit timeout on every request. Never rely on an unlimited wait.
- Base each budget on measured durations such as the 99th percentile plus headroom.
- Make the client timeout slightly longer than the server's own limits for the same work.
- Use progress notifications or a start then poll design for long jobs instead of a huge timeout.
- Keep the connection after a single request times out. Only repeated failures suggest the connection itself is bad.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The MCP Python SDK: read_timeout_seconds on Client and ClientSession and per call_tool. The TypeScript SDK: a timeout option per request (60 seconds by default) plus resetTimeoutOnProgress and maxTotalTimeout.
- anyio.fail_after and asyncio.timeout for timing out any block of async code.
- httpx (httpx2 in SDK 2) for connect and read and write and pool timeouts on HTTP transports.

### 8.2 Frameworks

Agent frameworks expose their own timeout settings for MCP servers. The OpenAI Agents SDK MCP server classes accept a client session timeout. LangChain's MCP adapters accept timeout settings in each server's connection configuration. Check these defaults because they may be shorter than your slowest tool.

### 8.3 Tools

Record the duration of every tool call in your logs or tracing so you can pick budgets from real data. MCP Inspector lets you set a request timeout and is handy for checking how long a tool really takes.

### 8.4 When to use each

Use a few seconds for discovery calls such as tools/list. Use tens of seconds for normal tools. For anything over a minute use progress updates with a generous total limit or a tool that starts a job and returns a job id to check later.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- No request can hang the application forever.
- Cancellation frees server resources held by abandoned work.
- Clear timeout errors are easy to log and alert on.

### 9.2 Drawbacks

- A budget that is too tight fails healthy but slow calls.
- Each kind of operation needs its own budget which takes measurement and upkeep.
- A timed out call may still have finished on the server so the client cannot assume nothing happened.

### 9.3 Trade-offs

Every timeout trades failing too early against waiting too long. Measure first and then pick the value that keeps false failures rare while keeping the worst wait acceptable to a user.

### 9.4 Common mistakes

- Leaving the Python SDK default of no request timeout in a production client.
- One timeout for everything from tools/list to a ten minute export.
- A client timeout shorter than the server's own limits for the same work.
- Treating a timed out call as if it never ran and resending an unsafe action.
- Forgetting proxies and gateways in the path that have their own idle limits.

---

## 10. Best Practices

### 10.1 Industry standards

Set explicit timeouts at every layer and make each outer layer slightly more patient than the one inside it. Cancel abandoned work. Use progress or async job patterns for long tasks.

### 10.2 Optimization techniques

Review timeout budgets with real data every few months. Tools get slower as data grows and a budget that once fit can start failing healthy calls.

### 10.3 Performance recommendations

Prefer progress notifications to very long silent waits. Users accept a long job much better when they can see it moving and proxies are less likely to cut an active stream.

---

## 11. Real Company Usage

### 11.1 Google

Gemini CLI lets you set a timeout in milliseconds for each MCP server in its settings file and uses a long default for tool calls.

### 11.2 OpenAI

The OpenAI Agents SDK MCP server classes take a client_session_timeout_seconds setting that limits how long each request to the server may take.

### 11.3 Anthropic

Claude Code reads an MCP_TIMEOUT environment variable for server startup and an MCP_TOOL_TIMEOUT variable for tool calls so users can raise limits for slow servers.

### 11.4 MCP SDKs

The official TypeScript SDK applies a 60 second default request timeout and can reset it on progress up to a maximum. The Python SDK leaves the request timeout to you and applies HTTP level defaults only.

### 11.5 Amazon

Amazon API Gateway has an integration timeout that defaults to 29 seconds for REST APIs. An MCP server behind it must finish or stream before that limit.

### 11.6 Microsoft

Azure Application Gateway and Azure Front Door have their own request timeouts that apply to MCP servers deployed behind them. Long tools need those limits raised or need to stream.

### 11.7 Production architecture

A typical production client sets budgets per operation from measured data and cancels abandoned calls. It uses progress for long jobs and keeps every layer's timeout slightly longer than the layer it calls.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build the slow server and the timeout policy client from sections 6 and 7 and tune the budgets from measured durations.

### 12.2 Step-by-step implementation

1. Build a server with a fast tool and a slow tool that logs when it is cancelled.
2. Call both with no timeout and record how long each takes.
3. Set budgets per tool from those numbers and run again.
4. Shrink one budget below the real duration and confirm the timeout error and the cancellation on the server.
5. Add progress reporting to the slow tool and show progress in the client.

### 12.3 Production-ready approach

A production ready client has an explicit timeout on every request and budgets based on data. It cancels abandoned calls and uses progress for long work. Its timeouts line up with every proxy and backend in the path.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are calls that hang forever because no timeout was set and healthy calls that fail because a proxy or gateway in the middle has a shorter limit than anyone expected. Another is duplicate work because a timed out call was retried while the first attempt was still running.

### 13.2 Debugging techniques

When timeouts appear compare the configured budget with the measured duration of successful calls. If successful calls cluster just under the limit the budget is too tight. If calls fail at a round number like 30 or 60 seconds that does not match your setting look for a proxy or gateway timeout.

### 13.3 Monitoring

Track call duration percentiles and the timeout rate per tool. A rising 99th percentile warns you before timeouts start.

### 13.4 Logging

Log every timeout with the tool name and the budget and the elapsed time and the request id. The request id lets you find the matching cancellation in the server log.

### 13.5 Security

Timeouts on the server side protect against slow requests that tie up resources and against tools stuck on slow backends. Limit how long any single tool may run even when the client allows longer.

### 13.6 Cost optimization

Cancellation stops paid work such as database queries or model calls that nobody will read. Tight but fair budgets release resources sooner under failure.

---

## 14. Summary

### 14.1 Key takeaways

- A timeout is the longest a client waits for a response before treating the request as failed.
- Set budgets per operation from measured durations and make each outer layer slightly more patient than the one inside.
- On timeout the client should send a cancellation and keep the connection unless failures repeat.

### 14.2 Important points to remember

- The Python SDK has no request timeout unless you set read_timeout_seconds.
- Use progress notifications or async jobs instead of a very long silent timeout.
- A timed out call may still have run on the server.
- The next lesson covers keep-alive which stops healthy idle connections from being dropped.

### 14.3 Quick revision

A timeout limits how long a client waits for a response. Choose budgets per operation from real durations and line them up across every layer. Cancel abandoned work and use progress for long jobs. The next lesson covers keep-alive which stops idle but healthy connections from being dropped.

