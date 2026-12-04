# Client-Server Communication

*AI Engineer › MCP › MCP Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/client-server-communication

The previous lesson covered how an MCP server is built inside. This lesson looks at client-server communication: exactly how a client and a server that were built separately exchange messages.

![A JSON-RPC message layer sitting on top of a stdio or HTTP transport layer](../images/client-server-communication/1785824631574-192526193.png)

*This diagram shows the two layers message and transport that make up client-server communication.*

---

## 1. Introduction

### 1.1 What is it?

Client-server communication in MCP happens through two layers: a message layer using JSON-RPC and a transport layer that physically carries those messages between client and server.

### 1.2 Why does it exist?

Separating the message format from the transport lets MCP support multiple different connection types like stdio and HTTP without changing how messages themselves are structured.

### 1.3 Why should you learn it?

Understanding this two layer separation is essential for choosing the right transport covered in Module 5 and for debugging connection issues effectively.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A letter has a written language like English and a physical delivery method like postal mail or a courier. MCP works similarly with a message language JSON-RPC that stays the same no matter which physical transport stdio or HTTP actually delivers it.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs their MCP server to run locally through a simple process for development but remotely over the network for production. Separating message format from transport lets the exact same server logic support both scenarios.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without this layered separation supporting a new transport would require redesigning the entire message format rather than simply plugging in a new delivery mechanism.

---

## 3. Core Concepts

### 3.1 Key terminology

| Layer | Role |
|---|---|
| Message layer | Defines the structure of communication using JSON-RPC |
| Transport layer | Physically carries messages such as stdio or HTTP |
| Serialization | Converting a message object into bytes for transport |
| Deserialization | Converting received bytes back into a message object |

### 3.2 Fundamental principles

The client sends messages through a message layer using JSON-RPC that sits on top of a transport layer like stdio or HTTP that actually carries the bytes to the server.

![A client using a JSON-RPC message layer on top of a stdio or HTTP transport layer connecting to a server](../images/client-server-communication/1785801503510-522234281.png)

*This two layer separation is exactly what lets MCP support multiple different transports without ever changing the message format itself.*

### 3.3 Important components

- The message layer covered in this lesson as the JSON-RPC structure already introduced in Module 2.
- The transport layer covered here and in much greater depth in Module 5.
- Serialization and deserialization covered here as the process converting between the two.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client builds a JSON-RPC message like a request or notification.
> - The message layer serializes this object into a JSON string.
> - The transport layer sends these bytes to the server whether over stdio or HTTP.
> - The server's transport layer receives the bytes and its message layer deserializes them back into a usable object.

### 4.2 Internal processing

A client serializes its request into JSON sends it as bytes over the transport and the server deserializes those bytes back into an object it can process.

The serialized form depends on the transport. Over stdio every message is one line of UTF-8 JSON written to the server's standard input or read from its standard output, so a message must never contain a raw newline. Over Streamable HTTP each message the client sends is the body of an HTTP POST, and the server answers either with a plain JSON body or with a stream of Server-Sent Events when it has more than one message to send back.

![A client serializing a request to JSON sending bytes over the transport and the server deserializing back to an object](../images/client-server-communication/1785801504928-866447673.png)

*This serialize transmit deserialize cycle is exactly what happens for every single message exchanged between a client and server regardless of which transport is in use.*

### 4.3 Data flow

Communication flows in both directions. The client sends requests and notifications to the server. The server sends back responses, sends notifications such as progress updates, and on connections that use the older handshake based revisions it can also send its own requests to the client, for example asking for an LLM completion (sampling) or asking the user for input (elicitation).

![A client sending requests to a server and the server sending back responses and notifications](../images/client-server-communication/1785801506436-120075378.png)

*This bidirectional flow is exactly what a transport must support since MCP is not a simple one-way request pattern.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A transport has to deliver every message whole and without corruption. Within one stdio pipe the bytes also arrive in the order they were written. That does not mean responses come back in the order requests were sent. A server may finish request 2 before request 1, so the client matches each response to its request through the id field and never through arrival order.

![Request 1 sent and request 2 sent both preserved in order by the transport](../images/client-server-communication/1785801507818-456201877.png)

*Messages travel through the transport intact, but the client pairs every response with its request by id because a slow request can finish after a fast one.*

### 5.2 Component interaction

- The next lesson covers the transport layer specifically the underlying channel carrying these messages.
- This connects directly to Module 4 MCP Communication Protocol that covers the JSON-RPC message layer in much greater technical depth.
- It also connects to Module 5 Transport Mechanisms that covers stdio HTTP and other transports in full depth.

### 5.3 Scalability considerations

Because the message layer is transport-agnostic a system can switch from a local stdio transport to a networked HTTP transport without redesigning its message handling.

### 5.4 Where it fits in production

Every production MCP connection relies on this same two layer communication model regardless of the specific transport chosen.

---

## 6. Examples

### 6.1 Beginner example

The clearest way to see the two layers is to skip the SDK and talk to a stdio server by hand. The script below starts the calculator server from section 7 as a child process, writes JSON-RPC messages to its standard input one per line, and reads the replies from its standard output. It opens with the initialize handshake from the 2025-11-25 protocol revision, which the Python SDK 2.x still accepts next to the newer 2026-07-28 revision.

```python
import json
import subprocess
import sys

proc = subprocess.Popen(
    [sys.executable, "server.py"],
    stdin=subprocess.PIPE,
    stdout=subprocess.PIPE,
    text=True,
)

def send(message: dict) -> None:
    line = json.dumps(message)
    proc.stdin.write(line + "\n")
    proc.stdin.flush()

def receive() -> dict:
    return json.loads(proc.stdout.readline())

send({"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {
    "protocolVersion": "2025-11-25",
    "capabilities": {},
    "clientInfo": {"name": "raw-client", "version": "1.0"},
}})
reply = receive()
print("id", reply["id"], "version", reply["result"]["protocolVersion"])

send({"jsonrpc": "2.0", "method": "notifications/initialized"})

send({"jsonrpc": "2.0", "id": 2, "method": "tools/call",
      "params": {"name": "add", "arguments": {"a": 2, "b": 3}}})
reply = receive()
print("id", reply["id"], "result", reply["result"]["structuredContent"])

proc.stdin.close()
proc.wait()
```

```text
id 1 version 2025-11-25
id 2 result {'result': 5}
```

json.dumps is the serialization step and json.loads is the deserialization step. The pipe is the transport. Notice that the notification has no id because nobody replies to it.

### 6.2 Intermediate example

Now the same tools/call request goes to a remote server over Streamable HTTP. The JSON body is byte for byte the same message. Only the envelope around it changes: an HTTP POST with headers instead of a line on a pipe.

```http
POST /mcp HTTP/1.1
Host: mcp.example.com
Content-Type: application/json
Accept: application/json, text/event-stream
MCP-Protocol-Version: 2025-11-25
Mcp-Session-Id: 1868a90c-6b7e-4f4e-9d2a-2b1f3c0e7a55

{"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "add", "arguments": {"a": 2, "b": 3}}}
```

The Mcp-Session-Id header is the value the server handed out in its reply to initialize, and the server can answer this POST with a single JSON response or open an event stream. The newer 2026-07-28 protocol revision drops the handshake and the session header for HTTP, so every POST carries its own protocol version and client details. The message layer itself stays JSON-RPC 2.0 in every revision.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team builds an internal MCP server for its ticketing system. Developers run it on their laptops over stdio straight from their editor. For the rest of the company the same server code runs behind Streamable HTTP with TLS and login. The tool functions and every JSON-RPC message stay identical. Only the line that picks the transport changes.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small server and a client that reaches it through a target chosen at startup. With the Python SDK 2.x the high level Client accepts a StdioServerParameters object for a local process or a URL string for a Streamable HTTP server, so the code that lists and calls tools does not change. Save the first block as server.py and the second as client.py in the same folder.

```python
from mcp.server.mcpserver import MCPServer

server = MCPServer("calculator")


@server.tool()
def add(a: int, b: int) -> int:
    """Add two numbers."""
    return a + b


if __name__ == "__main__":
    server.run()
```

```python
import asyncio
import sys

from mcp import Client, StdioServerParameters


def make_target(mode: str):
    if mode == "local":
        return StdioServerParameters(command=sys.executable, args=["server.py"])
    return "https://mcp.example.com/mcp"


async def run(mode: str) -> None:
    async with Client(make_target(mode)) as client:
        tools = await client.list_tools()
        print(mode, [t.name for t in tools.tools])
        result = await client.call_tool("add", {"a": 2, "b": 3})
        print(result.structured_content)


asyncio.run(run("local"))
```

```text
local ['add']
{'result': 5}
```

### 7.2 Code explanation

- MCPServer is the high level server class in the Python SDK 2.x. It was called FastMCP in version 1.
- make_target is the only place that knows about transports. StdioServerParameters launches server.py as a child process and a URL string makes the Client use Streamable HTTP.
- list_tools and call_tool send the same JSON-RPC requests whichever transport is underneath, and structured_content holds the typed result of the tool.
- Calling run("remote") would work against a real HTTP deployment of the same server without touching the rest of the code.

### 7.3 Best coding practices

- Keep application logic independent of the specific transport and let one small function or config value choose it.
- Never print to standard output inside a stdio server. Anything that is not a JSON-RPC line corrupts the stream, so send logs to standard error.
- Choose a transport based on deployment needs: local development versus remote production, covered in depth in Module 5.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs for Python, TypeScript and other languages, which give one client interface over stdio and Streamable HTTP.
- Standard JSON libraries plus validation models (Pydantic in the Python SDK) that serialize and check every message.

### 8.2 Frameworks

ASGI web frameworks such as Starlette sit underneath the Python SDK's Streamable HTTP transport, and the server can also be mounted inside an existing FastAPI app.

### 8.3 Tools

MCP Inspector supports multiple transports letting you test a server the same way whether it runs locally or remotely.

### 8.4 When to use each

Use stdio transport for local development and single-machine tools and HTTP-based transports for remote or multi-client production deployments.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Separating message format from transport lets the same server logic work across multiple deployment scenarios.
- A consistent message layer simplifies debugging since the same JSON-RPC structure applies everywhere.

### 9.2 Drawbacks

- Different transports have different reliability and latency characteristics that application code must still account for.
- Switching transports in production requires careful testing even though the message layer itself does not change.

### 9.3 Trade-offs

This layered communication model trades a small amount of abstraction overhead for significant flexibility in deployment options.

### 9.4 Common mistakes

- Writing application logic that accidentally depends on transport specific behaviour, which breaks portability.
- Assuming responses arrive in the same order the requests were sent instead of matching them by id.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps application and capability logic entirely independent of the underlying transport choice.

### 10.2 Optimization techniques

Choose the lightest transport that meets your deployment needs since simpler transports like stdio have lower overhead than network-based options.

### 10.3 Performance recommendations

Account for transport-specific latency characteristics when setting request timeouts since a network transport is inherently slower than a local stdio connection.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini CLI can connect to MCP servers over stdio, SSE and Streamable HTTP, configured per server in its settings file.

### 11.2 OpenAI

The OpenAI Agents SDK ships separate MCP server classes for stdio, SSE and Streamable HTTP, while the agent code that uses their tools is the same for all three.

### 11.3 Meta

Meta has not published details of its MCP usage. The general pattern at large companies is to run internal tools as remote MCP servers behind company login and keep stdio for local developer tools.

### 11.4 Netflix

Netflix has not published MCP specific details either. A streaming company would apply the same idea: one server codebase that runs over stdio during development and over HTTP in production.

### 11.5 Amazon

AWS publishes a set of open source MCP servers (the awslabs mcp repository) that run locally over stdio, and its cloud services also offer remote MCP endpoints.

### 11.6 Microsoft

VS Code supports both local stdio MCP servers and remote HTTP servers, configured in an mcp.json file, using this same layered approach.

### 11.7 Production architecture

A typical production system chooses its transport based on deployment needs while keeping message-level logic completely transport-independent.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a client and server that work correctly over stdio transport then adapt them to work over an HTTP-based transport instead.

### 12.2 Step-by-step implementation

1. Build a simple server and connect to it using stdio transport.
2. Confirm tool calls work correctly over this local connection.
3. Adapt the same server to run behind an HTTP-based transport instead.
4. Confirm the exact same client-side tool call logic works unchanged against the new transport.

### 12.3 Production-ready approach

A production-ready approach keeps transport selection as a configuration detail never baked directly into application or capability logic.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a stdio server that prints debug text with print(). The client reads that text as a broken JSON-RPC message and the connection fails with a parse error. Another is code that assumes stdio behaviour, such as one long lived process holding state, and breaks once deployed behind an HTTP transport.

### 13.2 Debugging techniques

When a connection issue occurs separate whether the problem is in the message layer or the transport layer before investigating further.

### 13.3 Monitoring

Track transport-level metrics like connection latency separately from message-level metrics like request processing time.

### 13.4 Logging

Log both the raw transport events and the parsed message events making it easier to isolate which layer an issue originates from.

### 13.5 Security

Apply transport-specific security measures like TLS for HTTP transports in addition to any message-level access control.

### 13.6 Cost optimization

Choose the most efficient transport for your actual deployment needs avoiding unnecessary network overhead for purely local use cases.

---

## 14. Summary

### 14.1 Key takeaways

- Client-server communication happens through a message layer JSON-RPC on top of a transport layer.
- This separation lets the same message format work across multiple transports like stdio and HTTP.
- Communication is bidirectional with clients sending requests and servers sending responses and notifications.

### 14.2 Important points to remember

- Application logic should stay independent of the specific transport in use.
- A reliable transport must preserve message order.
- The next lesson covers the transport layer specifically the underlying channel carrying these messages.

### 14.3 Quick revision

Client-server communication happens through a JSON-RPC message layer on top of a transport layer like stdio or HTTP letting the same message format work across different deployment scenarios. The next lesson covers the transport layer specifically the underlying channel carrying these messages.

