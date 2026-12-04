# Remote MCP Servers

*AI Engineer › MCP › Transport Mechanisms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/remote-mcp-servers

The previous lesson covered SSE which streams server messages over HTTP. This lesson steps back from wire formats and looks at remote MCP servers as a whole. It covers what it takes to run a server that other people and apps reach across the network and how hosts connect to one.

![Team A and team B both connecting to one shared remote server](../images/remote-mcp-servers/1785824673978-22834630.png)

*One remote server shared by several teams.*

---

## 1. Introduction

### 1.1 What is it?

A remote MCP server runs on a different machine from the host such as a cloud VM or a container or a serverless platform. Clients reach it by a URL like https://kb.example.com/mcp using the Streamable HTTP transport (or the older SSE transport for legacy clients). The host does not start or stop it. The server keeps running for everyone who connects.

### 1.2 Why does it exist?

Some capabilities belong to a team or a company and not to one laptop. A company knowledge base or a ticketing system or a SaaS product's API should have one server that one team maintains. Every AI app then connects to that same server instead of each user installing and updating a local copy. Remote servers also work for clients that cannot start local processes at all such as web apps and mobile apps and hosted agents.

### 1.3 Why should you learn it?

Most MCP servers offered by SaaS companies are remote. Inside companies the useful servers wrap shared systems so they are remote too. Building one means thinking about things a stdio server never faces: authentication and network exposure and scaling and uptime.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A central power plant serves electricity to an entire city rather than every home generating its own. A remote MCP server works the same way serving many different client applications rather than each one running its own separate local copy.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An organization with a shared internal database needs one authoritative MCP server for it deployed centrally and maintained by one team rather than every application team building and maintaining its own separate integration.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Centralizing a shared capability as one remote server avoids duplicated effort and keeps maintenance security and updates in one place.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Remote server | An MCP server running on separate infrastructure that clients reach by URL |
| Endpoint URL | The single address of a Streamable HTTP server such as https://kb.example.com/mcp |
| Central deployment | One running server shared by many client apps and users |
| Stateless mode | A server mode where each request stands alone with no session kept in memory so any instance can answer it |
| Bearer token | A credential sent in the Authorization header on every request. OAuth issues these in the full MCP auth flow |
| MCP Registry | A public directory of MCP servers run by the MCP project where servers publish their package or remote URL |

### 3.2 Fundamental principles

A remote server listens on a network address and serves many clients at the same time. Each client brings its own credentials. The server team owns uptime and updates. Clients only need the URL and a token.

![A remote server deployed on cloud infrastructure reachable by URL over the network and serving many different clients](../images/remote-mcp-servers/1785823556906-483962315.png)

*A remote server runs in the cloud and many clients reach it by URL.*

### 3.3 Important components

- Transport: Streamable HTTP on one endpoint. Legacy SSE only if old clients must be supported.
- Authentication: a token or OAuth on every request because anyone who finds the URL can send requests.
- Network exposure: TLS in front of the server and Host and Origin header checks.
- Operations: health checks and logs and metrics and scaling like any other web service.
- Discovery: a registry entry or internal documentation so other teams can find the URL.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A team builds an MCP server and runs it with the Streamable HTTP transport.
> - They deploy it behind HTTPS with a stable URL and require a token on every request.
> - Other teams find the URL in internal docs or a registry and get credentials.
> - Each app adds the URL and its token to its host or client configuration and connects.
> - The server team ships updates centrally. Clients pick up new tools through tools/list without changing anything.

### 4.2 Internal processing

One remote server can serve team A's support bot and team B's sales copilot and team C's internal agent at the same time. Each connection is independent. The server tells them apart by the credential each one sends.

![Team A app team B app and team C app all connecting to one shared remote MCP server](../images/remote-mcp-servers/1785823558651-951691035.png)

*Team A and team B and team C use the same server at once.*

### 4.3 Data flow

Running a server that others depend on brings operational work that a local stdio server never needs: authentication and monitoring and scaling. Module 12 covers authentication in depth and Module 15 covers production deployment.

![Authentication monitoring and scaling as remote server operational needs](../images/remote-mcp-servers/1785823562445-330089433.png)

*Remote servers need authentication and monitoring and scaling.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Developers find remote servers through a registry or through their company's internal docs. The official MCP Registry lists public servers along with how to reach them. They then connect using the published URL.

![A developer discovering a remote server via a registry then connecting using its published URL](../images/remote-mcp-servers/1785823564939-345368862.png)

*Developers find a server in a registry and connect with its URL.*

### 5.2 Component interaction

- The next lesson covers local MCP servers which run on the same machine as the host.
- Authentication and OAuth for remote servers are covered in Module 12.
- Docker and Kubernetes deployment and horizontal scaling are covered in Module 15.
- The connection management and timeouts lessons later in this module matter more for remote servers because the network can fail.

### 5.3 Scalability considerations

A remote server may receive calls from many apps at once so it must be sized and scaled on purpose. The easiest way to scale is stateless mode (stateless_http=True in the Python SDK). Every request is independent so a load balancer can send it to any instance. If tools need per session memory you must use sticky sessions or keep session data in a shared store such as Redis.

### 5.4 Where it fits in production

Remote servers are the normal choice for SaaS products and for company wide systems such as knowledge bases and ticketing and CRM and internal APIs. They are also the only option when the client is a web app or a hosted agent that cannot start local processes.

---

## 6. Examples

### 6.1 Beginner example

A minimal remote style server. It listens over HTTP instead of stdio and runs in stateless mode. For local testing it binds to 127.0.0.1. Save it as min_remote.py and run it.

```python
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("company-kb")


@mcp.tool()
def search_docs(query: str) -> str:
    """Search the company knowledge base."""
    return f"Top result for '{query}': Leave policy v3 (updated April 2026)"


if __name__ == "__main__":
    mcp.run(transport="streamable-http", host="127.0.0.1", port=8090, stateless_http=True)
```

Any client that knows the URL can now connect. In SDK 2 passing a URL to Client selects Streamable HTTP:

```python
import asyncio

from mcp import Client


async def main():
    async with Client("http://127.0.0.1:8090/mcp") as client:
        tools = await client.list_tools()
        print("tools:", [t.name for t in tools.tools])
        result = await client.call_tool("search_docs", {"query": "leave policy"})
        print(result.content[0].text)


asyncio.run(main())
```

```text
tools: ['search_docs']
Top result for 'leave policy': Leave policy v3 (updated April 2026)
```

Hosts connect the same way through configuration. In VS Code a remote server is one entry in mcp.json:

```json
{
  "servers": {
    "company-kb": {
      "type": "http",
      "url": "https://kb.example.com/mcp"
    }
  }
}
```

### 6.2 Intermediate example

Now two different apps use one shared server with their own keys. Start the server from section 7.1 and run this script. It connects as the support bot and the sales copilot at the same time.

```python
import asyncio

import httpx2
from mcp import ClientSession
from mcp.client.streamable_http import streamable_http_client

URL = "http://127.0.0.1:8080/mcp"


async def ask(app_key: str, question: str) -> str:
    headers = {"Authorization": f"Bearer {app_key}"}
    async with httpx2.AsyncClient(headers=headers, timeout=30) as http:
        async with streamable_http_client(URL, http_client=http) as (read, write):
            async with ClientSession(read, write) as session:
                await session.initialize()
                result = await session.call_tool("search_docs", {"query": question})
                return result.content[0].text


async def main():
    support, sales = await asyncio.gather(
        ask("key-support-123", "What is the refund timeline?"),
        ask("key-sales-456", "Does the invoice show GST?"),
    )
    print("support-bot:", support)
    print("sales-copilot:", sales)


asyncio.run(main())
```

```text
support-bot: Refunds go back to the original payment method within 5 to 7 working days.
sales-copilot: Every invoice shows GSTIN and the tax split as CGST plus SGST or IGST.
```

The server log shows which app made each request (INFO:kb:POST /mcp from support-bot). Requests without a valid key get HTTP 401. A request with a Host header the server does not expect is rejected with HTTP 421 Misdirected Request before it reaches any tool.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> GitHub runs a hosted MCP server at https://api.githubcopilot.com/mcp/. Users connect from VS Code or other hosts with OAuth or a personal access token. GitHub updates the server centrally and nobody has to install or upgrade anything on their own machine.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a shared knowledge base server ready to run in a container. It checks a per app API key on every request and serves a /health route for the load balancer. It runs in stateless JSON mode so it can scale out and it only accepts its own host name. Save it as kb_server.py.

```python
import logging
import os

import uvicorn
from mcp.server.mcpserver import MCPServer
from mcp.server.transport_security import TransportSecuritySettings
from starlette.middleware.base import BaseHTTPMiddleware
from starlette.responses import JSONResponse, PlainTextResponse

logging.basicConfig(level=logging.INFO)
log = logging.getLogger("kb")

API_KEYS = {
    os.environ.get("SUPPORT_BOT_KEY", "key-support-123"): "support-bot",
    os.environ.get("SALES_COPILOT_KEY", "key-sales-456"): "sales-copilot",
}

DOCS = {
    "refund": "Refunds go back to the original payment method within 5 to 7 working days.",
    "gst": "Every invoice shows GSTIN and the tax split as CGST plus SGST or IGST.",
}

mcp = MCPServer("company-kb")


@mcp.tool()
def search_docs(query: str) -> str:
    """Search the company knowledge base."""
    hits = [text for key, text in DOCS.items() if key in query.lower()]
    return hits[0] if hits else "No matching policy found"


@mcp.custom_route("/health", methods=["GET"])
async def health(request):
    return PlainTextResponse("ok")


class ApiKeyAuth(BaseHTTPMiddleware):
    async def dispatch(self, request, call_next):
        if request.url.path == "/health":
            return await call_next(request)
        token = request.headers.get("authorization", "").removeprefix("Bearer ")
        app_name = API_KEYS.get(token)
        if app_name is None:
            return JSONResponse({"error": "unauthorized"}, status_code=401)
        log.info("%s %s from %s", request.method, request.url.path, app_name)
        return await call_next(request)


security = TransportSecuritySettings(
    allowed_hosts=["kb.internal.example.com", "127.0.0.1:*", "localhost:*"],
    allowed_origins=["https://kb.internal.example.com"],
)

app = mcp.streamable_http_app(stateless_http=True, json_response=True, transport_security=security)
app.add_middleware(ApiKeyAuth)

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=int(os.environ.get("PORT", "8080")))
```

### 7.2 Code explanation

- streamable_http_app returns a Starlette app so you can add middleware and run it with uvicorn yourself.
- stateless_http=True drops server side sessions so any instance behind a load balancer can answer any request. json_response=True returns plain JSON instead of an SSE stream which suits short tool calls.
- The ApiKeyAuth middleware maps each key to an app name and rejects unknown keys with 401. Real deployments use OAuth as covered in Module 12 but the shape is the same.
- TransportSecuritySettings lists the Host and Origin values the server accepts. This blocks DNS rebinding attacks. The SDK turns it on by itself only when you bind to localhost.
- Binding to 0.0.0.0 makes the server reachable from outside its container. Put HTTPS termination in front of it and never expose the plain HTTP port to the internet.
- custom_route adds the /health path which the middleware lets through without a key.

### 7.3 Best coding practices

- Require authentication before the first deployment. Never leave a remote server open while you add auth later.
- Read keys and secrets from environment variables or a secret manager and never hard code them.
- Prefer stateless tools so the server can scale horizontally.
- Keep a health route outside the auth check for load balancers and uptime monitors.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python and TypeScript SDKs which serve Streamable HTTP and can be mounted inside an existing web app.
- Starlette and uvicorn in Python (used under the hood by the SDK) or Express in Node.
- The standalone FastMCP project which adds deployment and auth helpers on top of the same ideas.

### 8.2 Frameworks

Remote servers are usually packaged as Docker images and run on Kubernetes or a managed container service or a serverless platform such as Cloudflare Workers. Module 15 covers these options.

### 8.3 Tools

MCP Inspector can connect to a remote URL and send an Authorization header which makes it a quick smoke test after each deployment. curl is handy for checking status codes such as 401 and 421 directly.

### 8.4 When to use each

Run a server remotely when many users or apps share it or when it wraps a central system or when clients cannot start local processes. Keep it local when it needs the user's own files and tools or serves only one person.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One team maintains one server and every client gets updates at once.
- No install step for users. A URL and a token are enough.
- Works for web and mobile and hosted clients that cannot run local processes.

### 9.2 Drawbacks

- You now run a production service with auth and monitoring and on call needs.
- Every call crosses the network so latency and outages become real concerns.
- The server cannot see the user's local files or tools.

### 9.3 Trade-offs

Remote deployment trades extra operational work for central control and easy sharing. For a capability used across a company that trade is almost always worth it.

### 9.4 Common mistakes

- Exposing a server without authentication because it is only internal.
- Binding a development server to 0.0.0.0 on a laptop and exposing it to the whole office network.
- Keeping session state in memory and then adding a second instance without sticky sessions.
- Forgetting a health check so the load balancer keeps sending traffic to a broken instance.

---

## 10. Best Practices

### 10.1 Industry standards

Treat a remote MCP server like any other production API. Use HTTPS and OAuth or token auth and rate limits and structured logs and health checks and versioned deployments.

### 10.2 Optimization techniques

Use stateless mode and JSON responses for short tool calls. Cache expensive lookups inside the server. Publish the server in a registry or internal catalogue so teams reuse it instead of building duplicates.

### 10.3 Performance recommendations

Place the server close to the systems it wraps such as the database. Measure tool latency on the server side so you can separate slow tools from slow networks.

---

## 11. Real Company Usage

### 11.1 Google

Gemini CLI connects to remote MCP servers through an httpUrl entry in its settings file and can send custom headers for auth.

### 11.2 OpenAI

OpenAI's Responses API has a remote MCP tool. You pass a server URL and optional headers and OpenAI's platform calls the server during a response.

### 11.3 Anthropic

Claude supports remote MCP servers as custom connectors in its apps and through the MCP connector in the Messages API. The server must be reachable on a public HTTPS URL.

### 11.4 GitHub

GitHub runs an official hosted MCP server for repositories and issues and pull requests that clients reach over Streamable HTTP with OAuth or a personal access token.

### 11.5 Amazon

Amazon Bedrock AgentCore Runtime can host your MCP server for you and expects it to speak Streamable HTTP in stateless mode.

### 11.6 Microsoft

VS Code supports remote servers of type http in mcp.json and handles OAuth sign in for servers that need it.

### 11.7 Production architecture

A typical setup has a few remote servers each owned by one team and each covering one area such as docs or tickets or billing. They sit behind HTTPS and an API gateway with OAuth and every tool call is logged with the caller's identity.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Deploy the shared knowledge base server from section 7 and connect to it from two different apps with their own keys.

### 12.2 Step-by-step implementation

1. Build the server with one tool and run it with the Streamable HTTP transport.
2. Add API key checks and a /health route.
3. Run it in a container bound to 0.0.0.0 with HTTPS in front.
4. Connect two clients with different keys and confirm the log shows which app called.
5. Send a request without a key and one with a wrong Host header and check you get 401 and 421.
6. Start a second instance behind a load balancer and confirm stateless mode lets either one answer.

### 12.3 Production-ready approach

A production ready remote server has authentication and TLS and Host checks from day one. It runs stateless where possible with health checks and metrics and alerts. Its URL and owner are listed in a catalogue.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a firewall or security group that leaves the server open to the whole internet and a load balancer health check pointing at /mcp which returns an error for a plain GET. Another is a reverse proxy that strips the Authorization header or buffers streamed replies.

### 13.2 Debugging techniques

When a client cannot connect check in this order: DNS and TLS for the URL then the path (/mcp) then the status code. 401 means a bad token and 421 means the Host header is not allowed and 404 often means a wrong path or an expired session. Then reproduce the same request with curl from the client's network.

### 13.3 Monitoring

Monitor uptime and latency and error rate per tool and per client app. Alert on rising 5xx errors and on tool calls that slow down. Other teams now depend on this server.

### 13.4 Logging

Log each request with the calling app or user and the tool name and the duration and the result status. Never log tokens or full sensitive payloads.

### 13.5 Security

Require authentication on every request and serve only over HTTPS. Validate Host and Origin headers and limit network access with firewalls or a private network. Give each client app its own credential so you can revoke one without breaking the others.

### 13.6 Cost optimization

One shared server is cheaper than many duplicate integrations. Stateless servers can scale down to one or two instances at quiet times and serverless platforms can scale to zero.

---

## 14. Summary

### 14.1 Key takeaways

- A remote MCP server runs on separate infrastructure and clients reach it by URL over Streamable HTTP.
- It lets one team maintain a capability that many apps share.
- It brings production duties: authentication and TLS and Host checks and monitoring and scaling.

### 14.2 Important points to remember

- Stateless mode makes horizontal scaling simple.
- Give each client its own credential and log which client made each call.
- Never expose a remote server without authentication.
- The next lesson covers local MCP servers which run on the same machine as the host.

### 14.3 Quick revision

A remote MCP server is deployed separately from the host and reached by URL. It centralises maintenance for many apps but needs proper authentication and TLS and monitoring and scaling. The next lesson covers local MCP servers which run on the same machine as the host.

