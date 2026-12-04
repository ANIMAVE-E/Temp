# MCP Host

*AI Engineer › MCP › MCP Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/host

The previous lesson covered the client the layer maintaining one dedicated connection to one server. This lesson covers the host the AI application layer that owns and coordinates one or more clients.

![A host owning and coordinating two separate clients](../images/host/1785824508327-209544324.png)

*This diagram shows the host owning and coordinating one or more clients.*

---

## 1. Introduction

### 1.1 What is it?

The host is the AI application itself the layer that manages the user experience owns one or more clients and coordinates between the AI model and those clients.

### 1.2 Why does it exist?

The host exists because something must sit above the individual client connections. It decides when to create them and which one to use for a given request and how to present results to the user. It is also the only part that talks to both the user and the model so it is the right place for permission checks.

### 1.3 Why should you learn it?

If you are building an AI application that uses MCP you are building a host making this the layer most directly relevant to your own application code.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An orchestra conductor does not play every instrument directly but coordinates each musician to produce one coherent performance. The host plays a similar role not handling protocol details itself but coordinating multiple clients to produce one coherent AI application experience.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI application connecting to five different tools needs something to decide which client handles which request and how to merge results back into one coherent response for the user. The host is exactly that coordinating layer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a clear host layer the routing and consent and error handling end up scattered across the codebase. Worse still nothing stops one server from seeing data that belongs to another. Putting these decisions in one host keeps the app safe and easy to change.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Host | The AI application that owns one or more clients and coordinates them |
| User experience | What the end user of the AI application actually sees and interacts with |
| Coordination | Deciding which client handles which request and merging results |
| Routing table | A map from the tool name the model sees to the server and original tool name |
| Consent | The user agreeing before a tool runs or data is shared with a server |
| Server isolation | Each server sees only its own requests and never the whole conversation or other servers |

### 3.2 Fundamental principles

A host owns multiple clients each connecting to its own separate server.

![A host owning two clients each connecting to its own server](../images/host/1785800476064-777371860.png)

*This ownership relationship is exactly what defines the host sitting above the client layer covered in the previous lesson.*

### 3.3 Important components

- Client management. The host creates one client per server and closes them on shutdown.
- Model integration. The host runs the model loop and turns MCP tools into the model's tool format.
- Security and consent. The host asks the user before risky tool calls and before sharing data. It also handles authorisation decisions.
- Context aggregation. The host merges tools and resources and prompts from all servers but keeps each server isolated from the others.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The host starts and creates a client for each configured server.
> - It collects tools and resources and prompts from all clients and keeps a routing table.
> - It sends the user message and the combined tool list to the model.
> - When the model asks for a tool the host checks whether the user must approve it and then routes the call to the client that owns the tool.
> - It adds the result to the conversation and calls the model again until the model gives a final answer for the user.

### 4.2 Internal processing

Inside the host three things happen. It manages the user interface and the user's permissions. It owns and creates the clients. It runs the model and decides what context goes where. Servers only ever see what the host sends them through their own client.

![A host managing the user experience owning and creating clients and coordinating the AI model and tool results](../images/host/1785800477539-925995992.png)

*These three responsibilities are exactly what separates the host from the client that only manages one single connection.*

### 4.3 Data flow

When the AI model decides which tool to call the host routes that decision to the correct client for the server that owns that tool.

![An AI model deciding which tool to call the host routing that decision to the correct client for that server](../images/host/1785800479053-705211117.png)

*This routing responsibility is exactly what makes the host essential once an application connects to more than one server.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Real host applications include tools like Claude Desktop VS Code and custom-built agent applications.

![Claude Desktop VS Code and custom agent applications as examples of host applications](../images/host/1785800480596-396389036.png)

*These are exactly the kinds of applications that act as an MCP host each managing its own set of clients behind a single user experience.*

### 5.2 Component interaction

- The next lesson covers the server which exposes tools and resources and prompts to a connected client.
- Module 3 covers MCP host architecture and multi server architecture in more depth.
- Module 11 Building MCP Clients builds on the host level coordination covered here.

### 5.3 Scalability considerations

The host grows with the number of servers in two ways. It needs one client (and for stdio one child process) per server. It also sends more tool schemas to the model. A host with many servers should load tools lazily or let the user pick which servers are active.

### 5.4 Where it fits in production

Each running AI application is one host even if it manages many client connections. A desktop app is a host on the user's laptop. A web agent backend is a host on the server and may run one host per user session.

---

## 6. Examples

### 6.1 Beginner example

The simplest host has one client and one model loop. The model here is a fake function so the example runs without an API key. The loop is the real pattern. Send tools to the model and run any tool call through the client. Then add the result to the messages and ask the model again until it answers in text.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

weather = MCPServer("weather")


@weather.tool()
def get_weather(city: str) -> str:
    """Get current weather for a city"""
    return {"Chennai": "33 C and humid"}.get(city, "no data")


def fake_model(messages, tools):
    last = messages[-1]
    if last["role"] == "user":
        return {"tool_call": {"name": "get_weather", "arguments": {"city": "Chennai"}}}
    return {"text": f"It is {last['content']} in Chennai right now."}


async def main():
    async with Client(weather) as client:
        tools = (await client.list_tools()).tools
        messages = [{"role": "user", "content": "How is the weather in Chennai?"}]
        while True:
            reply = fake_model(messages, tools)
            if "tool_call" in reply:
                call = reply["tool_call"]
                print("Model asked for:", call["name"], call["arguments"])
                result = await client.call_tool(call["name"], call["arguments"])
                messages.append({"role": "tool", "content": result.content[0].text})
            else:
                print("Answer shown to user:", reply["text"])
                break


asyncio.run(main())
```

Output:

```text
Model asked for: get_weather {'city': 'Chennai'}
Answer shown to user: It is 33 C and humid in Chennai right now.
```

### 6.2 Intermediate example

A real host must survive a server that will not start. This host tries two stdio servers. One is the clock server from the client lesson and the other points at a file that does not exist. The host skips the broken one and keeps working with the rest. (Python also prints the child process error to stderr which is hidden here.)

```python
import asyncio
import sys
from contextlib import AsyncExitStack

from mcp import Client, StdioServerParameters

SERVERS = {
    "clock": StdioServerParameters(command=sys.executable, args=["clock_server.py"]),
    "broken": StdioServerParameters(command=sys.executable, args=["no_such_server.py"]),
}


def root_cause(error):
    while isinstance(error, BaseExceptionGroup):
        error = error.exceptions[0]
    return error


async def connect_all(stack):
    clients = {}
    for name, params in SERVERS.items():
        try:
            clients[name] = await stack.enter_async_context(Client(params, read_timeout_seconds=10))
            print(f"{name}: connected")
        except Exception as error:
            print(f"{name}: skipped ({root_cause(error)})")
    return clients


async def main():
    async with AsyncExitStack() as stack:
        clients = await connect_all(stack)
        for name, client in clients.items():
            tools = (await client.list_tools()).tools
            print(f"{name} tools:", [t.name for t in tools])


asyncio.run(main())
```

Output:

```text
clock: connected
broken: skipped (Connection closed)
clock tools: ['get_current_time']
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A coding assistant acts as the host. It owns separate clients for a file system server and a git server and a search server. It shows their combined tools to the model as one list. Reading a file runs at once but deleting a file or pushing a commit waits for the user to click Allow.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable host with two servers. It shows the three main host jobs. It owns the clients and routes tool calls with a clash safe name and asks the user before an action that changes data. It uses in memory servers so it runs anywhere with the MCP Python SDK 2.x.

```python
import asyncio
from contextlib import AsyncExitStack

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.types import ToolAnnotations

files = MCPServer("files")
DISK = {"notes.txt": "Standup at 10 AM", "old.log": "debug lines"}


@files.tool(annotations=ToolAnnotations(read_only_hint=True))
def read_file(path: str) -> str:
    """Read a file from the project folder"""
    return DISK.get(path, "file not found")


@files.tool(annotations=ToolAnnotations(destructive_hint=True))
def delete_file(path: str) -> str:
    """Delete a file from the project folder"""
    DISK.pop(path, None)
    return f"deleted {path}"


git = MCPServer("git")


@git.tool(annotations=ToolAnnotations(read_only_hint=True))
def read_file(path: str, ref: str = "HEAD") -> str:
    """Read a file as it was at a git ref"""
    return f"{path} at {ref}: Standup at 9:30 AM"


class Host:
    def __init__(self, ask_user):
        self.ask_user = ask_user
        self.stack = AsyncExitStack()
        self.clients = {}
        self.routes = {}

    async def connect(self, name, server):
        client = await self.stack.enter_async_context(Client(server))
        self.clients[name] = client
        for tool in (await client.list_tools()).tools:
            self.routes[f"{name}__{tool.name}"] = (name, tool)

    def tools_for_model(self):
        return [
            {"name": key, "description": tool.description, "input_schema": tool.input_schema}
            for key, (_, tool) in self.routes.items()
        ]

    async def call(self, qualified_name, arguments):
        server_name, tool = self.routes[qualified_name]
        read_only = tool.annotations and tool.annotations.read_only_hint
        if not read_only and not self.ask_user(qualified_name, arguments):
            return "denied by the user"
        result = await self.clients[server_name].call_tool(tool.name, arguments)
        return result.content[0].text

    async def close(self):
        await self.stack.aclose()


def ask_user(name, args):
    print(f"Ask user: allow {name} {args}? -> no")
    return False


async def main():
    host = Host(ask_user=ask_user)
    await host.connect("files", files)
    await host.connect("git", git)
    print("Tools shown to the model:", [t["name"] for t in host.tools_for_model()])

    model_calls = [
        ("files__read_file", {"path": "notes.txt"}),
        ("git__read_file", {"path": "notes.txt"}),
    ]
    results = await asyncio.gather(*(host.call(name, args) for name, args in model_calls))
    for (name, _), text in zip(model_calls, results):
        print(f"{name} -> {text}")

    print("files__delete_file ->", await host.call("files__delete_file", {"path": "notes.txt"}))
    await host.close()


asyncio.run(main())
```

Output:

```text
Tools shown to the model: ['files__read_file', 'files__delete_file', 'git__read_file']
files__read_file -> Standup at 10 AM
git__read_file -> notes.txt at HEAD: Standup at 9:30 AM
Ask user: allow files__delete_file {'path': 'notes.txt'}? -> no
files__delete_file -> denied by the user
```

### 7.2 Code explanation

- Two in memory servers stand in for real ones. Both expose a tool called read_file so the host must avoid a name clash.
- connect opens one Client per server and keeps it open in an AsyncExitStack. It records every tool under a name such as files__read_file in the routes table.
- tools_for_model builds the list the model will see. Each entry keeps the server's input schema.
- call looks up the route and checks the read only hint. If the tool may change something it asks the user first. Then it calls the original tool name on the right client.
- asyncio.gather runs the two read calls at the same time because they go to different clients.
- close shuts every client and server down in one place.

### 7.3 Best coding practices

- Keep host coordination logic centralized rather than scattering routing decisions across the codebase.
- Track which tools belong to which client so routing decisions stay reliable as more servers are added.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs which give you the Client class a host uses for each server.
- langchain-mcp-adapters and the OpenAI Agents SDK which give agent frameworks host style coordination across many servers.

### 8.2 Frameworks

LangGraph agents can load tools from several MCP servers at once through the MultiServerMCPClient class in the langchain-mcp-adapters package. The OpenAI Agents SDK takes a list of MCP servers per agent. Both do the routing part of the host job for you. Module 16 covers them.

### 8.3 Tools

MCP Inspector is a simple host for testing one server at a time. It shows every tool and resource and prompt and lets you call them by hand.

### 8.4 When to use each

Build a custom host when you need full control over coordination logic and use a framework when standard agent behavior is sufficient.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Centralizes coordination logic in one clear layer.
- Lets an application scale to many connected servers without scattering routing logic.

### 9.2 Drawbacks

- A poorly designed host can become a bottleneck if coordination logic grows too complex.
- The host is responsible for handling partial failures gracefully when one of several clients fails.

### 9.3 Trade-offs

Centralizing coordination in the host trades some added responsibility in that one layer for much simpler client and server implementations.

### 9.4 Common mistakes

- Letting client-specific logic leak into the host breaking the separation between coordination and connection handling.
- Failing to handle a partial failure gracefully when only one of several connected clients goes down.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps the host focused purely on coordination delegating protocol details entirely to the client layer.

### 10.2 Optimization techniques

Cache the combined tool list and refresh it only when a server sends notifications/tools/list_changed. Fetching every list on every model turn wastes time.

### 10.3 Performance recommendations

Route independent tool calls to different clients concurrently rather than sequentially when the AI model requests several at once.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Desktop and Claude Code are MCP hosts. They start the servers listed in their configuration and show the combined tools to Claude. They ask the user for permission before running tools.

### 11.2 OpenAI

ChatGPT can connect to remote MCP servers as connectors. Developers building their own host can use the OpenAI Agents SDK which keeps a list of MCP servers per agent and routes tool calls for them.

### 11.3 Microsoft

VS Code is a host. It reads servers from mcp.json and lets the user enable or disable each tool in Copilot Chat agent mode and asks for confirmation before running tools.

### 11.4 Google

Gemini CLI is a host. It reads the mcpServers section of its settings file and can include or exclude tools per server.

### 11.5 Cursor

Cursor is a host for MCP servers configured in an mcp.json file and shows their tools to its agent.

### 11.6 Custom agent apps

Many teams build their own host: a support bot or an internal assistant written with an MCP SDK or a framework such as LangGraph. The responsibilities in this lesson apply to them in the same way.

### 11.7 Production architecture

A production host typically maintains a registry of connected clients and routes each AI model tool call to the correct one automatically.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a simple host that manages two clients and routes tool calls to the correct one.

### 12.2 Step-by-step implementation

1. Build two simple MCP servers each exposing a different tool.
2. Write a host that creates one client for each server.
3. Have the host combine both clients' tool lists into one unified list.
4. Route a tool call from the combined list to the correct underlying client.

### 12.3 Production-ready approach

A production-ready approach handles one client failing without crashing the entire host or affecting other connected clients.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is routing a tool call to the wrong client when two servers expose a tool with the same name (read_file is a classic). Keep a routing table from the name the model sees to the server and the original tool name. Prefixing with the server name is the usual fix.

### 13.2 Debugging techniques

When a tool call produces unexpected results verify the host routed it to the correct client and server.

### 13.3 Monitoring

Track host-level metrics like total connected clients and overall request volume separate from per-client connection health.

### 13.4 Logging

Log every routing decision the host makes making it easy to trace which client actually handled a given request.

### 13.5 Security

The MCP specification puts consent on the host. The user must agree before data is shared with a server and before a tool runs. Tool annotations such as readOnlyHint and destructiveHint help the host decide when to ask. But they are hints from the server and must not be trusted from an unknown server. The host also decides what each server sees. A server gets only what the host sends through its own client (such as the arguments of its tool calls) and never the full chat or the data of other servers.

### 13.6 Cost optimization

Every tool the host shows to the model costs input tokens on every turn. A host with ten servers can easily send a hundred tool schemas. Good hosts let the user turn servers or tools off and send only what the current task needs.

---

## 14. Summary

### 14.1 Key takeaways

- The host is the AI application itself. It creates and owns one client per server.
- It runs the model loop: it shows the combined tools to the model and routes each tool call to the right client.
- It enforces security: user consent for risky actions and keeping servers isolated from each other and from the full conversation.
- Real hosts include Claude Desktop and Claude Code and VS Code and Cursor and custom agent applications.

### 14.2 Important points to remember

- The host coordinates and decides. Protocol details stay in the client layer.
- Tool names can clash across servers so the host must keep a routing table (often with a server prefix).
- A well designed host keeps working when one server fails.
- The next lesson covers the server which exposes tools and resources and prompts to a connected client.

### 14.3 Quick revision

The host is the AI application itself. It owns one client per server and runs the model loop and routes tool calls and asks the user before risky actions. It also keeps servers isolated. The next lesson covers the server which exposes tools and resources and prompts back to a connected client.

