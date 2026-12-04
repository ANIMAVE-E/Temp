# Transport Layer

*AI Engineer › MCP › MCP Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/transport-layer

The previous lesson introduced the transport layer as the physical channel carrying MCP messages. This lesson covers it in more depth comparing the main transport options and when to use each.

![stdio and HTTP as the main MCP transport options](../images/transport-layer/1785824633046-284304891.png)

*This diagram shows the main transport options covered in this lesson.*

---

## 1. Introduction

### 1.1 What is it?

The transport layer is the physical channel that carries MCP messages between client and server with stdio and various HTTP-based options being the main choices.

### 1.2 Why does it exist?

Different deployment scenarios need different transports: a local tool benefits from stdio's simplicity while a remote service needs an HTTP-based option.

### 1.3 Why should you learn it?

Choosing the right transport is one of the first practical decisions when building or deploying an MCP server making this a foundational topic before Module 5 goes deeper.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Talking to someone in the same room works fine with your voice but talking to someone in another city needs a phone or the internet instead. The transport layer is exactly this choice picking the right channel for how far and how reliably a message needs to travel.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer building a personal coding tool wants the simplest possible local connection while a company deploying a shared internal MCP server needs it reachable over the network by many different applications. Different transports serve each of these needs.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Picking the wrong transport for a given deployment scenario can mean unnecessary complexity for a simple local tool or an unworkable design for a shared remote service.

---

## 3. Core Concepts

### 3.1 Key terminology

| Transport | Best For | Status |
|---|---|---|
| stdio | Local tools where the host starts the server as a child process | Current standard transport |
| Streamable HTTP | Remote servers shared by many clients over the network | Current standard transport since the 2025-03-26 revision |
| HTTP with SSE | Older remote servers built before Streamable HTTP existed | Deprecated and kept only for backward compatibility |

### 3.2 Fundamental principles

The MCP specification defines two standard transports today: stdio and Streamable HTTP. The older HTTP with server-sent events transport used two endpoints, one for a long lived event stream and one for POST messages. It was replaced by Streamable HTTP in the 2025-03-26 revision, so you only meet it when connecting to older servers.

![stdio HTTP with SSE and streamable HTTP as the three main transport options](../images/transport-layer/1785801579239-962572760.png)

*These are the transport choices covered in much greater depth in Module 5 Transport Mechanisms. This lesson gives the high level picture you need before going deeper there.*

### 3.3 Important components

- stdio covered in this lesson as the simplest local-only option.
- HTTP-based transports covered here as the options for remote networked deployments.
- The trade-off between local simplicity and remote reach covered here as the key decision factor.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The host decides whether the server it needs runs locally or remotely.
> - For a local server the host spawns it as a subprocess and communicates over stdio.
> - For a remote server the host connects over the network using an HTTP-based transport.
> - Once connected the same JSON-RPC message layer works identically regardless of which transport was chosen.

### 4.2 Internal processing

With stdio transport the host process spawns the server as a subprocess using its standard input and output streams as the communication channel.

The framing rule for stdio is simple. Each JSON-RPC message is one line of UTF-8 text ending in a newline. The server reads its standard input line by line and writes replies to its standard output. Standard error is free for logs. When the host closes the server's input or ends the process the connection is over, so one stdio server process serves exactly one client.

![A host process spawning a server as a subprocess using stdin and stdout as the channel](../images/transport-layer/1785801580732-249346159.png)

*This subprocess model is exactly why stdio is such a simple low-overhead option for local tools requiring no network setup at all.*

### 4.3 Data flow

With Streamable HTTP the server exposes a single endpoint such as /mcp. The client sends every JSON-RPC message as the body of an HTTP POST to that endpoint. For a request the server either replies with one JSON response or upgrades the reply to a stream of server-sent events, which lets it send progress notifications before the final result. Notifications from the client get an empty 202 Accepted reply.

![A client sending an HTTP request over the network to a remote server](../images/transport-layer/1785801582151-568964403.png)

*This network-based model is exactly what makes remote shared MCP servers possible at the cost of some added latency compared to a local subprocess.*

Streamable HTTP has also changed between protocol revisions. Up to the 2025-11-25 revision a connection started with an initialize request, the server could return an Mcp-Session-Id header, and the client sent that header on every later POST. The 2026-07-28 revision makes each POST self contained: no handshake and no session header, with the protocol version and client details carried inside every request. The Python SDK 2.x handles both styles for you, which is one more reason to use an SDK instead of writing raw HTTP.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

stdio offers local low-latency communication while HTTP-based transports offer remote or networked reach at the cost of somewhat higher latency.

![stdio as local process with low latency compared with HTTP as remote or networked with higher latency](../images/transport-layer/1785801583819-674240948.png)

*This trade-off is exactly the deciding factor most teams weigh when choosing a transport covered in full technical depth throughout Module 5.*

### 5.2 Component interaction

- The next lesson covers session management: how connection state is tracked regardless of transport choice.
- Module 5 Transport Mechanisms covers stdio, HTTP, server-sent events, remote and local servers, connection management, reconnection strategies, timeouts and keep-alive in full depth.
- Remote MCP servers and local MCP servers each get a dedicated topic in Module 5.

### 5.3 Scalability considerations

HTTP-based transports scale to support many remote clients connecting to one shared server while stdio is inherently limited to one local host process per server instance.

### 5.4 Where it fits in production

Production systems commonly use stdio for local developer tools and HTTP-based transports for shared centrally deployed servers.

---

## 6. Examples

### 6.1 Beginner example

Most hosts describe their servers in a small config file. Here is a VS Code mcp.json entry that runs a local Python server over stdio. The host reads command and args, starts the process and talks to it through its standard input and output.

```json
{
  "servers": {
    "notes": {
      "type": "stdio",
      "command": "python",
      "args": ["notes_server.py"]
    }
  }
}
```

### 6.2 Intermediate example

When the same server is deployed for the whole team the entry changes to a URL. The host no longer starts any process. It sends HTTP requests to the address instead, and the tools it discovers are exactly the same.

```json
{
  "servers": {
    "notes": {
      "type": "http",
      "url": "https://notes.internal.example.com/mcp"
    }
  }
}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company runs its internal database MCP server behind Streamable HTTP with TLS and single sign on. Several internal AI applications connect to that one shared server remotely instead of each team running its own copy over stdio.

---

## 7. Code Implementation

### 7.1 Complete implementation

The Python SDK 2.x lets one server file run on either transport. Save the first block as notes_server.py. Run it with python notes_server.py http in one terminal to start Streamable HTTP on port 8000, then run the second block to call the same tool through both transports.

```python
import sys

from mcp.server.mcpserver import MCPServer

server = MCPServer("notes")
NOTES = {"standup": "Demo the search feature at 10 AM"}


@server.tool()
def read_note(name: str) -> str:
    """Return the text of a saved note."""
    return NOTES.get(name, "No such note")


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "http":
        server.run(transport="streamable-http", host="127.0.0.1", port=8000)
    else:
        server.run()
```

```python
import asyncio
import sys
import time

from mcp import Client, StdioServerParameters

LOCAL = StdioServerParameters(command=sys.executable, args=["notes_server.py"])
REMOTE = "http://127.0.0.1:8000/mcp"


async def call(target, label: str) -> None:
    async with Client(target) as client:
        start = time.perf_counter()
        result = await client.call_tool("read_note", {"name": "standup"})
        elapsed_ms = (time.perf_counter() - start) * 1000
        print(label, client.protocol_version, result.content[0].text)
        print(label, "round trip under 1 second:", elapsed_ms < 1000)


async def main() -> None:
    await call(LOCAL, "stdio")
    await call(REMOTE, "http")


asyncio.run(main())
```

```text
stdio 2026-07-28 Demo the search feature at 10 AM
stdio round trip under 1 second: True
http 2026-07-28 Demo the search feature at 10 AM
http round trip under 1 second: True
```

### 7.2 Code explanation

- server.run() with no arguments uses stdio. server.run(transport="streamable-http") starts an HTTP server with the MCP endpoint at /mcp.
- Client(StdioServerParameters(...)) starts notes_server.py as a child process, while Client(url) connects over Streamable HTTP. The tool call code is the same for both.
- client.protocol_version shows the protocol revision both sides agreed on. Your number can differ with other SDK versions.
- Measuring the round trip on your machine is the honest way to compare transports. Over localhost both are fast. Over a real network HTTP adds the network delay.

### 7.3 Best coding practices

- Choose stdio for local single-user tools where simplicity matters most.
- Choose an HTTP-based transport when a server needs to be reachable by multiple remote clients.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs providing built-in support for stdio and HTTP-based transports.
- Standard web server libraries commonly used to implement HTTP-based MCP server transports.

### 8.2 Frameworks

MCPServer in the Python SDK 2.x (called FastMCP in version 1) runs over stdio or Streamable HTTP by changing one argument. The separate open source FastMCP project offers the same idea with extra deployment helpers.

### 8.3 Tools

MCP Inspector can connect over stdio, Streamable HTTP or the older SSE transport, which makes it useful for testing a server in whichever way it is deployed.

### 8.4 When to use each

Use stdio during local development and for single-user tools switching to an HTTP-based transport once remote or multi-client access is needed.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- stdio offers minimal setup and low latency for local tools.
- HTTP-based transports enable remote access and support for many concurrent clients.

### 9.2 Drawbacks

- stdio cannot support remote access limiting it to a single local host process.
- HTTP-based transports add network complexity including authentication and connection management not needed with stdio.

### 9.3 Trade-offs

Choosing a transport is fundamentally a trade-off between local simplicity and remote reach matched to the actual deployment need.

### 9.4 Common mistakes

- Using stdio for a server that actually needs to support multiple remote clients.
- Adding unnecessary network complexity with an HTTP-based transport for a purely local single-user tool.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice matches transport choice directly to deployment need local tools use stdio shared services use HTTP-based transports.

### 10.2 Optimization techniques

Benchmark actual latency under your specific deployment conditions rather than assuming one transport is always faster.

### 10.3 Performance recommendations

Account for network latency variability when using an HTTP-based transport setting timeouts accordingly.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini CLI can connect to MCP servers over stdio, SSE and Streamable HTTP, chosen per server in its settings file.

### 11.2 OpenAI

The OpenAI Agents SDK has separate MCP server classes for stdio, SSE and Streamable HTTP, and the agent uses their tools the same way.

### 11.3 Meta

Meta has not published details of its MCP deployments. The common pattern is stdio for tools on a developer laptop and Streamable HTTP for shared internal services.

### 11.4 Netflix

Netflix has not published MCP specific details. Any large engineering team would make the same split between local developer servers and shared remote ones.

### 11.5 Amazon

AWS publishes open source MCP servers in its awslabs mcp repository that run locally over stdio and call AWS APIs from the developer's machine.

### 11.6 Microsoft

VS Code runs stdio servers as child processes and connects to remote servers by URL, both declared in an mcp.json file like the ones in section 6.

### 11.7 Production architecture

A typical production system mixes both transports: stdio for local developer tooling HTTP-based transports for shared centrally hosted servers.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Deploy the same server logic behind both a stdio transport and an HTTP-based transport comparing the setup and latency of each.

### 12.2 Step-by-step implementation

1. Run a simple server locally using stdio transport.
2. Measure the round trip latency for a basic tool call.
3. Deploy the same server logic behind an HTTP-based transport.
4. Measure the round trip latency again and compare the two results.

### 12.3 Production-ready approach

A production-ready approach chooses its transport deliberately based on actual deployment requirements not by default or convenience alone.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a stdio-based server accidentally writing debug output to stdout corrupting the message channel it shares with actual protocol data.

### 13.2 Debugging techniques

When a stdio connection behaves strangely check whether any unintended output is being written to stdout alongside the actual protocol messages.

### 13.3 Monitoring

Monitor connection stability and latency separately for each transport type in use across your deployment.

### 13.4 Logging

Log transport-level events like connection open and close separately from higher-level message events.

### 13.5 Security

Apply network-level security measures like TLS and authentication specifically for HTTP-based transports that stdio does not need since it stays entirely local.

### 13.6 Cost optimization

Avoid the overhead of a networked transport for purely local use cases where stdio would suffice.

---

## 14. Summary

### 14.1 Key takeaways

- The standard transports are stdio and Streamable HTTP. HTTP with SSE is deprecated and only matters for older servers.
- stdio suits local single user tools while Streamable HTTP suits remote shared deployments.
- The message layer stays identical regardless of which transport is chosen.

### 14.2 Important points to remember

- Match transport choice to actual deployment needs rather than defaulting to one option universally.
- Module 5 Transport Mechanisms covers every transport option in complete technical depth.
- The next lesson covers session management tracking connection state at the system level.

### 14.3 Quick revision

The transport layer carries MCP messages using stdio for local tools or HTTP-based options for remote shared deployments with the message layer staying identical either way. The next lesson covers session management tracking connection state at the system level regardless of transport choice.

