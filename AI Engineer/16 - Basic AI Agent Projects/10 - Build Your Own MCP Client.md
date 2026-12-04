# Build Your Own MCP Client

*AI Engineer › Basic AI Agent Projects* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-project/build-your-own-mcp-client

Every capable AI assistant eventually needs to reach outside the chat window. It has to look something up run a calculation or trigger a real action in another system.

MCP gives an assistant a standard way to talk to those outside tools but only if something on the assistant's side actually knows how to speak the protocol. That something is the MCP client.

A client's job is small and specific: connect to a server ask what tools it offers pick one when needed and hand the result back to the model. None of the actual tool logic lives inside the client itself.

This project builds that client from scratch. Every piece of code on this page connects to a server lists its tools calls one and handles whatever comes back using a small in-process mock so the whole thing runs without any real network setup.

![An app talks to an MCP client that connects to a server lists its available tools calls one and sends the result back to the app](images/build-your-own-mcp-client/1786047961290-186899914.png)

*The whole mechanism this project builds: connect discover call handle the result.*

---

## 1. Real-World Story and the Problem It Solves

> 💡 **Real-world example**
> 
> An engineer wires an internal AI assistant directly to a support ticket API writing custom code that builds the request parses the response and hands a plain string back to the model.
> 
> A second team building a completely different assistant for the sales side of the company needs the exact same ticket lookup. The obvious move is to copy the code add it to their own project and keep both copies in sync by hand.
> 
> Six months later a field in the API response changes shape and now two separate pieces of glue code need the same fix in two different codebases found by two different teams debugging the same symptom on their own.

An MCP client removes the need to copy that glue code at all. Once one team writes a server that exposes the ticket lookup as a tool any client including the second team's assistant can connect to it and call the same tool.

The client does not need to know anything about tickets APIs or authentication details specific to that backend. It only needs to know how to speak MCP: connect list tools call one read the result.

This is why the client side of MCP matters just as much as the server side. A great server is useless if nothing on the calling end knows how to discover its tools and call them correctly.

---

## 2. Core Concepts

A client sits between two things: a language model that decides what to do and a server that actually knows how to do it. Nothing happens until the client bridges the two.

Before a client can use a server it has to connect to it. That connection might be a local subprocess reached over stdio or a remote service reached over HTTP but either way the client treats it the same way once connected.

Once connected the client asks the server what it can do. The server answers with a list of tools each one described well enough for a model to decide when it is relevant.

Calling a tool means sending its name and arguments to the server and waiting for a result. The client does not run the tool itself it only forwards the request and reports back what the server sent.

A session usually starts with a short handshake before any tool gets listed or called. That handshake confirms both sides understand the same protocol version before real work begins.

- MCP server: a process that exposes a set of tools each one a function the client can call by name.
- MCP client: the piece of code usually inside an AI application that connects to a server and talks to it on the model's behalf.
- Tool discovery: asking a connected server for the list of tools it currently exposes along with a description of each one.
- Tool invocation: sending a specific tool's name and arguments to the server and waiting for its result.
- Transport: the actual channel messages travel over most commonly a local stdio subprocess or a remote HTTP connection.
- Session and handshake: the short exchange at the start of a connection where the client and server agree on protocol details before anything else happens.

### 2.1 Tool discovery: what list_tools returns

![A client sends a tools list request to the server and the server responds with each tool's name description and input schema](images/build-your-own-mcp-client/1786047963325-835286558.png)

*This is the only information a client or a model has to decide whether a tool fits a request.*

### 2.2 Transport: stdio vs HTTP

![A decision point asks where the server is running: a local subprocess points to stdio transport a remote service points to HTTP transport](images/build-your-own-mcp-client/1786047964911-816308876.png)

*Local development almost always starts with stdio. A server other people connect to usually ends up on HTTP.*

```python
class MockMCPServer:
    """Stands in for a real MCP server reached over stdio or HTTP.
    A real server would run in its own process; here it just lives
    in memory so the tool-discovery and tool-call shapes are visible."""

    def __init__(self):
        self._tools = {
            "get_weather": {
                "description": "Get the current weather for a city.",
                "input_schema": {"city": "string"},
            },
            "add_numbers": {
                "description": "Add two numbers together.",
                "input_schema": {"a": "number", "b": "number"},
            },
        }

    def list_tools(self):
        """Returns the tools this server exposes, the same shape a real
        MCP server sends back for a tools/list request."""
        return [{"name": name, **meta} for name, meta in self._tools.items()]

    def call_tool(self, name, arguments):
        """Runs a tool by name, the same shape as a tools/call request."""
        if name == "get_weather":
            return f"The weather in {arguments['city']} is sunny, 24C"
        if name == "add_numbers":
            return arguments["a"] + arguments["b"]
        raise ValueError(f"Unknown tool: {name}")


if __name__ == "__main__":
    server = MockMCPServer()

    print("Tools available:")
    for tool in server.list_tools():
        print(f"  - {tool['name']}: {tool['description']}")

    result = server.call_tool("get_weather", {"city": "Lisbon"})
    print(f"\ncall_tool(get_weather): {result}")

# Output:
# Tools available:
#   - get_weather: Get the current weather for a city.
#   - add_numbers: Add two numbers together.
#
# call_tool(get_weather): The weather in Lisbon is sunny, 24C

```

---

## 3. How It Works

### 3.1 Connecting and listing tools step by step

> 💡 **Step-by-step workflow**
> 
> - The client starts the server process or opens a connection to one already running.
> - The client sends an initialize request describing what it supports.
> - The server responds with its own information and capabilities.
> - The client requests the list of tools the server currently exposes.
> - The connection is ready and the client can call any tool from that list.

![A client starts or connects to a server sends an initialize request receives the server's capabilities requests the tool list and is ready to call a tool](images/build-your-own-mcp-client/1786047966444-524477662.png)

*This sequence happens once right when a session opens.*

### 3.2 Calling a tool and handling the response

Calling a tool starts with picking one. In a real application that choice comes from the language model given the user's request and the list of tools the client discovered earlier.

The client sends the tool's name and its arguments to the server and waits. The server runs its own code and only sends back a result once that work is done.

The response needs to be checked before it goes anywhere near the model. A client that treats every response as a success will eventually hand the model a broken result as if it were real data.

```python
class MockMCPServer:
    def __init__(self):
        self._tools = {
            "get_ticket_status": {
                "description": "Look up a support ticket by ID.",
            },
        }
        self._tickets = {"T-101": "open", "T-102": "closed"}

    def initialize(self):
        return {"protocolVersion": "2024-11-05", "serverName": "support-tools"}

    def list_tools(self):
        return [{"name": name, **meta} for name, meta in self._tools.items()]

    def call_tool(self, name, arguments):
        if name != "get_ticket_status":
            return {"isError": True, "content": f"Unknown tool: {name}"}
        ticket_id = arguments.get("ticket_id")
        status = self._tickets.get(ticket_id)
        if status is None:
            return {"isError": True, "content": f"No ticket found: {ticket_id}"}
        return {"isError": False, "content": f"Ticket {ticket_id} is {status}"}


def run_session(server, ticket_id):
    # 1. handshake
    info = server.initialize()
    print(f"Connected to {info['serverName']} (protocol {info['protocolVersion']})")

    # 2. discover tools
    tools = server.list_tools()
    print(f"Discovered {len(tools)} tool(s): {[t['name'] for t in tools]}")

    # 3. call a tool
    response = server.call_tool("get_ticket_status", {"ticket_id": ticket_id})

    # 4. handle the response
    if response["isError"]:
        print(f"Tool call failed: {response['content']}")
    else:
        print(f"Tool call result: {response['content']}")


if __name__ == "__main__":
    server = MockMCPServer()
    run_session(server, "T-101")
    run_session(server, "T-999")

# Output:
# Connected to support-tools (protocol 2024-11-05)
# Discovered 1 tool(s): ['get_ticket_status']
# Tool call result: Ticket T-101 is open
# Connected to support-tools (protocol 2024-11-05)
# Discovered 1 tool(s): ['get_ticket_status']
# Tool call failed: No ticket found: T-999

```

---

## 4. Architecture and System Design

### 4.1 Architecture diagram

![A user talks to an application that uses an MCP client to connect to an MCP server that reaches into a real backend like an API database or file system](images/build-your-own-mcp-client/1786047968069-167212067.png)

*The application and the backend never talk directly. The client and server are the only things that touch both sides.*

### 4.2 Handling a server that is unreachable

A server can be unreachable for reasons that have nothing to do with the tool itself. The process might still be starting up a subprocess might have crashed or a remote endpoint might be down.

A client that raises immediately on the first failed connection makes every one of those temporary situations look like a permanent one to the calling application.

A short retry with a small delay covers most of these cases without adding real complexity. If the server is truly gone the client should still give up and raise a clear error instead of retrying forever.

```python
import time


class UnreachableServerError(Exception):
    pass


class FlakyMockServer:
    """A mock server that is unreachable the first two times it is contacted,
    simulating a server process that has not started yet or a dropped connection."""

    def __init__(self, fail_times=2):
        self._fail_times = fail_times
        self._attempts = 0

    def call_tool(self, name, arguments):
        self._attempts += 1
        if self._attempts <= self._fail_times:
            raise UnreachableServerError("connection refused")
        return f"Result from {name}: ok"


def call_with_retry(server, name, arguments, max_attempts=4, base_delay=0.01):
    for attempt in range(1, max_attempts + 1):
        try:
            return server.call_tool(name, arguments)
        except UnreachableServerError as exc:
            print(f"Attempt {attempt} failed ({exc})")
            if attempt == max_attempts:
                raise
            time.sleep(base_delay * attempt)


if __name__ == "__main__":
    server = FlakyMockServer(fail_times=2)
    result = call_with_retry(server, "get_weather", {"city": "Oslo"})
    print(f"Final result: {result}")

# Output:
# Attempt 1 failed (connection refused)
# Attempt 2 failed (connection refused)
# Final result: Result from get_weather: ok

```

---

## 5. Examples

> 💡 **Real-world production example**
> 
> A coding assistant connects to a file system MCP server before suggesting any change to a codebase. It calls list_tools sees read_file and list_directory available and calls read_file to see the actual current contents of a file instead of guessing from an old copy in its context.
> 
> The client here is doing exactly the same three steps shown throughout this page: connect discover call. The only thing that changes between a toy demo and a real IDE assistant is what the server on the other end actually does.

Take a small server exposing one tool convert_currency backed by a tiny table of exchange rates. A client connects lists tools sees exactly one and calls it with an amount and two currency codes.

Ask it to convert an amount between two currencies it actually has a rate for and it returns a converted number. Ask about a currency pair it does not know and it returns a clear error instead of a made-up number.

Nothing about this changes if the server behind the same tool name suddenly points at a real live exchange rate API instead of a fixed table. The client code calling it does not change at all.

---

## 6. Code Implementation

The class below is the client itself: connect list_tools and call_tool plus a small cache so the tool list is not re-fetched on every single call.

The transport here is a MockMCPServer object living in the same process. In a real client this would be swapped for a stdio or HTTP connection to a separate server process with the exact same three methods on the client side.

```python
class MockMCPServer:
    """In-process stand-in for a real MCP server process reached over stdio."""

    def __init__(self, name):
        self.name = name
        self._tools = {
            "search_docs": "Search internal documentation for a query.",
            "get_time": "Get the current server time.",
        }

    def initialize(self):
        return {"serverName": self.name}

    def list_tools(self):
        return [{"name": n, "description": d} for n, d in self._tools.items()]

    def call_tool(self, name, arguments):
        if name == "search_docs":
            return f"3 results for '{arguments['query']}'"
        if name == "get_time":
            return "2026-08-06T12:00:00Z"
        raise ValueError(f"Unknown tool: {name}")


class MCPClient:
    """A minimal MCP client. In real code, transport would be a stdio or
    HTTP connection to a separate server process. Here it is a MockMCPServer,
    so the class works the same way whether the server is real or simulated."""

    def __init__(self, transport):
        self.transport = transport
        self._connected = False
        self._tool_cache = None

    def connect(self):
        info = self.transport.initialize()
        self._connected = True
        return info

    def list_tools(self, refresh=False):
        if not self._connected:
            raise RuntimeError("call connect() before list_tools()")
        if self._tool_cache is None or refresh:
            self._tool_cache = self.transport.list_tools()
        return self._tool_cache

    def call_tool(self, name, arguments=None):
        if not self._connected:
            raise RuntimeError("call connect() before call_tool()")
        return self.transport.call_tool(name, arguments or {})


if __name__ == "__main__":
    client = MCPClient(MockMCPServer("docs-server"))
    info = client.connect()
    print(f"Connected to {info['serverName']}")

    for tool in client.list_tools():
        print(f"  tool: {tool['name']}: {tool['description']}")

    result = client.call_tool("search_docs", {"query": "rate limits"})
    print(f"search_docs result: {result}")

# Output:
# Connected to docs-server
#   tool: search_docs: Search internal documentation for a query.
#   tool: get_time: Get the current server time.
# search_docs result: 3 results for 'rate limits'

```

A full session looks the same shape every time: connect discover what is available let something decide which tool fits the request call it and handle whatever comes back.

The pick_tool_for_request function below stands in for the model's decision. A real client hands the discovered tool list to a language model along with the user's message and lets the model choose.

```python
class MockMCPServer:
    def __init__(self):
        self._tools = {
            "convert_currency": "Convert an amount from one currency to another.",
        }
        self._rates = {("USD", "EUR"): 0.92, ("EUR", "USD"): 1.09}

    def initialize(self):
        return {"serverName": "finance-tools"}

    def list_tools(self):
        return [{"name": n, "description": d} for n, d in self._tools.items()]

    def call_tool(self, name, arguments):
        if name != "convert_currency":
            return {"isError": True, "content": f"Unknown tool: {name}"}
        pair = (arguments["from_currency"], arguments["to_currency"])
        rate = self._rates.get(pair)
        if rate is None:
            return {"isError": True, "content": f"No rate for {pair}"}
        converted = round(arguments["amount"] * rate, 2)
        return {"isError": False, "content": converted}

    def shutdown(self):
        return {"closed": True}


class MCPClient:
    def __init__(self, transport):
        self.transport = transport
        self._connected = False

    def connect(self):
        info = self.transport.initialize()
        self._connected = True
        return info

    def list_tools(self):
        return self.transport.list_tools()

    def call_tool(self, name, arguments):
        return self.transport.call_tool(name, arguments)

    def disconnect(self):
        self._connected = False
        return self.transport.shutdown()


def pick_tool_for_request(tools, user_request):
    """Stands in for a language model choosing a tool. A real client hands
    the tool list and the user's message to the model and lets it decide."""
    if "convert" in user_request.lower():
        return "convert_currency"
    return None


if __name__ == "__main__":
    client = MCPClient(MockMCPServer())
    client.connect()

    tools = client.list_tools()
    user_request = "Please convert 100 USD to EUR"
    chosen = pick_tool_for_request(tools, user_request)
    print(f"Model chose tool: {chosen}")

    response = client.call_tool(chosen, {"amount": 100, "from_currency": "USD", "to_currency": "EUR"})
    if response["isError"]:
        print(f"Error: {response['content']}")
    else:
        print(f"Converted amount: {response['content']}")

    client.disconnect()
    print("Session closed")

# Output:
# Model chose tool: convert_currency
# Converted amount: 92.0
# Session closed

```

### 6.1 Going further: calling multiple tools in one session

Nothing about a session limits it to a single tool call. A client can call one tool use its result to decide the next call and keep going for as long as the task needs.

The example below lists files first then reads every file it just discovered feeding the output of one call directly into the next.

```python
class MockMCPServer:
    def __init__(self):
        self._tools = {
            "list_files": "List files in a directory.",
            "read_file": "Read the contents of a file.",
        }
        self._fs = {
            "notes.txt": "Buy milk\nCall Sam",
            "todo.txt": "Finish report",
        }

    def initialize(self):
        return {"serverName": "files-server"}

    def list_tools(self):
        return [{"name": n, "description": d} for n, d in self._tools.items()]

    def call_tool(self, name, arguments):
        if name == "list_files":
            return list(self._fs.keys())
        if name == "read_file":
            return self._fs.get(arguments["path"], "")
        raise ValueError(f"Unknown tool: {name}")


class MCPClient:
    def __init__(self, transport):
        self.transport = transport

    def connect(self):
        return self.transport.initialize()

    def call_tool(self, name, arguments=None):
        return self.transport.call_tool(name, arguments or {})


if __name__ == "__main__":
    client = MCPClient(MockMCPServer())
    client.connect()

    # First call discovers what is available.
    files = client.call_tool("list_files")
    print(f"Files: {files}")

    # Second call uses the output of the first as its own input.
    for filename in files:
        contents = client.call_tool("read_file", {"path": filename})
        print(f"{filename}: {contents!r}")

# Output:
# Files: ['notes.txt', 'todo.txt']
# notes.txt: 'Buy milk\nCall Sam'
# todo.txt: 'Finish report'

```

### 6.2 Going further: connecting to multiple servers

A real application often needs more than one server at once: one for files one for a database one for an internal API. Each server still gets its own connection and its own tool list.

A small router on top of several individual clients can track which server owns which tool name so calling code just asks for a tool by name without knowing which server actually answers it.

![One client connects to three separate servers at once: a weather server a docs server and a math server](images/build-your-own-mcp-client/1786047969610-847604925.png)

*The router decides which server handles a call so the caller never has to.*

```python
class MockMCPServer:
    def __init__(self, name, tools):
        self.name = name
        self._tools = tools

    def initialize(self):
        return {"serverName": self.name}

    def list_tools(self):
        return [{"name": n} for n in self._tools]

    def call_tool(self, name, arguments):
        return self._tools[name](arguments)


class MCPClient:
    def __init__(self, transport):
        self.transport = transport

    def connect(self):
        return self.transport.initialize()

    def list_tools(self):
        return self.transport.list_tools()

    def call_tool(self, name, arguments=None):
        return self.transport.call_tool(name, arguments or {})


class MultiServerClient:
    """Holds one MCPClient per connected server, keyed by server name, and
    routes each tool call to whichever server actually exposes that tool."""

    def __init__(self):
        self._clients = {}
        self._tool_owner = {}

    def add_server(self, transport):
        client = MCPClient(transport)
        info = client.connect()
        name = info["serverName"]
        self._clients[name] = client
        for tool in client.list_tools():
            self._tool_owner[tool["name"]] = name
        return name

    def call_tool(self, tool_name, arguments=None):
        owner = self._tool_owner.get(tool_name)
        if owner is None:
            raise ValueError(f"No connected server exposes tool: {tool_name}")
        return self._clients[owner].call_tool(tool_name, arguments)


if __name__ == "__main__":
    weather_server = MockMCPServer("weather-server", {"get_weather": lambda a: f"Sunny in {a['city']}"})
    math_server = MockMCPServer("math-server", {"add": lambda a: a["a"] + a["b"]})

    multi = MultiServerClient()
    multi.add_server(weather_server)
    multi.add_server(math_server)

    print(multi.call_tool("get_weather", {"city": "Nairobi"}))
    print(multi.call_tool("add", {"a": 4, "b": 5}))

# Output:
# Sunny in Nairobi
# 9

```

---

## 7. Testing Your Code

The client class is easy to test without any real server at all since MockMCPServer already behaves like one. Swapping in a version that fails predictably makes every branch reachable on demand.

Four things are worth checking directly: that methods requiring a connection actually enforce that that list_tools reflects the server's real tools that a successful call returns the right value and that an unknown tool name fails clearly.

The suite below covers all four using plain assert statements with no test framework required to run it.

```python
class MockMCPServer:
    def __init__(self):
        self._tools = {"double": "Double a number."}

    def initialize(self):
        return {"serverName": "test-server"}

    def list_tools(self):
        return [{"name": n, "description": d} for n, d in self._tools.items()]

    def call_tool(self, name, arguments):
        if name != "double":
            raise ValueError(f"Unknown tool: {name}")
        return arguments["value"] * 2


class MCPClient:
    def __init__(self, transport):
        self.transport = transport
        self._connected = False

    def connect(self):
        self._connected = True
        return self.transport.initialize()

    def list_tools(self):
        if not self._connected:
            raise RuntimeError("not connected")
        return self.transport.list_tools()

    def call_tool(self, name, arguments):
        if not self._connected:
            raise RuntimeError("not connected")
        return self.transport.call_tool(name, arguments)


def test_list_tools_requires_connect():
    client = MCPClient(MockMCPServer())
    try:
        client.list_tools()
        assert False, "expected RuntimeError"
    except RuntimeError as exc:
        assert "not connected" in str(exc)


def test_list_tools_returns_server_tools():
    client = MCPClient(MockMCPServer())
    client.connect()
    tools = client.list_tools()
    assert [t["name"] for t in tools] == ["double"]


def test_call_tool_returns_correct_result():
    client = MCPClient(MockMCPServer())
    client.connect()
    result = client.call_tool("double", {"value": 21})
    assert result == 42


def test_call_tool_unknown_name_raises():
    client = MCPClient(MockMCPServer())
    client.connect()
    try:
        client.call_tool("triple", {"value": 1})
        assert False, "expected ValueError"
    except ValueError as exc:
        assert "Unknown tool" in str(exc)


if __name__ == "__main__":
    test_list_tools_requires_connect()
    test_list_tools_returns_server_tools()
    test_call_tool_returns_correct_result()
    test_call_tool_unknown_name_raises()
    print("All tests passed")

# Output:
# All tests passed

```

---

## 8. Libraries and Ecosystem

| Library or Tool | What it gives you | When to reach for it |
|---|---|---|
| mcp (official Python SDK) | Both the ClientSession class and the FastMCP server helpers from the same package | Building a real MCP client or server in Python |
| Claude Desktop MCP config | A ready-made host application that runs your server and manages its own client | Trying a server against a real assistant without writing any client code |
| LangChain MCP adapters | A bridge that turns any MCP server's tools into LangChain-compatible tools | Plugging MCP servers into an existing LangChain agent |
| FastMCP | A decorator-based way to build the server side quickly paired with any standard MCP client | Standing up a test server fast while building and testing a client |

---

## 9. Advantages and Limitations

| Aspect | Advantage | Limitation |
|---|---|---|
| Reuse | One client implementation works with any MCP-compatible server | Only helps if the server you need actually speaks MCP |
| Discovery | The client learns what a server offers at connection time not at build time | A model still has to be given a reason to pick the right tool from the list |
| Separation | The client never needs to know how a tool actually works internally | Adds a process and protocol hop compared to calling a function directly |
| Error handling | A failed call comes back as a clear result the client can check | The client still has to decide what to do about a failure MCP does not do that part |

---

## 10. Best Practices

- Always run the handshake and check the server's response before listing or calling anything instead of assuming the connection worked.
- Cache the tool list for a session instead of re-fetching it before every single call and refresh it only when the server signals its tools changed.
- Check a tool response for an error before handing it to the model since a silent failure passed along as data misleads whatever reads it next.
- Set a timeout on every tool call. A server that never responds should not be able to hang the whole application.
- Retry a failed connection a small fixed number of times then give up with a clear error instead of retrying forever.
- Keep one client instance per server connection instead of creating a new one for every single tool call.

---

## 11. Common Mistakes and How to Avoid Them

Most of these mistakes are invisible in a quick manual test and only show up once a client is calling a real server under real conditions.

| Mistake | Why it hurts | Fix |
|---|---|---|
| Calling a tool without checking connect() actually succeeded | Every call after a failed handshake fails in a way that looks unrelated to the real cause | Check the result of connect() and fail fast with a clear error if it did not succeed |
| Treating every tool response as a success | A tool error gets passed to the model as if it were real data and the model may act on it | Check the response for an error before using its content as shown in section 3.2 |
| Re-fetching the tool list before every single call | Adds an extra round trip to every tool call for no reason since the list rarely changes mid-session | Cache the tool list once per session and only refresh it when needed |

---

## 12. Real Company Usage

IDE assistants and coding tools are some of the most visible users of MCP clients today connecting to file system git and database servers to work with real current project state instead of a stale snapshot.

Internal platform teams use the same pattern to give an assistant access to ticketing systems internal wikis and deployment tools with one client implementation reused across every assistant the company builds not one custom integration per tool per app.

---

## 13. Hands-on Project: Build and Extend It

Build the MCPClient class from section 6 first and confirm its output matches what is shown above using MockMCPServer.

- Swap MockMCPServer for a real server built with FastMCP connected over stdio using the real mcp package.
- Add the retry logic from section 4.2 so a connection attempt against a server that has not started yet still succeeds.
- Add the multi-server router from section 6.2 and connect it to two real servers at once.
- Add a timeout around call_tool so a tool that never returns cannot hang the whole client.
- Add the structured logging from section 14 and trace one full tool call through the logs it produces.
- Wire a real language model in place of pick_tool_for_request so the model chooses the tool instead of a fixed keyword check.

![Starting from a working MCP client four extensions branch off it: adding a second server adding retry logic caching tool lists and adding a CLI interface](images/build-your-own-mcp-client/1786047971089-408171249.png)

*Each extension builds on the same base client shown in section 6 not a separate rewrite.*

---

## 14. Production Tips and Debugging

A client that logs nothing is nearly impossible to debug once it is running inside a real application instead of a test script on your own machine.

A request id generated once per tool call and attached to every log line about that call turns a vague bug report into something traceable in seconds.

Structured fields not full sentences meant for a human make those logs searchable later. A dictionary with fixed keys can be filtered and aggregated a free-form message cannot.

```python
import json


class ConnectionLostError(Exception):
    pass


class MockMCPServer:
    def __init__(self, fail_on_call=1):
        self._fail_on_call = fail_on_call
        self._calls = 0

    def initialize(self):
        return {"serverName": "prod-server"}

    def call_tool(self, name, arguments):
        self._calls += 1
        if self._calls == self._fail_on_call:
            raise ConnectionLostError("stream closed unexpectedly")
        return f"ok: {name}"


def log_event(event, **fields):
    print(json.dumps({"event": event, **fields}, sort_keys=True))


class ReconnectingClient:
    """Reconnects once and retries a tool call if the connection drops mid
    call, logging every attempt with a structured event."""

    def __init__(self, make_transport):
        self.make_transport = make_transport
        self.transport = make_transport()
        self.transport.initialize()

    def call_tool(self, name, arguments, request_id):
        log_event("mcp_call_start", request_id=request_id, tool=name)
        try:
            result = self.transport.call_tool(name, arguments)
        except ConnectionLostError:
            log_event("mcp_connection_lost", request_id=request_id, tool=name)
            self.transport = self.make_transport()
            self.transport.initialize()
            result = self.transport.call_tool(name, arguments)
        log_event("mcp_call_end", request_id=request_id, tool=name)
        return result


if __name__ == "__main__":
    server = MockMCPServer(fail_on_call=1)
    client = ReconnectingClient(lambda: server)
    result = client.call_tool("get_status", {}, request_id="req-1")
    print(f"Result: {result}")

# Output:
# {"event": "mcp_call_start", "request_id": "req-1", "tool": "get_status"}
# {"event": "mcp_connection_lost", "request_id": "req-1", "tool": "get_status"}
# {"event": "mcp_call_end", "request_id": "req-1", "tool": "get_status"}
# Result: ok: get_status

```

---

## 15. Performance at Scale

A client calling several independent tools one after another spends most of its time simply waiting on each one to finish even though none of those calls actually depend on each other.

Calling them concurrently lets the client wait on several tool calls at once instead of queued up one behind another that matters a lot once a session needs a dozen small lookups instead of just one.

```python
import time
from concurrent.futures import ThreadPoolExecutor


class MockMCPServer:
    def call_tool(self, name, arguments, latency=0.05):
        time.sleep(latency)  # simulates real network latency to the server
        return f"{name}({arguments}) done"


def call_sequential(server, calls):
    return [server.call_tool(name, args) for name, args in calls]


def call_concurrent(server, calls, max_workers=5):
    with ThreadPoolExecutor(max_workers=max_workers) as pool:
        futures = [pool.submit(server.call_tool, name, args) for name, args in calls]
        return [f.result() for f in futures]


if __name__ == "__main__":
    server = MockMCPServer()
    calls = [("get_price", {"symbol": s}) for s in ["AAPL", "MSFT", "GOOG", "AMZN", "META"]]

    start = time.perf_counter()
    call_sequential(server, calls)
    sequential_time = time.perf_counter() - start

    start = time.perf_counter()
    call_concurrent(server, calls)
    concurrent_time = time.perf_counter() - start

    print(f"Concurrent finished faster: {concurrent_time < sequential_time}")
    print(f"Sequential took at least 0.2s: {sequential_time >= 0.2}")
    print(f"Concurrent took less than 0.15s: {concurrent_time < 0.15}")

# Output:
# Concurrent finished faster: True
# Sequential took at least 0.2s: True
# Concurrent took less than 0.15s: True

```

![Five tool calls sent one at a time is slow because it waits for each reply before starting the next while the same five calls sent concurrently overlap their network waits and finish faster](images/build-your-own-mcp-client/1786047972595-583471435.png)

*Same work same server just not queued up one call behind another.*

---

## 16. Frequently Asked Questions

Q: Does the client need to know what a tool does internally?

A: No. It only needs the tool's name its description and its expected arguments. The server is the only side that knows how a tool actually works.

Q: What happens if two servers expose a tool with the same name?

A: MCP itself does not resolve that collision. An application connecting to both needs its own rule like the router in section 6.2 to decide which one wins.

Q: Is the tool list fixed for the whole session?

A: Usually but not always. Some servers can notify a connected client that their tools changed and a well-behaved client refreshes its cached list when that happens.

Q: Can a client call a tool it never listed?

A: Technically the request can be sent but the server will reject a name it does not recognize. Listing tools first is what lets the client and the model know what is actually valid to call.

Q: Why does the client check for an error field instead of relying on an exception?

A: A tool failing is a normal expected outcome not a bug in the client. Representing it as a regular field in the response rather than an exception makes it something the calling code always has to consciously handle.

---

## 17. Quick Reference: Client Settings at a Glance

These are reasonable starting defaults for a client talking to a typical MCP server not fixed rules that fit every situation.

| Setting or Step | Reasonable default | Notes |
|---|---|---|
| Connection attempts before giving up | 3 | More than this usually means the server is genuinely unreachable not just slow to start |
| Per-call timeout | 5 to 30 seconds | Shorter for a fast lookup tool longer for one that does real work like a search |
| Tool list caching | Once per session | Refresh only when the server signals its tools changed |
| Retry delay | 0.5 to 1 second growing on each attempt | Avoids hammering a server that is still starting up |
| Response check before use | Always | Check for an error field before treating a response as real data |

---

## 18. Self-Check: Test Your Understanding

1. What are the three things an MCP client needs to do in order before it can hand a tool's result back to a model?

2. Why does the client check a tool response for an error instead of trusting that every response is valid data?

3. What changes about the client's code when the transport switches from a local mock to a real stdio connection?

4. Why does caching the tool list for a session make sense and when would that cache need to be refreshed?

5. In the multi-server example from section 6.2 what decides which server actually handles a given tool call?

---

## 19. Summary

An MCP client's job is narrow and specific: connect to a server discover what it offers call a tool when needed and hand back a checked result. Everything else in a real application sits on top of that small core.

This project built that core with a class small enough to read in a few minutes backed by a mock server that behaves exactly like a real one for the purposes of connecting listing and calling.

The pattern barely changes as a real project grows. Real servers real transports multiple connections and retry logic are all layers added around the same connect list call loop shown throughout this page.

From here the natural next step is pointing this same client at a real MCP server built with FastMCP and watching the exact same list_tools and call_tool calls work against a real subprocess instead of an in-memory mock.

