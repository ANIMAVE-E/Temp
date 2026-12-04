# MCP Python SDK

*AI Engineer › MCP › MCP Frameworks & SDKs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-python-sdk

The previous module closed with disaster recovery the practice of restoring an MCP based service after a major regional failure. This lesson opens a new module on MCP frameworks and SDKs starting with the official Python SDK the library most Python based MCP servers and clients are actually built on.

![A Python developer writing a plain function with a tool decorator the SDK converting it into schema and protocol messages and a host application receiving it](../images/mcp-python-sdk/1785839829670-211712071.png)

*This is what the Python SDK does at its core: it turns an ordinary Python function into a fully described protocol correct MCP tool without the author writing any JSON-RPC code by hand.*

---

## 1. Introduction

### 1.1 What is it?

The MCP Python SDK is the official library maintained alongside the Model Context Protocol specification for building MCP servers and clients in Python. It is installed with pip install mcp. It provides a low level Server class and a higher level MCPServer class (called FastMCP in version 1 of the SDK). Both handle message framing capability negotiation and schema generation so a developer can expose a Python function as a tool with a single decorator instead of writing protocol code directly. The same package also has a Client class for connecting to any MCP server.

### 1.2 Why does it exist?

MCP itself is defined as a set of JSON-RPC messages: requests to list tools requests to call a tool requests to read a resource and so on. Implementing that correctly by hand means handling message parsing error codes schema validation and transport details for every server. The SDK exists so that work is done once tested thoroughly and reused letting developers focus on the logic of their tools rather than the plumbing of the protocol.

### 1.3 Why should you learn it?

Most production MCP servers written in Python including many referenced elsewhere in this course are built directly on this SDK. Learning it means learning the reference implementation of the protocol that makes it far easier to read other people’s servers debug protocol level issues and eventually contribute to or extend the SDK itself.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A data platform team wants an AI assistant to answer questions about sales figures stored in an internal database. Instead of building a custom API and a custom integration for every AI tool that might need this data they write a small Python MCP server. Any MCP compatible assistant can now query sales data through the same handful of tool functions.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Without a shared SDK every team that wants to expose internal systems to an AI assistant would hand roll its own protocol handling. That means duplicated effort inconsistent error handling and a much higher chance of subtle bugs in schema validation or message framing that only show up once a real client connects.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A single well tested SDK means every Python based MCP server behaves consistently. The data platform team’s server and a completely unrelated team’s server both speak MCP the same way because both are built on the same library that means any MCP client can talk to either one without special casing.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Server | The low level class representing an MCP server where you register a handler for each protocol method yourself |
| MCPServer | The higher level class that wraps Server with decorator based registration. In SDK 1.x it was named FastMCP and imported from mcp.server.fastmcp |
| tool decorator | Marks a Python function as an MCP tool generating its JSON schema from type hints automatically |
| resource decorator | Marks a function as an MCP resource returning data identified by a URI rather than invoked with arguments |
| prompt decorator | Marks a function as a reusable prompt template that clients can list and fill in |
| Context object | An object the SDK injects into a handler that declares a Context parameter giving access to progress reporting logging and the current request |
| ToolError | The exception to raise for expected failures. Its message is sent to the client while other exceptions are reported only as a generic error |
| Client | The SDK class for connecting to a server by URL or command or directly to an MCPServer object in tests |

### 3.2 Fundamental principles

The SDK is built around the idea that a Python function’s signature is enough to describe an MCP tool. Type hints become the JSON schema clients see the docstring becomes the tool description and the function body becomes the implementation. This keeps a server’s Python code and its protocol facing description in sync automatically instead of requiring the developer to maintain a separate schema file.

![A server or FastMCP instance connected to tool handlers resource handlers prompt handlers and a transport layer supporting stdio and streamable HTTP](../images/mcp-python-sdk/1785839831570-876319740.png)

*These are the building blocks the SDK gives you: handlers you register with plain Python and a transport layer that the SDK manages so the same handlers work whether the server runs locally over stdio or remotely over HTTP.*

### 3.3 Important components

- The Server or MCPServer instance that is the central object a script creates and configures.
- Tool resource and prompt handlers each registered through a decorator covered in an earlier module on MCP primitives.
- The transport layer that moves JSON-RPC messages between the server process and the client covered in more detail in section five.

---

## 4. How It Works

### 4.1 Step-by-step workflow

Building a server with the SDK follows the same small set of steps regardless of what the tools actually do.

> 💡 **Step-by-step workflow**
> 
> - Create an MCPServer instance with a name for the server.
> - Write plain Python functions for each capability the server should expose.
> - Apply the tool resource or prompt decorator to each function.
> - Call the run method to start the server on a chosen transport.
> - Connect a client or the MCP Inspector covered later in this module to exercise the server.

### 4.2 Internal processing

When a client sends a call tool request the SDK looks up the matching registered function and validates the incoming arguments against the schema it generated from that function’s type hints. Only then does it invoke the Python code. Errors are handled in two ways. If the function raises ToolError the message is returned to the client as an error result so the model can read it and try again. Any other exception is treated as a crash: the client only sees a generic Error executing tool message while the full traceback is logged on the server. This keeps internal details such as file paths or SQL out of model context.

- Incoming JSON-RPC messages are parsed and routed to the correct handler by method name.
- Arguments are validated against the generated schema before the handler ever runs.
- Return values are serialized back into the JSON-RPC response format the client expects.

### 4.3 Data flow

Every tool call follows the same round trip: a request arrives the SDK routes it to the right Python function that function runs and returns a value and the SDK turns that value into a response the client can understand.

![An MCP client sending a JSON-RPC request through the SDK router to a Python tool function then back through a serializer to a JSON-RPC response](../images/mcp-python-sdk/1785839833245-68257305.png)

*This request and response cycle is the same for every tool call the server handles no matter how simple or complex the underlying Python function is.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A Python SDK based server is really one process holding a set of registered handlers behind a transport.

![A FastMCP or Server instance with registered tool resource and prompt handlers connected to a transport layer that supports stdio or streamable HTTP reaching a host application](../images/mcp-python-sdk/1785839834823-373890243.png)

*The handlers stay the same no matter which transport is chosen that is why a server written for local stdio use can usually be moved to remote HTTP with only a small configuration change.*

### 5.2 Component interaction

The Server or FastMCP instance does not know or care what a tool function does internally. It only knows the function’s name its schema and how to call it. This separation means a tool function can call out to a database an internal API or another service and the SDK simply waits for it to return.

### 5.3 Scalability considerations

A single Python process handling MCP requests over stdio is inherently single client since stdio is a direct pipe to one process. Scaling to many concurrent clients means running the server over the streamable HTTP transport behind a normal web server setup at which point the same scaling patterns used for any Python web service covered in an earlier module on high availability apply directly.

### 5.4 Where it fits in production

In production a Python SDK based server usually sits behind an MCP gateway or is invoked directly by a host application with the SDK handling protocol details while the surrounding infrastructure handles authentication logging and scaling all covered later in this lesson’s production tips section.

---

## 6. Examples

### 6.1 Beginner example

The simplest possible server is a single file that creates an MCPServer instance and defines one function that adds two numbers. Decorating it as a tool and calling run starts the server over stdio which is the default transport. Running that file through the MCP Inspector covered later in this module immediately shows the tool available for testing.

```python
from mcp.server import MCPServer

mcp = MCPServer("calculator")


@mcp.tool()
def add(a: int, b: int) -> int:
    """Add two numbers."""
    return a + b


if __name__ == "__main__":
    mcp.run()

```

### 6.2 Intermediate example

A more realistic server exposes several tools such as looking up a customer record listing recent orders and searching a product catalog each backed by a real database query. It also defines a resource for reading a configuration file and declares a Context parameter in a longer running tool so it can report progress while it works. The full example in section 7 shows these pieces on a small inventory server.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support tooling team builds a Python SDK based server that wraps their internal ticketing system. Tools let an assistant search tickets read a ticket’s history and draft a reply. The server runs behind the streamable HTTP transport sits behind the same authentication gateway as their other internal services and logs every tool call for audit purposes.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example builds a small MCPServer with two tools one resource and one prompt. It targets SDK 2.x. In SDK 1.x the same code used from mcp.server.fastmcp import FastMCP and FastMCP("inventory-server").

server.py

```python
from mcp.server import MCPServer
from mcp.server.mcpserver import Context
from mcp.server.mcpserver.exceptions import ToolError

mcp = MCPServer("inventory-server")

INVENTORY = {"widget": 42, "gadget": 7}


@mcp.tool()
def check_stock(item: str) -> str:
    """Return how many units of an item are in stock."""
    count = INVENTORY.get(item)
    if count is None:
        return f"No item named {item} in inventory"
    return f"{item} has {count} units in stock"


@mcp.tool()
async def restock(item: str, quantity: int, ctx: Context) -> str:
    """Add units of an item to the inventory."""
    if quantity <= 0:
        raise ToolError("quantity must be positive")
    await ctx.report_progress(0.5, 1.0, "updating stock")
    INVENTORY[item] = INVENTORY.get(item, 0) + quantity
    return f"{item} now has {INVENTORY[item]} units"


@mcp.resource("inventory://summary")
def inventory_summary() -> str:
    """All items and their stock counts."""
    return "\n".join(f"{name}: {count}" for name, count in INVENTORY.items())


@mcp.prompt()
def reorder_advice(item: str) -> str:
    """Ask the model whether an item should be reordered."""
    return f"Stock for {item} is low. Suggest a reorder quantity and explain why."


if __name__ == "__main__":
    mcp.run(transport="stdio")

```

The SDK’s Client class can connect straight to the server object in memory which makes testing easy without starting a separate process. Save this as test_server.py next to server.py and run it.

```python
import asyncio

from mcp import Client

from server import mcp


async def main():
    async with Client(mcp) as client:
        tools = await client.list_tools()
        for tool in tools.tools:
            print(tool.name, tool.input_schema["properties"])

        result = await client.call_tool("check_stock", {"item": "widget"})
        print(result.content[0].text)

        result = await client.call_tool("restock", {"item": "gadget", "quantity": 5})
        print(result.content[0].text)

        result = await client.call_tool("restock", {"item": "gadget", "quantity": -1})
        print(result.is_error, result.content[0].text)

        summary = await client.read_resource("inventory://summary")
        print(summary.contents[0].text)


asyncio.run(main())

```

Output:

```text
check_stock {'item': {'title': 'Item', 'type': 'string'}}
restock {'item': {'title': 'Item', 'type': 'string'}, 'quantity': {'title': 'Quantity', 'type': 'integer'}}
widget has 42 units in stock
gadget now has 12 units
True Error executing tool restock: quantity must be positive
widget: 42
gadget: 12
```

### 7.2 Code explanation

- MCPServer("inventory-server") creates the server instance with a name the client displays.
- The tool decorator registers check_stock and builds its input schema from the type hint item: str. The docstring becomes the tool description.
- restock is async and declares ctx: Context. The SDK injects the context and leaves that parameter out of the schema so the client only sees item and quantity.
- Raising ToolError sends a readable message back as an error result which the output shows as True followed by the message.
- The resource decorator registers inventory_summary under the URI inventory://summary so clients read it rather than call it.
- The prompt decorator registers reorder_advice as a template a client can list and fill in.
- mcp.run(transport="stdio") starts the server for a local client. Switching to "streamable-http" serves the same handlers over HTTP.
- test_server.py uses Client(mcp) to list tools call them and read the resource in process. Note that SDK 2.x uses snake_case field names such as input_schema and is_error.

### 7.3 Best coding practices

- Give every tool function a clear docstring since the SDK surfaces it to clients as the tool description.
- Use specific type hints rather than generic ones so the generated schema actually constrains what a client can send.
- Raise ToolError with a helpful message for expected failures such as bad input or a missing record.
- Never print to stdout in a stdio server because stdout carries the protocol messages. Use the logging module which writes to stderr.
- Keep tool functions focused on one action mirroring the single responsibility guidance covered in an earlier module on tool design.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- mcp the official package on PyPI containing the low level Server class the MCPServer class and the Client class. pip install "mcp[cli]" adds the mcp command.
- pydantic used internally by the SDK to validate arguments and generate JSON schemas from type hints.
- httpx commonly used inside tool functions that need to call external HTTP APIs.
- uvicorn which the SDK uses to serve the streamable HTTP transport when you call run("streamable-http"). You can also mount streamable_http_app() inside an existing Starlette or FastAPI app.

### 8.2 Frameworks

- The standalone FastMCP framework covered in the FastMCP lesson later in this module. Its first version was merged into the official SDK in 2024 and it has since continued as a separate project with extra features.
- Standard async web frameworks such as Starlette that the SDK’s HTTP transport is built on top of.

### 8.3 Tools

- The MCP Inspector covered later in this module for manually exercising a Python SDK server during development. mcp dev server.py starts the server together with the Inspector.
- The mcp command that ships with the SDK. mcp run starts a server and mcp install adds it to the Claude desktop app. The MCP CLI lesson later in this module covers command line tooling in more depth.
- pytest for writing automated tests against tool functions directly or through Client(mcp) as in section 7.

### 8.4 When to use each

- Reach for the low level Server class when a server needs fine grained control over protocol behavior that MCPServer abstracts away.
- Reach for MCPServer for the overwhelming majority of servers where decorator based registration is simpler and sufficient.
- Use the Inspector for manual exploratory testing and pytest for repeatable automated tests.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Removes the need to hand write JSON-RPC parsing schema generation or transport handling.
- Keeps a tool’s Python signature and its protocol facing schema automatically in sync.
- Being the official reference implementation means it tracks protocol changes quickly and reliably.

### 9.2 Drawbacks

- Being Python specific it is not useful for teams standardized on another language that is where the TypeScript SDK covered next fits in.
- The automatic schema generation from type hints can be too implicit for complex validation rules sometimes requiring manual pydantic models.

### 9.3 Trade-offs

- MCPServer trades some low level control for a much smaller amount of boilerplate and that is the right trade for most servers.
- Choosing stdio keeps a server simple but limited to one client while HTTP adds complexity but supports many clients at once.

### 9.4 Common mistakes

- Using vague type hints such as a generic dictionary that produces a weak schema that fails to guide the client.
- Raising plain exceptions for expected failures. The client then sees only a generic error so the model cannot correct its input. Raise ToolError instead.
- Blocking the event loop with long synchronous work inside an async tool function instead of using an async library.
- Copying SDK 1.x examples that import mcp.server.fastmcp. In SDK 2.x that import fails with a message pointing to MCPServer.

---

## 10. Best Practices

### 10.1 Industry standards

- Version the server’s name and description clearly since clients often display them to end users.
- Follow the same input validation discipline used for any public API even though tool calls come from an AI assistant rather than a human.

### 10.2 Optimization techniques

- Use async tool functions for anything that performs network or database calls so the server can handle other requests while waiting.
- Cache expensive lookups inside resource handlers when the underlying data does not change on every request.

### 10.3 Performance recommendations

- Keep tool functions fast and use the Context object’s report_progress for anything that genuinely takes a while.
- Prefer the streamable HTTP transport over stdio once a server needs to serve more than one client at a time.

---

## 11. Real Company Usage

### 11.1 MCP reference servers

Several reference servers in the official modelcontextprotocol servers repository such as fetch git and time are written in Python on this SDK. They are good real examples to read after this lesson.

### 11.2 AWS Labs

AWS Labs publishes a large set of open source MCP servers for AWS services in its awslabs mcp repository. Most of them are written in Python and use the same decorator based server pattern taught in this lesson.

### 11.3 OpenAI Agents SDK

The OpenAI Agents SDK for Python can connect agents to MCP servers over stdio and streamable HTTP. A server built with this SDK works with it without any OpenAI specific code.

### 11.4 Claude and other MCP hosts

Hosts such as the Claude desktop app Claude Code and VS Code launch local Python SDK servers over stdio from a small JSON config. The mcp install command writes that config for the Claude desktop app.

### 11.5 Production architecture

Across these examples the shape is consistent: an assistant talks to a gateway and the gateway forwards requests to a Python SDK based server. That server talks to whatever internal system it wraps with authentication and logging applied consistently at the gateway layer.

![An AI assistant talking through an MCP gateway to a Python SDK based server that reaches an internal database and API and reports to logging and monitoring](../images/mcp-python-sdk/1785839836419-265967851.png)

*This is the common production shape: the SDK handles the protocol and everything else from auth to logging is handled by the surrounding infrastructure the same way it would be for any internal service.*

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small MCP server that exposes a personal task list: a tool to add a task a tool to list open tasks and a tool to mark a task complete backed by a simple in-memory list or a local file.

### 12.2 Step-by-step implementation

1. Create an MCPServer instance named task-server.
2. Write add_task list_tasks and complete_task functions with clear type hints and docstrings.
3. Raise ToolError when complete_task gets an id that does not exist.
4. Decorate each function as a tool and write a test that uses Client(mcp) to call all three.
5. Run mcp dev server.py and call each tool manually in the MCP Inspector covered later in this module.
6. Once satisfied switch the transport to streamable HTTP and confirm the same tools still work over the network.

![A project workflow starting at scaffolding a server defining and decorating tool functions running it over stdio testing with the Inspector and deploying over HTTP](../images/mcp-python-sdk/1785839838024-806435089.png)

*This is the same small workflow behind almost every Python SDK server from a weekend project to something running in production.*

### 12.3 Production-ready approach

For a production version of this project persist tasks to a real database instead of memory add structured logging around each tool call and run the server behind the same authentication gateway used for other internal tools rather than exposing it directly.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- A tool function returning a type that does not match its declared return type hint confusing clients that rely on the schema.
- Forgetting to await an async call inside a tool function causing it to return before real work finishes.
- Registering two tools with the same name. The SDK keeps the first one and only logs a warning so the second function is never called.
- A print statement in a stdio server that corrupts the protocol stream and makes the client disconnect.

### 13.2 Debugging techniques

- Use the MCP Inspector covered later in this module to call a tool directly and see the exact request and response messages.
- Write a quick in process test with Client(mcp) to reproduce a failing call in a few lines.
- Read the server’s stderr log where the SDK writes full tracebacks for crashed tools.
- Run the server locally over stdio first since it removes network variables and isolates protocol issues from infrastructure issues.

### 13.3 Monitoring

- Track tool call counts and latency per tool name the same way any internal API endpoint would be monitored.
- Alert on a rising error rate from any single tool since it often points to an upstream dependency failing.

### 13.4 Logging

- Log the tool name and a summary of arguments for every call without logging full sensitive payloads.
- Use Python’s logging module writing to stderr for server side logs. The Context object’s info and warning methods send log messages to the client when it has asked for them.

### 13.5 Security

- Validate and sanitize any argument used to build a database query or file path even though it arrived through a typed schema.
- Apply authentication at the transport or gateway layer covered in an earlier module on MCP security rather than trusting the client.

### 13.6 Cost optimization

- Cache results for expensive resource reads that do not change often reducing repeated load on backend systems.
- Keep the server’s process lightweight so running many instances behind a gateway remains cheap.

---

## 14. Summary

### 14.1 Key takeaways

- The MCP Python SDK is the official reference implementation for building MCP servers and clients in Python.
- MCPServer’s decorator based registration (FastMCP in SDK 1.x) turns a plain typed function into a fully described MCP tool.
- The same handlers work over both the stdio and streamable HTTP transports with minimal changes.

### 14.2 Important points to remember

- Type hints and docstrings directly become the schema and description a client sees so keep them accurate.
- Production servers rely on the surrounding infrastructure not the SDK for authentication logging and scaling.
- The next topic in this module covers the MCP TypeScript SDK the same ideas expressed in TypeScript.

### 14.3 Quick revision

The Python SDK provides Server and MCPServer classes that turn plain Python functions into MCP tools resources and prompts and handle schema generation and protocol messages automatically. Raise ToolError for expected failures and test with Client(mcp). The next lesson covers the MCP TypeScript SDK which brings the same ideas to Node and TypeScript projects using registerTool calls and Zod schemas.

![A stadium node for this lesson on the MCP Python SDK pointing to a circle node for the next lesson on the MCP TypeScript SDK](../images/mcp-python-sdk/1785839839614-123289536.png)

*Same protocol same ideas next in TypeScript.*

