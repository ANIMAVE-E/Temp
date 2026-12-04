# Tool Discovery

*AI Engineer › MCP › MCP Tools* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/tool-discovery

The previous lesson covered tool schemas. This lesson covers tool discovery. It shows how a client learns which tools a server exposes before any of them can be called.

![A client sending a tools list request to a server and the server responding with a tool list](../images/tool-discovery/1785826207285-273026233.png)

*The client sends tools/list and the server answers with its tool list.*

---

## 1. Introduction

### 1.1 What is it?

Tool discovery is the client asking a server for its list of tools with a tools/list request. Each entry has the tool's name its description and its inputSchema plus optional fields such as title outputSchema and annotations. A client normally does this right after the initialize handshake.

### 1.2 Why does it exist?

Discovery exists so the AI model knows exactly what actions are available to it without needing every tool hardcoded into the host in advance.

### 1.3 Why should you learn it?

Understanding discovery explains exactly how a growing set of tools from multiple servers gets combined into what the AI model actually sees.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A new employee reviewing an equipment manual before their first shift learns exactly what tools are available and what each one does rather than guessing. Tool discovery gives an AI model this same kind of upfront orientation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI application connecting to a new unfamiliar server has no way of knowing what actions it can trigger without asking and discovery is exactly the mechanism that answers this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without discovery every tool would need to be hardcoded into the host in advance breaking the moment a server added removed or changed a tool.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| tools/list | The request a client sends to discover the available tools |
| Discovery response | The tools array. Each tool has a name a description and an inputSchema and may have title outputSchema and annotations |
| Cursor and nextCursor | Pagination fields. If the response contains nextCursor the client sends tools/list again with that cursor to get the next page |
| listChanged | A flag in the server's tools capability saying it will tell clients when its tool list changes |
| List changed event | The message a server sends when tools are added or removed. In 2025 protocol versions it is notifications/tools/list_changed. From 2026-07-28 it arrives on a subscriptions/listen stream |
| Tool aggregation | Combining tools discovered from several servers into one list for the model |

### 3.2 Fundamental principles

A discovery response lists each tool's name description and input schema giving the AI model everything it needs to decide when and how to call it.

![A discovery response made up of name description and input schema](../images/tool-discovery/1785826209356-170635310.png)

*Each discovered tool has a name, a description and an input schema.*

### 3.3 Important components

- The tools/list request and its cursor based pagination.
- The shape of each tool entry in the discovery response.
- Change events that tell the client to discover again.
- Aggregation and namespacing when a host talks to several servers.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - After initialize the client sends tools/list. If the response has a nextCursor it keeps asking until there are no more pages.
> - The host caches the list for the session.
> - The host merges these tools with tools from other servers and gives each one a unique name.
> - The combined list is given to the AI model. If the server later reports that its list changed the host discovers again and updates the model's tool list.

### 4.2 Internal processing

Tool discovery happens right after connect and initialize before any tool actually gets called matching the same workflow pattern covered back in Module 1.

![Connect initialize discover tools and present to the AI model](../images/tool-discovery/1785826210937-58407829.png)

*Connect, initialize, discover tools, then present them to the model.*

### 4.3 Data flow

A host combines tools from server A and server B into one list. This follows the multi-server pattern from Module 3. Two servers can both have a tool called read so hosts usually add the server name as a prefix to keep every name unique.

![Server A tools and server B tools being combined by the host into one list](../images/tool-discovery/1785826212587-752747166.png)

*Tools from two servers are merged by the host into one list.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The full discovery flow runs from host through client to server returning a tool list that ultimately gets presented to the AI model.

![A host connecting through a client to a server receiving a tool list and presenting it to the AI model](../images/tool-discovery/1785826214384-353784154.png)

*Discovery runs from host to client to server and the tool list ends up in front of the model.*

### 5.2 Component interaction

- The next lesson covers tool invocation which is the call that follows discovery.
- This connects to MCP host architecture and multi-server architecture in Module 3 where hosts combine several servers.
- It also connects to tool schemas from the previous lesson because every discovery response carries them.

### 5.3 Scalability considerations

Every tool definition is sent to the model on every turn and costs tokens. A large tool list also makes it harder for the model to pick the right tool. Hosts handle this by letting users switch tools off and by loading only the servers a task needs.

### 5.4 Where it fits in production

Every production MCP client performs tool discovery typically once per session right after connecting to each configured server.

---

## 6. Examples

### 6.1 Beginner example

A weather server with two tools. The client discovers them and prints each name with its parameters and description. The code uses version 2 of the official Python SDK (pip install mcp) with the server running in memory.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

mcp = MCPServer("weather")


@mcp.tool()
def current_temperature(city: str) -> str:
    """Get the current temperature in a city."""
    return f"{city}: 31 C"


@mcp.tool()
def rain_forecast(city: str, days: int = 3) -> str:
    """Get the chance of rain in a city for the next few days."""
    return f"{city}: 60% chance of rain in the next {days} days"


async def main():
    async with Client(mcp) as client:
        result = await client.list_tools()
        for tool in result.tools:
            params = list(tool.input_schema["properties"])
            print(f"{tool.name}{params}: {tool.description}")


asyncio.run(main())
```

```text
current_temperature['city']: Get the current temperature in a city.
rain_forecast['city', 'days']: Get the chance of rain in a city for the next few days.
```

### 6.2 Intermediate example

A host that talks to three servers. Two of them have a tool named read. The host discovers all of them and builds a routing table keyed by alias__tool so every name the model sees is unique. When the model picks a name the host looks up which client and which original tool name to use.

```python
import asyncio
from contextlib import AsyncExitStack

from mcp import Client
from mcp.server.mcpserver import MCPServer

files = MCPServer("files")
git = MCPServer("git")
search = MCPServer("search")


@files.tool(name="read")
def read_file(path: str) -> str:
    """Read a text file from the project."""
    return f"contents of {path}"


@git.tool()
def status() -> str:
    """Show changed files in the repository."""
    return "modified: app.py"


@search.tool(name="read")
def fetch_page(url: str) -> str:
    """Fetch a web page and return its text."""
    return f"text of {url}"


async def main():
    servers = {"files": files, "git": git, "search": search}
    async with AsyncExitStack() as stack:
        routes = {}
        for alias, server in servers.items():
            client = await stack.enter_async_context(Client(server))
            for tool in (await client.list_tools()).tools:
                routes[f"{alias}__{tool.name}"] = (client, tool.name)

        print("tools shown to the model:", sorted(routes))

        client, real_name = routes["search__read"]
        result = await client.call_tool(real_name, {"url": "https://example.com"})
        print("search__read ->", result.content[0].text)


asyncio.run(main())
```

```text
tools shown to the model: ['files__read', 'git__status', 'search__read']
search__read -> text of https://example.com
```

Without the prefix one read tool would hide the other and the model could call the wrong server. Claude Code uses the same idea and names MCP tools like mcp__servername__toolname.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A coding assistant discovers tools from a file system server a version control server and a search server presenting the AI model with one combined toolset spanning all three at the start of a session.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete example handles the two things a real client must handle. It follows nextCursor until every page has been read and it listens for list changed events so its cache never goes stale. The server adds a new tool at runtime and tells the client.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import Context, MCPServer

mcp = MCPServer("store")


@mcp.tool()
def list_products() -> str:
    """List the products in the store."""
    return "rice, dal, oil"


def apply_discount(product: str, percent: int) -> str:
    """Apply a discount to a product."""
    return f"{percent}% off {product}"


@mcp.tool()
async def enable_admin_tools(ctx: Context) -> str:
    """Turn on the admin tools for this store."""
    mcp.add_tool(apply_discount)
    await ctx.notify_tools_changed()
    return "admin tools enabled"


async def discover_all(client: Client) -> list:
    tools, cursor = [], None
    while True:
        page = await client.list_tools(cursor=cursor)
        tools.extend(page.tools)
        cursor = page.next_cursor
        if cursor is None:
            return tools


async def main():
    async with Client(mcp) as client:
        cache = await discover_all(client)
        print("first discovery:", [tool.name for tool in cache])

        async with client.listen(tools_list_changed=True) as sub:
            await client.call_tool("enable_admin_tools", {})
            event = await anext(aiter(sub))
            print("event:", type(event).__name__)
            cache = await discover_all(client)
            print("after refresh:", [tool.name for tool in cache])


asyncio.run(main())
```

```text
first discovery: ['list_products', 'enable_admin_tools']
event: ToolsListChanged
after refresh: ['list_products', 'enable_admin_tools', 'apply_discount']
```

### 7.2 Code explanation

- discover_all keeps calling list_tools with the last nextCursor until it is None. This small server fits in one page but the same loop works for servers that split their list.
- client.listen(tools_list_changed=True) opens a stream of change events (protocol 2026-07-28). On 2025 era servers the same signal is the notifications/tools/list_changed message.
- enable_admin_tools registers a new tool with add_tool and calls notify_tools_changed. The client sees ToolsListChanged and discovers again.
- After the refresh apply_discount is in the cache and the host can show it to the model.

### 7.3 Best coding practices

- Cache discovery results for the session instead of listing tools before every call.
- Always follow nextCursor so no tools are silently missed.
- Discover again when the server reports a list change and only then.
- Prefix tool names with a server alias when aggregating so names never collide.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK version 2 with Client.list_tools (and a cursor argument) and Client.listen for change events.
- langchain-mcp-adapters whose MultiServerMCPClient loads tools from several servers into LangChain and LangGraph.

### 8.2 Frameworks

Agent frameworks convert discovered tool schemas into their own internal tool representations automatically.

### 8.3 Tools

MCP Inspector performs discovery automatically when connecting displaying every tool a server exposes.

### 8.4 When to use each

Discover once per session and cache the result. Discover again only when a change event arrives or when you reconnect.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Discovery lets an AI model learn about available tools dynamically without hardcoding them in advance.
- Aggregation lets a host present one coherent toolset spanning multiple connected servers.

### 9.2 Drawbacks

- A very large discovered tool set can make it harder for the AI model to choose the correct tool.
- Re-discovering unnecessarily adds avoidable overhead compared to caching a stable result.

### 9.3 Trade-offs

Discovery trades a small upfront cost for the flexibility of not needing every tool hardcoded in the host.

### 9.4 Common mistakes

- Re-running discovery before every single tool call instead of caching the result for the session.
- Aggregating tools without namespacing risking naming collisions between servers.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice performs discovery once per session and refreshes it only when a relevant change notification arrives.

### 10.2 Optimization techniques

Keep the discovered tool count manageable per session disabling irrelevant tools where a host supports selective enabling.

### 10.3 Performance recommendations

Cache discovery results and refresh them efficiently avoiding unnecessary repeated network round trips.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Code discovers the tools of every configured MCP server and names them mcp__server__tool so tools from different servers never clash.

### 11.2 OpenAI

When the Responses API uses a remote MCP server it first imports the server's tool list and returns it as an mcp_list_tools item. The OpenAI Agents SDK offers a cache_tools_list option so the list is not fetched again on every run.

### 11.3 Google

Gemini CLI discovers tools from the MCP servers in its settings and lets each server entry narrow the list with includeTools and excludeTools.

### 11.4 GitHub

GitHub's MCP server groups its many tools into toolsets. Users enable only the toolsets they need so discovery returns a smaller and more focused list.

### 11.5 LangChain

The langchain-mcp-adapters package connects to several MCP servers at once and returns all of their tools as one list of LangChain tools.

### 11.6 Microsoft

VS Code discovers tools from configured MCP servers and shows them in a tool picker where users can switch individual tools on or off for Copilot agent mode.

### 11.7 Production architecture

A typical production host discovers tools once per session aggregates them cleanly and refreshes only when notified of a change.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a host that discovers and aggregates tools from two separate servers into one combined list.

### 12.2 Step-by-step implementation

1. Build two simple MCP servers each exposing a different tool.
2. Write a host that discovers tools from both servers.
3. Combine both discovered lists into one unified namespaced tool set.
4. Confirm the combined list correctly reflects tools from both servers.

### 12.3 Production-ready approach

A production-ready approach caches discovery results for the session and aggregates them cleanly avoiding naming collisions across servers.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a client using a stale cached tool list after a server added or removed a tool because it ignored the change event. Another is reading only the first page of a paginated list.

### 13.2 Debugging techniques

When an expected tool seems missing verify whether the client's discovery cache is actually up to date.

### 13.3 Monitoring

Track the total discovered tool count over time watching for it growing large enough to affect AI model tool selection accuracy.

### 13.4 Logging

Log every discovery response making it easy to audit exactly what tools were available at a given point in time.

### 13.5 Security

Tool descriptions go straight into the model's context so a malicious server can hide instructions in them. Security researchers call this tool poisoning. Review the tools of third party servers and look again whenever a server's tool list changes after you approved it.

### 13.6 Cost optimization

Caching discovery results avoids the redundant cost of repeatedly listing tools that have not actually changed.

---

## 14. Summary

### 14.1 Key takeaways

- Tool discovery uses tools/list and may span several pages linked by nextCursor.
- Each tool entry has a name a description and an inputSchema.
- A server can announce list changes so clients refresh their cache.
- A host merges tools from several servers and prefixes names to avoid collisions.

### 14.2 Important points to remember

- Cache discovery for the session and refresh it on a change event.
- A very large tool list costs tokens and hurts tool choice.
- Tool descriptions are untrusted text from the server.
- The next lesson covers tool invocation which is the call that follows discovery.

### 14.3 Quick revision

Tool discovery lets a client learn a server's tools through tools/list. The client follows pagination and caches the list and refreshes it when the server reports a change. The host merges tools from several servers into one list for the model. The next lesson covers tool invocation which is the call that follows discovery.

