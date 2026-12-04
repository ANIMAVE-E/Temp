# HTTP Transport

*AI Engineer › MCP › Transport Mechanisms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/http-transport

The previous lesson covered stdio transport where the host starts the server as a local process. This lesson covers the HTTP transport which lets a client talk to an MCP server running somewhere else on the network. The MCP specification calls it Streamable HTTP. It is the standard remote transport since the 2025-03-26 version of the spec where it replaced the older HTTP plus SSE transport.

![A client sending an HTTP POST to a remote server](../images/http-transport/1785824662329-80015472.png)

*This diagram shows HTTP transport connecting to a remote server.*

---

## 1. Introduction

### 1.1 What is it?

Streamable HTTP carries MCP's JSON-RPC messages over ordinary HTTP. The server exposes one endpoint URL such as https://tools.example.com/mcp. The client sends every message to that URL as an HTTP POST. For each request the server replies either with a single JSON body or with a Server-Sent Events (SSE) stream. A stream lets the server send progress notifications before the final result.

### 1.2 Why does it exist?

stdio only works when the client and server sit on the same machine and the client starts the server itself. Many real MCP servers need to run centrally: one company database server used by many AI apps or a SaaS vendor's server used by thousands of customers. That needs a network transport and HTTP is the obvious choice because every language and firewall and load balancer already understands it.

### 1.3 Why should you learn it?

Every hosted MCP server you connect to (GitHub's or a vendor's or your own team's) speaks Streamable HTTP. Knowing what travels on the wire helps you debug connection failures and design servers that scale.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Calling a customer care line connects you to an operator in another city over the phone network. You do not need to be in the same building. You do need the right number and you may have to prove who you are before they help. HTTP transport works the same way. The client needs the server's URL and usually a token and then it can reach a server on any machine.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A retail company in Hyderabad wants one inventory MCP server that its support chatbot and its warehouse agent and its analytics assistant can all use. With stdio each app would have to run its own copy of the server on its own machine with its own database credentials. With HTTP transport there is one server and one set of credentials and one place to log every request.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a network transport MCP servers could never be hosted centrally and shared across many applications and users.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Streamable HTTP | The MCP transport that sends JSON-RPC messages over HTTP POST and GET to one endpoint |
| Endpoint | The single URL (often ending in /mcp) where the server accepts all MCP traffic |
| HTTP POST | How the client sends every JSON-RPC request or notification to the server |
| SSE stream | A text/event-stream response that lets the server send several messages over one HTTP response |
| Mcp-Session-Id | A header the server returns on initialize; the client sends it on every later request |
| TLS | Encryption that protects HTTP traffic in transit (the S in HTTPS) |

### 3.2 Fundamental principles

The client posts a JSON-RPC message to the endpoint. It sends an Accept header listing both application/json and text/event-stream because the server may answer either way. A quick tool call usually gets a single JSON reply. A long running call can get an SSE stream that carries progress notifications and then the final result. The client can also open a GET request on the same URL to receive messages the server starts on its own such as notifications that the tool list changed.

![A client sending an HTTP POST with a JSON-RPC body to a remote server that returns an HTTP response with a JSON-RPC body](../images/http-transport/1785823282277-827069070.png)

*JSON-RPC sits on top of HTTP exactly as it sat on top of stdio. Only the transport underneath changes.*

### 3.3 Important components

- The endpoint URL where the server accepts every request.
- The Mcp-Session-Id header that ties requests to one session when the server keeps state.
- Authentication (usually a bearer token in the Authorization header) so the server knows who is calling.
- Support for many clients at once which is the key advantage over stdio.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client knows the URL of the server's MCP endpoint and has a token if one is needed.
> - It POSTs an initialize request. The server replies with its capabilities and usually an Mcp-Session-Id header.
> - The client sends the session id (and from spec version 2025-06-18 an MCP-Protocol-Version header) on every later POST.
> - For each request the server replies with JSON or with an SSE stream that ends with the JSON-RPC response.
> - When the client is done it can send an HTTP DELETE with the session id to end the session.

### 4.2 Internal processing

All MCP traffic for a server goes through one endpoint URL. The JSON-RPC method inside the body (initialize or tools/list or tools/call) decides what happens and not the URL path. That is different from a REST API where every operation has its own path.

![One HTTP endpoint at a specific URL handling all MCP traffic](../images/http-transport/1785823283833-241597574.png)

*One endpoint handles every MCP operation. The method inside the JSON-RPC body says what to do.*

### 4.3 Data flow

Every request over a network should carry authentication and travel over TLS. A remote server usually expects a bearer token in the Authorization header. The MCP specification defines an OAuth 2.1 based flow for this which Module 12 covers in depth. A server should also check the Origin header and when it runs only for local use bind to 127.0.0.1 and not 0.0.0.0. The spec asks for both to block DNS rebinding attacks from web pages.

![A bearer token or API key and TLS encryption as HTTP auth headers on every request](../images/http-transport/1785823285399-481482456.png)

*Authentication and TLS are needed on every request once traffic leaves the machine. Module 12 covers them in depth.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

One remote server reachable over HTTP can serve many clients at the same time. Each client gets its own session. stdio's one process per client model cannot do this.

![A remote server serving client 1 client 2 and client 3 concurrently](../images/http-transport/1785823287189-361116183.png)

*One server and many clients at once is the core advantage of HTTP transport over stdio.*

### 5.2 Component interaction

- The next lesson covers Server-Sent Events (SSE) which Streamable HTTP uses for streaming and which the older HTTP plus SSE transport was built on.
- Remote MCP servers later in this module look at this deployment pattern in more depth.
- Module 12 Authentication and Security covers how HTTP based servers secure their endpoints with OAuth.

### 5.3 Scalability considerations

HTTP servers scale with the usual web tools such as load balancers and autoscaling. There is one catch. When the server keeps session state in memory every request with a given Mcp-Session-Id must reach the same instance. Either use sticky sessions on the load balancer or run the server in stateless mode where each request stands alone. The Python SDK supports both (stateless_http=True turns on stateless mode).

### 5.4 Where it fits in production

Every shared or hosted MCP server in production uses Streamable HTTP. Some older servers and clients still use the deprecated HTTP plus SSE transport which the next lesson explains.

---

## 6. Examples

### 6.1 Beginner example

A minimal server that serves one tool over Streamable HTTP and a client that calls it. Run the server in one terminal and the client in another. The examples use version 2 of the official Python SDK (pip install mcp).

```python
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("greeter")


@mcp.tool()
def greet(name: str) -> str:
    """Greet someone by name."""
    return f"Namaste {name}"


if __name__ == "__main__":
    mcp.run(transport="streamable-http", host="127.0.0.1", port=8000)
```

```python
import asyncio

from mcp import Client


async def main():
    async with Client("http://127.0.0.1:8000/mcp") as client:
        result = await client.call_tool("greet", {"name": "Asha"})
        print(result.content[0].text)


asyncio.run(main())
```

```text
Namaste Asha
```

Client is the high level client in SDK 2. Given a URL it uses Streamable HTTP and runs the initialize handshake for you. In SDK 1.x the server class was called FastMCP (from mcp.server.fastmcp) and you would build the client from streamablehttp_client and ClientSession yourself.

### 6.2 Intermediate example

It helps to see what actually travels on the wire. This curl command sends the initialize request that every client sends first. It goes to the protected server built in section 7.

```bash
curl -i -X POST http://127.0.0.1:8765/mcp \
  -H "Authorization: Bearer dev-secret-token" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json, text/event-stream" \
  -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"curl","version":"1"}}}'
```

```text
HTTP/1.1 200 OK
cache-control: no-cache, no-transform
content-type: text/event-stream
mcp-session-id: 7d8cdcd844f54e29a0c18fe5a29a7e4e

event: message
data: {"jsonrpc":"2.0","id":1,"result":{"capabilities":{"prompts":{"listChanged":false},"resources":{"listChanged":false,"subscribe":false},"tools":{"listChanged":false}},"protocolVersion":"2025-06-18","serverInfo":{"name":"stock-checker","version":""}}}
```

Notice three things. The reply came as an SSE stream (content-type text/event-stream) even for one message. The server created a session and returned its id in the mcp-session-id header. The JSON-RPC body is identical to what stdio would carry. A later tools/list request without that session id gets HTTP 400 and one with an unknown or expired id gets HTTP 404 which tells the client to initialize again.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company deploys one internal inventory MCP server behind an HTTPS endpoint. It sits behind the same load balancer and single sign on as its other internal services. Dozens of internal applications connect to it at the same time and each request carries a token so every tool call is logged against a real user.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete server and client with bearer token authentication. The server wraps the SDK's Starlette app in a small middleware that rejects requests without the right token. The client passes the token through its own httpx2 client (the HTTP library SDK 2 uses).

```python
import os

import uvicorn
from mcp.server.mcpserver import MCPServer
from starlette.middleware.base import BaseHTTPMiddleware
from starlette.responses import JSONResponse

TOKEN = os.environ.get("MCP_TOKEN", "dev-secret-token")

mcp = MCPServer("stock-checker")

STOCK = {"basmati rice 5kg": 42, "toor dal 1kg": 0, "mustard oil 1l": 17}


@mcp.tool()
def check_stock(item: str) -> str:
    """Return how many units of an item are left in the warehouse."""
    units = STOCK.get(item.lower())
    if units is None:
        return f"{item} is not in the catalogue"
    return f"{item}: {units} units left"


class BearerAuth(BaseHTTPMiddleware):
    async def dispatch(self, request, call_next):
        if request.headers.get("authorization") != f"Bearer {TOKEN}":
            return JSONResponse({"error": "unauthorized"}, status_code=401)
        return await call_next(request)


app = mcp.streamable_http_app()
app.add_middleware(BearerAuth)

if __name__ == "__main__":
    uvicorn.run(app, host="127.0.0.1", port=8765)
```

```python
import asyncio
import os

import httpx2
from mcp import ClientSession
from mcp.client.streamable_http import streamable_http_client

URL = "http://127.0.0.1:8765/mcp"
TOKEN = os.environ.get("MCP_TOKEN", "dev-secret-token")


async def main():
    headers = {"Authorization": f"Bearer {TOKEN}"}
    async with httpx2.AsyncClient(headers=headers, timeout=30) as http:
        async with streamable_http_client(URL, http_client=http) as (read, write):
            async with ClientSession(read, write) as session:
                await session.initialize()
                tools = await session.list_tools()
                print("tools:", [t.name for t in tools.tools])
                result = await session.call_tool("check_stock", {"item": "basmati rice 5kg"})
                print("result:", result.content[0].text)


asyncio.run(main())
```

```text
tools: ['check_stock']
result: basmati rice 5kg: 42 units left
```

Start the server with python server.py then run python client.py. A request without the token gets HTTP 401 before it ever reaches MCP.

### 7.2 Code explanation

- MCPServer (called FastMCP in SDK 1.x) defines the tool. streamable_http_app() turns the server into an ASGI app that uvicorn can serve at /mcp.
- BearerAuth checks the Authorization header on every request and returns 401 when it is missing or wrong.
- streamable_http_client opens the transport and yields a read stream and a write stream. In SDK 1.x the function was streamablehttp_client and it yielded a third value for the session id.
- The ClientSession code (initialize and list_tools and call_tool) is identical to the stdio version from the previous lesson. Only the transport line changes.

### 7.3 Best coding practices

- Use HTTPS for every production MCP server and never plain HTTP outside your own laptop.
- Require authentication on every request and never leave an endpoint open by default.
- Read tokens from environment variables or a secret store and never hard code them as the demo does.
- Bind to 127.0.0.1 for local development and check the Origin header on any server a browser could reach.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs (Python and TypeScript and others) include Streamable HTTP clients and servers.
- ASGI servers such as uvicorn and frameworks such as Starlette or FastAPI host the Python server side and let you add middleware for auth and logging.

### 8.2 Frameworks

The Python SDK's MCPServer switches from stdio to HTTP with run(transport='streamable-http'). The standalone FastMCP project has the same idea with its own run options.

### 8.3 Tools

MCP Inspector can connect to a Streamable HTTP URL directly and lets you add headers such as Authorization. It is the quickest way to test a remote endpoint before writing client code. curl is useful for checking raw status codes and headers.

### 8.4 When to use each

Use stdio for a server that only one local app needs. Use Streamable HTTP whenever a server must be reachable over the network or shared by several clients.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Enables remote access and many clients at once.
- Reuses mature web infrastructure for security and scaling and monitoring.
- Streams progress for long running tools while keeping simple calls as plain JSON replies.

### 9.2 Drawbacks

- Adds network latency compared to a local stdio connection.
- Needs authentication and TLS and session handling that stdio does not.
- Stateful sessions complicate load balancing unless you use sticky sessions or stateless mode.

### 9.3 Trade-offs

HTTP transport trades some latency and setup work for the ability to reach a server remotely and serve many clients at once.

### 9.4 Common mistakes

- Deploying an HTTP MCP server without authentication so anyone who finds the URL can call its tools.
- Using plain HTTP instead of HTTPS in production so tokens and data travel unencrypted.
- Running a stateful server behind a load balancer without sticky sessions so requests land on an instance that does not know the session.
- Binding a local development server to 0.0.0.0 so other machines on the network can reach it.

---

## 10. Best Practices

### 10.1 Industry standards

Production HTTP MCP servers use HTTPS and OAuth or token based authentication. They validate the Origin header and log every tool call against an identity.

### 10.2 Optimization techniques

Use stateless mode when your tools do not need per session memory. Any instance can then answer any request and horizontal scaling becomes trivial.

### 10.3 Performance recommendations

Set client timeouts with network delay in mind. A remote call can take hundreds of milliseconds where stdio takes almost none. Long running tools should stream progress over SSE instead of making the client wait in silence.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini CLI can connect to remote MCP servers over Streamable HTTP by setting an httpUrl for the server in its settings file.

### 11.2 OpenAI

OpenAI's Responses API offers a remote MCP tool. You give it a server URL and OpenAI's platform connects to that server over Streamable HTTP (or the older SSE transport) during a response.

### 11.3 Anthropic

Anthropic's MCP connector in the Messages API and the remote connectors in Claude's apps reach MCP servers over HTTP. That is why a server must be on a public HTTPS URL to be used from them.

### 11.4 GitHub

GitHub runs a hosted remote MCP server that clients reach over Streamable HTTP with OAuth or a personal access token. Nobody has to run the server locally.

### 11.5 Amazon

Amazon Bedrock AgentCore Runtime can host MCP servers for you and expects them to speak Streamable HTTP in stateless mode.

### 11.6 Microsoft

VS Code lets you add remote MCP servers of type http in its mcp.json configuration so Copilot agent mode can use tools from a hosted server.

### 11.7 Production architecture

A typical production setup puts the MCP server behind HTTPS and an API gateway or load balancer. It checks an OAuth token on every request and logs each tool call with the caller's identity.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build the stock checker server from section 7 and connect to it over HTTP. Then harden it step by step.

### 12.2 Step-by-step implementation

1. Run the minimal greeter server with transport='streamable-http' and call it from the Client example.
2. Send the initialize request with curl and find the mcp-session-id header in the reply.
3. Add the bearer token middleware and confirm that a request without the token gets HTTP 401.
4. Restart the server and send an old session id again. Confirm you get HTTP 404 and that your client reconnects.
5. Open MCP Inspector and connect to the URL with the Authorization header set.

### 12.3 Production-ready approach

A production ready deployment serves the endpoint over HTTPS. It requires a token or OAuth on every request and validates the Origin header. It either uses stateless mode or sticky sessions behind the load balancer.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bugs are a wrong endpoint URL (a missing /mcp path or a trailing slash that triggers a 307 redirect) and a missing Authorization header. Another is forgetting that a server restart throws away in-memory sessions so old session ids start getting HTTP 404.

### 13.2 Debugging techniques

When an HTTP connection fails check things in this order: the URL and path then the status code (401 means auth and 404 means unknown session and 400 often means a missing session id) then the TLS certificate. Reproducing the request with curl shows exactly what the server returns.

### 13.3 Monitoring

Monitor normal HTTP metrics such as request latency and error rates by status code. Add MCP specific metrics such as calls per tool and active sessions.

### 13.4 Logging

Log the HTTP status code and the session id alongside the JSON-RPC method and tool name. Never log the Authorization header or the token itself.

### 13.5 Security

Require authentication and TLS for any HTTP MCP server reachable outside a fully trusted private network. Validate the Origin header and bind local servers to 127.0.0.1.

### 13.6 Cost optimization

Put MCP servers behind infrastructure you already run such as a shared load balancer or API gateway instead of provisioning dedicated infrastructure for each one. Stateless servers can scale down to very few instances when traffic is low.

---

## 14. Summary

### 14.1 Key takeaways

- Streamable HTTP sends MCP's JSON-RPC messages as POST requests to one endpoint. The server answers with JSON or an SSE stream.
- It enables remote access and many clients at once unlike stdio.
- Sessions are tracked with the Mcp-Session-Id header.
- Production servers need authentication and TLS and Origin checks.

### 14.2 Important points to remember

- It replaced the older HTTP plus SSE transport in the 2025-03-26 spec.
- Stateful sessions need sticky load balancing or stateless mode.
- Account for network latency when setting timeouts.
- The next lesson covers Server-Sent Events.

### 14.3 Quick revision

Streamable HTTP carries MCP messages over HTTP POST to one endpoint and can stream replies over SSE. It makes remote shared servers possible but needs authentication and TLS and careful session handling in production. The next lesson looks at Server-Sent Events: how the streaming part works and how the older HTTP plus SSE transport used it.

