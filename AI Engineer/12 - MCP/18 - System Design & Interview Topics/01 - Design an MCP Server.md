# Design an MCP Server

*AI Engineer › MCP › System Design & Interview Topics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/design-an-mcp-server

The previous module closed with the Multi-Tool AI Assistant lesson where several MCP servers were wired together behind one assistant. This lesson steps back to the beginning of that story: how do you actually design a single MCP server from scratch the kind of question that shows up directly in system design interviews.

![Requirements flowing into capability decisions schema design transport choice auth and deployment](../images/design-an-mcp-server/1785839929345-158768631.png)

*Designing an MCP server is a sequence of deliberate decisions not just writing handler code.*

---

## 1. Introduction

### 1.1 What is it?

Designing an MCP server means walking through the full system design process for a production server: gathering requirements deciding which tools resources and prompts to expose choosing a transport adding authentication and planning how it will be deployed and scaled.

### 1.2 Why does it exist?

This exists as a discipline because an MCP server is a real piece of infrastructure. Skipping the design step leads to servers with an inconsistent tool surface no auth boundary and no plan for load problems that only surface once real traffic hits them.

### 1.3 Why should you learn it?

This is one of the most common MCP interview questions because it forces you to combine everything from earlier modules protocol basics tool and resource design authentication and production concerns into one coherent answer.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **A platform team builds an internal MCP server**
> 
> A platform team at a mid-size company is asked to give AI assistants access to the internal ticketing system the deployment pipeline and internal documentation. Instead of writing three separate integrations they design one MCP server that exposes ticket tools a deployment tool and documentation resources all behind one auth boundary.

### 2.2 Business problem

> 💡 **Ad hoc integrations do not scale**
> 
> Without a deliberate design pass teams tend to bolt on tools one at a time each with its own auth pattern and error handling. Six months later nobody can say which tools are safe to expose to which users. Designing the server up front avoids that drift.

### 2.3 Why this concept is needed

> 💡 **Design thinking prevents rework**
> 
> An MCP server that was designed with clear boundaries around tools resources and auth from day one is far cheaper to extend later than one that was assembled piece by piece. This is why the design step matters even for a first version.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Requirements gathering | Identifying which systems and actions the server needs to expose |
| Tool surface | The full set of tools a server offers and how narrow or broad each one is |
| Resource design | How data is organized and addressed through resource URIs |
| Prompt design | Reusable prompt templates the server offers to clients |
| Capability negotiation | The handshake where client and server agree on supported features |
| Transport choice | Whether the server runs over stdio as a local subprocess or over Streamable HTTP as a remote service. The older HTTP with SSE transport is deprecated |
| Auth boundary | The layer that decides who can call which tool or read which resource |
| Deployment target | Where the server actually runs from a laptop process to a Kubernetes cluster |
| Tool annotations | Hints such as readOnlyHint and destructiveHint that tell the host which tools only read and which change or delete data |

### 3.2 Fundamental principles

Good MCP server design follows a few consistent principles. Keep the tool surface as narrow as the task needs. Treat every tool call as something that must be authorized. Use resources for read only data the host or user may attach as context and use tools for anything the model should decide to call or anything that changes data. Design the server to be stateless wherever possible so it can be scaled horizontally later.

### 3.3 Important components

- Server core the process that implements the MCP protocol and routes requests
- Tool registry where tool schemas and handlers are registered
- Resource provider where resource URIs are resolved to actual data
- Prompt library where reusable prompt templates live
- Auth layer that checks identity and permissions before a request is executed
- Observability layer covering logging metrics and tracing

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **The design workflow step by step**
> 
> - Gather requirements: which systems actions and data need to be exposed
> - Decide what becomes a tool a resource or a prompt
> - Design tool schemas with clear names parameters descriptions and annotations
> - Design resource URIs that map cleanly to underlying data
> - Choose a transport: stdio for a local server or Streamable HTTP for a remote one
> - Add authentication with OAuth access tokens for remote servers and a scope check per tool
> - Add logging metrics and error handling
> - Deploy test with real clients and iterate

### 4.2 Internal processing

Once the server is running every incoming request goes through the path covered in the MCP Communication Protocol module. The transport layer receives a JSON-RPC message and the server routes it by its method such as tools/call or resources/read. A handler runs and a response or error goes back over the same transport. One design detail matters here. A tool that fails in an expected way such as ticket not found should return a tool result with isError set to true so the model can read the reason and recover. Protocol errors are kept for problems like an unknown method or invalid parameters.

### 4.3 Data flow

![A client request moving through the transport layer router and the correct handler then back to the client](../images/design-an-mcp-server/1785839931384-960732319.png)

*The same request path applies whether the call resolves to a tool handler or a resource provider.*

Tool calls typically reach out to an external system like a ticketing API or a database while resource reads pull from a data store. Both paths converge on a single response builder that keeps the client-facing contract consistent regardless of which capability handled the request.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

![A server core connected to a tool registry resource provider prompt library auth layer and observability layer](../images/design-an-mcp-server/1785839933355-2332791.png)

*Each concern gets its own component so the server core stays simple and each piece can be tested on its own.*

### 5.2 Component interaction

The server core never talks directly to business logic or data sources. It always goes through the tool registry or resource provider that keeps the core protocol handling separate from the actual integrations. The auth layer sits in front of both checking every call before it reaches a handler.

### 5.3 Scalability considerations

![Multiple client requests hitting a load balancer that spreads them across several server instances sharing one session store](../images/design-an-mcp-server/1785839935459-80525265.png)

*This exact pattern is the subject of the upcoming How to Scale MCP Servers lesson.*

### 5.4 Where it fits in production

In a production system the MCP server sits between AI clients and the company internal systems it wraps. It is usually deployed behind an API gateway alongside a fleet of similar servers with its own auth service and its own logging pipeline patterns covered earlier in the Production MCP module.

---

## 6. Examples

### 6.1 Beginner example

The simplest MCP server design exposes a single tool. For example a calculator tool that takes two numbers and an operation. It runs over stdio on the developer's own laptop so it needs no network auth and no resources. It has just enough structure to prove the protocol works end to end.

### 6.2 Intermediate example

A more realistic design adds a handful of tools alongside a couple of resources. For example a weather lookup tool plus a resource that lists supported cities. This forces a real decision about which capability type fits which piece of functionality. The city list rarely changes and is useful as context so it is a resource. The lookup needs an argument chosen by the model so it is a tool.

### 6.3 Real-world production example

> 💡 **An internal enterprise MCP server**
> 
> A production design might expose ticket search and ticket creation as tools internal documentation as resources and a standard incident-report prompt template all behind OAuth-based authentication and per-team rate limits. This mirrors the Internal Enterprise Tools lesson from the previous module.

---

## 7. Code Implementation

### 7.1 Complete implementation

```python
from mcp.server.auth.middleware.auth_context import get_access_token
from mcp.server.auth.provider import AccessToken
from mcp.server.auth.settings import AuthSettings
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError
from mcp.types import ToolAnnotations

TOKENS = {
    "token-agent": AccessToken(token="token-agent", client_id="support-bot", scopes=["tickets:read"]),
    "token-lead": AccessToken(token="token-lead", client_id="team-lead", scopes=["tickets:read", "tickets:write"]),
}


class DemoTokenVerifier:
    async def verify_token(self, token: str) -> AccessToken | None:
        return TOKENS.get(token)


server = MCPServer(
    "support-server",
    instructions="Read and create support tickets for the internal help desk.",
    token_verifier=DemoTokenVerifier(),
    auth=AuthSettings(
        issuer_url="https://auth.example.com",
        resource_server_url="http://127.0.0.1:8771/mcp",
        required_scopes=["tickets:read"],
    ),
)

TICKETS = {"T-1": {"title": "Login issue", "status": "open"}}


def require_scope(scope: str) -> str:
    token = get_access_token()
    if token is None or scope not in token.scopes:
        raise ToolError(f"missing scope {scope}")
    return token.client_id


@server.tool(annotations=ToolAnnotations(readOnlyHint=True))
def get_ticket(ticket_id: str) -> dict[str, str]:
    """Fetch one support ticket by its id such as T-1."""
    require_scope("tickets:read")
    ticket = TICKETS.get(ticket_id)
    if ticket is None:
        raise ToolError(f"ticket {ticket_id} not found")
    return ticket


@server.tool(annotations=ToolAnnotations(readOnlyHint=False, destructiveHint=False))
def create_ticket(title: str) -> dict[str, str]:
    """Create a new open ticket and return its id."""
    caller = require_scope("tickets:write")
    ticket_id = f"T-{len(TICKETS) + 1}"
    TICKETS[ticket_id] = {"title": title, "status": "open", "created_by": caller}
    return {"id": ticket_id}


@server.resource("tickets://open")
def open_tickets() -> str:
    """Titles of all open tickets."""
    return "\n".join(f"{k}: {v['title']}" for k, v in TICKETS.items() if v["status"] == "open")


@server.prompt()
def incident_report(ticket_id: str) -> str:
    """Draft an incident report for a ticket."""
    return f"Read ticket {ticket_id} with get_ticket and write a short incident report with impact cause and next steps."


if __name__ == "__main__":
    server.run(transport="streamable-http", host="127.0.0.1", port=8771, stateless_http=True)

```

The server above runs over Streamable HTTP on port 8771. Start it with python support_server.py in one terminal. Then run this client in a second terminal. It connects once as a support bot with only the read scope and once as a team lead with read and write scopes.

```python
import asyncio

import httpx2
from mcp import ClientSession
from mcp.client.streamable_http import streamable_http_client

URL = "http://127.0.0.1:8771/mcp"


async def run_as(token: str):
    headers = {"Authorization": f"Bearer {token}"}
    async with httpx2.AsyncClient(headers=headers, timeout=30) as http:
        async with streamable_http_client(URL, http_client=http) as (read, write):
            async with ClientSession(read, write) as session:
                await session.initialize()
                tools = await session.list_tools()
                print(token, "tools:", [t.name for t in tools.tools])
                result = await session.call_tool("get_ticket", {"ticket_id": "T-1"})
                print(token, "get_ticket:", result.structured_content)
                result = await session.call_tool("create_ticket", {"title": "VPN drops"})
                if result.is_error:
                    print(token, "create_ticket refused:", result.content[0].text)
                else:
                    print(token, "create_ticket:", result.structured_content)


async def main():
    await run_as("token-agent")
    await run_as("token-lead")
    async with httpx2.AsyncClient(timeout=30) as http:
        response = await http.post(URL, json={})
        print("no token:", response.status_code)


asyncio.run(main())

```

Running the client prints this output.

```text
token-agent tools: ['get_ticket', 'create_ticket']
token-agent get_ticket: {'title': 'Login issue', 'status': 'open'}
token-agent create_ticket refused: Error executing tool create_ticket: missing scope tickets:write
token-lead tools: ['get_ticket', 'create_ticket']
token-lead get_ticket: {'title': 'Login issue', 'status': 'open'}
token-lead create_ticket: {'id': 'T-2'}
no token: 401
```

### 7.2 Code explanation

- MCPServer is the high level API in the MCP Python SDK 2.x. In SDK 1.x the same class was called FastMCP.
- DemoTokenVerifier stands in for real token validation. In production it would check a JWT signature or call your identity provider. AuthSettings tells clients which authorization server issues tokens and which scope every request needs.
- require_scope reads the validated token through get_access_token. The caller identity always comes from the token and never from a tool argument the model could fake.
- get_ticket is marked read only and create_ticket is marked as a write tool so a host can ask the user before running it.
- ToolError turns an expected failure into a tool result with is_error set so the model sees a clear reason such as missing scope tickets:write.
- tickets://open is a resource for read only context and incident_report is a reusable prompt so the server shows all three capability types.
- stateless_http=True means any server instance can answer any request which keeps horizontal scaling simple.
- A request with no token gets HTTP 401 before it reaches any tool.

### 7.3 Best coding practices

- Give every tool a name and description that a model can reliably choose between
- Use typed parameters and return types so the SDK generates strict input and output schemas
- Put authorization checks at the top of every handler and read identity only from the token
- Return expected failures as tool errors with a short reason instead of crashing the handler
- Keep handlers thin and delegate real logic to separate testable functions

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCP Python SDK for building servers and clients in Python. Its high level MCPServer class was called FastMCP in SDK 1.x
- MCP TypeScript SDK the equivalent for Node and TypeScript projects
- The separate open source FastMCP project which adds extras such as server composition and proxying on top of the protocol

### 8.2 Frameworks

- LangChain through the langchain-mcp-adapters package for loading MCP tools into LangChain agents
- LangGraph with the same adapters for graph based multi step agent workflows that call MCP tools

### 8.3 Tools

- MCP Inspector for manually exploring a server tools resources and prompts during development
- MCP CLI for scripting interactions with a server from the command line

### 8.4 When to use each

Use MCPServer for almost every new Python server. Drop to the low level Server class only when you need full control over every protocol message. Use the Inspector constantly during development. Bring in LangChain or LangGraph only on the client side once an actual agent needs to drive the server.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A designed server has a predictable documented tool surface
- Auth and observability are built in rather than retrofitted
- The same design scales from a laptop prototype to a production fleet

### 9.2 Drawbacks

- Upfront design takes real time before any code is shipped
- Overly cautious design can slow down early prototyping
- Getting the tool versus resource split wrong early is expensive to fix later

### 9.3 Trade-offs

- A narrow tool surface is safer but may require more round trips
- Statelessness simplifies scaling but pushes session data into an external store
- Strict schemas reduce ambiguity but require more upfront schema work

### 9.4 Common mistakes

- Skipping the requirements step and designing tools around existing code instead of real needs
- Exposing one giant do everything tool instead of several narrow ones
- Taking the caller's identity or role as a tool argument instead of reading it from the access token
- Adding authentication as an afterthought instead of designing it in from the start

---

## 10. Best Practices

### 10.1 Industry standards

- Document every tool and resource as if a new engineer will read it cold
- Version tool schemas so changes do not silently break existing clients
- Follow the MCP authorization spec for remote servers which builds on OAuth 2.1 and publishes protected resource metadata
- Never pass the client's token through to downstream APIs. Get a separate token for each backend

### 10.2 Optimization techniques

- Batch related reads into a single resource instead of many small tool calls
- Cache resource reads that do not change often
- Keep tool handlers stateless so any server instance can handle any request

### 10.3 Performance recommendations

- Set sensible timeouts on every external call a tool makes
- Return errors quickly rather than retrying silently inside a handler
- Instrument each tool call with latency metrics from day one

---

## 11. Real Company Usage

### 11.1 Google

Google publishes MCP Toolbox for Databases. It is an open source MCP server where each tool is a named and reviewed SQL query defined in a config file. This is a clear example of a narrow tool surface instead of a raw run any SQL tool.

### 11.2 OpenAI

OpenAI documents MCP as a supported way to connect its models to external tools and data through its Responses API and Agents SDK. Teams building on its platform design their servers with the same discipline covered in this lesson.

### 11.3 GitHub

GitHub's official MCP server groups its many tools into toolsets that can be switched on or off and supports a read only mode. This keeps the tool surface small for each use case.

### 11.4 Stripe

Stripe runs a remote MCP server that uses OAuth so an assistant acts with the permissions of the signed in Stripe account. It shows auth designed in from the start for a server that touches money.

### 11.5 Amazon

AWS publishes a large set of open source MCP servers in its awslabs mcp repository. Each one wraps a single AWS service or task and relies on IAM permissions for its auth boundary.

### 11.6 Microsoft

Microsoft ships MCP support in VS Code and Copilot Studio and publishes its own MCP servers for services such as Azure. Developers can design small focused servers for their own tools and plug them in.

### 11.7 Production architecture

![Internal apps calling through an API gateway to a fleet of MCP servers backed by an auth service logs metrics and tool backends](../images/design-an-mcp-server/1785839937703-219246289.png)

*This is the shape most companies converge on once a server moves from prototype to production.*

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Design and build an MCP server for a personal knowledge base: a tool to add a note a tool to search notes and a resource that lists all note titles.

### 12.2 Step-by-step implementation

1. Write down the requirements: add a note search notes list note titles
2. Decide that add and search are tools and the title list is a resource
3. Design the tool schemas with clear parameter names and types and mark search as read only
4. Design the resource URI scheme for example notes://titles
5. Implement the handlers against a simple in memory or file backed store
6. Run it over Streamable HTTP with a token verifier and give add_note its own write scope
7. Test the server end to end with the MCP Inspector and a small client script

### 12.3 Production-ready approach

To take this to production swap the in-memory store for a real database add structured logging around every tool call add rate limiting per caller and package the server as a container so it can be deployed and scaled like any other service.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- Tool schemas that accept looser input than the handler actually supports
- Resource URIs that are not parsed consistently across handlers
- Auth checks that are missing on newly added tools
- Handlers that raise plain exceptions for expected cases so the model gets a vague error instead of a clear reason

### 13.2 Debugging techniques

- Use the MCP Inspector to call each tool manually with edge-case input
- Log the full request and response for every failed call during development
- Reproduce issues with the smallest possible client script before touching the server code

### 13.3 Monitoring

Track request volume latency and error rate per tool not just per server so a single slow or failing tool does not hide inside an overall healthy average.

### 13.4 Logging

Log tool name caller identity and outcome for every call without logging sensitive payload contents so incidents can be traced without creating a new data exposure.

### 13.5 Security

Treat every tool as a privileged action and every resource as potentially sensitive data. The Authentication and Security module topics on access control and sandboxing apply directly here.

### 13.6 Cost optimization

Cache resource reads that rarely change and avoid designing tools that make several expensive downstream calls when one well-designed call would do.

---

## 14. Summary

### 14.1 Key takeaways

- Designing an MCP server means deliberately choosing its tools resources prompts transport and auth before writing handlers
- A narrow well-documented tool surface is easier to secure and scale
- Statelessness and clear component boundaries make later scaling much simpler

### 14.2 Important points to remember

- Auth and observability should be designed in from the start not added later
- The same design principles scale from a prototype to a production fleet
- The next lesson Design a Multi-Tool AI Agent using MCP builds on this by connecting several such servers to one agent

### 14.3 Quick revision

- Requirements first then tools resources and prompts then transport auth and deployment
- Keep the server core thin and push logic into registries and providers
- Up next: designing a multi-tool AI agent that orchestrates several MCP servers together

![A stadium node for this lesson pointing to a circle node for the next lesson](../images/design-an-mcp-server/1785839939645-378494537.png)

*Design an MCP server leads directly into designing an agent that uses several such servers together.*

