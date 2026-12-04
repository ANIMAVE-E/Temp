# MCP Client

*AI Engineer › MCP › MCP Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/client

Module 1 covered why MCP exists the problems it solves its architecture workflow terminology and how it compares to other approaches. Module 2 now covers each core piece in technical depth starting with the client.

![A host connecting through a client to a server the client maintaining one dedicated connection](../images/client/1785824504320-76115256.png)

*This diagram shows the client sitting between the host and the server the role covered in this lesson.*

---

## 1. Introduction

### 1.1 What is it?

The MCP client is the component that maintains one dedicated connection to one MCP server handling the protocol details of sending requests and receiving responses.

### 1.2 Why does it exist?

The client exists so the host does not handle raw protocol messages itself. It hides message framing and request ids and version negotiation behind simple methods like call_tool. Keeping one client per server also means a crash in one server cannot confuse the state of another.

### 1.3 Why should you learn it?

Every MCP interaction passes through a client so understanding its exact responsibilities is essential before building or debugging any MCP-based system.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A translator at a business meeting handles the language details of talking to one specific foreign partner so the business team does not need to. The MCP client plays a similar role handling the protocol details of talking to one specific server.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Without a dedicated client abstraction a host application would need to implement raw protocol handling message framing and connection state tracking for every single server it connects to a significant amount of duplicated work.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The client is the piece that actually speaks MCP on the wire. When a tool call fails or hangs the cause is usually in the client: a setup that never finished or a timeout or a server that crashed. Knowing its job makes these problems easy to find.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Client | Maintains one connection to one server and speaks the MCP protocol |
| Session | The connection between one client and one server after setup has finished |
| Request | A message the client sends expecting a response |
| Response | The reply the client receives back from the server |
| Notification | A one way message with no id that expects no reply such as notifications/tools/list_changed |
| Capabilities | The optional features each side says it supports during setup |
| Client features | Sampling and roots and elicitation which a server can ask the client for |

### 3.2 Fundamental principles

The client sits between the host and the server connecting the two layers together.

![A host owning a client that connects to a server](../images/client/1785800402282-76528253.png)

*This middle position is exactly what defines the client's role translating host-level intent into protocol-level requests sent to the server.*

### 3.3 Important components

- Connection. The client owns one transport to one server: a child process over stdio or an HTTP connection.
- Setup. It agrees the protocol version and declares its own capabilities such as sampling and roots and elicitation.
- Requests and responses. It sends requests like tools/list and tools/call and matches replies by id.
- Client features. It answers requests that come from the server: sampling (use the host's model) and roots (which folders the server may use) and elicitation (ask the user for input).

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The host creates a client and points it at one server (a command to launch for stdio or a URL for Streamable HTTP).
> - The client opens the connection and agrees a protocol version and capabilities. In protocol versions up to 2025-11-25 this is the initialize request followed by the notifications/initialized notification. The 2026-07-28 revision adds server/discover and the Python SDK Client tries that first.
> - When the host needs something from that server it calls a method such as list_tools or call_tool on the client.
> - The client turns that call into a JSON-RPC request and sends it. It then returns the matching response to the host.
> - If the server sends a request back (for example sampling to ask the host's model for a completion) the client handles it and replies.

### 4.2 Internal processing

The client keeps one connection open. It gives every request a unique id and matches each response to its request by that id. It also remembers what was agreed at setup: the protocol version and the capabilities of both sides. If the server sends a notification such as tools/list_changed the client passes it on to the host.

![A client maintaining one connection sending requests and receiving responses and tracking session state](../images/client/1785800403718-37876481.png)

*These three responsibilities are exactly what every MCP client implementation regardless of language or SDK is built to handle.*

### 4.3 Data flow

When the host calls a tool the client sends a request to the server receives a response and passes the result back to the host.

![A host calling a tool the client sending a request to the server the server sending a response and the client passing the result back to the host](../images/client/1785800405205-82739003.png)

*This four step message flow is exactly what happens at the client level every single time the host needs something from a connected server.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A host with multiple server connections creates one separate client per server keeping each connection independent.

![A host with client A connecting to server A and client B connecting to server B](../images/client/1785800406692-76886780.png)

*This one client per server pattern is exactly what was introduced in the MCP architecture lesson in Module 1 now examined specifically from the client's point of view.*

### 5.2 Component interaction

- The next lesson covers the host which owns and coordinates one or more clients.
- Session lifecycle later in this module looks at connection state from setup to shutdown in more depth.
- Module 11 Building MCP Clients covers writing a full client in much greater depth.

### 5.3 Scalability considerations

Because each client is independent a host can add or remove server connections without affecting any other existing client.

### 5.4 Where it fits in production

Every production MCP-based application includes at least one client and typically several one for each connected server.

---

## 6. Examples

### 6.1 Beginner example

The Client class in 7.1 is built on a lower level ClientSession. Seeing the lower level version once makes the client's job clear. You open the transport and create the session and call initialize yourself. This path always uses the classic initialize handshake so it reports version 2025-11-25.

```python
import asyncio
import sys

from mcp import ClientSession, StdioServerParameters, stdio_client


async def main():
    params = StdioServerParameters(command=sys.executable, args=["clock_server.py"])
    async with stdio_client(params) as (read, write):
        async with ClientSession(read, write) as session:
            init = await session.initialize()
            print("Handshake done with", init.server_info.name, "on version", init.protocol_version)
            result = await session.call_tool("get_current_time", {"timezone": "Europe/London"})
            print("Result:", result.content[0].text)


asyncio.run(main())
```

Output (the time will differ):

```text
Handshake done with clock on version 2025-11-25
Result: 07:34 GMT
```

### 6.2 Intermediate example

A client must handle a server that disappears. This example uses a server with a crash tool that kills its own process. The client sees MCPError: Connection closed. The helper opens a fresh connection and retries once. Because the SDK raises errors from inside task groups the helper unwraps the exception group to show the real cause.

```python
import os

from mcp.server.mcpserver import MCPServer

mcp = MCPServer("flaky")


@mcp.tool()
def ping() -> str:
    """Reply with pong"""
    return "pong"


@mcp.tool()
def crash() -> str:
    """Kill the server process to simulate a lost connection"""
    os._exit(1)


if __name__ == "__main__":
    mcp.run()
```

```python
import asyncio
import sys

from mcp import Client, StdioServerParameters

PARAMS = StdioServerParameters(command=sys.executable, args=["flaky_server.py"])


def root_cause(error: BaseException) -> BaseException:
    while isinstance(error, BaseExceptionGroup):
        error = error.exceptions[0]
    return error


async def call_with_reconnect(tool: str, retries: int = 1) -> str:
    for attempt in range(retries + 1):
        try:
            async with Client(PARAMS, read_timeout_seconds=5) as client:
                result = await client.call_tool(tool, {})
                return result.content[0].text
        except Exception as error:
            cause = root_cause(error)
            print(f"Attempt {attempt + 1} failed: {type(cause).__name__}: {cause}")
    return "gave up"


async def main():
    print("ping ->", await call_with_reconnect("ping"))
    print("crash ->", await call_with_reconnect("crash"))


asyncio.run(main())
```

Output:

```text
ping -> pong
Attempt 1 failed: MCPError: Connection closed
Attempt 2 failed: MCPError: Connection closed
crash -> gave up
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A coding assistant creates one client for its file system server when the editor opens. It reuses that client for hundreds of read and write calls during the editing session. If the server process dies the host shows the server as disconnected and starts a fresh client instead of crashing the whole app.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable client. It starts a small clock server over stdio and talks to it with the high level Client class from the MCP Python SDK 2.x. First save the server as clock_server.py.

```python
from datetime import datetime
from zoneinfo import ZoneInfo

from mcp.server.mcpserver import MCPServer

mcp = MCPServer("clock")


@mcp.tool()
def get_current_time(timezone: str = "Asia/Kolkata") -> str:
    """Return the current time in an IANA timezone such as Asia/Kolkata"""
    return datetime.now(ZoneInfo(timezone)).strftime("%H:%M %Z")


if __name__ == "__main__":
    mcp.run()
```

Then run this client from the same folder.

```python
import asyncio
import sys

from mcp import Client, StdioServerParameters


async def main():
    params = StdioServerParameters(command=sys.executable, args=["clock_server.py"])
    async with Client(params) as client:
        print("Connected to:", client.server_info.name)
        print("Protocol version:", client.protocol_version)
        print("Server offers tools:", client.server_capabilities.tools is not None)
        tools = await client.list_tools()
        print("Tools:", [t.name for t in tools.tools])
        result = await client.call_tool("get_current_time", {"timezone": "Asia/Kolkata"})
        print("Result:", result.content[0].text)


asyncio.run(main())
```

Output (the time will differ on your machine):

```text
Connected to: clock
Protocol version: 2026-07-28
Server offers tools: True
Tools: ['get_current_time']
Result: 13:04 IST
```

### 7.2 Code explanation

- clock_server.py is a tiny MCP server with one tool. mcp.run() serves it over stdio by default.
- StdioServerParameters tells the client which command starts the server. The client launches it as a child process and talks over its stdin and stdout.
- async with Client(params) opens the connection and runs the setup before your code continues. With the 2026-07-28 protocol the SDK sends server/discover. With an older server it falls back to the initialize handshake.
- server_info and protocol_version and server_capabilities hold what the client learned during setup.
- list_tools and call_tool each send one JSON-RPC request and return the parsed result. Leaving the async with block closes the connection and stops the server process.

### 7.3 Best coding practices

- Prefer the high level Client class. It handles setup and version negotiation inside async with.
- Reuse one client across many requests in a session instead of reconnecting each time.
- Set read_timeout_seconds so a hung server cannot block your host forever.
- Check server_capabilities before calling a feature the server may not support.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK. Version 2.x has the high level Client class plus the lower level ClientSession class with transport helpers such as stdio_client.
- The official MCP TypeScript SDK with its Client class and transports for stdio and Streamable HTTP.
- Official SDKs also exist for other languages such as Java and Kotlin and C# and Go.

### 8.2 Frameworks

LangChain (through the langchain-mcp-adapters package) and the OpenAI Agents SDK wrap MCP client sessions so an agent can load MCP tools in one call. Module 16 covers these frameworks.

### 8.3 Tools

MCP Inspector covered later in this course acts as a client itself for manually testing a server.

### 8.4 When to use each

Use the raw SDK client directly when building a custom host and a framework wrapper when building an agent on top of an existing framework.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Isolates protocol details from the rest of the host application.
- Keeps each server connection independent and separately manageable.

### 9.2 Drawbacks

- A host with many connected servers must manage many separate client instances.
- Each client adds its own connection and resource overhead.

### 9.3 Trade-offs

Dedicating one client per server trades some added management overhead for much simpler more isolated connection handling.

### 9.4 Common mistakes

- Creating a new client for every single request instead of reusing one across a session.
- Forgetting to call initialize before sending other requests.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps one long-lived client per server connection for the duration of a session.

### 10.2 Optimization techniques

Reuse client connections across multiple requests rather than paying reconnection overhead repeatedly.

### 10.3 Performance recommendations

Calls to different servers go through different clients so they can run at the same time with asyncio.gather. Requests on one client can also overlap because each response carries the id of its request.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Desktop and Claude Code are MCP hosts. For every server in their configuration they start one client and keep it open while the app runs.

### 11.2 OpenAI

The OpenAI Agents SDK has MCP server classes for stdio and Streamable HTTP. Each one wraps an MCP client session that the agent uses to list and call tools.

### 11.3 Microsoft

VS Code reads MCP servers from an mcp.json file and starts a client for each one. Copilot Chat in agent mode then uses the tools those clients discover.

### 11.4 Google

Gemini CLI lists MCP servers under mcpServers in its settings file and creates a client connection for each when it starts.

### 11.5 Cursor

The Cursor editor also acts as an MCP host. Each configured server gets its own client and its tools appear in the agent.

### 11.6 MCP Inspector

The official MCP Inspector is itself a client. It connects to one server and lets you send each request by hand which makes it the standard debugging tool.

### 11.7 Production architecture

A production host typically manages a pool of long-lived clients one per connected server reused across the life of a session.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple client that connects to a server calls a tool and gracefully handles a dropped connection.

### 12.2 Step-by-step implementation

1. Create a client and connect it to a simple MCP server.
2. Call initialize and confirm the session is ready.
3. Call a tool and print the result.
4. Simulate a dropped connection and confirm the client reports the failure clearly.

### 12.3 Production-ready approach

A production-ready approach handles connection failures gracefully and reuses client instances across a session rather than reconnecting repeatedly.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug with the low level ClientSession is sending a request before initialize has finished. Another one is a stdio server that prints debug text to stdout. The client then reads that text as a broken JSON-RPC message and the connection fails.

### 13.2 Debugging techniques

When a client request fails first confirm the session was properly initialized before the request was sent.

### 13.3 Monitoring

Track client connection health separately for each server since one failing connection should not be confused with another.

### 13.4 Logging

Log every request and response passing through a client with the server name and the request id. For a stdio server also capture its stderr because servers write their own logs there (stdout is reserved for protocol messages).

### 13.5 Security

Give each client only the credentials needed for its one server. Pass secrets to a stdio server through the env field of StdioServerParameters and not as command line arguments. Other users on the machine can see arguments in the process list. Treat everything a server returns (tool results and descriptions) as untrusted input.

### 13.6 Cost optimization

Reusing client connections instead of reconnecting repeatedly reduces unnecessary connection overhead.

---

## 14. Summary

### 14.1 Key takeaways

- The client keeps one dedicated connection to one server and speaks MCP on the wire for the host.
- It agrees a protocol version and capabilities first and then sends requests and matches each response by its id.
- It also serves the server: sampling and roots and elicitation are features the client offers.
- A host creates one client per server it connects to.

### 14.2 Important points to remember

- Never send tools/call or any other request before the connection setup has finished. The SDK Client class does this for you inside async with.
- Reuse a client across a session rather than reconnecting for every request.
- The next lesson covers the host which owns and coordinates one or more clients.

### 14.3 Quick revision

The client keeps one dedicated connection to one server. It does the version and capability setup and then sends requests and receives responses for the host. It can also answer requests from the server such as sampling. The next lesson covers the host which owns and coordinates one or more clients.

