# MCP vs APIs

*AI Engineer › MCP › Introduction to MCP* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-vs-apis

The previous lesson compared MCP against traditional tool calling. This lesson compares MCP against APIs directly examining the protocol level differences between a standard REST API and an MCP server.

![A REST API for human developers compared with MCP for AI models at runtime](../images/mcp-vs-apis/1785824432026-670298508.png)

*This diagram contrasts a traditional REST API against MCP.*

---

## 1. Introduction

### 1.1 What is it?

An API most commonly a REST API is a general-purpose interface designed for developers to integrate against. MCP is a specific protocol designed for AI models to discover and use tools at runtime.

### 1.2 Why does it exist?

MCP servers often wrap an existing API. Engineers who already know REST then ask what MCP really adds. The short answer is a standard way for an AI application to list tools and call them and get results in one format no matter which company built the server.

### 1.3 Why should you learn it?

Most engineers already know REST well. Mapping MCP onto that knowledge (endpoints become tools and API docs become tool descriptions) is one of the fastest ways to understand what an MCP server is really doing.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant menu written for humans lists dishes in prose. A structured order form filled out by a machine lists exact item codes and quantities. A REST API is like the menu designed for a human developer to read and integrate against. MCP is like the structured order form designed for an AI model to use directly at runtime.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A company already has a REST API for its product catalog built for human developers. Making this catalog usable by an AI model at runtime without needing a developer to hardcode every possible interaction in advance is exactly the gap MCP fills.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Teams often ask whether they should build an API or an MCP server. In practice the answer is usually both. The API stays the source of truth for web apps and mobile apps and partners. A thin MCP server sits on top so AI applications can use a curated part of it.

---

## 3. Core Concepts

### 3.1 Key terminology

| Aspect | REST API | MCP |
|---|---|---|
| Primary audience | Developers writing client code | AI applications that show tools to a model at runtime |
| Discovery | Documentation or an OpenAPI spec read before coding | A tools/list request answered by the server during the session |
| Message format | HTTP verbs on many URLs (GET /products/2) | JSON-RPC 2.0 messages (method tools/call) |
| Transport | HTTP | stdio for local servers or Streamable HTTP for remote ones |
| Session | Usually stateless requests | Starts with an initialize handshake that agrees version and capabilities |
| Usage pattern | Fixed endpoints integrated once at build time | Tools invoked dynamically as the AI model decides |
| Relationship to MCP | Often wrapped by an MCP server | Frequently sits on top of an existing API |

### 3.2 Fundamental principles

Using a REST API a developer reads documentation and writes custom client code per endpoint resulting in fixed endpoints and schemas.

![A developer reading API docs writing custom client code per endpoint resulting in fixed endpoints and schemas](../images/mcp-vs-apis/1785800217613-109355018.png)

*This is exactly the traditional REST API integration pattern built once by a human developer ahead of time.*

### 3.3 Important components

- The audience. A REST API is read by developers who write client code. MCP tools are listed to an AI application which shows them to a model at runtime.
- The message format. REST maps actions to URLs and HTTP verbs. MCP uses JSON-RPC 2.0 messages with fixed methods such as tools/list and tools/call.
- The session. REST requests are usually independent. An MCP connection starts with an initialize handshake where both sides agree on a protocol version and capabilities.
- The relationship. An MCP server very often wraps an existing API. It does not replace it.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A company already has a REST API serving its data or functionality.
> - A developer builds an MCP server that wraps this existing API.
> - The MCP server exposes the API's functionality as discoverable tools.
> - An AI model connects through an MCP client and discovers these tools at runtime without a developer needing to hardcode each interaction.

### 4.2 Internal processing

With MCP the AI model connects through an MCP client that discovers available tools at runtime from a server that wraps an underlying API.

![An AI model connecting through an MCP client discovering available tools at runtime with an MCP server wrapping an underlying API](../images/mcp-vs-apis/1785800219464-867474864.png)

*This runtime discovery process is exactly what an AI model needs and exactly what a traditional REST API does not provide on its own.*

### 4.3 Data flow

An underlying API or database sits behind an MCP server that adds standard discovery authentication and formatting on top of it.

![An underlying API or database behind an MCP server adding standard discovery authentication and format](../images/mcp-vs-apis/1785800221059-858860030.png)

*This layering relationship is exactly how most real MCP servers are built adding an AI-friendly layer on top of an already-existing system.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A REST API is designed for human developers while an MCP server is designed for AI models operating at runtime.

![A REST API designed for human developers compared with an MCP server designed for AI models at runtime](../images/mcp-vs-apis/1785800222566-261440668.png)

*This difference in intended audience is exactly the core distinction between the two even when an MCP server is built directly on top of a REST API.*

### 5.2 Component interaction

- This connects directly to the problems solved by MCP covered earlier in this module particularly the missing discovery mechanism.
- The next lesson compares MCP against function calling a closely related but distinct concept.
- Module 5 Transport Mechanisms covers the technical transports including HTTP used to carry MCP traffic.

### 5.3 Scalability considerations

Wrapping an existing API that already scales usually adds little overhead because the underlying system does the heavy lifting. Two things change. A local stdio MCP server runs once per user on their own machine. A remote Streamable HTTP server is shared and must be scaled like any web service. Also an agent may call tools in loops so expect more API calls per user than a normal app makes.

### 5.4 Where it fits in production

Most production MCP servers wrap an existing internal API or database rather than replacing it entirely.

---

## 6. Examples

### 6.1 Beginner example

The clearest beginner example is to look at what goes over the wire. Below is the same product lookup done as a REST call and as an MCP tool call. REST uses a different URL and HTTP verb for each action. MCP sends a JSON-RPC 2.0 message where the method is always tools/call and the tool name is inside params. Over Streamable HTTP every MCP message is a POST to one endpoint such as /mcp.

```text
# REST API call
GET /products/2 HTTP/1.1
Authorization: Bearer demo-token

HTTP/1.1 200 OK
{"id": 2, "name": "Copper water bottle", "price": 899}

# The same lookup as an MCP tool call (JSON-RPC 2.0)
{"jsonrpc": "2.0", "id": 7, "method": "tools/call",
 "params": {"name": "get_product", "arguments": {"product_id": 2}}}

{"jsonrpc": "2.0", "id": 7, "result": {
  "content": [{"type": "text", "text": "Copper water bottle costs Rs 899"}],
  "isError": false}}
```

### 6.2 Intermediate example

When you wrap several endpoints the tool list is the contract the model reads. This short script shows the schemas that MCPServer generates for two catalog tools. Type hints decide the JSON types and default values make an argument optional. The docstring tells the model when to use each tool.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("catalog-contract")


@mcp.tool()
def search_products(query: str, max_price: int = 1000) -> str:
    """Search the product catalog by keyword. Use when the user describes an item."""
    return "stub"


@mcp.tool()
def get_product(product_id: int) -> str:
    """Get one product by its numeric id. Use after search_products."""
    return "stub"


async def main():
    async with Client(mcp) as client:
        for tool in (await client.list_tools()).tools:
            schema = tool.input_schema
            print(tool.name, "->", tool.description)
            print("  properties:", json.dumps(schema["properties"]))
            print("  required:", schema.get("required", []))


asyncio.run(main())
```

Output:

```text
search_products -> Search the product catalog by keyword. Use when the user describes an item.
  properties: {"query": {"title": "Query", "type": "string"}, "max_price": {"default": 1000, "title": "Max Price", "type": "integer"}}
  required: ['query']
get_product -> Get one product by its numeric id. Use after search_products.
  properties: {"product_id": {"title": "Product Id", "type": "integer"}}
  required: ['product_id']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company with an internal REST API for customer data builds an MCP server on top of it. The support assistant gets three tools (find customer and recent orders and open tickets) instead of the forty endpoints in the API. The API keeps its own rate limits and audit logs. The MCP server adds tool descriptions and trims responses. It also checks which agent is calling.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is an MCP server that wraps an existing REST API. To keep it runnable offline the script also starts a small local catalog API on a random port. The MCP part uses the Python SDK 2.x.

```python
import asyncio
import json
import os
import threading
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import parse_qs, urlparse

import httpx

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

PRODUCTS = [
    {"id": 1, "name": "Steel tiffin box", "price": 450},
    {"id": 2, "name": "Copper water bottle", "price": 899},
    {"id": 3, "name": "Steel water bottle", "price": 520},
]


class CatalogAPI(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.headers.get("Authorization") != "Bearer demo-token":
            return self.reply(401, {"error": "unauthorised"})
        url = urlparse(self.path)
        if url.path == "/products/search":
            q = parse_qs(url.query).get("q", [""])[0].lower()
            return self.reply(200, [p for p in PRODUCTS if q in p["name"].lower()])
        if url.path.startswith("/products/"):
            pid = int(url.path.rsplit("/", 1)[1])
            match = [p for p in PRODUCTS if p["id"] == pid]
            return self.reply(200, match[0]) if match else self.reply(404, {"error": "not found"})
        self.reply(404, {"error": "unknown path"})

    def reply(self, status, body):
        data = json.dumps(body).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(data)

    def log_message(self, *args):
        pass


api = HTTPServer(("127.0.0.1", 0), CatalogAPI)
threading.Thread(target=api.serve_forever, daemon=True).start()
BASE_URL = f"http://127.0.0.1:{api.server_port}"
TOKEN = os.environ.get("CATALOG_TOKEN", "demo-token")

mcp = MCPServer("product-catalog", log_level="WARNING")


def call_api(path: str, params: dict | None = None):
    response = httpx.get(
        f"{BASE_URL}{path}",
        params=params,
        headers={"Authorization": f"Bearer {TOKEN}"},
        timeout=10,
    )
    if response.status_code == 404:
        raise ToolError(f"Nothing found at {path}")
    response.raise_for_status()
    return response.json()


@mcp.tool()
def search_products(query: str) -> str:
    """Search the product catalog by keyword and return matching names and prices"""
    items = call_api("/products/search", {"q": query})
    return "\n".join(f"{p['id']}: {p['name']} Rs {p['price']}" for p in items) or "no match"


@mcp.tool()
def get_product(product_id: int) -> str:
    """Get one product by its numeric id"""
    p = call_api(f"/products/{product_id}")
    return f"{p['name']} costs Rs {p['price']}"


async def main():
    async with Client(mcp) as client:
        tools = await client.list_tools()
        print("Tools:", [t.name for t in tools.tools])
        result = await client.call_tool("search_products", {"query": "bottle"})
        print(result.content[0].text)
        result = await client.call_tool("get_product", {"product_id": 2})
        print(result.content[0].text)
        result = await client.call_tool("get_product", {"product_id": 99})
        print("is_error:", result.is_error, "|", result.content[0].text)
    api.shutdown()


asyncio.run(main())
```

Output:

```text
Tools: ['search_products', 'get_product']
2: Copper water bottle Rs 899
3: Steel water bottle Rs 520
Copper water bottle costs Rs 899
is_error: True | Error executing tool get_product: Nothing found at /products/99
```

### 7.2 Code explanation

- CatalogAPI is a tiny local REST API that stands in for a real company API. It needs a bearer token and has a search endpoint and a get by id endpoint.
- call_api is the only place that knows the base URL and the token. The token comes from an environment variable and is never a tool argument so the model can never see or change it.
- Each REST endpoint the model actually needs becomes one MCP tool. The tool turns the JSON body into short readable text which is easier for a model to use.
- A 404 from the API becomes a ToolError. The client receives a normal result with is_error set to True and a clear message the model can read and react to.
- Client(mcp) connects in memory for the demo. A real host would start the server over stdio or connect over Streamable HTTP and see the same tools.

### 7.3 Best coding practices

- Reuse an existing well-tested API inside an MCP server rather than duplicating its logic.
- Keep the MCP tool's description clear and accurate since the AI model relies on it to decide when to call the tool.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- HTTP clients such as httpx or requests in Python (or fetch in TypeScript) used inside the MCP server to call the underlying REST API.
- The official MCP SDKs for Python and TypeScript and other languages. They add the JSON-RPC protocol and the tools/list and tools/call handlers and the transports.

### 8.2 Frameworks

The high level MCPServer class in the official Python SDK 2.x (called FastMCP in SDK 1.x) makes wrapping an existing API quick: one decorated function per tool. The standalone fastmcp package adds helpers such as generating a server from an OpenAPI spec. Module 16 covers these frameworks.

### 8.3 Tools

An OpenAPI specification describes REST endpoints in a machine readable way. It helps you pick which endpoints are worth wrapping. Some tools can even generate an MCP server from it. MCP Inspector is the tool for testing the result because it shows the exact tool list and lets you call each tool by hand.

### 8.4 When to use each

Keep a REST API for general developer integration and add an MCP server specifically when AI models need runtime access to that same functionality.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- MCP adds runtime discoverability that a plain REST API does not provide by itself.
- Wrapping an existing API avoids duplicating already-working business logic.

### 9.2 Drawbacks

- Adding an MCP layer introduces one more component to build deploy and maintain.
- Not every REST API endpoint makes sense as an AI-facing tool so some curation is needed.

### 9.3 Trade-offs

MCP trades the simplicity of a direct API call for the added benefit of runtime discovery and standardized AI model access.

### 9.4 Common mistakes

- Wrapping every single API endpoint as an MCP tool even ones that make no sense for an AI model to call directly.
- Assuming MCP replaces the underlying API entirely rather than adding an AI-friendly layer on top of it.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice treats MCP servers as a thin curated layer over an existing already-proven API rather than a full replacement.

### 10.2 Optimization techniques

Wrap only the API endpoints genuinely useful for an AI model keeping the exposed tool set focused and clear.

### 10.3 Performance recommendations

Cache underlying API responses inside the MCP server where appropriate to avoid redundant calls for frequently requested data.

---

## 11. Real Company Usage

### 11.1 GitHub

The GitHub MCP server is maintained by GitHub and exposes repository and issue and pull request actions as tools. Under the hood it calls the same GitHub REST and GraphQL APIs that developers use directly.

### 11.2 Stripe

Stripe publishes an MCP server that wraps parts of the Stripe API (customers and payment links and documentation search) so an agent can use them without custom integration code.

### 11.3 Amazon Web Services

AWS Labs publishes open source MCP servers on GitHub for several AWS services and for AWS documentation. Each one wraps existing AWS APIs and SDK calls.

### 11.4 Microsoft

Microsoft publishes MCP servers for products such as Azure and Playwright. VS Code can connect to them from Copilot Chat in agent mode.

### 11.5 Atlassian and Notion

Atlassian (Jira and Confluence) and Notion offer remote MCP servers that sit in front of their existing REST APIs. The user signs in with OAuth and the agent calls curated tools instead of raw endpoints.

### 11.6 OpenAPI generators

Several open source projects and the standalone FastMCP library can generate an MCP server from an OpenAPI specification. Generated servers are a fast start but most teams then trim and rename the tools by hand.

### 11.7 Production architecture

A typical production architecture keeps the underlying REST API as the source of truth with an MCP server layered on top specifically for AI model access.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an MCP server that wraps a public REST API exposing a curated subset of its endpoints as tools.

### 12.2 Step-by-step implementation

1. Pick a simple public REST API with a few useful endpoints.
2. Build an MCP server wrapping two or three of those endpoints as tools.
3. Connect a client and confirm the tools are discoverable at runtime.
4. Compare the AI model's experience calling these tools versus reading raw API documentation.

### 12.3 Production-ready approach

A production-ready approach curates which API endpoints become MCP tools rather than exposing an entire API surface indiscriminately.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an MCP tool silently failing when the underlying API changes its response format without the wrapper being updated. Another one is returning a raw Python dict or a huge JSON body when the tool is declared to return a string. Shape the API response into short text or a typed result.

### 13.2 Debugging techniques

When an MCP tool misbehaves check whether the underlying API it wraps has changed independently.

### 13.3 Monitoring

Monitor both the MCP server and the underlying API it wraps since a failure in either layer can cause tool errors.

### 13.4 Logging

Log both the MCP tool call and the underlying API request it triggers making it easier to trace failures across the two layers.

### 13.5 Security

Apply the underlying API's authentication requirements inside the MCP server rather than loosening them for convenience. Keep the API key in an environment variable on the server side and never in a tool argument. If the MCP server itself is remote it needs its own authentication too (the MCP authorization spec uses OAuth 2.1 and is covered in Module 12).

### 13.6 Cost optimization

Every tool call the model makes becomes at least one API call. If the API is billed per request (a maps or SMS provider for example) a chatty agent can multiply the bill. Cache slow changing responses inside the MCP server and return only the fields the model needs so the reply also uses fewer tokens.

---

## 14. Summary

### 14.1 Key takeaways

- A REST API is designed for human developers integrating at build time.
- MCP is designed for AI models discovering and using tools at runtime.
- MCP servers frequently wrap an existing API rather than replacing it.

### 14.2 Important points to remember

- Runtime discovery is the key capability MCP adds on top of a traditional API.
- Curate which API endpoints become MCP tools rather than exposing everything.
- The next lesson compares MCP against function calling a closely related but distinct concept.

### 14.3 Quick revision

A REST API serves human developers integrating at build time while MCP serves AI models discovering and using tools at runtime often by wrapping that same underlying API. The next lesson compares MCP against function calling a closely related but distinct concept covered in more depth.

