# FastMCP

*AI Engineer › MCP › MCP Frameworks & SDKs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/fastmcp

The previous lesson covered the MCP CLI the mcp command for running testing and installing Python servers. This lesson covers FastMCP a high level framework for building MCP servers that goes further than the official Python SDK. It adds composition of several servers into one tools generated directly from an existing OpenAPI spec a rich middleware system for cross-cutting concerns like auth and logging and its own CLI and test client.

![A decorated tool function passing through the FastMCP framework that handles composition and middleware on top of the underlying MCP SDK core before reaching a host application](../images/fastmcp/1785840402509-401357961.png)

*FastMCP sits on top of the same protocol the Python SDK implements. It adds conveniences rather than replacing the protocol.*

---

## 1. Introduction

### 1.1 What is it?

FastMCP is a high level decorator based framework for building MCP servers and clients in Python. Its first version was contributed to the official Python SDK in late 2024 and became the SDK’s built-in FastMCP class. The standalone project kept growing as the fastmcp package on PyPI (version 4.x at the time of writing) and adds features the SDK does not have: mounting several servers into one generating tools from an OpenAPI specification hook based middleware auth providers and a test client that talks to a server in memory. In SDK 2.x the built-in class was renamed MCPServer so the name FastMCP now refers only to the standalone framework.

### 1.2 Why does it exist?

Even with the official SDK removing most JSON-RPC boilerplate teams still faced repeated work: wrapping existing REST APIs one endpoint at a time adding the same authentication check to every tool or wanting to split a large server into smaller logical pieces without running separate processes. FastMCP exists to solve those specific recurring problems on top of the protocol basics the SDK already handles.

### 1.3 Why should you learn it?

A large share of Python MCP servers in the open source community are built on FastMCP because of these extra conveniences. Learning it also sharpens the difference between the protocol itself the reference SDK that implements it and an opinionated framework built on top. That distinction is worth understanding before you adopt any similar tool.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A team already maintains a REST API for their internal customer records fully described by an OpenAPI spec. Rather than hand writing a tool function for every endpoint using the Python SDK they point FastMCP at the existing spec and get a working MCP server with one function call then mount it inside their main server alongside a few custom tools.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Manually wrapping dozens of REST endpoints as individual MCP tools one at a time is slow and repetitive and every hand written wrapper is a new place for a mistake to slip in such as a mismatched parameter name or a forgotten error case.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A framework that can generate tools directly from a spec that already exists and compose several smaller servers into one turns a multi-day wrapping exercise into a task measured in minutes while keeping the generated tools consistent with the API they represent.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| FastMCP instance | The main server object. You decorate functions on it with @mcp.tool @mcp.resource and @mcp.prompt like the SDK’s MCPServer |
| Mounting | Attaching a smaller FastMCP server to a larger one with main.mount(sub namespace="billing") so its tools appear as billing_ |
| OpenAPI generation | FastMCP.from_openapi(openapi_spec=... client=...) creates one tool per API operation instead of writing each by hand |
| Middleware | A class with hooks such as on_call_tool and on_list_tools that runs around every matching request. Used for auth logging timing and rate limits |
| Auth provider | A pluggable component that checks tokens for an HTTP server so tools do not check credentials themselves |
| fastmcp.Client | A client that can connect to a server object in memory a script path or a URL. It is the usual way to test a FastMCP server |

### 3.2 Fundamental principles

FastMCP keeps the core idea of the SDK: a typed Python function becomes a tool through a decorator and its type hints become the input schema. On top of that it adds composition. Several FastMCP instances each possibly owned by a different team can be mounted into one server that a client sees as a single coherent set of tools.

### 3.3 Important components

- The FastMCP instance itself which plays the same role as MCPServer in the official SDK 2.x.
- Mounted sub-servers that let a large server be developed and tested as several smaller independent pieces.
- The middleware stack that centralises concerns like authentication timing and logging instead of repeating them in every tool function.

![A FastMCP server instance with tool and resource handlers two mounted sub-servers for billing and support a middleware stack for auth and logging and tools generated from an OpenAPI spec](../images/fastmcp/1785840404373-29790607.png)

*These are the pieces that go beyond the raw SDK: mounting middleware and spec based generation all sitting on top of the same protocol fundamentals covered in the Python SDK lesson.*

---

## 4. How It Works

### 4.1 Step-by-step workflow

Building a server with FastMCP follows the familiar decorator pattern extended with a few optional composition steps.

> 💡 **Step-by-step workflow**
> 
> - Create a FastMCP instance for the main server.
> - Write and decorate tool functions the same way as with the SDK.
> - Optionally build a sub-server from an existing OpenAPI spec with FastMCP.from_openapi.
> - Mount sub-servers onto the main instance with a namespace.
> - Add middleware classes for cross-cutting concerns then run the server and test it with fastmcp.Client.

### 4.2 Internal processing

A call to a tool on a mounted sub-server is routed by the main instance to that sub-server’s own handler with the name prefix stripped so from the sub-server’s point of view nothing about being mounted changes its code. Middleware wraps every call running before the handler to check things like authentication and after it to log the result.

- Mounting adds the namespace to each tool name (billing_get_balance) so sub-servers can share tool names without collisions.
- Middleware runs in the order it was added. The first one added is the outermost layer so it runs first on the way in and last on the way out.
- OpenAPI generated tools go through the exact same call path as hand written ones once created.

### 4.3 Data flow

A request passes through the middleware chain before reaching the actual handler and back through it on the way out. That gives one place to add logging authentication or rate limiting without touching individual tool functions. FastMCP also ships ready made middleware for logging timing error handling rate limiting and response caching.

![A JSON-RPC request passing through a middleware chain to a tool handler then back through the middleware chain to a JSON-RPC response](../images/fastmcp/1785840405939-986970617.png)

*Every request passes through the middleware chain on the way in and on the way out. SDK 2.x has a low level middleware hook too but FastMCP adds per operation hooks and ready made middleware.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A larger FastMCP deployment often looks like one main server made up of several mounted pieces all sharing the same middleware.

![A main FastMCP server mounting a billing sub-server and a support sub-server sharing middleware for auth and logging connected to a transport layer supporting stdio or streamable HTTP](../images/fastmcp/1785840407391-329744421.png)

*Each mounted sub-server can be developed and tested independently then combined here into a single server a client only ever sees as one connection.*

### 5.2 Component interaction

Mounted sub-servers do not need to know about each other or even about the main server’s middleware since the main instance handles composition transparently. This mirrors good modular design in any codebase where independent pieces are combined at a higher level rather than being tightly coupled to each other directly.

### 5.3 Scalability considerations

Composing servers with mounting is a code organization tool not a scaling mechanism. A composed server still runs as one process so scaling to more concurrent clients still means running it behind the streamable HTTP transport with the same patterns covered in the Python SDK lesson’s scalability discussion.

### 5.4 Where it fits in production

Many production MCP servers use FastMCP because its middleware and auth providers map naturally onto production requirements: central authentication consistent logging and rate limits without extra code in every tool.

---

## 6. Examples

### 6.1 Beginner example

The smallest FastMCP server looks almost the same as an SDK server. FastMCP lets you write @mcp.tool without brackets.

```python
from fastmcp import FastMCP

mcp = FastMCP("hello")


@mcp.tool
def greet(name: str) -> str:
    """Greet a person by name."""
    return f"Namaste {name}!"


if __name__ == "__main__":
    mcp.run()

```

The fastmcp CLI can list and call its tools from the terminal without writing any client code:

```bash
fastmcp list hello.py
# Tools (1)
#   greet(name: str) -> dict
#     Greet a person by name.

fastmcp call hello.py greet name=Asha
# {
#   "result": "Namaste Asha!"
# }
```

### 6.2 Intermediate example

An intermediate example generates tools from an OpenAPI spec. Here the spec is inline and a mock HTTP transport stands in for the real orders service so the script runs anywhere. In real use you load the spec from the service and drop the mock transport.

```python
import asyncio

import httpx2
from fastmcp import Client, FastMCP

SPEC = {
    "openapi": "3.1.0",
    "info": {"title": "Orders API", "version": "1.0"},
    "servers": [{"url": "https://orders.example.com"}],
    "paths": {
        "/orders/{order_id}": {
            "get": {
                "operationId": "get_order",
                "summary": "Get one order by id",
                "parameters": [{"name": "order_id", "in": "path", "required": True, "schema": {"type": "string"}}],
                "responses": {"200": {"description": "The order"}},
            }
        }
    },
}


def fake_backend(request: httpx2.Request) -> httpx2.Response:
    order_id = request.url.path.rsplit("/", 1)[-1]
    return httpx2.Response(200, json={"id": order_id, "status": "shipped", "city": "Pune"})


http = httpx2.AsyncClient(base_url="https://orders.example.com", transport=httpx2.MockTransport(fake_backend))
orders = FastMCP.from_openapi(openapi_spec=SPEC, client=http, name="orders-api")


async def demo():
    async with Client(orders) as client:
        print("tools:", [t.name for t in await client.list_tools()])
        result = await client.call_tool("get_order", {"order_id": "BLR-1042"})
        print(result.content[0].text)


asyncio.run(demo())

```

Running it prints:

```text
tools: ['get_order']
{"id":"BLR-1042","status":"shipped","city":"Pune"}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A platform team generates an MCP server directly from their internal API’s OpenAPI spec mounts it inside a main FastMCP server alongside a handful of custom tools and adds a single authentication middleware that checks a token once for every call regardless of which sub-server the tool actually came from.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example builds a billing sub-server mounts it onto a main server and adds a logging middleware. Run python support_desk.py to start it over stdio or python support_desk.py --demo to test it in memory with fastmcp.Client.

```python
import asyncio
import sys

from fastmcp import Client, FastMCP
from fastmcp.server.middleware import Middleware, MiddlewareContext

billing = FastMCP("billing")


@billing.tool
def get_balance(account_id: str) -> str:
    """Return the current balance of a customer account."""
    return f"Account {account_id} has a balance of Rs 4,200"


main = FastMCP("support-desk")


@main.tool
def ping() -> str:
    """Check that the support desk server is alive."""
    return "pong"


class LogToolCalls(Middleware):
    async def on_call_tool(self, context: MiddlewareContext, call_next):
        print(f"calling tool: {context.message.name}", file=sys.stderr)
        result = await call_next(context)
        print(f"tool finished: {context.message.name}", file=sys.stderr)
        return result


main.add_middleware(LogToolCalls())
main.mount(billing, namespace="billing")


async def demo():
    async with Client(main) as client:
        tools = await client.list_tools()
        print("tools:", sorted(t.name for t in tools))
        result = await client.call_tool("billing_get_balance", {"account_id": "ACC-1042"})
        print("result:", result.content[0].text)


if __name__ == "__main__":
    if "--demo" in sys.argv:
        asyncio.run(demo())
    else:
        main.run()

```

Output of python support_desk.py --demo (the two middleware lines go to stderr):

```text
tools: ['billing_get_balance', 'ping']
calling tool: billing_get_balance
tool finished: billing_get_balance
result: Account ACC-1042 has a balance of Rs 4,200
```

### 7.2 Code explanation

- billing is a small self contained FastMCP server with one tool.
- main is the server clients actually connect to. It defines its own ping tool in addition to what it mounts.
- LogToolCalls subclasses Middleware and overrides on_call_tool so it wraps only tool calls. It prints to stderr because stdout carries the protocol in a stdio server.
- main.mount(billing namespace="billing") exposes get_balance as billing_get_balance in the main server’s tool list.
- demo uses fastmcp.Client(main) which connects to the server object in memory. This is the quickest way to test a FastMCP server without starting a process.

### 7.3 Best coding practices

- Keep sub-servers focused on one area such as billing or support mirroring the single responsibility guidance from earlier SDK lessons.
- Put cross-cutting concerns like logging or authentication in middleware rather than repeating them inside every tool function.
- Choose clear mount prefixes so a client can tell which sub-server a given tool actually belongs to.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- fastmcp the standalone package on PyPI providing the framework covered in this lesson.
- mcp the official SDK. Current fastmcp releases depend on it for the protocol types and transports.
- httpx2 the HTTP client FastMCP uses to call the API behind OpenAPI generated tools.

### 8.2 Frameworks

- FastMCP itself. Older tutorials import FastMCP from mcp.server.fastmcp which was the SDK 1.x class. In SDK 2.x that class is MCPServer and from fastmcp import FastMCP means the standalone framework.
- Existing web frameworks a mounted server’s tools might call into internally the same way any Python code would.

### 8.3 Tools

- The MCP Inspector which fastmcp dev inspector opens for you.
- fastmcp list and fastmcp call for checking a server from the terminal or CI.
- fastmcp install which writes config entries for Claude Desktop Claude Code Cursor and other hosts.

### 8.4 When to use each

- Use the official SDK’s MCPServer for a small server with no need for composition or rich middleware.
- Use FastMCP when a server needs to be composed from smaller pieces generated from an existing API spec or needs shared middleware and auth.
- Remember that both speak the same protocol so a client cannot tell which one built the server.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Generating tools from an existing OpenAPI spec removes most of the manual work of wrapping a REST API.
- Mounting lets large servers be built and tested as smaller independent pieces.
- Middleware centralizes concerns like authentication and logging instead of duplicating them across every tool.

### 9.2 Drawbacks

- Adds an extra dependency beyond the official SDK which matters for teams trying to keep their dependency list minimal.
- The project moves fast and has had breaking changes between major versions (for example mount(prefix=...) became mount(namespace=...)) so tutorials go out of date quickly.

### 9.3 Trade-offs

- OpenAPI generated tools save time but inherit whatever naming and structure the original API already has that is not always ideal for an assistant to reason about.
- Middleware centralizes logic but adds an extra layer to reason about when debugging an unexpected response.

### 9.4 Common mistakes

- Copying old examples that import FastMCP from mcp.server.fastmcp. That path is gone in SDK 2.x.
- Shipping OpenAPI generated tools without reviewing their descriptions leaving an assistant with confusing or overly technical tool names.
- Adding middleware in the wrong order causing logging to run before an authentication check that should have happened first.
- Printing from middleware or tools to stdout in a stdio server which corrupts the protocol stream.

---

## 10. Best Practices

### 10.1 Industry standards

- Pin the fastmcp version explicitly given how actively the framework and the underlying SDK both evolve.
- Review any OpenAPI generated tool’s name and description before exposing it the same way you would review a hand written one.

### 10.2 Optimization techniques

- Use mounting to keep individual sub-servers small enough to test in isolation speeding up iteration.
- Keep middleware functions lightweight since every one added runs on every single tool call.

### 10.3 Performance recommendations

- Order middleware so cheap checks like basic auth validation run before more expensive ones like a database backed permission check.
- Avoid mounting an excessive number of tiny sub-servers since each mount adds a small amount of routing overhead.

---

## 11. Real Company Usage

### 11.1 The official Python SDK

FastMCP 1.0 was contributed to the official Python SDK where it became the high level server API used in the SDK’s own examples. In SDK 2.x that class is called MCPServer.

### 11.2 Prefect

FastMCP is maintained under the Prefect organisation on GitHub and its creator Jeremiah Lowin founded Prefect. The project publishes its docs at gofastmcp.com.

### 11.3 Wrapping existing REST APIs

Teams that already publish an OpenAPI spec commonly use from_openapi to stand up an MCP server for that API in an afternoon and then curate which operations are exposed.

### 11.4 Composing team servers

Organisations with several small servers use mounting to give a host one entry point while each team keeps its own sub-server and tests.

### 11.5 Shared middleware

Platform teams add one authentication and one logging middleware to the main server so every mounted tool gets the same checks and log format.

### 11.6 Multi host installs

fastmcp install writes entries for several hosts such as Claude Desktop Claude Code and Cursor which makes it easy to share one server across a team that uses different tools.

### 11.7 Production architecture

Across these patterns the production shape adds one thing on top of the SDK pattern from earlier lessons: a middleware layer that handles auth and logging consistently across every mounted part of the server.

![An AI assistant talking through an MCP gateway to a FastMCP based server with auth and logging middleware reaching an internal database and an API generated from an OpenAPI spec](../images/fastmcp/1785840408893-39141135.png)

*This is the same overall shape as the raw SDK’s production architecture with FastMCP’s middleware filling in the auth and logging work a raw SDK server would otherwise leave to the surrounding infrastructure alone.*

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Extend the task list server from earlier lessons into a FastMCP based project: keep the task tools on a main server generate a small notes server from a sample OpenAPI spec mount it and add a logging middleware shared by both.

### 12.2 Step-by-step implementation

1. Build a small notes server with FastMCP.from_openapi from a sample notes API spec as in section 6.2.
2. Mount it onto the main task server with namespace="notes".
3. Add the LogToolCalls middleware from section 7 to the main server.
4. Run fastmcp list on the combined server and confirm both task tools and notes_ tools appear.
5. Write a small test with fastmcp.Client that calls one tool from each part and check that the middleware logs both calls.

![A workflow starting from an existing OpenAPI spec generating a server from it mounting it onto a main server adding logging middleware running it over stdio and testing with the Inspector](../images/fastmcp/1785840410441-544266919.png)

*This project combines every FastMCP specific feature covered in this lesson into one small testable server.*

### 12.3 Production-ready approach

For production replace the print based logging middleware with one that writes structured logs to a real logging system add an authentication middleware backed by the team’s existing identity provider and run the combined server behind the streamable HTTP transport.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- Two mounted sub-servers using the same namespace so one set of tools clashes with or shadows the other.
- A middleware hook that forgets to await call_next(context) silently swallowing every request.
- Confusing an OpenAPI generated tool’s odd naming with an actual bug when it simply reflects the original API’s operationId.

### 13.2 Debugging techniques

- Run fastmcp list on the combined server to confirm namespaces did not collide.
- Temporarily remove middleware one at a time to isolate whether an issue is in a handler or in the middleware chain.
- Compare a generated tool’s schema against the original OpenAPI spec directly when its behaviour looks unexpected.

### 13.3 Monitoring

- Use middleware to record per tool call latency and error rate consistently without adding that code to every handler.
- Track mounted sub-servers separately in monitoring dashboards since each one usually maps to a different underlying system.

### 13.4 Logging

- Centralize request and response logging in middleware so every mounted sub-server gets consistent log output automatically.
- Include the mount prefix in log lines making it easy to tell which underlying system a given tool call actually touched.

### 13.5 Security

- Use an auth provider or middleware for authentication rather than checking credentials separately inside each mounted sub-server.
- Review OpenAPI generated tools carefully for any endpoint that should not be exposed to an assistant such as a destructive delete operation.

### 13.6 Cost optimization

- Reuse one main server process for several mounted sub-servers instead of running each as a separate deployment.
- Use FastMCP’s response caching middleware for read only tools whose results do not change often.

---

## 14. Summary

### 14.1 Key takeaways

- FastMCP is a high level framework built on the same protocol as the official Python SDK adding composition OpenAPI generation middleware and a test client.
- Mounting with a namespace combines independently built sub-servers into one server a client sees as a single tool list.
- Middleware classes with hooks like on_call_tool centralise authentication and logging across every mounted piece.

### 14.2 Important points to remember

- In SDK 2.x the built-in class is MCPServer. from fastmcp import FastMCP means the standalone framework.
- Reach for FastMCP when a server needs composition spec based generation or shared middleware beyond what the SDK offers.
- The next topic in this module is LangChain MCP: connecting MCP servers into LangChain agents.

### 14.3 Quick revision

FastMCP builds on the same protocol as the Python SDK and adds server mounting OpenAPI based tool generation middleware and a test client. The next lesson covers LangChain MCP and shows how the tools of servers like these are loaded into a LangChain agent.

![A stadium node for this lesson on FastMCP pointing to a circle node for the next lesson on LangChain MCP](../images/fastmcp/1785840412008-765121253.png)

*From a framework that reduces server boilerplate to connecting those servers into a LangChain based agent.*

