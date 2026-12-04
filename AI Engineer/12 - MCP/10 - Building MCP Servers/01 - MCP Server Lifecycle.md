# MCP Server Lifecycle

*AI Engineer › MCP › Building MCP Servers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-server-lifecycle

Module 9 covered context management in depth. Module 10 now shifts to the practical side of building MCP servers. It starts with the server lifecycle which is the full sequence of stages every server moves through from start to exit.

![A server moving through start registering capabilities listening for connections handling requests and shutdown](../images/mcp-server-lifecycle/1785828647572-413061120.png)

*The server lifecycle from the moment it starts to the moment it shuts down.*

---

## 1. Introduction

### 1.1 What is it?

The server lifecycle is the sequence of stages a server moves through. There are two views of it. The process view is startup, active and shutdown. The connection view comes from the MCP specification and has three phases for every client connection: initialization where the two sides agree on a version and capabilities, operation where normal requests flow, and shutdown where the connection is closed.

### 1.2 Why does it exist?

A lifecycle model gives server developers a clear picture of what must happen and in what order. It tells you where to load configuration, where to open and close shared resources and what a client is allowed to send at each point.

### 1.3 Why should you learn it?

This lesson opens a module about the practical mechanics of building servers. The lifecycle is the frame that the next lessons fill in: initialization, capability declaration, registration of resources, tools and prompts, and graceful shutdown.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant opening for the day follows a clear sequence unlocking doors preparing the kitchen and then serving customers before eventually closing up at night. A server's lifecycle follows this same kind of clear ordered sequence.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A server that starts handling requests before it has finished registering its capabilities could give clients an incomplete or incorrect picture of what it actually offers.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A clear lifecycle model helps a developer reason about exactly what state a server is in at any given moment and what operations are safe to perform at each stage.

---

## 3. Core Concepts

### 3.1 Key terminology

| Stage | What Happens |
|---|---|
| Startup | The process loads configuration, registers its tools, resources and prompts and opens shared resources |
| Initialization phase | Per connection: the client sends initialize, the server replies with version and capabilities, the client sends notifications/initialized |
| Active or operation | The server answers requests such as tools/list and tools/call |
| Shutdown | The connection closes, the server stops taking new work, cleans up and exits |

### 3.2 Fundamental principles

A server's lifecycle moves through three broad stages: startup, active and shutdown. Inside the active stage each client connection runs its own initialization, operation and shutdown phases. A stdio server usually serves one client so the two views line up. An HTTP server can serve many connections during one process lifetime.

![A server lifecycle made up of startup active and shutdown stages](../images/mcp-server-lifecycle/1785828651307-777652896.png)

*Startup, active and shutdown: the frame the rest of this module fills in.*

### 3.3 Important components

- Startup which this lesson introduces and the next lesson covers in depth.
- The active stage where the server does its real work for each connected client.
- Shutdown which this lesson introduces and the last lesson of this module covers in depth.
- The lifespan hook in the Python SDK which is the one place to run code at startup and at shutdown.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The process starts, loads configuration and the decorators register every tool, resource and prompt.
> - mcp.run() starts the transport and runs the startup half of the lifespan.
> - A client connects and completes the initialize handshake.
> - The server is active and answers requests until the client disconnects or a stop signal arrives.
> - The lifespan cleanup runs, shared resources are closed and the process exits.

### 4.2 Internal processing

The startup stage involves loading configuration, registering capabilities, opening shared resources and binding the chosen transport. For stdio that means reading stdin and writing stdout. For Streamable HTTP it means listening on a port.

![A server loading configuration registering capabilities and binding transport during startup](../images/mcp-server-lifecycle/1785828652796-455658473.png)

*The startup sequence which the next lesson covers in depth.*

### 4.3 Data flow

The specification also defines how a connection ends. On stdio the client closes the server's stdin and waits for the process to exit. If it does not exit in time the client sends SIGTERM and finally SIGKILL. On HTTP the client closes its connections and can send a DELETE request to end its session. Your server must handle both cleanly.

![Module 9 complete covering context management windows through long-running sessions and Module 10 starting with building mcp servers beginning with server lifecycle](../images/mcp-server-lifecycle/1785828649569-890146544.png)

*This module covers the practical mechanics of building a real MCP server.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Inside a server the transport receives messages, the session tracks the initialize state and a dispatcher routes each request to a handler. The lifespan wraps all of this so its startup code runs before the first message and its cleanup runs after the last.

![A host connecting through a client to a server lifecycle manager coordinating startup active and shutdown stages](../images/mcp-server-lifecycle/1785828654731-169112038.png)

*Where the lifecycle fits in the MCP architecture.*

### 5.2 Component interaction

- The next lesson covers server initialization which is the startup sequence in much greater depth.
- This connects to server architecture in Module 3 which introduced the transport, registry and dispatcher this lifecycle coordinates.
- It connects to the initialization handshake in Module 4 which is the first phase of every connection.
- It also connects to graceful shutdown at the end of this module which covers the final stage in depth.

### 5.3 Scalability considerations

A predictable lifecycle makes a server easier to scale. When startup is quick and shutdown is clean an orchestrator can add and remove copies of the server safely.

### 5.4 Where it fits in production

Every production MCP server follows this same lifecycle whether deployed as a simple local script or a complex horizontally scaled service.

---

## 6. Examples

### 6.1 Beginner example

A simple stdio server that logs its startup and shutdown to stderr through a lifespan. Three JSON-RPC lines were piped into it and then stdin was closed. The output shows every stage in order: startup, the initialize result, a tool call during the active stage, and then shutdown when stdin closed.

```python
import logging
import sys
from contextlib import asynccontextmanager

from mcp.server.mcpserver import MCPServer

logging.basicConfig(stream=sys.stderr, level=logging.WARNING, format="%(message)s")
log = logging.getLogger("lifecycle")
log.setLevel(logging.INFO)


@asynccontextmanager
async def lifespan(server: MCPServer):
    log.info("startup: server is ready")
    try:
        yield {}
    finally:
        log.info("shutdown: cleaning up")


mcp = MCPServer("demo-server", lifespan=lifespan)


@mcp.tool()
def ping() -> str:
    """Confirm the server is active."""
    return "pong"


if __name__ == "__main__":
    mcp.run()
    log.info("stopped: process will exit now")
```

Input lines sent on stdin:

```json
{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"demo-client","version":"1.0.0"}}}
{"jsonrpc":"2.0","method":"notifications/initialized"}
{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"ping","arguments":{}}}
```

Combined stderr and stdout output:

```text
startup: server is ready
{"jsonrpc":"2.0","id":1,"result":{"capabilities":{"prompts":{"listChanged":false},"resources":{"listChanged":false,"subscribe":false},"tools":{"listChanged":false}},"protocolVersion":"2025-11-25","serverInfo":{"name":"demo-server","version":""}}}
{"jsonrpc":"2.0","id":2,"result":{"content":[{"text":"pong","type":"text"}],"isError":false,"structuredContent":{"result":"pong"}}}
shutdown: cleaning up
stopped: process will exit now
```

### 6.2 Intermediate example

Logging each stage safely. On a stdio server stdout carries the JSON-RPC messages so lifecycle messages must go to stderr. The first line below would break the protocol. The other two are safe and hosts collect them as logs.

```python
import logging
import sys

logging.basicConfig(stream=sys.stderr, level=logging.INFO)

print("Startup: registering capabilities")
print("Startup: registering capabilities", file=sys.stderr)
logging.info("Startup: registering capabilities")
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production server logs stage=startup with its tool count, stage=active once it is ready and stage=shutdown with the number of calls it served. Operators can read a server's whole life from its logs and spot one that restarts too often or never reaches active.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete server that tracks its own stage and counts calls during the active stage. The lifespan yields a small Stats object that every tool can reach. The script connects through the SDK's in-process client and makes three calls.

```python
import asyncio
import logging
import sys
import time
from collections.abc import AsyncIterator
from contextlib import asynccontextmanager
from dataclasses import dataclass, field

from mcp import Client
from mcp.server.mcpserver import Context, MCPServer

logging.basicConfig(stream=sys.stderr, level=logging.WARNING, format="%(message)s")
log = logging.getLogger("lifecycle")
log.setLevel(logging.INFO)


@dataclass
class Stats:
    started_at: float = field(default_factory=time.monotonic)
    calls: int = 0


@asynccontextmanager
async def lifespan(server: MCPServer) -> AsyncIterator[Stats]:
    log.info("stage=startup tools=%d", len(await server.list_tools()))
    stats = Stats()
    log.info("stage=active")
    try:
        yield stats
    finally:
        log.info("stage=shutdown calls=%d", stats.calls)


mcp = MCPServer("demo-server", lifespan=lifespan)


@mcp.tool()
def ping(ctx: Context) -> str:
    """Confirm the server is active."""
    stats: Stats = ctx.request_context.lifespan_context
    stats.calls += 1
    return f"pong {stats.calls}"


async def main():
    async with Client(mcp) as client:
        for _ in range(3):
            result = await client.call_tool("ping", {})
            log.info("client got %s", result.content[0].text)


if __name__ == "__main__":
    asyncio.run(main())
```

Output:

```text
stage=startup tools=1
stage=active
client got pong 1
client got pong 2
client got pong 3
stage=shutdown calls=3
```

### 7.2 Code explanation

- The lifespan logs stage=startup with the number of registered tools. Registration has already happened because the decorators ran at import time.
- Everything between yield and finally is the active stage. The Stats object lives exactly that long.
- The tool reaches Stats through ctx.request_context.lifespan_context so no global variable is needed.
- The finally block runs at shutdown even if the server stops because of an error.
- Logs go to stderr so the same file is safe to run over stdio with mcp.run().
- MCPServer is the version 2 name of the high level server. In version 1 it was FastMCP in mcp.server.fastmcp.

### 7.3 Best coding practices

- Keep startup focused on configuration and registration so the server becomes active quickly.
- Put setup and cleanup of shared resources in one lifespan instead of scattering them.
- Log lifecycle transitions to stderr and never to stdout on stdio servers.
- Make shutdown idempotent and quick so a host never has to escalate to SIGKILL.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK where MCPServer.run() drives the lifecycle and the lifespan argument hooks into startup and shutdown. It was named FastMCP in version 1.
- The official TypeScript SDK where you connect McpServer to a transport and close it to end the lifecycle.
- The low level Server in the Python SDK which also accepts a lifespan when you need full control.

### 8.2 Frameworks

Process managers and container orchestration platforms covered in Module 15 interact directly with a server's startup and shutdown lifecycle stages.

### 8.3 Tools

MCP Inspector can help verify a server's active stage is behaving correctly once startup completes.

### 8.4 When to use each

Rely on MCPServer and its lifespan for most servers. Use the low level Server only when you need custom transport handling or a hand written dispatcher.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A clear lifecycle model makes server behavior predictable and easy to reason about.
- Well-structured startup and shutdown stages make a server easier to operate reliably in production.

### 9.2 Drawbacks

- A poorly structured lifecycle can make it unclear when a server is genuinely ready to handle requests.
- Skipping proper shutdown handling can cause resource leaks or incomplete work when a server stops.

### 9.3 Trade-offs

Investing in clear lifecycle structure trades a small amount of upfront design effort for a much more predictable operable server.

### 9.4 Common mistakes

- Starting to accept requests before capability registration has actually completed.
- Ignoring the shutdown stage entirely risking incomplete cleanup when the server stops.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice follows a clear well-ordered lifecycle for every server: complete registration during startup handle requests reliably while active and clean up properly during shutdown.

### 10.2 Optimization techniques

Keep startup fast by deferring any non-essential work until after the server is already accepting requests.

### 10.3 Performance recommendations

Monitor how long a server spends in each lifecycle stage especially startup to catch performance regressions early.

---

## 11. Real Company Usage

### 11.1 MCP specification

The MCP specification has a lifecycle page that defines the initialization, operation and shutdown phases and the stdio shutdown order of closing stdin, then SIGTERM, then SIGKILL. Every SDK follows it.

### 11.2 Claude Desktop

Claude Desktop starts each configured stdio server when it launches and stops them when it quits. A server with a slow startup or a messy shutdown shows up quickly in its MCP logs.

### 11.3 MCP Inspector

MCP Inspector lets you connect and disconnect a server by hand so you can watch startup, the initialize handshake and shutdown one stage at a time.

### 11.4 Production architecture

A typical production server explicitly tracks its lifecycle stage using it to inform health checks and orchestration decisions.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a server that logs each of its lifecycle stage transitions clearly.

### 12.2 Step-by-step implementation

1. Build a simple server with one tool.
2. Log a message when startup begins and when it completes.
3. Log a message confirming the server has entered its active stage.
4. Log a final message when the server shuts down.

### 12.3 Production-ready approach

A production-ready approach makes every lifecycle transition observable through logging supporting reliable operation and debugging.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a print() that writes lifecycle messages to stdout on a stdio server. The host cannot parse it as JSON-RPC and the connection fails during initialization. Another is cleanup code placed after mcp.run() that never runs when the process is killed.

### 13.2 Debugging techniques

When a server behaves oddly right after starting check its stderr log. Confirm that startup finished, that initialize succeeded and that nothing was written to stdout.

### 13.3 Monitoring

Track startup duration and shutdown duration separately both useful signals for operational health.

### 13.4 Logging

Log every lifecycle stage transition clearly making it straightforward to understand a server's behavior from its logs alone.

### 13.5 Security

Ensure shutdown cleanup properly releases any sensitive resources or credentials the server was holding.

### 13.6 Cost optimization

A fast efficient startup stage reduces the resource cost of frequent server restarts in a dynamically scaled deployment.

---

## 14. Summary

### 14.1 Key takeaways

- The server lifecycle moves through startup, active and shutdown stages.
- Every client connection runs its own initialization, operation and shutdown phases as defined in the MCP specification.
- The lifespan hook is the right place for startup and shutdown work in the Python SDK.

### 14.2 Important points to remember

- Never write to stdout on a stdio server. Log lifecycle stages to stderr.
- Handle shutdown properly to avoid resource leaks or lost work.
- The next lesson covers server initialization which is the startup sequence in much greater depth.

### 14.3 Quick revision

The server lifecycle moves through startup, active and shutdown stages while each connection runs initialization, operation and shutdown phases. A lifespan keeps startup and cleanup in one place. The next lesson covers server initialization which is the startup sequence in much greater depth.

