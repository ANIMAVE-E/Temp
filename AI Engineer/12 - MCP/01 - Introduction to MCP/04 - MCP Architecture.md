# MCP Architecture

*AI Engineer › MCP › Introduction to MCP* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-architecture

The previous lesson looked closer at the specific problems MCP solves: fragmentation inconsistent authentication and missing discovery. This lesson covers MCP architecture the host client and server layers that together make up every MCP system.

![A host connecting through a client to a server the three layer MCP architecture](../images/mcp-architecture/1785824396743-836157849.png)

*This diagram shows the host client and server layers that together make up MCP architecture.*

---

## 1. Introduction

### 1.1 What is it?

MCP architecture is built from three participants: the host which is the AI application itself and the client which manages one connection to one server and the server which exposes tools and resources and prompts. On top of these roles the specification describes two layers: a data layer (the JSON-RPC messages for the connection lifecycle and for tools and resources and prompts) and a transport layer (stdio for local servers or Streamable HTTP for remote servers) that carries those messages.

### 1.2 Why does it exist?

This separation lets a host connect to many servers at once each through its own dedicated client without those servers knowing anything about each other. It also keeps security in one place. The specification's design principles say a server should not be able to read the whole conversation or see into other servers. Only the host sees everything and decides what each server receives.

### 1.3 Why should you learn it?

Every other MCP concept in this course including tools resources prompts and transports sits inside one of these three layers so understanding the layers first makes everything else easier to place.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A web browser is the host managing your overall experience. Each browser tab connecting to a different website is like a client maintaining its own dedicated connection. Each website server responds to just that one tab. MCP's host client and server layers work in a similar layered way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI application needs to connect to five different external tools at once but mixing all five connections into one undifferentiated blob of code becomes unmanageable. Splitting each connection into its own client coordinated by one host keeps this manageable as the number of tools grows.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without this layered architecture adding a new tool connection would require touching shared tangled code instead of simply adding one more independent client-server pair.

---

## 3. Core Concepts

### 3.1 Key terminology

| Layer | Role |
|---|---|
| Host | The AI application itself. It creates and manages clients and owns the conversation with the model and enforces user consent and security policies |
| Client | Maintains one dedicated connection to one server and speaks the MCP protocol for it. It can also offer client features such as sampling and roots and elicitation to that server |
| Server | Exposes tools and resources and prompts. It can run locally as a child process or remotely as a web service |
| Data layer | The JSON-RPC 2.0 messages: lifecycle and capability negotiation and the tools and resources and prompts methods and notifications |
| Transport layer | How the messages move: stdio for local servers or Streamable HTTP for remote servers |

### 3.2 Fundamental principles

The host sits at the top owning one or more clients. Each client maintains exactly one connection to exactly one server.

Communication is not only one way. Servers expose tools and resources and prompts to the client. Clients can expose features back to the server: roots tell a server which folders it may work in and sampling lets a server ask the host's model for a completion and elicitation lets a server ask the user a question through the host. Each feature is used only if both sides declared it during capability negotiation.

![A host owning a client which connects to a server the three core architecture layers](../images/mcp-architecture/1785799829537-635944110.png)

*This three layer structure is exactly the foundation every MCP concept covered later in this course builds on top of.*

### 3.3 Important components

- The host: the application layer that holds the model and the user interface and decides which servers to start and which tool calls need user approval.
- The client: the connection layer. One client per server. It negotiates the protocol version and capabilities and sends requests and receives responses and notifications.
- The server: the capability layer. It wraps a real system such as a file system or GitHub or a database and exposes it through MCP primitives.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The host the overall AI application starts up and decides which external servers it needs to connect to.
> - For each server the host creates one dedicated client.
> - Each client opens a connection to its one assigned server and negotiates capabilities.
> - The host coordinates between the AI model and all of its clients routing requests and responses.

### 4.2 Internal processing

The host manages the overall user experience. It owns its clients and coordinates between the model and those clients: it gathers the tool lists from every client and gives them to the model and routes each tool call the model makes to the client of the server that offers that tool. It also asks the user for approval before sensitive calls.

![The host as an AI application managing the user experience owning one or more MCP clients and coordinating between the AI model and MCP clients](../images/mcp-architecture/1785799831017-656255329.png)

*This is exactly the role the host plays sitting above the client layer and ultimately deciding how tool results flow back to the AI model.*

### 4.3 Data flow

Each client maintains one dedicated connection and handles requests and responses for its one assigned server. For a local server the client usually starts the server as a child process and talks to it over stdin and stdout. For a remote server it sends HTTP requests to the server's URL.

![A client maintaining one dedicated connection speaking the MCP protocol and handling requests and responses to one server](../images/mcp-architecture/1785799832578-390054275.png)

*This one to one relationship between a client and its server is exactly what keeps each connection independent and easy to reason about.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A server exposes tools resources and prompts the three core primitives covered in depth later in this course back to whichever client connects to it.

![A server exposing tools resources and prompts to a connected client](../images/mcp-architecture/1785799834133-87478622.png)

*This capability exposure is exactly what a server is responsible for independent of which client or host eventually connects to it.*

### 5.2 Component interaction

- A host with multiple clients can connect to several different servers at once each handling a different kind of tool or data source.
- This connects directly to multi-server architecture covered in Module 3 examining this pattern in more depth.
- The next lesson traces a full request end to end through these three layers.

### 5.3 Scalability considerations

Because each client-server pair is independent a host can scale up the number of connected servers without any single connection becoming more complex.

### 5.4 Where it fits in production

This layered architecture applies to every MCP-based AI application from a simple single-server assistant to a large system connecting dozens of servers.

![A host owning client 1 client 2 and client 3 connecting respectively to server 1 file system server 2 database and server 3 search](../images/mcp-architecture/1785799835625-438553455.png)

*This multi-server pattern is exactly how a real production AI application typically uses MCP connecting to several independent servers through separate dedicated clients.*

---

## 6. Examples

### 6.1 Beginner example

A host with exactly one client connected to one local time server. The host lists the server's tools and calls one when the model asks.

### 6.2 Intermediate example

A host with two clients: one for a files server and one for a git server. The host builds a routing table from tool name to client and sends each call to the right one. Section 7 builds this host.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A coding assistant acting as the host might maintain separate clients connected to a file system server and the GitHub MCP server and a documentation search server. The host shows the model one combined list of tools. When the model calls create_pull_request the host routes the call to the GitHub client only. The file system server never sees GitHub data and the GitHub server never sees local files.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small host that creates one client per server and routes tool calls through a routing table. It uses the MCP Python SDK 2.x Client class connected to in-process servers so it runs as one file.

```python
import asyncio
from contextlib import AsyncExitStack

from mcp import Client
from mcp.server.mcpserver import MCPServer

files = MCPServer("files")
git = MCPServer("git")


@files.tool()
def read_file(path: str) -> str:
    """Read a text file from the project folder."""
    return {"README.md": "# Billing service"}.get(path, "file not found")


@git.tool()
def recent_commits(limit: int = 2) -> list[str]:
    """Return the latest commit messages."""
    return ["Fix GST rounding", "Add UPI refund flow", "Bump FastAPI"][:limit]


class Host:
    def __init__(self, servers: list[MCPServer]):
        self.servers = servers
        self.stack = AsyncExitStack()
        self.clients: dict[str, Client] = {}
        self.routes: dict[str, str] = {}

    async def __aenter__(self):
        for server in self.servers:
            client = await self.stack.enter_async_context(Client(server))
            self.clients[server.name] = client
            for tool in (await client.list_tools()).tools:
                if tool.name in self.routes:
                    raise ValueError(f"tool {tool.name} is offered by two servers")
                self.routes[tool.name] = server.name
        return self

    async def __aexit__(self, *exc):
        await self.stack.aclose()

    async def call(self, tool: str, args: dict) -> str:
        server_name = self.routes[tool]
        result = await self.clients[server_name].call_tool(tool, args)
        print(f"host -> client[{server_name}] -> {tool}")
        if result.structured_content is not None:
            return str(result.structured_content["result"])
        return result.content[0].text


async def main():
    async with Host([files, git]) as host:
        print("clients:", list(host.clients))
        print("routing table:", host.routes)
        print(await host.call("read_file", {"path": "README.md"}))
        print(await host.call("recent_commits", {"limit": 2}))


asyncio.run(main())
```

Output:

```text
clients: ['files', 'git']
routing table: {'read_file': 'files', 'recent_commits': 'git'}
host -> client[files] -> read_file
# Billing service
host -> client[git] -> recent_commits
['Fix GST rounding', 'Add UPI refund flow']
```

In a real host each server would be a separate program. Replace Client(server) with Client(StdioServerParameters(command="python", args=["files_server.py"])) for a local server or Client("https://example.com/mcp") for a remote one. The rest of the host stays the same.

### 7.2 Code explanation

- Host is the host layer. It owns an AsyncExitStack that keeps every client connection open for the life of the host and closes them all on exit.
- For each server the host opens one Client. That is the one client per server rule.
- During startup the host calls list_tools on every client and records which server offers which tool. It refuses to start if two servers offer the same tool name because routing would be ambiguous.
- call looks up the server in the routing table and sends the request through that server's client only. The printed arrow shows the path host to client to tool.
- recent_commits returns a list so the SDK puts it in structured_content as well as text content. The host reads the structured value when it is present.

### 7.3 Best coding practices

- Keep one client dedicated to one server rather than sharing a connection across multiple logical servers.
- Keep routing and approval logic in the host and keep client code focused on its one connection.
- Detect tool name collisions at startup. Many hosts prefix tool names with the server name to avoid them.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK provides Client and ClientSession for hosts and MCPServer for servers.
- The official TypeScript SDK and the SDKs for Java and Kotlin and C# and Go and Ruby and Rust and Swift and PHP provide the same client and server building blocks.

### 8.2 Frameworks

In the Python SDK the high-level MCPServer class (named FastMCP in SDK 1.x) builds the server layer without hand written protocol code. Module 16 covers it.

### 8.3 Tools

MCP Inspector covered later in this course lets you manually exercise a server as if you were a client.

### 8.4 When to use each

Use the SDK's Client class when building a custom host and MCPServer when building servers quickly. Drop down to the low level Server class only when you need full control over every message.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Keeps each server connection independent and easy to reason about.
- Lets a host scale to many connected servers without added complexity per connection.

### 9.2 Drawbacks

- Managing many clients inside one host adds coordination logic the host must handle.
- Each additional server connection adds its own resource and connection management overhead.

### 9.3 Trade-offs

This layered design trades some coordination complexity in the host for much simpler more independent client-server connections.

### 9.4 Common mistakes

- Trying to share one client across multiple servers breaking the one to one connection model.
- Putting server-specific logic into the host layer instead of keeping it inside the appropriate server.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps the host client and server layers cleanly separated matching the architecture this lesson describes.

### 10.2 Optimization techniques

Reuse client connections across a session rather than reconnecting for every single request.

### 10.3 Performance recommendations

Let the host coordinate parallel requests across multiple clients when a task genuinely needs several servers at once.

---

## 11. Real Company Usage

### 11.1 Google

Gemini CLI acts as a host. Each server listed under mcpServers in its settings gets its own connection and the CLI combines their tools for the model.

### 11.2 OpenAI

In the OpenAI Agents SDK an agent takes a list of MCP server objects such as MCPServerStdio or MCPServerStreamableHttp. Each object is one client connection and the agent sees the combined tool list.

### 11.3 Anthropic

Claude Desktop is a host. It starts every server in claude_desktop_config.json as a separate process with its own client connection and asks the user for approval before tool calls.

### 11.4 Cursor

The Cursor editor reads MCP servers from an mcp.json file and connects to each one separately. Tools from all connected servers are offered to its agent.

### 11.5 Amazon

Amazon Bedrock AgentCore Gateway takes a different position in the same architecture. It is a single MCP server that fronts many targets such as APIs and Lambda functions so a host needs only one client to reach all of them.

### 11.6 Microsoft

VS Code lists MCP servers in an mcp.json file. Each server can be started and stopped on its own and GitHub Copilot agent mode receives the tools of every running server.

### 11.7 Production architecture

A typical production system has one host application managing several clients each independently connected to its own server.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple host application that creates two clients each connecting to a different server.

### 12.2 Step-by-step implementation

1. Build two simple MCP servers each exposing a different tool and give each a --stdio mode.
2. Write a host that opens one Client per server with StdioServerParameters.
3. Build a routing table from list_tools and call one tool from each server.
4. Stop one server process and confirm the other client keeps working.

### 12.3 Production-ready approach

A production-ready approach cleanly separates host coordination logic from client connection logic and server capability logic.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a host accidentally routing a request meant for one server through the wrong client.

### 13.2 Debugging techniques

If a request fails check whether the host routed it to the correct client for the intended server.

### 13.3 Monitoring

Track connection health per client since one server going down should not affect other independent client connections.

### 13.4 Logging

Log which client handled each request making it easy to trace an issue back to a specific server connection.

### 13.5 Security

Give each server only the credentials it needs through its own environment so a compromised server cannot reach other systems. The host should show the user which server a tool belongs to and ask for approval before calls that change data.

### 13.6 Cost optimization

Reuse existing client connections instead of repeatedly reconnecting reducing unnecessary connection overhead.

---

## 14. Summary

### 14.1 Key takeaways

- MCP architecture has three layers: host client and server.
- The host owns one or more clients each maintaining one dedicated connection to one server.
- This layered design keeps connections independent and lets a host scale to many servers.

### 14.2 Important points to remember

- A client always connects to exactly one server.
- A server exposes tools resources and prompts covered in depth in later modules.
- The next lesson traces a full request end to end through these three layers.

### 14.3 Quick revision

MCP architecture is built from three layers: the host the client and the server each with a distinct responsibility. The next lesson covers MCP workflow tracing a full request end to end through this architecture.

