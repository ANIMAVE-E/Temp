# Client Initialization

*AI Engineer › MCP › Building MCP Clients* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/client-initialization

Module 10 covered building MCP servers in complete practical depth. Module 11 now shifts to the client side starting with client initialization the precise sequence a client follows to establish a working connection.

![A client choosing a transport connecting initializing a session and becoming ready to use](../images/client-initialization/1785829470491-166445070.png)

*This is exactly the client initialization sequence this lesson covers: the precise steps needed before a client can safely start using a server.*

---

## 1. Introduction

### 1.1 What is it?

Client initialization is the sequence of steps a client follows to establish a working connection: choosing a transport connecting and completing the protocol handshake.

### 1.2 Why does it exist?

This precise sequence exists to guarantee a client is fully correctly connected and has exchanged capabilities before attempting any real operation.

### 1.3 Why should you learn it?

This lesson opens a module focused entirely on the practical mechanics of building clients mirroring the server-focused Module 10 from the other side of the connection.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Dialing a phone number waiting for the connection and exchanging a greeting before actually starting a conversation follows a clear necessary sequence. Client initialization follows this same kind of necessary ordered sequence before real communication begins.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A client attempting to call a tool before completing initialization has no guarantee the server has even acknowledged the connection let alone agreed on shared capabilities.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A precise initialization sequence prevents a whole category of subtle bugs caused by attempting operations before a connection is genuinely ready.

---

## 3. Core Concepts

### 3.1 Key terminology

| Step | What Happens |
|---|---|
| Transport selection | Choosing stdio for a local process or Streamable HTTP for a remote URL |
| Connection | Starting the server process or opening the HTTP connection |
| initialize request | The client sends the protocol version it prefers plus its capabilities and clientInfo |
| InitializeResult | The server replies with the version it accepts plus its capabilities and serverInfo and optional instructions |
| notifications/initialized | The client confirms it is ready and normal requests can begin |

### 3.2 Fundamental principles

A client chooses stdio for local servers or HTTP for remote ones a decision covered in depth back in Module 5 Transport Mechanisms.

![stdio for local servers and HTTP for remote servers as transport choices](../images/client-initialization/1785829474563-972003840.png)

*This choice already covered extensively in Module 5 is exactly the first practical decision a client implementation needs to make.*

### 3.3 Important components

- Transport selection covered in this lesson as the first practical decision.
- The connection step covered here as establishing the underlying transport link.
- The handshake covered here as exchanging capabilities and protocol version.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client decides which transport to use based on where the target server runs.
> - It opens the connection. For stdio this means launching the server as a child process. For Streamable HTTP it means posting to the server URL.
> - It sends an initialize request with the latest protocol version it supports and its capabilities such as sampling or roots and a clientInfo name and version.
> - The server answers with the protocol version it will use and its own capabilities and serverInfo.
> - If the client cannot work with that version it disconnects. Otherwise it sends a notifications/initialized message and the session is ready for discovery and tool calls.

### 4.2 Internal processing

The client sends its capabilities and preferred protocol version. The server responds with its own capabilities and either the same version or another version it supports. Capabilities decide what each side may ask for later. A client should only call tools/list if the server declared tools and a server should only send sampling requests if the client declared sampling.

![A client sending capabilities and protocol version and a server responding with its own capabilities](../images/client-initialization/1785829476233-588607615.png)

*This handshake already covered conceptually in Module 2 is exactly what a real client implementation performs during initialization.*

Newer protocol revisions dated 2026 add a server/discover request that can replace this handshake for stateless servers. The high level Client class in the Python SDK 2.x tries discover first and falls back to the classic initialize handshake when the server is older. Code that uses ClientSession directly and calls initialize() still works with every server.

### 4.3 Data flow

On the wire the handshake is three JSON-RPC messages. The first two are a normal request and response with the same id. The third is a notification so it has no id and gets no reply.

```json
{"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {"protocolVersion": "2025-11-25", "capabilities": {"sampling": {}}, "clientInfo": {"name": "my-host", "version": "1.0.0"}}}

{"jsonrpc": "2.0", "id": 1, "result": {"protocolVersion": "2025-11-25", "capabilities": {"tools": {"listChanged": false}, "resources": {"subscribe": false, "listChanged": false}, "prompts": {"listChanged": false}}, "serverInfo": {"name": "weather-desk", "version": "1.0.0"}}}

{"jsonrpc": "2.0", "method": "notifications/initialized"}
```

![Module 10 complete covering building mcp servers lifecycle through shutdown and Module 11 starting with building mcp clients beginning with initialization](../images/client-initialization/1785829472829-885625597.png)

*This transition marks the start of a module focused entirely on the practical mechanics of building a real MCP client.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A host owns a client being initialized and once that initialization completes the client is ready for discovery against its connected server.

![A host owning a client being initialized connecting to a server ready for discovery once complete](../images/client-initialization/1785829477749-901477997.png)

*This end-to-end view is exactly where client initialization fits within the broader host client server architecture covered throughout this course.*

### 5.2 Component interaction

- The next lesson covers server discovery examining how a client actually finds servers to connect to.
- This connects directly to session lifecycle covered in Module 2 and capabilities also covered in Module 2 both directly implemented here.
- It also connects to transport mechanisms covered in Module 5 that this lesson's transport selection step relies on.

### 5.3 Scalability considerations

A host that manages many clients initializes each one independently. Starting slow servers in parallel can cut startup time. With the Python SDK each connection must be opened and closed inside the same asyncio task because the SDK uses anyio cancel scopes. Run one task per server that keeps its own connection open instead of entering contexts inside asyncio.gather and leaving them in the main task.

### 5.4 Where it fits in production

Every production MCP client follows this exact initialization sequence before performing any real discovery or invocation.

---

## 6. Examples

### 6.1 Beginner example

A small stdio server and a client that launches it and completes the handshake. Save the server as server.py and run the client from the same folder.

```python
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("weather-desk", version="1.0.0")


@mcp.tool()
def get_temperature(city: str) -> str:
    """Return today's temperature for a city."""
    readings = {"pune": 31, "delhi": 38, "bengaluru": 27}
    return f"{city}: {readings.get(city.lower(), 'unknown')} C"


if __name__ == "__main__":
    mcp.run()
```

```python
import asyncio
import sys

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client


async def main():
    params = StdioServerParameters(command=sys.executable, args=["server.py"])
    async with stdio_client(params) as (read, write):
        async with ClientSession(read, write) as session:
            info = await session.initialize()
            print("server:", info.server_info.name, info.server_info.version)
            print("protocol:", info.protocol_version)
            print("capabilities:", sorted(info.capabilities.model_dump(exclude_none=True)))


asyncio.run(main())
```

Running the client prints:

```text
server: weather-desk 1.0.0
protocol: 2025-11-25
capabilities: ['prompts', 'resources', 'tools']
```

MCPServer declares tools and resources and prompts even when some of those lists are empty. A client should still check each capability before using it because other servers may declare fewer.

### 6.2 Intermediate example

A client that puts a time limit on the whole connection and handshake and handles a server that fails to start. The second call points at a file that does not exist so the child process exits and the client sees the connection close.

```python
import asyncio
import sys

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client


def root_cause(error: BaseException) -> BaseException:
    while isinstance(error, BaseExceptionGroup):
        error = error.exceptions[0]
    return error


async def connect(script: str, timeout: float = 10.0):
    params = StdioServerParameters(command=sys.executable, args=[script])
    try:
        async with asyncio.timeout(timeout):
            async with stdio_client(params) as (read, write):
                async with ClientSession(read, write) as session:
                    await session.initialize()
                    tools = await session.list_tools()
                    print(f"{script}: ready with tools {[t.name for t in tools.tools]}")
    except TimeoutError:
        print(f"{script}: no handshake within {timeout} seconds")
    except Exception as error:
        print(f"{script}: failed: {root_cause(error)}")


async def main():
    await connect("server.py")
    await connect("missing_server.py", timeout=5)


asyncio.run(main())
```

Running it next to server.py prints the lines below. The child Python process also writes its own file not found message to stderr which the SDK passes through to your terminal.

```text
server.py: ready with tools ['get_temperature']
missing_server.py: failed: Connection closed
```

Errors from the SDK can arrive wrapped in an ExceptionGroup because it runs the transport inside an anyio task group. The root_cause helper unwraps the group so the log shows the real reason.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production host initializes several clients concurrently at startup each connecting to a different configured server reducing overall application startup time compared to initializing them one at a time.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete startup routine for a host. It uses the high level Client class from the Python SDK 2.x. It initializes every configured server with a time limit and skips the ones that fail and logs what each server declared. All connections stay open on one AsyncExitStack and close together at the end.

```python
import asyncio
import sys
from contextlib import AsyncExitStack

from mcp import Client, StdioServerParameters

SERVERS = {
    "weather": StdioServerParameters(command=sys.executable, args=["server.py"]),
    "broken": StdioServerParameters(command=sys.executable, args=["no_such_server.py"]),
}


async def open_client(stack: AsyncExitStack, name: str, params: StdioServerParameters):
    client = Client(params, read_timeout_seconds=15)
    try:
        async with asyncio.timeout(10):
            await stack.enter_async_context(client)
    except Exception:
        print(f"{name}: initialization failed, skipping it")
        return None
    caps = sorted(client.server_capabilities.model_dump(exclude_none=True))
    print(f"{name}: {client.server_info.name} protocol {client.protocol_version} capabilities {caps}")
    return client


async def main():
    async with AsyncExitStack() as stack:
        clients = {}
        for name, params in SERVERS.items():
            client = await open_client(stack, name, params)
            if client is not None:
                clients[name] = client
        print("ready:", sorted(clients))
        reply = await clients["weather"].call_tool("get_temperature", {"city": "Pune"})
        print(reply.content[0].text)
    print("all clients closed")


asyncio.run(main())
```

Running it next to server.py prints:

```text
weather: weather-desk protocol 2026-07-28 capabilities ['prompts', 'resources', 'tools']
broken: initialization failed, skipping it
ready: ['weather']
Pune: 31 C
all clients closed
```

The negotiated version here is 2026-07-28 because Client and this server both support the newest revision. The low level ClientSession in section 6 used the 2025-11-25 handshake. Your numbers can differ with other SDK versions.

### 7.2 Code explanation

- Client accepts a StdioServerParameters object and launches the command for you. It also accepts a URL string for Streamable HTTP.
- Entering the client with stack.enter_async_context runs the full handshake. asyncio.timeout stops a server that never answers from blocking startup.
- A server that fails is logged and skipped so one broken entry in the configuration does not stop the whole host.
- protocol_version and server_info and server_capabilities are filled in only after initialization succeeds. That is why the code reads them after entering the client.
- Leaving the AsyncExitStack closes every client and stops every child process.

### 7.3 Best coding practices

- Never send a tool call or a list request before the handshake has finished.
- Handle initialization failures explicitly since a wrong command or a missing package or a bad token can each break the handshake.
- Open and close each connection inside the same asyncio task. Exiting an SDK context from a different task raises a RuntimeError about cancel scopes.
- Read the server capabilities after initialization and only use the features the server declared.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs. In Python 2.x these are Client and ClientSession with the stdio_client and streamable_http_client transports. The HTTP helper was called streamablehttp_client in version 1.
- Standard async libraries such as asyncio and anyio for timeouts and for managing several connections.

### 8.2 Frameworks

Agent frameworks handle client initialization for you. The OpenAI Agents SDK for example has MCPServerStdio and MCPServerStreamableHttp classes that connect and run the handshake when you enter them with async with. LangChain does the same through its MCP adapters package.

### 8.3 Tools

MCP Inspector performs this exact initialization sequence automatically when you connect to a server for testing.

### 8.4 When to use each

Use the official SDK's initialization helpers directly when building a custom host and rely on a framework's built-in handling otherwise.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A precise initialization sequence guarantees a client is fully ready before real use.
- Explicit capability exchange during initialization enables safe predictable interoperability.

### 9.2 Drawbacks

- Initialization adds a small amount of upfront latency before a client can be used.
- A failed initialization needs explicit handling adding some implementation complexity.

### 9.3 Trade-offs

A precise initialization sequence trades a small amount of upfront latency for a much more reliable predictable client connection.

### 9.4 Common mistakes

- Attempting discovery or invocation before initialization has genuinely completed.
- Not handling initialization failures explicitly leaving the application in an unclear state.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always completes the full initialization sequence handling failures explicitly before ever attempting discovery or invocation.

### 10.2 Optimization techniques

Initialize multiple clients concurrently at startup rather than sequentially when a host connects to several servers.

### 10.3 Performance recommendations

Set a reasonable timeout on the initialization sequence itself avoiding an indefinite wait if a server never responds.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Desktop starts every stdio server listed under mcpServers in its claude_desktop_config.json file when the app launches and runs the initialize handshake with each one. Claude Code shows the connection status of every configured server through its /mcp command so a failed handshake is easy to spot.

### 11.2 Microsoft

VS Code reads MCP servers from an mcp.json file and starts them for GitHub Copilot agent mode. Each server gets its own output log where startup and handshake errors appear.

### 11.3 OpenAI

The OpenAI Agents SDK wraps client initialization in server classes such as MCPServerStdio. Entering the object with async with starts the server and completes the handshake before an agent can list or call its tools.

### 11.4 MCP Inspector

The official MCP Inspector debugging tool runs exactly this handshake when you connect it to a server. It then shows the negotiated capabilities which makes it a quick way to check a new server before adding it to a host.

### 11.5 Production architecture

A typical production host initializes every configured client at startup with a time limit on each. It logs the declared capabilities and keeps running with the servers that connected while it reports the ones that failed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a client that initializes a connection and handles both success and failure scenarios explicitly.

### 12.2 Step-by-step implementation

1. Build a simple server to connect to.
2. Write a client that initializes a connection to it successfully.
3. Simulate a failed connection such as an incorrect command and confirm the failure is handled clearly.
4. Print the server's declared capabilities upon successful initialization.

### 12.3 Production-ready approach

A production-ready approach handles initialization failures explicitly and applies a reasonable timeout never leaving the application waiting indefinitely.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is calling a tool before initialization has genuinely completed causing a confusing failure unrelated to the actual tool itself.

### 13.2 Debugging techniques

When a client operation fails unexpectedly right after connecting verify initialization actually completed successfully first.

### 13.3 Monitoring

Track initialization success rates and duration both useful signals for connection reliability.

### 13.4 Logging

Log the outcome of every initialization attempt including the server's declared capabilities for easier debugging.

### 13.5 Security

Validate server-provided capabilities during initialization rather than blindly trusting them for security-sensitive decisions.

### 13.6 Cost optimization

Concurrent initialization across multiple servers reduces overall startup time without adding meaningful resource cost.

---

## 14. Summary

### 14.1 Key takeaways

- Client initialization chooses a transport connects and completes the handshake before real use.
- This precise sequence guarantees a client is fully ready before discovery or invocation.
- Handle initialization failures explicitly rather than assuming success.

### 14.2 Important points to remember

- Never attempt discovery or invocation before initialization genuinely completes.
- Initialize multiple clients concurrently when a host connects to several servers.
- The next lesson covers server discovery finding servers to connect to.

### 14.3 Quick revision

Client initialization chooses a transport establishes a connection and completes the capability handshake guaranteeing the client is fully ready before real use. The next lesson covers server discovery examining how a client actually finds servers to connect to.

