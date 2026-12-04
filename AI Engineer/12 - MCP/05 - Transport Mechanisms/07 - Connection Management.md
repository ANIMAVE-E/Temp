# Connection Management in MCP

*AI Engineer › MCP › Transport Mechanisms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/connection-management

The previous two lessons covered remote and local MCP servers. This lesson covers connection management: how a host opens its connections to those servers and keeps track of their health and reuses them and closes them cleanly. The ideas apply to both stdio and HTTP connections.

![A connection pool with healthy and idle connections](../images/connection-management/1785824676958-797395341.png)

*A host keeps track of every connection it owns.*

---

## 1. Introduction

### 1.1 What is it?

Connection management is the code in a host or client that owns each MCP connection for its whole life. It decides when to connect and keeps a record of each connection's state. It notices when a connection has died or gone quiet. It reuses healthy connections and shuts every connection down cleanly when the host exits.

### 1.2 Why does it exist?

A connection is not fire and forget. A stdio server can crash. A remote server can restart and forget your session. A Wi-Fi drop can leave an HTTP stream that looks open but carries nothing. Without management the first sign of trouble is a user's tool call failing or hanging with no clear reason.

### 1.3 Why should you learn it?

A real host such as an IDE assistant holds connections to five or ten servers for hours. Most reliability bugs in MCP hosts come from connections: leaked server processes and stale sessions and calls sent to a dead server. Good connection management turns these into clear states that the host can show and recover from.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A car needs regular maintenance checks to catch problems before they cause a breakdown on the road. A connection needs similar active management health checks and monitoring to catch problems before they cause a failed request.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support assistant connects to a ticket server and a docs server. It opens a fresh connection for every question. Each connect starts a process or does an HTTP handshake and then the MCP setup so answers take seconds longer than needed. When the ticket server crashes the assistant keeps sending calls to it and agents see random errors.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Reusing one long lived connection per server removes the repeated setup cost. Tracking each connection's state lets the host stop using a broken one at once and hand it to the reconnection logic covered in the next lesson.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Connection | One client talking to one server over one transport. In MCP each client holds exactly one connection to one server |
| Connection state | Where a connection is in its life: connecting or connected or degraded or closed |
| Health check | A cheap request sent only to confirm the server still answers. Handshake era MCP versions have a ping request for this |
| Degraded connection | A connection that may look open but is no longer working reliably |
| HTTP connection pool | A set of reused TCP and TLS connections kept by the HTTP library under a Streamable HTTP client |
| Exit stack | A Python AsyncExitStack that records every async with context opened so they can all be closed together |

### 3.2 Fundamental principles

Every connection moves through a small set of states: idle then connecting then connected. From connected it may become degraded when checks fail and finally closed. The host should always know which state each connection is in and act on it.

![Idle connecting connected degraded and closed as connection lifecycle states](../images/connection-management/1785823726286-518852357.png)

*A connection moves from idle to connecting to connected and may become degraded before it closes.*

### 3.3 Important components

- A registry of connections: one entry per configured server with its client object and its state.
- Health detection: transport errors such as a closed pipe plus optional periodic health checks with a timeout.
- Reuse: one long lived connection per server instead of connecting for each call. For HTTP the HTTP library also pools the underlying TCP connections.
- Cleanup: closing every connection in reverse order so no server process or HTTP session is left behind.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - At startup the host creates one client per configured server and marks it connecting.
> - It runs the MCP setup (the initialize handshake in versions up to 2025-11-25) and marks the connection connected.
> - Tool calls reuse that connection. If a call fails because the transport closed the host marks the connection degraded at once.
> - A background check sends a cheap request with a timeout every 30 to 60 seconds. A failure or a timeout also marks the connection degraded.
> - A degraded connection gets no new calls. The host hands it to its reconnection logic (next lesson).
> - At shutdown the host closes every connection which stops stdio processes and ends HTTP sessions.

### 4.2 Internal processing

For MCP the thing you keep and reuse is the session to each server. A host does not usually open several MCP sessions to the same server. Pooling happens one level down: a Streamable HTTP client's HTTP library keeps TCP and TLS connections open and reuses them across requests so each call skips the network handshake.

![A connection pool with connection 1 in use connection 2 idle and ready and connection 3 in use](../images/connection-management/1785823727831-94552729.png)

*Some connections are busy and some are idle and ready to reuse.*

### 4.3 Data flow

A health check is a request whose only job is to get an answer. In the handshake era MCP versions (2024-11-05 up to 2025-11-25) either side can send a ping request and the other must reply with an empty result straight away. The keep-alive lesson at the end of this module covers ping in depth.

![A client sending a periodic ping to a server the server responding with a pong and the client confirming the connection is healthy](../images/connection-management/1785823729414-719786542.png)

*A health check is a cheap request that the server answers at once.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Detecting a problem is only half the job. A detected failure should move the connection to degraded and trigger recovery. It should not leave the client broken and silent.

![A lost connection detected by a health check triggering a reconnection strategy](../images/connection-management/1785823730978-159616415.png)

*A failed check leads to recovery and not silence.*

### 5.2 Component interaction

- The next lesson covers reconnection strategies: what to do once a connection is marked degraded.
- The session lifecycle lesson in Module 2 described initialize and operate and shutdown. Connection management is the code that drives that lifecycle.
- The timeouts and keep-alive lessons later in this module cover the two main tools for spotting a silent connection.
- The multi-server support lesson in Module 11 builds a client that manages many servers at once.

### 5.3 Scalability considerations

Each connection costs something: a process for stdio and an open session plus sockets for HTTP. A host with many servers should connect lazily (only when a server's tools are first needed) or close connections that sit unused for a long time. A backend that serves many users should share one connection per server where the server allows it and not open one per user request.

### 5.4 Where it fits in production

Every MCP host has a connection layer even when it is hidden. Desktop hosts show it as a status dot next to each server. Backend agents use it to keep warm connections to remote servers between requests.

---

## 6. Examples

### 6.1 Beginner example

Start with why reuse matters. This script makes five tool calls to a local stdio server twice: once connecting for every call and once reusing one client. The server is flaky_server.py from section 7.1.

```python
import asyncio
import sys
import time

from mcp import Client, StdioServerParameters

params = StdioServerParameters(command=sys.executable, args=["flaky_server.py", "docs"])


async def connect_per_call(n: int) -> float:
    start = time.perf_counter()
    for i in range(n):
        async with Client(params) as client:
            await client.call_tool("echo", {"text": str(i)})
    return time.perf_counter() - start


async def reuse_one(n: int) -> float:
    start = time.perf_counter()
    async with Client(params) as client:
        for i in range(n):
            await client.call_tool("echo", {"text": str(i)})
    return time.perf_counter() - start


async def main():
    print(f"connect per call: {await connect_per_call(5):.2f} s")
    print(f"reuse one client: {await reuse_one(5):.2f} s")


asyncio.run(main())
```

```text
connect per call: 1.74 s
reuse one client: 0.44 s
```

Your numbers will differ but the gap will not. Connecting per call pays for a new Python process and the MCP setup every time. Reuse pays once. For a remote server the extra cost per connect is network round trips and TLS instead of a process start.

### 6.2 Intermediate example

The connection manager in section 7.1 marks connections degraded. Here is what it prints when one of two servers crashes in the middle of a session:

```text
states: {'docs': 'connected', 'tickets': 'connected'}
hello from docs
crash call failed: Connection closed
tickets: health check failed (MCPError: Connection closed)
states: {'docs': 'connected', 'tickets': 'degraded'}
tickets is degraded; not sending echo
states: {'docs': 'closed', 'tickets': 'closed'}
```

Two things are worth noticing. The docs connection stays healthy while tickets fails so one bad server does not take down the host. Once tickets is degraded the manager refuses new calls with a clear message instead of letting them hang.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An IDE assistant connects to six servers when a project opens. Each server shows a status in the settings panel. When the local database server crashes its status turns to error and its tools disappear from the model's tool list. The other five keep working and the user can restart the failed one with one click.

---

## 7. Code Implementation

### 7.1 Complete implementation

First a small test server with a tool that crashes the process on purpose. Save it as flaky_server.py.

```python
import os
import sys

from mcp.server.mcpserver import MCPServer

mcp = MCPServer(sys.argv[1] if len(sys.argv) > 1 else "flaky")


@mcp.tool()
def echo(text: str) -> str:
    """Echo the text back."""
    return text


@mcp.tool()
def crash() -> str:
    """Exit the server process at once to simulate a crash."""
    os._exit(1)


if __name__ == "__main__":
    mcp.run()
```

Now a connection manager that opens one client per server and tracks state and runs a health check with a timeout and closes everything at the end. Save it as manager.py and run it.

```python
import asyncio
import sys
import warnings
from contextlib import AsyncExitStack

import anyio
from mcp import Client, MCPDeprecationWarning, StdioServerParameters

warnings.filterwarnings("ignore", category=MCPDeprecationWarning)


class ConnectionManager:
    def __init__(self, servers: dict[str, StdioServerParameters]):
        self.servers = servers
        self.clients: dict[str, Client] = {}
        self.state: dict[str, str] = {}
        self.stack = AsyncExitStack()

    async def __aenter__(self):
        await self.stack.__aenter__()
        for name, params in self.servers.items():
            self.state[name] = "connecting"
            client = Client(params, mode="legacy")
            self.clients[name] = await self.stack.enter_async_context(client)
            self.state[name] = "connected"
        return self

    async def __aexit__(self, *exc):
        await self.stack.aclose()
        for name in self.state:
            self.state[name] = "closed"

    async def check(self, name: str, timeout: float = 5.0) -> bool:
        try:
            with anyio.fail_after(timeout):
                await self.clients[name].send_ping()
        except Exception as exc:
            self.state[name] = "degraded"
            print(f"{name}: health check failed ({type(exc).__name__}: {exc})")
            return False
        self.state[name] = "connected"
        return True

    async def call(self, name: str, tool: str, args: dict):
        if self.state.get(name) != "connected":
            raise RuntimeError(f"{name} is {self.state.get(name)}; not sending {tool}")
        return await self.clients[name].call_tool(tool, args)


def server(name: str) -> StdioServerParameters:
    return StdioServerParameters(command=sys.executable, args=["flaky_server.py", name])


async def main():
    async with ConnectionManager({"docs": server("docs"), "tickets": server("tickets")}) as cm:
        print("states:", cm.state)
        result = await cm.call("docs", "echo", {"text": "hello from docs"})
        print(result.content[0].text)
        try:
            await cm.call("tickets", "crash", {})
        except Exception as exc:
            print("crash call failed:", exc)
        for name in cm.clients:
            await cm.check(name)
        print("states:", cm.state)
        try:
            await cm.call("tickets", "echo", {"text": "are you there?"})
        except RuntimeError as exc:
            print(exc)
    print("states:", cm.state)


asyncio.run(main())
```

### 7.2 Code explanation

- AsyncExitStack keeps every open Client so __aexit__ can close them all in reverse order. That stops every server process even when an error is raised.
- The state dict is the single source of truth. call() refuses to use a connection that is not connected.
- check() sends a ping inside anyio.fail_after so a server that never answers counts as a failure after 5 seconds instead of hanging forever.
- mode="legacy" makes the client use the initialize handshake (protocol 2025-11-25 here) where ping exists. SDK 2 can also negotiate the newer 2026-07-28 protocol which removes ping. That is why the SDK marks send_ping deprecated and the script silences the warning. With that newer protocol use a cheap real request or transport errors and timeouts as your health signal.
- On stdio the crash was noticed at once because the pipe closed. Over HTTP a dead network path can stay silent which is where periodic checks and timeouts earn their keep.

### 7.3 Best coding practices

- Keep one long lived connection per server and reuse it.
- Open connections with async with or an exit stack so cleanup always runs.
- Put a timeout on every health check and every call.
- Give every degraded connection a defined next step: reconnect or show an error or disable its tools. Never leave it in limbo.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs. In Python Client and ClientSession manage one connection each and ClientSessionGroup manages several servers and merges their tools.
- httpx (httpx2 in Python SDK 2) which pools HTTP connections under the Streamable HTTP client.
- anyio for timeouts and task groups around connection code.

### 8.2 Frameworks

Agent frameworks wrap this for you. The OpenAI Agents SDK has MCP server classes that connect once and can cache the tool list. LangChain's MultiServerMCPClient in langchain-mcp-adapters manages connections to several servers.

### 8.3 Tools

Host logs are the main tool. Claude Desktop and VS Code log each server's start and stop and errors. MCP Inspector shows the connection status and lets you send a ping by hand.

### 8.4 When to use each

A short script that makes one or two calls can open a connection and close it. Anything long running such as a host or an agent backend or a chat app needs a real connection manager with reuse and state tracking and health checks.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reuse removes repeated setup cost from every call.
- Clear states make failures visible and recoverable.
- Proper cleanup prevents leaked processes and orphaned server sessions.

### 9.2 Drawbacks

- Health checks add a little traffic and code.
- Long lived connections hold resources even when idle.

### 9.3 Trade-offs

Connection management trades a small amount of code and background traffic for much faster calls and failures that are detected early and handled clearly.

### 9.4 Common mistakes

- Connecting for every tool call.
- Never checking health so the first sign of a dead server is a user facing error.
- Health checks with no timeout which hang exactly when the server is in trouble.
- Forgetting cleanup so stdio server processes keep running after the host exits.
- Opening a connection in one asyncio task and closing it in another which anyio based SDKs do not allow.

---

## 10. Best Practices

### 10.1 Industry standards

Mature hosts keep one connection per server and show its status to the user. They detect failures from transport errors and timeouts and close everything cleanly on exit.

### 10.2 Optimization techniques

Connect lazily to servers that are rarely used. Cache each server's tool list and refresh it only when the server sends a list changed notification. Close connections that have been idle for a long time.

### 10.3 Performance recommendations

Run health checks every 30 to 60 seconds and not every few seconds. Real calls already prove a connection is healthy so a check is only needed when the connection has been quiet.

---

## 11. Real Company Usage

### 11.1 Google

Gemini CLI lists each configured server with its connection status through its /mcp command so users can see which servers are connected.

### 11.2 OpenAI

The OpenAI Agents SDK connects to each MCP server once per agent run and offers a cache_tools_list option so it does not refetch the tool list for every step.

### 11.3 Anthropic

Claude Desktop starts each configured server when it launches and shows failed servers in its settings with their log files for debugging.

### 11.4 LangChain

LangChain's MultiServerMCPClient connects to several servers over stdio or HTTP and exposes their tools to an agent as one combined list.

### 11.5 Amazon

Amazon Bedrock AgentCore Gateway sits between agents and many tools and manages the connections to them on the agent's behalf.

### 11.6 Microsoft

VS Code shows each MCP server's state in its server list and lets users start and stop and restart servers and read their output logs.

### 11.7 Production architecture

A typical host has one connection manager. It keeps one client per server with a state for each. It runs light health checks on idle connections and passes degraded ones to a reconnect routine. It closes everything on shutdown.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build the connection manager from section 7 and use it with two servers. Crash one and confirm the other keeps working.

### 12.2 Step-by-step implementation

1. Build flaky_server.py with a normal tool and a crash tool.
2. Build the manager with one client per server and a state for each.
3. Measure connect per call against reuse with the script from section 6.1.
4. Crash one server and confirm its state becomes degraded while the other stays connected.
5. Add a background task that runs check() for idle connections every 30 seconds.
6. Confirm no server processes are left running after the script exits (ps on macOS or Linux).

### 12.3 Production-ready approach

A production ready manager tracks state per server and reuses connections. It puts timeouts on every check and call. It logs every state change and closes all connections on shutdown.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are leaked stdio processes after the host exits and calls that hang forever on a dead HTTP connection. Another is a cached client object that is reused after its session was closed which fails with a confusing closed resource error.

### 13.2 Debugging techniques

When calls fail now and then log the connection state just before each call. If failures cluster after idle periods suspect a proxy or server timeout on idle connections (see the keep-alive lesson). If they follow server restarts suspect stale sessions (see the next lesson).

### 13.3 Monitoring

Track per server: current state and time spent degraded and health check failures and reconnect count. A server that flaps between connected and degraded needs attention even if users rarely notice.

### 13.4 Logging

Log every state change with the server name and the reason such as connected or degraded because of a ping timeout or closed at shutdown. These lines make connection problems easy to trace later.

### 13.5 Security

When a connection is reused for a long time its credentials may expire. Refresh tokens before they run out and treat a 401 as a reason to re-authenticate and not as a dead server.

### 13.6 Cost optimization

Reuse cuts process starts and TLS handshakes. Closing idle connections frees server memory and lets remote servers scale down.

---

## 14. Summary

### 14.1 Key takeaways

- Connection management owns each MCP connection from connect to close and tracks its state.
- Reuse one long lived connection per server. HTTP pooling happens underneath in the HTTP library.
- Detect failures from transport errors and timed health checks and stop using degraded connections at once.

### 14.2 Important points to remember

- Every health check and call needs a timeout.
- Always close connections through async with or an exit stack.
- ping exists in the handshake era protocol versions but is removed in the 2026-07-28 revision.
- The next lesson covers reconnection strategies for degraded connections.

### 14.3 Quick revision

Connection management keeps one reusable connection per server and tracks whether it is connected or degraded or closed. It detects failures through transport errors and timed health checks and cleans up every connection on exit. The next lesson covers reconnection strategies: how to recover once a connection is marked degraded.

