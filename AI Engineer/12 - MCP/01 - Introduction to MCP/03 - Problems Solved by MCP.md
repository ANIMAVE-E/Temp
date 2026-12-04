# Problems Solved by MCP

*AI Engineer › MCP › Introduction to MCP* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/problems-solved-by-mcp

The previous lesson covered why MCP was created focused on the N times M integration explosion problem. This lesson looks closer at the specific concrete pain points that problem actually caused in practice.

![Fragmented code inconsistent auth and no discovery as the problems MCP solves](../images/problems-solved-by-mcp/1785824390279-308482966.png)

*This diagram shows the three concrete pain points fragmentation inconsistent authentication and missing discovery that MCP directly addresses.*

---

## 1. Introduction

### 1.1 What is it?

This lesson identifies three concrete problems MCP solves: fragmented integration code inconsistent authentication across tools and the lack of a standard way for AI models to discover what tools are even available.

### 1.2 Why does it exist?

Each of these problems independently made building AI applications with real external tool access slow fragile and hard to maintain.

Here is what each problem looked like in practice. Fragmentation meant every tool needed its own wrapper code in every app: one for a calendar API and another for a search API and another for the database. Inconsistent authentication meant one tool used an API key in a header and another used OAuth and a third used a database password in a config file. Missing discovery meant the list of tools and their argument formats was hard coded in the app so a new tool needed a code change and a redeploy.

### 1.3 Why should you learn it?

Seeing these specific pain points makes it much easier to recognize exactly which part of a real project MCP will actually help with.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A team builds an AI assistant that needs access to a calendar tool a database and a search engine. Each tool needs its own separate integration code its own separate authentication approach and its own separate way of describing what it can do. The engineering effort multiplies with every new tool added.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Every new tool integration becomes a multi-day engineering project instead of a quick configuration change slowing down how fast a company can extend its AI applications with new capabilities.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Understanding these specific pain points shows exactly where MCP standardization delivers real measurable value rather than treating it as abstract architecture.

---

## 3. Core Concepts

### 3.1 Key terminology

| Problem | What It Means | What MCP Provides |
|---|---|---|
| Integration fragmentation | Every tool needs its own separate incompatible integration code | One client library and one message format (JSON-RPC 2.0) for every server |
| Inconsistent authentication | Every tool uses a different security and credential model | A standard OAuth 2.1 based authorization flow for remote HTTP servers. Local stdio servers read credentials from their environment |
| No discovery mechanism | AI models cannot find out what tools exist without hardcoded knowledge | tools/list and resources/list and prompts/list requests plus list changed notifications |

### 3.2 Fundamental principles

Without a shared standard an AI application ends up writing separate custom code for every single tool it connects to.

![An AI application needing separate custom code for tool 1 tool 2 and tool 3](../images/problems-solved-by-mcp/1785799753636-422419013.png)

*This fragmentation is exactly the first concrete pain point MCP solves replacing scattered custom code with one consistent integration pattern.*

### 3.3 Important components

- Fragmented integration code one of the core pain points this lesson covers.
- Inconsistent authentication across tools a second core pain point.
- Missing tool discovery a third core pain point covered here.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Without MCP each tool integration ships with its own authentication method and request format and its own way of describing capabilities.
> - Developers hardcode which tools exist and what arguments each one takes.
> - Adding or removing or updating a tool means editing that hardcoded list everywhere it is used.
> - With MCP the client sends tools/list and gets every tool's name and description and JSON Schema for its inputs. A server can send a notification when its list changes. Remote servers use the same OAuth based authorization flow.

### 4.2 Internal processing

Different tools using different authentication methods create an inconsistent security model that is hard to reason about or audit. MCP's authorization specification applies to HTTP based servers: the server acts as an OAuth 2.1 resource server and tells the client where to get a token. A host that supports this flow can sign in to any compliant remote server the same way.

![Tool 1 auth method A tool 2 auth method B and tool 3 auth method C all leading to an inconsistent security model](../images/problems-solved-by-mcp/1785799755157-976479070.png)

*This inconsistency is exactly the second pain point making security review and credential management significantly harder across a growing set of tools.*

### 4.3 Data flow

Without a discovery mechanism an AI model has no built-in way to learn what tools are available forcing developers to hardcode every tool manually.

![An AI model not knowing what tools are available forcing the developer to hardcode every tool manually](../images/problems-solved-by-mcp/1785799756678-795022174.png)

*This missing discovery mechanism is exactly the third pain point since hardcoded tool lists cannot adapt as new tools get added or removed.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

MCP addresses all three problems with one protocol. A standard client connects to any MCP server. Every server describes its tools in the same format and answers the same list requests. Remote servers follow one authorization flow. Each server still decides what access it allows and stdio servers still manage their own credentials so MCP narrows the authentication problem rather than removing it.

![An AI application connecting through an MCP client to MCP server tool 1 tool 2 and tool 3 all following standard discovery authentication and format conventions](../images/problems-solved-by-mcp/1785799758162-241792328.png)

*This unified solution is exactly how MCP eliminates fragmentation inconsistent authentication and missing discovery in one architectural stroke.*

### 5.2 Component interaction

- This connects directly to the host client and server architecture covered in the previous lesson.
- The next lesson covers MCP architecture in more technical depth examining exactly how these layers interact.
- It also connects to MCP versus traditional tool calling covered later in this module.

### 5.3 Scalability considerations

Solving discovery and authentication once at the protocol level scales far better than solving them separately for every new tool added.

### 5.4 Where it fits in production

These three pain points show up in any production AI application connecting to more than a handful of external tools or data sources.

---

## 6. Examples

### 6.1 Beginner example

Without MCP a host calls a search API with requests.get and an API key header and a calendar API with a Google client library and an OAuth token. Each needs its own code and its own error handling. With MCP both become client.call_tool(name, args) on two servers and the host code does not change when a third server is added.

### 6.2 Intermediate example

A calendar team ships a new tool book_meeting on its MCP server. The host's next discovery call returns it and the model can use it immediately. No code in the host changes. Section 7 runs exactly this scenario.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Atlassian's remote MCP server gives AI hosts access to Jira and Confluence. The user signs in once through OAuth and the host discovers the available Jira and Confluence tools from the server. The host does not need Atlassian specific integration code or a hardcoded list of Jira actions.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example shows dynamic discovery with two servers. The client builds its tool registry from list_tools instead of a hardcoded dict. Then the calendar server gains a new tool and the same client code finds it on the next discovery.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

calendar = MCPServer("calendar")
search = MCPServer("search")


@calendar.tool()
def free_slots(date: str) -> list[str]:
    """List free meeting slots on a date written as YYYY-MM-DD."""
    return ["10:00", "15:30"]


@search.tool()
def web_search(query: str) -> str:
    """Search the web and return the top result title."""
    return f"Top result for {query!r}"


async def discover(servers: list[MCPServer]) -> dict[str, MCPServer]:
    registry = {}
    for server in servers:
        async with Client(server) as client:
            for tool in (await client.list_tools()).tools:
                registry[tool.name] = server
                print(f"  {server.name}.{tool.name}: {tool.description}")
    return registry


async def call(registry: dict[str, MCPServer], name: str, args: dict) -> str:
    async with Client(registry[name]) as client:
        result = await client.call_tool(name, args)
        return result.content[0].text


async def main():
    servers = [calendar, search]
    print("discovered at startup:")
    registry = await discover(servers)
    print(await call(registry, "web_search", {"query": "MCP specification"}))

    def book_meeting(date: str, slot: str) -> str:
        """Book a meeting in a free slot."""
        return f"Booked {date} at {slot}"

    calendar.add_tool(book_meeting)
    print("discovered after the calendar team shipped a new tool:")
    registry = await discover(servers)
    print(await call(registry, "book_meeting", {"date": "2026-12-01", "slot": "15:30"}))


asyncio.run(main())
```

Output:

```text
discovered at startup:
  calendar.free_slots: List free meeting slots on a date written as YYYY-MM-DD.
  search.web_search: Search the web and return the top result title.
Top result for 'MCP specification'
discovered after the calendar team shipped a new tool:
  calendar.free_slots: List free meeting slots on a date written as YYYY-MM-DD.
  calendar.book_meeting: Book a meeting in a free slot.
  search.web_search: Search the web and return the top result title.
Booked 2026-12-01 at 15:30
```

### 7.2 Code explanation

- discover connects to each server and calls list_tools. The registry maps each tool name to the server that offers it. Nothing is hardcoded.
- call looks up the right server and calls the tool with the same call_tool method whatever the tool is.
- calendar.add_tool registers a new tool at runtime to simulate the calendar team shipping an update. The second discovery picks it up and the host can call book_meeting with no code change.
- In a long running host the server would also send a tools list changed notification so the client knows to discover again.

### 7.3 Best coding practices

- Build tool lists from discovery and never from a hardcoded dict.
- Refresh the list when the server sends a list changed notification instead of on a fixed timer.
- For remote servers use the MCP authorization flow rather than inventing a custom token scheme.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs implement discovery and the client side of the authorization flow out of the box.
- The Python SDK's MCPServer class covered in Module 16 generates tool schemas from type hints so discovery data is always in sync with the code.

### 8.2 Frameworks

Agent frameworks such as the OpenAI Agents SDK and LangChain and LangGraph can load tools from MCP servers through discovery so the agent's tool list comes straight from the servers.

### 8.3 Tools

MCP Inspector covered later in this course lets developers manually test discovery and authentication for a server during development.

### 8.4 When to use each

Reach for MCP whenever fragmented integrations inconsistent authentication or missing discovery are slowing down a project.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Removes fragmented duplicated integration code across tools.
- Provides one consistent authentication and security model.
- Gives AI models a standard way to discover available tools at runtime.

### 9.2 Drawbacks

- Existing tools without MCP support need a wrapper server before they can benefit.
- Teams must learn the standard discovery and authentication conventions instead of ad hoc approaches.

### 9.3 Trade-offs

Adopting MCP trades short-term migration effort for long-term reductions in fragmentation security inconsistency and manual discovery work.

### 9.4 Common mistakes

- Continuing to hardcode tool lists even after adopting MCP missing out on dynamic discovery.
- Mixing MCP authentication with ad hoc custom authentication for the same tool recreating inconsistency.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice increasingly expects new tools to expose an MCP server rather than a bespoke integration.

### 10.2 Optimization techniques

Use MCP's dynamic discovery instead of maintaining a manually updated tool list.

### 10.3 Performance recommendations

Consolidate authentication at the MCP server layer rather than repeating credential logic inside individual tool calls.

---

## 11. Real Company Usage

### 11.1 Google

Google's open source MCP Toolbox for Databases puts database connections and credentials in one server. Agents discover the SQL tools it defines instead of holding database passwords themselves.

### 11.2 OpenAI

The OpenAI Responses API accepts a remote MCP server as a tool. The API imports the server's tool list through discovery and lets you pass an authorization header and restrict which tools are allowed.

### 11.3 Cloudflare

Cloudflare lets developers host remote MCP servers on Workers and publishes an OAuth provider library so those servers can implement the MCP authorization flow.

### 11.4 Atlassian

Atlassian runs a remote MCP server for Jira and Confluence that users sign in to with OAuth. Hosts discover its tools rather than shipping their own Jira integration.

### 11.5 Amazon

Amazon Bedrock AgentCore Gateway converts existing APIs and Lambda functions into MCP tools and handles authentication for incoming agent requests and outgoing calls to those APIs in one place.

### 11.6 Microsoft

VS Code can connect to remote MCP servers and supports the MCP authorization flow so a developer signs in through the browser instead of pasting tokens into configuration files.

### 11.7 Production architecture

A production system solving these three problems typically centralizes discovery and authentication behind one MCP client layer used by every tool connection.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build two simple MCP servers and one client that discovers and calls tools from both without any hardcoded tool knowledge.

### 12.2 Step-by-step implementation

1. Build a first MCP server exposing one tool.
2. Build a second MCP server exposing a different tool.
3. Write a client that connects to both and calls list_tools to discover what is available.
4. Confirm the client never hardcodes the tool names directly.

### 12.3 Production-ready approach

A production-ready approach always discovers tools dynamically and never assumes a fixed hardcoded tool list.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is caching a discovered tool list too long missing new tools added to a server after the cache was built.

### 13.2 Debugging techniques

If a newly added tool is not appearing check whether the client is using a stale cached discovery result.

### 13.3 Monitoring

Track discovery call frequency and authentication failures separately since each points to a different underlying problem.

### 13.4 Logging

Log every discovery response useful for auditing exactly which tools were visible to a client at a given time.

### 13.5 Security

Standard discovery means the model sees every tool a server lists so review tool descriptions as carefully as code. A malicious description can contain instructions aimed at the model. For remote servers use the OAuth based flow with narrow scopes. For local servers pass only the credentials that one server needs through its environment.

### 13.6 Cost optimization

Reducing fragmented integration code directly reduces the ongoing engineering cost of maintaining a growing tool ecosystem.

---

## 14. Summary

### 14.1 Key takeaways

- MCP solves three concrete problems: fragmented integration code inconsistent authentication and missing tool discovery.
- Each problem independently slowed down AI application development before MCP.
- MCP solves all three with one standard client-server protocol.

### 14.2 Important points to remember

- Dynamic discovery removes the need for hardcoded tool lists.
- Standard authentication creates one consistent security model across tools.
- The next lesson covers MCP architecture examining the host client and server layers in technical depth.

### 14.3 Quick revision

MCP solves fragmented integration code inconsistent authentication and missing tool discovery the three concrete pain points this lesson covered. The next lesson covers MCP architecture examining exactly how the host client and server layers work together to deliver these solutions.

