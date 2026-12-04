# Multi-Server Support

*AI Engineer › MCP › Building MCP Clients* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/multi-server-support

The previous lesson covered prompt usage. This final lesson of the module covers multi-server support examining exactly how a client implementation manages connections to several servers at once.

![A host connecting through client A to server A and through client B to server B](../images/multi-server-support/1785830053122-485150978.png)

*This is exactly what multi-server support means in practice: a host managing several independent client connections at once.*

---

## 1. Introduction

### 1.1 What is it?

Multi-server support is the client-side implementation pattern for managing several independent server connections at once aggregating their capabilities into one unified interface.

### 1.2 Why does it exist?

This practical implementation exists to turn the multi-server architecture concepts covered in Module 3 into concrete client-building code.

### 1.3 Why should you learn it?

Most real useful AI applications connect to more than one server making multi-server support essential practical client-building knowledge.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A universal remote control manages several different devices a TV a sound system and a streaming box through one unified interface. Multi-server support gives a client this same kind of unified management over several independent server connections.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI coding assistant needing file system access version control and search capabilities needs a client implementation that manages all three connections cleanly without scattering coordination logic throughout the codebase.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a deliberate multi-server implementation pattern managing several client connections risks becoming tangled hard-to-maintain code.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Multi-server manager | A component coordinating several independent client sessions |
| Aggregation | Combining capabilities from multiple servers into one unified view |
| Partial failure handling | Continuing operation when only some connected servers fail |

### 3.2 Fundamental principles

A dedicated multi-server manager class manages many ClientSessions exposing one unified interface to the rest of the application.

![A multi-server client managing many client sessions through one unified interface](../images/multi-server-support/1785830054898-425666141.png)

*This unified interface pattern is exactly the practical implementation of the host architecture concepts covered back in Module 3.*

### 3.3 Important components

- The multi-server manager covered in this lesson as the central coordination component.
- Namespacing covered here as resolving collisions between similarly named capabilities.
- Partial failure handling covered here as staying operational when one server fails.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The application creates a client session for each configured server.
> - A multi-server manager aggregates their discovered tools resources and prompts into one combined view.
> - When an operation targets a specific capability the manager routes it to the correct underlying client.
> - If one server fails the manager continues operating with the remaining healthy connections.

### 4.2 Internal processing

When server A and server B both expose a tool named search the client cannot pass both to the model under the same name. This naming collision was first covered in Module 3 and is solved with namespacing. The client adds the server name as a prefix such as docs__search and tickets__search and keeps a routing table back to the real server and tool. Use only letters and digits and underscores and hyphens in the final name and keep it within 64 characters. Model APIs such as OpenAI function calling and Anthropic tool use reject names outside that pattern so a dot separator like docs.search can fail.

![Server A exposing search and server B exposing search causing a naming collision resolved with namespacing](../images/multi-server-support/1785830056470-223626514.png)

*This exact collision scenario first covered in multi-server architecture back in Module 3 is precisely what a multi-server client implementation needs to handle correctly.*

### 4.3 Data flow

If client A stays healthy but client B fails a well-built multi-server client continues operating with a reduced toolset rather than failing entirely.

![A multi-server client with client A healthy and client B failed continuing with a reduced toolset](../images/multi-server-support/1785830058134-883142557.png)

*This partial failure handling first covered as failure isolation back in Module 3 is exactly what a resilient multi-server client implementation needs to provide.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson completes Module 11 Building MCP Clients having now covered client initialization server discovery session creation resource consumption prompt usage and finally multi-server support.

![Module 11 complete covering initialization and discovery session creation resource and prompt usage and retry and multi-server support](../images/multi-server-support/1785830059685-153569458.png)

*This full picture is exactly the complete practical client-building foundation the next module Authentication and Security builds on to protect these systems.*

### 5.2 Component interaction

- The next module Authentication and Security covers protecting MCP systems in complete technical depth.
- This connects directly to multi-server architecture covered in Module 3 that this lesson turns into practical client implementation.
- It also connects to tool discovery covered in Module 7 examining how aggregated tools from multiple servers get presented to the AI model.

### 5.3 Scalability considerations

A well-designed multi-server manager scales to dozens of connected servers as long as namespacing and failure isolation are handled deliberately.

### 5.4 Where it fits in production

Most production AI applications with real utility rely on multi-server support to combine capabilities from several independent focused servers.

---

## 6. Examples

### 6.1 Beginner example

Two small servers with different tool names joined into one tool list. Both servers live in the same file and the Client class connects to them in process so you can run it without any setup.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

weather = MCPServer("weather")
calendar = MCPServer("calendar")


@weather.tool()
def get_forecast(city: str) -> str:
    """Tomorrow's forecast for a city."""
    return f"{city}: light rain, 26 C"


@calendar.tool()
def next_meeting() -> str:
    """The next meeting on the calendar."""
    return "Sprint review at 11 am"


async def main():
    async with Client(weather) as w, Client(calendar) as c:
        tools = {}
        for client in (w, c):
            for tool in (await client.list_tools()).tools:
                tools[tool.name] = client
        print("combined tools:", sorted(tools))
        meeting = await tools["next_meeting"].call_tool("next_meeting", {})
        forecast = await tools["get_forecast"].call_tool("get_forecast", {"city": "Mumbai"})
        print(meeting.content[0].text, "|", forecast.content[0].text)


asyncio.run(main())
```

Output:

```text
combined tools: ['get_forecast', 'next_meeting']
Sprint review at 11 am | Mumbai: light rain, 26 C
```

The tools dictionary is the simplest routing table. It maps each tool name to the client that owns it. This only works while no two servers share a tool name.

### 6.2 Intermediate example

Two stdio servers that both expose a tool named search. ClientSessionGroup from the MCP Python SDK connects to both and its component_name_hook renames every tool with the server name so both stay usable. Save the two servers as docs_server.py and tickets_server.py.

```python
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("docs")


@mcp.tool()
def search(query: str) -> str:
    """Search the internal documentation."""
    return f"docs: 2 pages mention '{query}'"


if __name__ == "__main__":
    mcp.run()
```

```python
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("tickets")


@mcp.tool()
def search(query: str) -> str:
    """Search open support tickets."""
    return f"tickets: 5 open tickets mention '{query}'"


if __name__ == "__main__":
    mcp.run()
```

```python
import asyncio
import sys

from mcp import ClientSessionGroup, StdioServerParameters


def namespaced(name, server_info):
    return f"{server_info.name}__{name}"


async def main():
    async with ClientSessionGroup(component_name_hook=namespaced) as group:
        for script in ["docs_server.py", "tickets_server.py"]:
            await group.connect_to_server(StdioServerParameters(command=sys.executable, args=[script]))
        print("tools:", sorted(group.tools))
        for name in ["docs__search", "tickets__search"]:
            result = await group.call_tool(name, {"query": "refund"})
            print(result.content[0].text)


asyncio.run(main())
```

Output:

```text
tools: ['docs__search', 'tickets__search']
docs: 2 pages mention 'refund'
tickets: 5 open tickets mention 'refund'
```

Without the hook the group raises an error when the second server brings a tool name that already exists. That is better than silently replacing the first tool.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A production coding assistant's multi-server manager aggregates tools from file system version control and search servers presenting the AI model with one namespaced unified toolset while continuing to function if any single server temporarily goes down.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a multi-server manager you control fully. It connects to every configured server with a time limit and records the ones that fail. It builds a namespaced routing table and routes each call to the right server and turns errors into plain messages so one bad server never crashes the host. billing_server.py does not exist on purpose to show failure isolation. Use the two servers from section 6.2.

```python
import asyncio
import re
import sys
from contextlib import AsyncExitStack

from mcp import Client, StdioServerParameters

SERVERS = {
    "docs": StdioServerParameters(command=sys.executable, args=["docs_server.py"]),
    "tickets": StdioServerParameters(command=sys.executable, args=["tickets_server.py"]),
    "billing": StdioServerParameters(command=sys.executable, args=["billing_server.py"]),
}


def safe_name(server: str, tool: str) -> str:
    return re.sub(r"[^A-Za-z0-9_-]", "_", f"{server}__{tool}")[:64]


class MultiServerClient:
    def __init__(self, servers: dict):
        self.servers = servers
        self.stack = AsyncExitStack()
        self.clients: dict[str, Client] = {}
        self.routes: dict[str, tuple[str, str]] = {}
        self.failed: dict[str, str] = {}

    async def __aenter__(self):
        for name, params in self.servers.items():
            try:
                async with asyncio.timeout(10):
                    self.clients[name] = await self.stack.enter_async_context(Client(params))
            except Exception as error:
                self.failed[name] = type(error).__name__
        await self.refresh_tools()
        return self

    async def __aexit__(self, *exc_info):
        await self.stack.aclose()

    async def refresh_tools(self):
        self.routes.clear()
        for server, client in self.clients.items():
            for tool in (await client.list_tools()).tools:
                self.routes[safe_name(server, tool.name)] = (server, tool.name)

    async def call(self, public_name: str, arguments: dict) -> str:
        if public_name not in self.routes:
            return f"unknown tool {public_name}"
        server, tool = self.routes[public_name]
        try:
            result = await self.clients[server].call_tool(tool, arguments)
        except Exception as error:
            return f"{server} failed: {type(error).__name__}"
        return result.content[0].text


async def main():
    async with MultiServerClient(SERVERS) as hub:
        print("connected:", sorted(hub.clients), "failed:", sorted(hub.failed))
        print("tools for the model:", sorted(hub.routes))
        print(await hub.call("tickets__search", {"query": "UPI refund"}))
        print(await hub.call("billing__invoice", {"id": "INV-7"}))


asyncio.run(main())
```

Output:

```text
connected: ['docs', 'tickets'] failed: ['billing']
tools for the model: ['docs__search', 'tickets__search']
tickets: 5 open tickets mention 'UPI refund'
unknown tool billing__invoice
```

### 7.2 Code explanation

- __aenter__ connects to each server inside its own try block. A server that fails is stored in failed and the rest keep working.
- safe_name builds names such as tickets__search that model APIs accept. routes maps each public name back to the real server and tool.
- call looks up the route and calls the right client. A missing route or a failing server returns a readable message that can go back to the model.
- refresh_tools can be called again when a server sends notifications/tools/list_changed so the routing table stays correct.
- All clients sit on one AsyncExitStack so leaving the block closes every connection and every child process.

### 7.3 Best coding practices

- Always namespace aggregated tools and resources and prompts with the server name.
- Keep public tool names to letters and digits and underscores and hyphens within 64 characters.
- Isolate failures per server during connection and during every call.
- Keep the routing table in one place and rebuild it when a server reports that its tool list changed.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The MCP Python SDK. Client and ClientSession are the building blocks and ClientSessionGroup connects to several servers with a hook for renaming tools.
- LangChain's langchain-mcp-adapters package whose MultiServerMCPClient loads tools from several servers as LangChain tools for LangGraph agents.

### 8.2 Frameworks

Most agent frameworks accept a list of MCP servers. The OpenAI Agents SDK takes an mcp_servers list on an Agent and LangChain's MultiServerMCPClient takes a dictionary of named server connections. Check how each one handles two servers with the same tool name before you depend on it. If it does not rename tools for you then add prefixes yourself or filter the tools you pass to the model.

### 8.3 Tools

MCP Inspector tests one server at a time but helps identify potential naming collisions before combining servers into a multi-server client.

### 8.4 When to use each

Build a custom multi-server manager when you need fine control over aggregation and routing and use a framework when standard behavior suffices.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Multi-server support lets one application combine capabilities from several independent focused servers.
- Failure isolation keeps the overall application resilient to individual server outages.

### 9.2 Drawbacks

- Naming collisions between servers require deliberate namespacing to resolve.
- Managing many client connections adds coordination complexity compared to a single-server client.

### 9.3 Trade-offs

Multi-server support trades some added coordination complexity for significantly richer capability coverage across an application.

### 9.4 Common mistakes

- Not namespacing aggregated capabilities causing ambiguous or incorrect routing when two servers share a name.
- Letting one failed server crash the entire multi-server client instead of isolating the failure.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice namespaces aggregated capabilities and isolates failures at the individual server level in every multi-server client.

### 10.2 Optimization techniques

Initialize connections to multiple servers concurrently at startup rather than sequentially reducing overall client startup time.

### 10.3 Performance recommendations

Cache each server's discovered capabilities separately only re-aggregating when an individual server signals a change.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Code names every MCP tool as mcp__ followed by the server name and two underscores and the tool name. Two servers can both offer a search tool and the model still sees two distinct names.

### 11.2 OpenAI

The OpenAI Agents SDK lets an agent use several MCP servers at once through its mcp_servers list. The SDK collects the tools from every server and sends the call back to the server that owns the tool.

### 11.3 LangChain

The langchain-mcp-adapters package provides MultiServerMCPClient which connects to several stdio and HTTP servers by name and returns their tools as one list for a LangGraph agent.

### 11.4 MCP Python SDK

The official Python SDK ships ClientSessionGroup which aggregates tools and resources and prompts from several sessions and accepts a hook that renames components to avoid collisions.

### 11.5 Production architecture

A typical production host namespaces every tool and keeps one routing table. It watches the health of each server separately and keeps serving with a smaller toolset when one server is down.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a multi-server client aggregating tools from two servers with a deliberate naming collision resolved through namespacing.

### 12.2 Step-by-step implementation

1. Build two simple MCP servers both exposing a tool with the same name.
2. Build a multi-server client connecting to both.
3. Aggregate their tools with namespacing to resolve the naming collision.
4. Simulate one server failing and confirm the client continues working with the other.

### 12.3 Production-ready approach

A production-ready approach namespaces every aggregated capability deliberately and isolates every server's failure never letting one bad connection break the entire client.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an unresolved naming collision silently causing the wrong tool to be called when two servers share a name.

### 13.2 Debugging techniques

When a tool call produces unexpected behavior in a multi-server client check for naming collisions across the connected servers first.

### 13.3 Monitoring

Track the health of each connected server independently giving clear visibility into exactly which one is causing a partial outage.

### 13.4 Logging

Log which server ultimately handled every routed operation making multi-server routing issues much easier to trace.

### 13.5 Security

Apply consistent access control and credential management across every connected server even though each is independently managed.

### 13.6 Cost optimization

Efficient multi-server aggregation avoids redundant client connections and unnecessary re-aggregation reducing overall resource usage.

---

## 14. Summary

### 14.1 Key takeaways

- Multi-server support manages several independent client connections aggregating their capabilities into one unified interface.
- Namespacing resolves collisions between similarly named capabilities from different servers.
- A resilient multi-server client isolates failures continuing with a reduced toolset rather than failing entirely.

### 14.2 Important points to remember

- This completes Module 11 Building MCP Clients covering the full practical implementation of a real client.
- Always namespace aggregated capabilities to avoid ambiguous routing.
- The next module Authentication and Security covers protecting MCP systems in complete technical depth.

### 14.3 Quick revision

Multi-server support manages several independent client connections namespacing their aggregated capabilities and isolating failures to stay resilient. This completes Module 11 Building MCP Clients. The next module Authentication and Security covers protecting MCP systems in complete technical depth.

