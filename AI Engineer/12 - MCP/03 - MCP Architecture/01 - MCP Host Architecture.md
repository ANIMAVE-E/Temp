# MCP Host Architecture

*AI Engineer › MCP › MCP Architecture* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-host-architecture

Module 2 covered the client and the host and the server as ideas along with tools and resources and prompts and the messages that connect them. Module 3 looks inside these layers from a system design view. It starts with the host.

![A host containing a client manager and a tool router](../images/mcp-host-architecture/1785824628233-761263669.png)

*This diagram shows the internal structure of a host: a client manager and a tool router.*

---

## 1. Introduction

### 1.1 What is it?

The host is the application the user actually uses. Claude Desktop and Claude Code and an IDE such as VS Code and a custom agent service are all hosts. Host architecture is the inner design of that application. It covers how the host starts one MCP client per server and keeps them healthy. It covers how it merges their tools into one list for the model and routes each tool call to the right client. It also covers where it applies the user's permissions.

The rule to remember is one client per server. A host that talks to five servers holds five separate client connections. Each client speaks to exactly one server. The host sits above them and is the only part that sees the whole picture. That means the conversation and the model and the user and every server.

### 1.2 Why does it exist?

A host has to do several jobs at once. It talks to the model and the user and many servers. Each server is written by a different team and can fail on its own. Without a clear inner structure the code for these jobs gets mixed together. Then adding the tenth server breaks the first nine.

### 1.3 Why should you learn it?

Most people who build with MCP build a host. Any agent service or chat app or internal assistant that connects to servers is one. Getting its structure right decides whether the product stays reliable as servers are added.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An air traffic control tower tracks many aircraft. Each one is independent and each pilot talks only to the tower. The tower gives controllers one combined view and makes sure one aircraft's problem does not ground the others. A host does the same for MCP servers. Each server talks only to its own client and the host combines them into one view for the model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An AI assistant at a company connects to ten servers for GitHub and Jira and the CRM and the wiki and more. It must merge all their tools into one list and send every call to the right server. When the CRM server is down the rest must keep working. Without a deliberate structure the assistant breaks every time one server misbehaves.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A badly structured host turns into a single point of failure. The more servers it connects to the more likely it is that one of them is down at any moment. The host's design has to expect that.

---

## 3. Core Concepts

### 3.1 Key terminology

| Component | Role |
|---|---|
| Agent loop | Sends the conversation and tools to the model and runs the tool calls it asks for |
| Client manager | Starts one client per configured server and tracks its health and lifecycle |
| Tool registry | The combined list of tools from every healthy server with unique names |
| Tool router | Maps a tool name chosen by the model back to its client and original tool name |
| Policy and consent layer | Asks the user before risky tool calls and decides which servers may do what |
| Failure isolation | Keeps one failed server from affecting the others |

### 3.2 Fundamental principles

Inside a host there is an agent loop or a user interface. Under it a client manager owns the connections. A tool registry and router sit between them. A policy layer wraps everything that reaches the outside world.

![A host containing a UI or agent loop a client manager and a tool router with the client manager tracking client 1 and client 2](../images/mcp-host-architecture/1785801347424-728975563.png)

*Agent loop and client manager and tool router inside one host.*

### 3.3 Important components

- The client manager owns connections. It starts and stops and restarts clients.
- The tool registry and router turn many servers into one tool list and send calls back to the right place.
- The policy layer applies the user's consent and the company's rules to every call.
- Failure isolation keeps the whole system working when one server is down.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The host reads its configuration. Claude Desktop for example reads an mcpServers section in its config file.
> - The client manager starts one client per server. Each one connects and learns its server's capabilities.
> - Each client lists its server's tools. The registry gives each tool a unique public name and stores where it came from.
> - The agent loop sends the user's message and the combined tool list to the model.
> - When the model asks for a tool the router finds the owning client. The policy layer checks whether the call needs the user's approval.
> - The client sends tools/call and the result goes back into the conversation. The loop repeats until the model gives a final answer.

### 4.2 Internal processing

The model sees one flat list of tools. It does not know or care which server each tool comes from. The host keeps that mapping to itself.

![Client 1 tools and client 2 tools being aggregated by the host into one list presented to the AI model](../images/mcp-host-architecture/1785801348847-696163602.png)

*Tools from many servers merged into one list for the model.*

### 4.3 Data flow

A healthy server keeps working when another one fails. The host marks the failed server as down and removes its tools from the list. It may try to restart it in the background. The model only sees tools that can actually run.

![A host with client 1 healthy and connected to server 1 while client 2 has failed and its server 2 is down](../images/mcp-host-architecture/1785801350279-264786636.png)

*One server down and the other still working.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Hosts come in several forms. Desktop apps such as Claude Desktop launch local servers as subprocesses over stdio. IDEs such as VS Code and Cursor do the same and also connect to remote servers. Command line agents such as Claude Code and Gemini CLI work the same way in a terminal. Server side agent services connect mainly to remote servers over Streamable HTTP.

![Desktop app web application and CLI tool as host deployment models](../images/mcp-host-architecture/1785801351827-925613417.png)

*Desktop app and web app and CLI tool as host forms.*

### 5.2 Component interaction

- The next lesson covers server architecture. That is the inner design of the other side of each connection.
- Multi server architecture later in this module looks at hosts that manage many servers at scale.
- State management later in this module looks at how a host keeps state across its client connections.

### 5.3 Scalability considerations

A host scales by keeping each client independent. The client manager and router do not change when a server is added. Only the configuration does. Watch the size of the tool list as well. Models choose tools less accurately when they get very many to pick from. So large hosts let users turn servers or tools off.

### 5.4 Where it fits in production

Every AI product that connects to more than one MCP server needs this structure. It also needs it for security. The host is the only place that sees the full conversation. It decides what each server is allowed to see and do.

---

## 6. Examples

### 6.1 Beginner example

The smallest host has one server and one client. It lists the tools and converts them into the function format a model API expects. Then it runs the call the model chose. The model choice here is hard coded so the example runs without an API key.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import MCPServer

weather = MCPServer("weather")


@weather.tool()
def get_weather(city: str) -> str:
    """Return today's weather for a city."""
    return f"{city}: 33 C and sunny"


def to_model_tool(tool):
    return {"type": "function", "name": tool.name,
            "description": tool.description, "parameters": tool.input_schema}


async def main():
    async with Client(weather) as client:
        tools = [to_model_tool(t) for t in (await client.list_tools()).tools]
        print("tools sent to the model:", tools)

        model_choice = {"name": "get_weather", "arguments": {"city": "Hyderabad"}}
        result = await client.call_tool(model_choice["name"], model_choice["arguments"])
        print("tool output for the model:", result.content[0].text)


asyncio.run(main())
```

```text
tools sent to the model: [{'type': 'function', 'name': 'get_weather', 'description': "Return today's weather for a city.", 'parameters': {'type': 'object', 'properties': {'city': {'title': 'City', 'type': 'string'}}, 'required': ['city'], 'title': 'get_weatherArguments'}}]
tool output for the model: Hyderabad: 33 C and sunny
```

### 6.2 Intermediate example

Two servers with a tool of the same name. Both GitHub and Jira servers offer search. The host gives each tool a public name made of the server name and the tool name. The router maps it back. AsyncExitStack keeps both clients open and closes them in the right order.

```python
import asyncio
from contextlib import AsyncExitStack

from mcp import Client
from mcp.server.mcpserver import MCPServer

github = MCPServer("github")
jira = MCPServer("jira")


@github.tool()
def search(query: str) -> str:
    """Search code in the repository."""
    return f"3 files mention {query}"


@jira.tool()
def search(query: str) -> str:
    """Search tickets."""
    return f"2 open tickets mention {query}"


async def main():
    servers = {"github": github, "jira": jira}
    async with AsyncExitStack() as stack:
        clients = {name: await stack.enter_async_context(Client(server))
                   for name, server in servers.items()}
        routes = {}
        for name, client in clients.items():
            for tool in (await client.list_tools()).tools:
                routes[f"{name}__{tool.name}"] = (name, tool.name)

        print("names the model sees:", sorted(routes))
        for public_name in ("github__search", "jira__search"):
            server_name, tool_name = routes[public_name]
            result = await clients[server_name].call_tool(tool_name, {"query": "UPI refund"})
            print(f"{public_name} -> {result.content[0].text}")


asyncio.run(main())
```

```text
names the model sees: ['github__search', 'jira__search']
github__search -> 3 files mention UPI refund
jira__search -> 2 open tickets mention UPI refund
```

Real hosts use the same idea. Claude Code for example names MCP tools with the pattern mcp__server__tool so two servers can offer a tool with the same name.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A coding assistant at a company connects to a dozen internal servers. It merges their tools into one list with a prefix per server. It asks the developer before any tool that writes to a repository or a ticket. When the CRM server is down its tools vanish from the list and a status page shows the outage. The assistant keeps working with the other eleven.

---

## 7. Code Implementation

### 7.1 Complete implementation

A complete small host. It has a client manager that records the health of each server and a registry with prefixed names and a router. Failure isolation lets a server that fails to start be marked down without stopping the others.

```python
import asyncio
import sys
from contextlib import AsyncExitStack

from mcp import Client, StdioServerParameters
from mcp.server.mcpserver import MCPServer

weather = MCPServer("weather")
calendar = MCPServer("calendar")


@weather.tool()
def get_weather(city: str) -> str:
    """Return today's weather for a city."""
    return f"{city}: 33 C and sunny"


@calendar.tool()
def next_meeting() -> str:
    """Return the user's next meeting."""
    return "Sprint review at 4 PM"


def root_cause(exc):
    while isinstance(exc, BaseExceptionGroup):
        exc = exc.exceptions[0]
    return exc


broken = StdioServerParameters(command=sys.executable, args=["-c", "import sys; sys.exit(1)"])


class Host:
    def __init__(self, servers):
        self.servers = servers
        self.clients = {}
        self.health = {}
        self.routes = {}
        self._stack = AsyncExitStack()

    async def start(self, timeout=5):
        for name, server in self.servers.items():
            try:
                client = Client(server, read_timeout_seconds=timeout)
                self.clients[name] = await asyncio.wait_for(
                    self._stack.enter_async_context(client), timeout)
                self.health[name] = "up"
            except Exception as exc:
                cause = root_cause(exc)
                self.health[name] = f"down: {type(cause).__name__} {cause}"
        await self.refresh_tools()

    async def refresh_tools(self):
        self.routes = {}
        for name, client in self.clients.items():
            for tool in (await client.list_tools()).tools:
                self.routes[f"{name}__{tool.name}"] = (name, tool)

    def tools_for_model(self):
        return [{"name": public, "description": tool.description, "parameters": tool.input_schema}
                for public, (_, tool) in self.routes.items()]

    async def call(self, public_name, arguments):
        if public_name not in self.routes:
            return f"Unknown tool {public_name}"
        server_name, tool = self.routes[public_name]
        result = await self.clients[server_name].call_tool(tool.name, arguments)
        text = result.content[0].text if result.content else ""
        return f"Tool failed: {text}" if result.is_error else text

    async def stop(self):
        await self._stack.aclose()


async def main():
    host = Host({"weather": weather, "calendar": calendar, "crm": broken})
    await host.start()
    print("health:", host.health)
    print("model tools:", [t["name"] for t in host.tools_for_model()])
    print(await host.call("weather__get_weather", {"city": "Lucknow"}))
    print(await host.call("calendar__next_meeting", {}))
    print(await host.call("crm__find_customer", {"phone": "98xxxxxx10"}))
    await host.stop()


asyncio.run(main())
```

```text
health: {'weather': 'up', 'calendar': 'up', 'crm': 'down: MCPError Connection closed'}
model tools: ['weather__get_weather', 'calendar__next_meeting']
Lucknow: 33 C and sunny
Sprint review at 4 PM
Unknown tool crm__find_customer
```

### 7.2 Code explanation

- start() opens each client inside a try block with a timeout. The crm server exits at once so it is marked down and the host carries on.
- root_cause() unwraps the ExceptionGroup that the SDK's task group raises so the health table shows the real error.
- refresh_tools() builds the registry only from healthy clients. The model never sees tools that cannot run.
- call() routes a public name to its client and turns isError results into a clear message for the model.
- AsyncExitStack closes every client in reverse order when the host stops.

### 7.3 Best coding practices

- Keep one client per server and never share a client between servers.
- Isolate failures at the client level with timeouts and try blocks around each server.
- Give tools unique public names and keep the mapping in one router.
- Put consent checks in the host. A server cannot be trusted to ask the user itself.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs. They give you the client and transports that a host is built on.
- LangChain MCP adapters. Their MultiServerMCPClient connects to several servers and returns their tools as LangChain tools. Module 16 MCP Frameworks and SDKs covers it with LangGraph.
- The OpenAI Agents SDK. An agent can take a list of MCP servers and the SDK merges their tools for the model.

### 8.2 Frameworks

Agent frameworks act as a ready made host layer. They handle tool merging and the agent loop. You still decide how failures and consent are handled.

### 8.3 Tools

MCP Inspector tests one server at a time. Use it to check each server before adding it to a host. Then test the host itself with in memory servers as in the examples above.

### 8.4 When to use each

Build your own host layer when you need control over routing and consent and failure handling. Use a framework when its defaults fit your product.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- New servers can be added by configuration alone.
- Failure isolation keeps the product working during a server outage.
- One central place for consent and policy keeps the system secure.

### 9.2 Drawbacks

- A host with routing and health tracking and consent takes real engineering effort.
- Merging many servers can cause tool name clashes and very long tool lists.
- Every extra server is another process or connection to watch.

### 9.3 Trade-offs

A structured host costs more to build than a script with one client. It pays back once there are several servers and real users depending on them.

### 9.4 Common mistakes

- Letting one failed server crash the whole host at startup.
- Merging tools without unique names so one server's search hides another's.
- Sending every tool from every server to the model on every turn even when most are irrelevant.
- Trusting servers to ask for user consent instead of doing it in the host.

---

## 10. Best Practices

### 10.1 Industry standards

Use one client per server. Isolate failures per client. Route tool calls through one registry and keep user consent in the host.

### 10.2 Optimization techniques

Cache the merged tool list and rebuild it only when a server sends a list_changed notification or reconnects. Rebuilding it on every turn wastes requests.

### 10.3 Performance recommendations

Start servers in parallel where your SDK allows it so startup takes as long as the slowest server and not the sum of all of them. With anyio based clients like the Python SDK each client must be entered and exited in the same task. So run each one in its own long lived task if you parallelise.

---

## 11. Real Company Usage

### 11.1 Anthropic

Claude Desktop reads its MCP servers from claude_desktop_config.json and starts each local server as its own process. Claude Code adds servers with the claude mcp add command and names their tools mcp__server__tool.

### 11.2 OpenAI

The OpenAI Agents SDK lets an agent use several MCP servers at once. It lists tools from each server and passes calls to the right one.

### 11.3 Microsoft

VS Code reads MCP servers from an mcp.json file. Each server can be started and stopped on its own. The chat view has a tool picker so users can turn tools off.

### 11.4 Google

Gemini CLI reads mcpServers from its settings.json and connects to each one. Its /mcp command shows the status of every server and the tools it offers.

### 11.5 LangChain

The langchain-mcp-adapters package has a MultiServerMCPClient. It is a small host layer that connects to several servers and turns their tools into LangChain tools for an agent.

### 11.6 Cursor

Cursor reads MCP servers from an mcp.json file in the project or the user's home folder and shows each server with its tools in its settings.

### 11.7 Production architecture

A typical production host has a client manager with health checks and restarts. It has a tool registry with unique names and a router. It has a policy layer for consent and logging.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a host that manages three servers. It merges their tools and isolates a failure in one of them.

### 12.2 Step-by-step implementation

1. Build three small MCP servers with different tools. Give two of them a tool with the same name.
2. Write a Host class with a client manager and a registry that adds the server name as a prefix.
3. Point one server at a command that fails and confirm the host still starts and marks it down.
4. Print the tool list for the model and confirm only healthy servers appear.
5. Route a call for each tool and print the results.
6. Add a consent step that asks for approval before any tool whose name starts with delete or create.

### 12.3 Production-ready approach

For production add restarts with backoff for failed servers. Rebuild the registry on list_changed and on reconnect. Log every routed call with the server name. Show server health in the user interface.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a host that starts servers in a loop without a try block. One bad server config then stops the whole application from starting. Another is a router keyed by tool name alone so one server's tool silently replaces another's.

### 13.2 Debugging techniques

When a host misbehaves first test each server alone in MCP Inspector. If they all work the problem is in the host's registry or router or agent loop. Print the registry and the routing decision for the failing call.

### 13.3 Monitoring

Track health and latency and error rate per server. A host level dashboard should show which server is slow or down.

### 13.4 Logging

Log every routed call with the public tool name and the server and the duration and the outcome. Log every registry rebuild with the tool count per server.

### 13.5 Security

The host is the security boundary. It should ask the user before risky tool calls. It should show what a server sends back. It should never pass one server's data to another server without a reason. A server should not see the full conversation. It gets only the arguments of the calls made to it.

### 13.6 Cost optimization

Send the model only the tools that fit the task. Fewer tool definitions mean fewer input tokens on every turn and usually better tool choices.

---

## 14. Summary

### 14.1 Key takeaways

- The host is the user facing application. It runs one MCP client per server.
- Inside it a client manager and a tool registry and router and a policy layer work together.
- Failure isolation keeps one bad server from breaking the rest.

### 14.2 Important points to remember

- Give tools unique public names and route calls through one registry.
- The host owns user consent and decides what each server can see.
- The next lesson covers server architecture.

### 14.3 Quick revision

A host runs one client per server and merges their tools into one list for the model. It routes calls back to the right client and isolates failures and applies the user's consent. The next lesson covers server architecture and the inner design of the other side of each connection.

