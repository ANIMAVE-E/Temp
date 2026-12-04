# MCP Server Architecture

*AI Engineer › MCP › MCP Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-server-architecture

The previous lesson looked inside the host and showed how it manages many clients at once. This lesson looks at the other end of each connection. You will see how an MCP server is built inside so that it can receive JSON RPC messages and find the right code to run and send back a correct reply every time.

![A server containing a transport handler and a capability registry](../images/mcp-server-architecture/1785824630113-191286281.png)

*This diagram shows the internal structure of a server: a transport handler and a capability registry.*

---

## 1. Introduction

### 1.1 What is it?

Server architecture is the internal structure of an MCP server. It answers three questions. How do messages get in and out? Where does the server keep the list of things it offers? How does each incoming request reach the right piece of code?

Almost every MCP server answers these questions with the same four parts. A transport handler moves raw bytes over stdio or HTTP. A session layer runs the initialize handshake and matches every reply to its request id. Capability registries hold the tools and resources and prompts the server offers. A request dispatcher reads the method of each request and calls the matching handler.

### 1.2 Why does it exist?

In Module 2 you learned that every request carries a method such as tools/list or tools/call and that every response must carry the same id as its request. A server has to do this correctly for every message while its tools talk to slow databases and APIs. If the connection code and the tool code are mixed together one bug in a tool can break the whole connection. A clear structure keeps each job in its own place.

### 1.3 Why should you learn it?

SDKs such as the official Python SDK build this structure for you. Knowing what sits underneath tells you where to look when a tool is missing from tools/list or a request hangs or a client gets a strange error code. It also prepares you for Module 10 where you register tools and resources and prompts yourself and control how the server starts and shuts down.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a busy restaurant kitchen in Bengaluru. Waiters bring order slips from many tables. The menu board lists every dish the kitchen can make. The head chef reads each slip and sends it to the right station such as tandoor or chaat or desserts. Each slip has a table number so the finished plate goes back to the right table.
> 
> An MCP server works the same way. The transport handler is the waiter. The capability registry is the menu board. The dispatcher is the head chef. The request id is the table number.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team builds a support desk server with two tools. Six months later it has forty tools and every new tool means another branch in one giant if block that also parses JSON and writes replies. Nobody can test a tool alone and one wrong exception closes the connection for every user.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> With a registry and a dispatcher adding the forty first tool means writing one function and registering it. The transport code never changes. The dispatcher never changes. The tool can be unit tested like any normal function.

---

## 3. Core Concepts

### 3.1 Key terminology

| Component | Role |
|---|---|
| Transport handler | Reads and writes raw messages over stdio or Streamable HTTP and knows nothing about tools |
| Session layer | Runs the initialize handshake and tracks request ids so each response goes back to the request that asked for it |
| Capability registry | Tracks every registered tool and resource and prompt with its name and description and input schema |
| Request dispatcher | Looks up the handler for the method of an incoming request and calls it |
| Handler | The function that does the real work for one method or one tool |
| Lifespan | Code that runs once at startup and once at shutdown to open and close shared things like a database pool |

### 3.2 Fundamental principles

Think of the server as layers. The transport handler sits at the bottom and only moves messages. The session layer sits on top of it and understands JSON RPC. The dispatcher sits above that and decides which handler runs. The handlers sit at the top and hold your business logic. Each layer only talks to the one next to it.

A request passes down through the layers and the answer passes back up. The transport never looks inside a tool. A tool never parses JSON-RPC. Each layer only talks to the one next to it.

A useful rule follows from this. The capabilities a server announces during initialize come from what is in its registries. In the official Python SDK a server that has no prompts/list handler does not announce the prompts capability at all. You will see this in the code later in this lesson.

### 3.3 Important components

- The transport handler owns the connection. Swapping stdio for HTTP should not change a single tool.
- The registries own the catalogue. tools/list and resources/list and prompts/list simply read from them.
- The dispatcher owns routing. It turns a method string into a function call and turns failures into proper error replies.
- The lifespan owns shared resources. Handlers borrow a database pool or HTTP client from it instead of opening a new one on every call.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - At startup the server fills its registries with tools and resources and prompts and runs its lifespan code.
> - The transport handler opens the connection. For stdio it reads standard input. For HTTP it starts listening on a URL.
> - The client sends initialize. The session layer replies with the server name and version and the capabilities built from the registries.
> - A request arrives. The session layer parses it and the dispatcher reads its method field.
> - The dispatcher calls the matching handler. For tools/call it also reads the tool name from params and looks it up in the tool registry.
> - The handler returns a result or raises an error. The session layer wraps it in a response with the same id and the transport sends it back.

### 4.2 Internal processing

Routing happens at two levels. First the method picks the kind of operation. tools/call goes to the tool handler and resources/read goes to the resource handler. Then a value inside params picks the exact item. For a tool it is the name and for a resource it is the URI.

The dispatcher works on two levels. First it reads the JSON-RPC method such as tools/call or resources/read. Then for tools/call it reads the tool name inside the params and finds that tool in the registry. A request for an unknown method gets a -32601 error. A call to an unknown tool gets a tool error result.

The dispatcher also decides what kind of failure to report. These rules come from the MCP specification.

| Situation | What the server sends back |
|---|---|
| Method the server does not support | JSON RPC error with code -32601 Method not found |
| Unknown tool name or bad arguments | JSON RPC error with code -32602 Invalid params |
| Tool ran but failed such as a bad date or an API timeout | A normal result with isError set to true and the error message as text so the model can read it and try again |
| Bug inside the server itself | JSON RPC error with code -32603 Internal error |

The third row matters most for AI apps. A protocol error goes to the client code and the model never sees it. A tool result with isError true goes back into the conversation so the model can correct its arguments.

### 4.3 Data flow

A server rarely holds the data itself. Its handlers call backend systems such as a database or an external API or the local file system and turn the answer into MCP content like text or JSON.

Most real tools and resources are thin wrappers around a database or an API or the file system. Keep that backend code in its own module. The MCP handler should only read arguments and call that code and shape the result.

Expensive connections belong in the lifespan. A Postgres pool opened once at startup and shared by every handler is far cheaper than a new connection on every tools/call. The lifespan also closes the pool cleanly when the server stops.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

How many clients a server talks to depends on the transport. A stdio server is started by the host as a child process and serves exactly one client. A server running over Streamable HTTP can serve many clients at the same time and each one gets its own session.

A server must handle many requests at once. Over Streamable HTTP several clients can be connected together. Even a single client can send several requests without waiting. Handlers must not keep per user state in global variables and must not block the event loop with slow synchronous work.

Even with a single client requests overlap. A host may ask for a slow report and a quick lookup together. A good server runs handlers concurrently with async code and sends each reply as soon as it is ready. Replies can arrive in a different order from the requests because the client matches them by id.

### 5.2 Component interaction

- The next lesson covers client server communication and shows how the host side and the server side exchange messages.
- The transport layer lesson in this module and Module 5 Transport Mechanisms go deeper into stdio and HTTP.
- The request response flow lesson later in this module follows one request through these layers in more detail.
- Module 10 Building MCP Servers covers server initialization and tool and resource and prompt registration and graceful shutdown in practice.

### 5.3 Scalability considerations

Adding a capability should only add an entry to a registry. The transport and dispatcher stay the same. For HTTP servers that run as several instances behind a load balancer keep handlers free of in memory state or keep that state in a shared store such as Redis so any instance can answer. The session management lesson in this module covers this further.

### 5.4 Where it fits in production

Every production MCP server has these layers whether you write them or an SDK does. A small local server for your laptop and a remote server used by thousands of people differ mainly in the transport and in what the lifespan sets up. The registry and dispatcher pattern is the same.

---

## 6. Examples

### 6.1 Beginner example

Here is a one tool server built with MCPServer from the official Python SDK. The decorator adds the function to the tool registry. Client connects to the server object in memory so you can run it without starting a separate process.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

server = MCPServer("ticket-desk")


@server.tool()
def ticket_status(ticket_id: str) -> str:
    """Return the status of a support ticket."""
    return f"Ticket {ticket_id} is open and assigned to Priya"


async def main():
    async with Client(server) as client:
        tools = (await client.list_tools()).tools
        print("registered tools:", [t.name for t in tools])
        result = await client.call_tool("ticket_status", {"ticket_id": "T-1042"})
        print("result:", result.content[0].text)


asyncio.run(main())
```

```text
registered tools: ['ticket_status']
result: Ticket T-1042 is open and assigned to Priya
```

You never wrote any routing code. The SDK received tools/list and tools/call and sent each one to the right place.

### 6.2 Intermediate example

Now the same server grows to two tools and a resource and a prompt. Each decorator fills a different registry. The capabilities the client sees after initialize come straight from those registries.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

server = MCPServer("ticket-desk")
TICKETS = {"T-1042": "open", "T-1043": "closed"}


@server.tool()
def ticket_status(ticket_id: str) -> str:
    """Return the status of a support ticket."""
    return TICKETS.get(ticket_id, "unknown")


@server.tool()
def close_ticket(ticket_id: str) -> str:
    """Close a support ticket."""
    TICKETS[ticket_id] = "closed"
    return f"{ticket_id} closed"


@server.resource("tickets://open")
def open_tickets() -> str:
    """List every open ticket."""
    return ", ".join(t for t, s in TICKETS.items() if s == "open") or "none"


@server.prompt()
def reply_to_customer(ticket_id: str) -> str:
    """Draft a polite reply for a ticket."""
    return f"Write a short polite update for the customer on ticket {ticket_id}."


async def main():
    async with Client(server) as client:
        caps = client.server_capabilities
        print("tools:", caps.tools is not None, "resources:", caps.resources is not None,
              "prompts:", caps.prompts is not None)
        print("tools/list ->", [t.name for t in (await client.list_tools()).tools])
        print("resources/list ->", [str(r.uri) for r in (await client.list_resources()).resources])
        print("prompts/list ->", [p.name for p in (await client.list_prompts()).prompts])

        done = await client.call_tool("close_ticket", {"ticket_id": "T-1042"})
        print("tools/call ->", done.content[0].text)
        page = await client.read_resource("tickets://open")
        print("resources/read ->", page.contents[0].text)
        prompt = await client.get_prompt("reply_to_customer", {"ticket_id": "T-1042"})
        print("prompts/get ->", prompt.messages[0].content.text)


asyncio.run(main())
```

```text
tools: True resources: True prompts: True
tools/list -> ['ticket_status', 'close_ticket']
resources/list -> ['tickets://open']
prompts/list -> ['reply_to_customer']
tools/call -> T-1042 closed
resources/read -> none
prompts/get -> Write a short polite update for the customer on ticket T-1042.
```

Each method went to a different handler. resources/read returned none because close_ticket had just changed the shared state. Both handlers read the same data.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company exposes its orders database to an internal AI assistant through one MCP server. The lifespan opens a read only connection pool at startup. The tool registry holds a dozen query tools such as find_order and refunds_for_customer and each is a small function with its own tests. One dispatcher routes every tools/call by name. The server runs over Streamable HTTP so the whole support team shares it and each person gets a separate session.

---

## 7. Code Implementation

### 7.1 Complete implementation

To see what the SDK does for you here is a small server built from scratch with only the Python standard library. It has a registry and a dispatcher with proper JSON RPC errors and a transport that handles several requests at once. Instead of reading real standard input it feeds six raw JSON lines so you can run it anywhere.

```python
import asyncio
import json
import time

METHOD_NOT_FOUND = -32601
INVALID_PARAMS = -32602


class Registry:
    def __init__(self):
        self.tools = {}
        self.resources = {}

    def tool(self, fn):
        self.tools[fn.__name__] = fn
        return fn

    def resource(self, uri):
        def wrap(fn):
            self.resources[uri] = fn
            return fn
        return wrap


class Dispatcher:
    def __init__(self, registry):
        self.registry = registry
        self.routes = {
            "tools/list": self.list_tools,
            "tools/call": self.call_tool,
            "resources/read": self.read_resource,
        }

    async def handle(self, message):
        handler = self.routes.get(message["method"])
        if handler is None:
            return self.error(message, METHOD_NOT_FOUND, f"Method not found: {message['method']}")
        try:
            result = await handler(message.get("params", {}))
        except KeyError as exc:
            return self.error(message, INVALID_PARAMS, f"Unknown name {exc}")
        return {"jsonrpc": "2.0", "id": message["id"], "result": result}

    def error(self, message, code, text):
        return {"jsonrpc": "2.0", "id": message["id"], "error": {"code": code, "message": text}}

    async def list_tools(self, params):
        return {"tools": [{"name": name} for name in self.registry.tools]}

    async def call_tool(self, params):
        fn = self.registry.tools[params["name"]]
        try:
            text = await fn(**params.get("arguments", {}))
            return {"content": [{"type": "text", "text": text}], "isError": False}
        except Exception as exc:
            return {"content": [{"type": "text", "text": str(exc)}], "isError": True}

    async def read_resource(self, params):
        fn = self.registry.resources[params["uri"]]
        return {"contents": [{"uri": params["uri"], "text": await fn()}]}


class Transport:
    def __init__(self, dispatcher):
        self.dispatcher = dispatcher

    async def serve(self, raw_lines):
        async def one(line):
            reply = await self.dispatcher.handle(json.loads(line))
            print("<-", json.dumps(reply))
        await asyncio.gather(*(one(line) for line in raw_lines))


registry = Registry()


@registry.tool
async def pnr_status(pnr: str) -> str:
    await asyncio.sleep(0.5)
    return f"PNR {pnr} is confirmed in coach B2"


@registry.tool
async def fare(source: str, destination: str) -> str:
    if source == destination:
        raise ValueError("Source and destination are the same")
    await asyncio.sleep(0.5)
    return f"{source} to {destination}: Rs 1,450 in 3A"


@registry.resource("trains://popular")
async def popular_trains() -> str:
    return "Rajdhani, Shatabdi, Vande Bharat"


incoming = [
    '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"pnr_status","arguments":{"pnr":"4521837690"}}}',
    '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"fare","arguments":{"source":"Pune","destination":"Delhi"}}}',
    '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"fare","arguments":{"source":"Pune","destination":"Pune"}}}',
    '{"jsonrpc":"2.0","id":4,"method":"resources/read","params":{"uri":"trains://popular"}}',
    '{"jsonrpc":"2.0","id":5,"method":"tools/call","params":{"name":"refund","arguments":{}}}',
    '{"jsonrpc":"2.0","id":6,"method":"sampling/createMessage","params":{}}',
]

start = time.perf_counter()
asyncio.run(Transport(Dispatcher(registry)).serve(incoming))
print(f"6 requests answered in {time.perf_counter() - start:.1f} s")
```

```text
<- {"jsonrpc": "2.0", "id": 3, "result": {"content": [{"type": "text", "text": "Source and destination are the same"}], "isError": true}}
<- {"jsonrpc": "2.0", "id": 4, "result": {"contents": [{"uri": "trains://popular", "text": "Rajdhani, Shatabdi, Vande Bharat"}]}}
<- {"jsonrpc": "2.0", "id": 5, "error": {"code": -32602, "message": "Unknown name 'refund'"}}
<- {"jsonrpc": "2.0", "id": 6, "error": {"code": -32601, "message": "Method not found: sampling/createMessage"}}
<- {"jsonrpc": "2.0", "id": 1, "result": {"content": [{"type": "text", "text": "PNR 4521837690 is confirmed in coach B2"}], "isError": false}}
<- {"jsonrpc": "2.0", "id": 2, "result": {"content": [{"type": "text", "text": "Pune to Delhi: Rs 1,450 in 3A"}], "isError": false}}
6 requests answered in 0.5 s
```

Look at the order of the replies. Requests 1 and 2 each wait half a second so the quick ones finish first. All six were answered in about half a second rather than one second because the two slow tools ran at the same time. Request 3 failed inside the tool so it came back as a result with isError true. Requests 5 and 6 failed at the dispatcher so they came back as JSON RPC errors.

The official SDK has the same table inside it. Its low level Server keeps a dictionary from method name to handler. You pass handlers in and it registers them and builds its capabilities from them.

```python
import asyncio

from mcp import Client
from mcp.server.lowlevel import Server
from mcp_types import CallToolResult, ListToolsResult, TextContent, Tool

TOOLS = {
    "pnr_status": Tool(
        name="pnr_status",
        description="Check a railway PNR",
        input_schema={"type": "object", "properties": {"pnr": {"type": "string"}}, "required": ["pnr"]},
    )
}


async def list_tools(ctx, params):
    return ListToolsResult(tools=list(TOOLS.values()))


async def call_tool(ctx, params):
    if params.name == "pnr_status":
        pnr = params.arguments["pnr"]
        return CallToolResult(content=[TextContent(type="text", text=f"PNR {pnr} is confirmed")])
    return CallToolResult(content=[TextContent(type="text", text=f"Unknown tool {params.name}")], is_error=True)


server = Server("railway", on_list_tools=list_tools, on_call_tool=call_tool)


async def main():
    print("tools/list handler registered:", server.get_request_handler("tools/list") is not None)
    print("prompts/list handler registered:", server.get_request_handler("prompts/list") is not None)
    async with Client(server) as client:
        caps = client.server_capabilities
        print("advertises tools:", caps.tools is not None, "| advertises prompts:", caps.prompts is not None)
        result = await client.call_tool("pnr_status", {"pnr": "4521837690"})
        print(result.content[0].text)


asyncio.run(main())
```

```text
tools/list handler registered: True
prompts/list handler registered: False
advertises tools: True | advertises prompts: False
PNR 4521837690 is confirmed
```

### 7.2 Code explanation

- Registry stores tools by function name and resources by URI. Decorators fill it at import time before any client connects.
- Dispatcher.routes maps each supported method to a handler. Adding a new method means adding one line to this table.
- An unknown method returns -32601 and an unknown tool name returns -32602 as the MCP specification asks.
- call_tool catches exceptions from the tool and returns them with isError true so a model can read the message.
- Transport.serve uses asyncio.gather so slow handlers do not block quick ones. Each reply keeps the id of its request.
- In the SDK example get_request_handler shows the real method table and server_capabilities shows that prompts are not advertised because no prompts/list handler exists.

### 7.3 Best coding practices

- Keep each handler a plain function that you can test without any MCP connection.
- Register everything in one place at startup so tools/list always matches what the server can actually do.
- Use async handlers and an async database or HTTP client so one slow call does not stall the others.
- Return tool failures as isError results and save JSON RPC errors for protocol problems.
- Give tools clear names and descriptions and strict input schemas because the model reads them to decide what to call.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- MCPServer in the official Python SDK gives you decorators that fill the registries and a ready dispatcher. In SDK 1.x the same class was called FastMCP.
- The low level Server in the same SDK lets you pass your own handlers for each method when you need full control.
- The official TypeScript SDK offers McpServer for high level use and a lower level Server class. Official SDKs also exist for languages such as Java and C# and Go.
- FastMCP is also a separate open source Python project that adds extras such as server composition and proxying on top of the protocol.

### 8.2 Frameworks

When a Python server runs over Streamable HTTP the SDK builds a Starlette ASGI app and you serve it with an ASGI server such as Uvicorn. You can also mount that app inside a bigger web app. Module 5 covers the HTTP transport in detail.

### 8.3 Tools

MCP Inspector is the official debugging tool. It connects to your server and lists every tool and resource and prompt it advertises. You can call each one by hand and see the raw messages. If something you registered is missing from the list the problem is in registration and not in the client.

### 8.4 When to use each

Use MCPServer for most servers. Drop to the low level Server when you need custom routing such as tools that appear and disappear at runtime or a tool list loaded from a config file.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Adding a capability is one function and one registration.
- Transport and registry and dispatcher can each be tested alone.
- The same tools can be served over stdio for local use and over HTTP for remote use without changes.
- Capabilities announced at initialize always match what is registered.

### 9.2 Drawbacks

- A tiny one tool script does not need custom layers. The SDK defaults are enough.
- Too many layers of middleware around the dispatcher can make a simple request hard to trace.

### 9.3 Trade-offs

High level classes like MCPServer save time but hide the routing. The low level Server gives full control but you write more code and own more bugs. Most teams start high level and only drop down for the parts that need it.

### 9.4 Common mistakes

- Writing JSON parsing or reply code inside tool handlers instead of leaving it to the transport and session layers.
- Raising exceptions for normal tool failures so the model never sees the reason.
- Calling blocking code such as requests.get or time.sleep inside an async handler which freezes every other request.
- Opening a new database connection on every call instead of sharing one from the lifespan.

---

## 10. Best Practices

### 10.1 Industry standards

Follow the MCP specification for error codes and for the initialize handshake. Let an official SDK handle the protocol details and keep your own code to handlers and registration.

### 10.2 Optimization techniques

Registry lookups are dictionary lookups so they cost almost nothing. Real speed comes from the handlers. Share connection pools through the lifespan and cache slow lookups that do not change often. Keep tool output short because the model pays tokens to read it.

### 10.3 Performance recommendations

Run handlers concurrently and never block the event loop. If you must call a blocking library run it in a worker thread with asyncio.to_thread. Put timeouts on every backend call so one stuck API does not keep a request open forever.

---

## 11. Real Company Usage

### 11.1 Anthropic reference servers

The modelcontextprotocol/servers repository on GitHub holds reference servers such as filesystem and git and fetch and memory. They are small and readable and show the registry and handler pattern built on the official SDKs.

### 11.2 GitHub

GitHub publishes an official open source MCP server written in Go. It groups its many tools into toolsets such as issues and pull requests that you can switch on or off. That is a registry decision made at startup.

### 11.3 Microsoft

Microsoft publishes Playwright MCP which exposes browser actions such as navigate and click as tools. It runs over stdio for local use or over HTTP.

### 11.4 Amazon Web Services

AWS Labs maintains an open source collection of MCP servers for AWS services and documentation. Each server focuses on one area which keeps every registry small.

### 11.5 Google

Google maintains MCP Toolbox for Databases. Database tools are declared in a configuration file and the server registers them at startup and routes calls to the right database.

### 11.6 Cloudflare

Cloudflare lets developers deploy remote MCP servers on its Workers platform over HTTP. This is a common way to run the HTTP transport without managing servers yourself.

### 11.7 Production architecture

Across these projects the shape is the same. A transport at the edge. A protocol session in the middle. Registries of capabilities. Small handlers that call real systems. You can open the source of any of them and find these parts.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a college library server. It should offer three tools search_books and issue_book and return_book plus one resource library://overdue that lists overdue books. Store the data in a Python dictionary for now.

### 12.2 Step-by-step implementation

1. Write each tool as a plain function and test it with pytest before adding any MCP code.
2. Create an MCPServer and register the three tools and the resource with decorators.
3. Connect with Client in memory as in section 6 and check that tools/list shows all three tools and that server_capabilities shows tools and resources but not prompts.
4. Make issue_book fail when a book is already issued and confirm the client gets a result with is_error true.
5. Call a tool that does not exist and note the error the client receives.
6. Run the server over stdio and open it in MCP Inspector to call each tool by hand.

### 12.3 Production-ready approach

Move the dictionary to a real database and open the connection pool in the lifespan. Make every handler async. Add a timeout around each database call. Log every tool call with its name and duration and success flag.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- A stdio server that prints debug text to standard output corrupts the message stream because stdout is the transport. Log to standard error instead.
- A tool is registered under a different name than the one the model calls such as getWeather against get_weather.
- A handler blocks the event loop so every other request seems to hang.

### 13.2 Debugging techniques

First check tools/list in MCP Inspector. If the tool is missing the bug is in registration. If it is listed but calls fail the bug is in the handler or its arguments. Test the handler alone as a normal function to separate MCP problems from logic problems.

### 13.3 Monitoring

Track count and latency and error rate per method and per tool name. A single slow tool shows up clearly when metrics are split this way.

### 13.4 Logging

Log the request id and method and tool name and duration for every request. The request id lets you join server logs with client logs when you debug a single call.

### 13.5 Security

Treat tool arguments as untrusted input because they come from a model that can be manipulated by prompt injection. Validate arguments against the input schema before the handler runs. Give each server only the database and API permissions its tools need. Module 12 covers authentication and security in depth.

### 13.6 Cost optimization

Reuse connections from the lifespan and cache results that rarely change. Return only the fields the model needs because every extra line of tool output costs tokens on every turn that follows.

---

## 14. Summary

### 14.1 Key takeaways

- An MCP server has four layers. Transport handler and session layer and capability registries and request dispatcher.
- The dispatcher routes by method first and then by tool name or resource URI.
- Unknown methods return -32601. Unknown tools return -32602. Tool failures return a result with isError true.
- Capabilities announced at initialize come from what is registered.

### 14.2 Important points to remember

- A stdio server serves one client. An HTTP server can serve many sessions at once.
- Use async handlers so slow calls do not block others and replies can return in any order.
- Share expensive resources through the lifespan.
- The next lesson covers client server communication.

### 14.3 Quick revision

A server is layers. The transport moves bytes. The session runs the handshake and matches ids. The registries list what the server offers. The dispatcher sends each request to its handler. Handlers do the real work and call backend systems. In the next lesson you will see how the host side and this server side talk to each other.

