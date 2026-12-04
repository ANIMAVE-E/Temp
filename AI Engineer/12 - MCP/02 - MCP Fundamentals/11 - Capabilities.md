# MCP Capabilities

*AI Engineer › MCP › MCP Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/capabilities

The previous lesson covered responses. This lesson covers capabilities. Capabilities tell each side of an MCP connection which optional features the other side supports.

![A client and a server negotiating capabilities during initialization](../images/capabilities/1785824540322-18997439.png)

*This diagram shows capability negotiation between a client and a server.*

---

## 1. Introduction

### 1.1 What is it?

Capabilities are small JSON objects in which a client or server lists the optional features it supports. A server lists things like tools and resources and prompts and logging. A client lists things like roots and sampling and elicitation. If a capability is missing the other side must not use that feature.

In the classic protocol capabilities are exchanged once in the initialize request and its response. In the 2026-07-28 revision there is no initialize step. The client sends its capabilities in the _meta of every request. A client can learn the server's capabilities from a server/discover request. The idea is the same in both versions. Only the place where the capabilities travel has changed.

### 1.2 Why does it exist?

MCP keeps growing. Not every client or server implements every feature. Capabilities let each side say what it supports so the other side can avoid requests that are bound to fail. They also let new features be added without breaking older software. An older peer simply does not declare the new capability.

### 1.3 Why should you learn it?

Capabilities explain why a feature works with one server and not another. They also guide your own design. A server must declare what it offers. A host must adapt its interface to what each server declares. Getting this right avoids confusing failures for users.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Before a call over an old modem both ends agreed on speeds and features before sending real data. MCP capabilities work the same way. Each side states what it can do so the conversation uses only features both sides understand.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A host connects to many servers built by different teams. One offers only tools. Another offers resources and prompts too. If the host assumed every server had resources its resource picker would fail on the first server. Capabilities let the host show each feature only where it exists.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> As MCP evolves capabilities are what let older and newer clients and servers keep working together. A feature is used only when both sides have said they support it.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Capability | An optional feature a client or server declares. It is a key in the capabilities object |
| Server capabilities | tools and resources and prompts and logging and completions and experimental |
| Client capabilities | roots and sampling and elicitation and experimental |
| Sub flags | Details inside a capability. listChanged means the side will send list_changed notifications. subscribe means resources can be watched |
| Negotiation | The exchange of capabilities. In the classic protocol it happens once in initialize |
| Feature detection | Checking a capability before using the feature |

### 3.2 Fundamental principles

Each side declares only what it supports. A missing key means not supported. An empty object such as sampling with no fields means supported with no extra options. After the exchange both sides know the set of features they can safely use.

![A client sending its capabilities and a server sending its capabilities resulting in both sides knowing what the other supports](../images/capabilities/1785801159943-855682120.png)

*Both sides declare their capabilities.*

### 3.3 Important components

- Server side: tools and resources and prompts. These match the three primitives from earlier lessons.
- Server side: logging for log messages and completions for argument autocomplete.
- Client side: roots to share folders and sampling to let a server use the host's model and elicitation to let a server ask the user a question.
- Both sides: experimental for features that are not yet in the specification.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client sends initialize with its protocol version and its capabilities.
> - The server replies with the version it will use and its own capabilities.
> - The client sends notifications/initialized and normal traffic begins.
> - Before using an optional feature each side checks the other side's capabilities.
> - If a feature is missing the host hides it or uses a fallback instead of sending a request that will fail.

### 4.2 Internal processing

Here is a real capability exchange from the classic handshake. The client declares that it supports roots and sampling and elicitation. The server declares tools and resources and prompts.

```json
// client -> server: initialize request params
{"protocolVersion": "2025-11-25",
 "capabilities": {"roots": {"listChanged": true}, "sampling": {}, "elicitation": {}},
 "clientInfo": {"name": "my-host", "version": "1.0"}}

// server -> client: initialize result
{"protocolVersion": "2025-11-25",
 "capabilities": {"prompts": {"listChanged": false},
                  "resources": {"listChanged": false, "subscribe": false},
                  "tools": {"listChanged": false}},
 "serverInfo": {"name": "weather", "version": ""}}
```

![Capabilities covering whether tools resources prompts and notifications are supported](../images/capabilities/1785801161449-9459078.png)

*The main capability groups match the MCP primitives.*

### 4.3 Data flow

If a client asks for something the server never declared the server can reject it. A clean client does not send the request at all. It checks the capability first and shows the user that the feature is not available on this server.

![A client requesting a resource but the server never declared resource support resulting in the request failing gracefully](../images/capabilities/1785801162925-618491683.png)

*Check the capability before using the feature.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In the classic protocol capabilities are exchanged during initialize before any discovery or invocation. In the 2026-07-28 revision the client attaches its capabilities to every request and the server must not assume anything from earlier requests.

![A connect step followed by initialize which exchanges capabilities then discover then invoke](../images/capabilities/1785801164377-544840943.png)

*Capabilities come first and then discovery and invocation.*

### 5.2 Component interaction

- The next lesson covers the session lifecycle. That is how a connection starts and runs and ends around this exchange.
- Module 3 MCP Architecture covers capability negotiation again from a system design view.
- Module 4 covers protocol versioning. Each protocol version can add capabilities.

### 5.3 Scalability considerations

Capabilities let MCP grow without breaking old peers. A new feature gets a new capability. Old software does not declare it so nobody uses that feature with it.

### 5.4 Where it fits in production

Every production host checks capabilities. It decides from them which menus to show and which notifications to listen for and whether a server can use sampling or elicitation through it.

---

## 6. Examples

### 6.1 Beginner example

Read a server's capabilities from a client. This server is built with the low level Server class and handles only tools/list and tools/call. The SDK declares capabilities only for the handlers you registered.

```python
import asyncio

import mcp_types as types
from mcp import Client
from mcp.server.lowlevel import Server


async def list_tools(ctx, params):
    return types.ListToolsResult(tools=[
        types.Tool(name="ping_host", description="Ping a host",
                   input_schema={"type": "object", "properties": {"host": {"type": "string"}}}),
    ])


async def call_tool(ctx, params):
    host = params.arguments["host"]
    return types.CallToolResult(content=[types.TextContent(type="text", text=f"{host} is up")])


tools_only = Server("net-tools", on_list_tools=list_tools, on_call_tool=call_tool)


async def main():
    async with Client(tools_only) as client:
        caps = client.server_capabilities
        print("tools    :", caps.tools)
        print("resources:", caps.resources)
        print("prompts  :", caps.prompts)
        print("logging  :", caps.logging)


asyncio.run(main())
```

```text
tools    : list_changed=False
resources: None
prompts  : None
logging  : None
```

The high level MCPServer class behaves differently. It always declares tools and resources and prompts even if you register only tools. Those lists are simply empty. So a host should check the capability and also handle an empty list.

### 6.2 Intermediate example

Client capabilities seen from the server. The Python Client declares elicitation only when you pass an elicitation_callback. The tool reads ctx.client_capabilities and reports what the caller declared.

```python
import asyncio

from mcp import Client
from mcp.server.mcpserver import Context, MCPServer

mcp = MCPServer("inspector")


@mcp.tool()
def client_features(ctx: Context) -> str:
    """Report which optional features the calling client declared."""
    caps = ctx.client_capabilities
    declared = [name for name in ("sampling", "elicitation", "roots") if getattr(caps, name)]
    return ", ".join(declared) or "none"


async def answer_form(context, params):
    raise NotImplementedError


async def main():
    async with Client(mcp) as plain:
        print("plain client  ->", (await plain.call_tool("client_features")).content[0].text)
    async with Client(mcp, elicitation_callback=answer_form) as forms:
        print("forms client  ->", (await forms.call_tool("client_features")).content[0].text)
        print("protocol      ->", forms.protocol_version)


asyncio.run(main())
```

```text
plain client  -> none
forms client  -> elicitation
protocol      -> 2026-07-28
```

The protocol line shows that this SDK used the 2026-07-28 revision. Here the capabilities travelled in the _meta of the tools/call request itself. A server must check them on every request because a different call may come from a client with different features.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A host such as an IDE connects to many servers. It shows the resource picker only for servers that declare resources. It offers prompts as slash commands only for servers that declare prompts. If a server asks for sampling and the host did not declare it the server must fall back to another approach.

---

## 7. Code Implementation

### 7.1 Complete implementation

A small host that builds a menu from capabilities. It connects to a tools only server and to a docs server with a resource and a prompt. It lists each primitive only when the server declared it.

```python
import asyncio

import mcp_types as types
from mcp import Client
from mcp.server.lowlevel import Server
from mcp.server.mcpserver import MCPServer


async def list_tools(ctx, params):
    return types.ListToolsResult(tools=[
        types.Tool(name="ping_host", description="Ping a host",
                   input_schema={"type": "object", "properties": {"host": {"type": "string"}}}),
    ])


async def call_tool(ctx, params):
    return types.CallToolResult(content=[types.TextContent(type="text", text="up")])


net_tools = Server("net-tools", on_list_tools=list_tools, on_call_tool=call_tool)

docs = MCPServer("docs")


@docs.resource("docs://handbook")
def handbook() -> str:
    """The team handbook."""
    return "Deploys happen on Tuesdays and Thursdays."


@docs.prompt()
def explain(topic: str) -> str:
    """Explain a topic from the handbook."""
    return f"Explain {topic} using the team handbook."


async def describe(server):
    async with Client(server) as client:
        caps = client.server_capabilities
        menu = []
        if caps.tools:
            menu += [f"tool:{t.name}" for t in (await client.list_tools()).tools]
        if caps.resources:
            menu += [f"resource:{r.uri}" for r in (await client.list_resources()).resources]
        if caps.prompts:
            menu += [f"prompt:{p.name}" for p in (await client.list_prompts()).prompts]
        print(f"{client.server_info.name:<9} {menu}")


async def main():
    await describe(net_tools)
    await describe(docs)


asyncio.run(main())
```

```text
net-tools ['tool:ping_host']
docs      ['resource:docs://handbook', 'prompt:explain']
```

### 7.2 Code explanation

- client.server_capabilities holds the server's declared capabilities after connecting. A missing capability is None.
- Each list call is made only when its capability is present. The net-tools server never receives resources/list or prompts/list.
- The docs server is an MCPServer. It declares tools too but its tool list is empty so nothing is added.
- In SDK 1.x code you often saw session.initialize() returning the capabilities. In 2.x the Client connects for you and exposes them as properties.

### 7.3 Best coding practices

- Check the capability before using an optional feature.
- Also handle an empty list. A declared capability does not promise any items.
- On a server declare only what you really implement. With the low level API that happens automatically from the handlers you register.
- On a server check client capabilities before sampling or elicitation and provide a fallback.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP SDKs. They build the capabilities objects for you from what you register or pass.
- MCPServer in the Python SDK 2.x. It declares tools and resources and prompts by default. The low level Server declares only the handlers you register.

### 8.2 Frameworks

Hosts adapt their interface to capabilities. A host can hide prompt commands for servers without prompts and skip subscriptions for servers without resources subscribe.

### 8.3 Tools

MCP Inspector shows the capabilities a server declared when it connects. It is the quickest way to check what a server claims to support.

### 8.4 When to use each

Let the SDK build capabilities. Check them yourself only around optional features such as resources and prompts on the client side or sampling and elicitation on the server side.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Feature support is explicit so a host never has to guess.
- New features can be added without breaking older clients and servers.
- Servers can adapt to clients and clients can adapt to servers.

### 9.2 Drawbacks

- A declared capability says nothing about how many items exist or how well the feature works.
- A server that declares a capability it does not implement still causes failures.
- Every optional feature adds an extra check to client and server code.

### 9.3 Trade-offs

Capabilities add a little code for checks. In return MCP software built by different teams at different times can work together safely.

### 9.4 Common mistakes

- Using a feature without checking that the other side declared it.
- Declaring a capability that is not fully implemented.
- Treating a declared capability as a promise of non empty lists.
- Caching client capabilities across requests on a 2026-07-28 server. They must be read from each request.

---

## 10. Best Practices

### 10.1 Industry standards

Check declared capabilities before relying on any optional feature and declare your own accurately.

### 10.2 Optimization techniques

Turn on listChanged only if your server really sends list_changed notifications. Clients that see it may wait for those messages instead of polling.

### 10.3 Performance recommendations

In the classic protocol the exchange happens once per session so it costs almost nothing. In the 2026-07-28 revision the capabilities ride on every request. They are small JSON objects so the extra bytes do not matter next to the tool results.

---

## 11. Real Company Usage

### 11.1 Anthropic

The MCP specification published by Anthropic defines the capabilities objects for clients and servers. Claude Desktop and Claude Code use them when they connect to servers.

### 11.2 Microsoft

VS Code supports many client side MCP features such as roots and sampling and elicitation. It declares them so servers know they can use them.

### 11.3 Python SDK

The official Python SDK declares client capabilities from the callbacks you pass to Client. Pass an elicitation_callback and the client declares elicitation. Pass none and it does not.

### 11.4 Reference servers

The Everything reference server in the official servers repository declares almost every server capability. It is useful for testing how a client reacts to each one.

### 11.5 MCP Inspector

MCP Inspector shows the capabilities a server declared as soon as it connects. Developers use it to confirm what a server claims before writing a client against it.

### 11.6 Agent frameworks

Agent frameworks that use only tools from MCP servers can ignore most capabilities. Frameworks that also use resources and prompts check the capabilities before calling those methods.

### 11.7 Production architecture

A typical production host keeps one client per server and stores each server's capabilities. Its interface and its agent loop read from that store to decide what to offer.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build two servers with different capabilities and one host that adapts to both.

### 12.2 Step-by-step implementation

1. Build a low level Server that handles only tools.
2. Build an MCPServer with a resource and a prompt.
3. Write a host that prints the capabilities of each server and lists only the declared primitives.
4. Add a tool that reads ctx.client_capabilities and call it from clients with and without an elicitation_callback.
5. Confirm that no request is sent for a feature the other side did not declare.

### 12.3 Production-ready approach

For production keep feature checks in one place in the host. Log the capabilities of each server when it connects. Add tests against a tools only server so a missing feature never crashes the host.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a host that assumes every server supports resources and calls resources/list on a tools only server. Another is a server that calls sampling on a client that never declared it.

### 13.2 Debugging techniques

When a feature fails print the capabilities of both sides. Check whether the feature was declared and whether the list was simply empty.

### 13.3 Monitoring

Record which capabilities each connected server declares. Across a fleet this shows which features are worth building into the host.

### 13.4 Logging

Log the capabilities exchanged when each session starts or on each request in the 2026-07-28 revision. Mismatches are then easy to find later.

### 13.5 Security

Capabilities are claims and not proof. A server that declares a feature can still behave badly. Validate what actually comes back and never make a security decision based only on a declared capability or on clientInfo.

### 13.6 Cost optimization

Skipping requests for undeclared features avoids round trips that would only return errors.

---

## 14. Summary

### 14.1 Key takeaways

- Capabilities list the optional features a client or server supports.
- Server capabilities include tools and resources and prompts and logging and completions. Client capabilities include roots and sampling and elicitation.
- Check a capability before using the feature.

### 14.2 Important points to remember

- In the classic protocol capabilities are exchanged once in initialize. In 2026-07-28 the client sends them on every request and server/discover returns the server's.
- Declare only what you implement and handle empty lists.
- The next lesson covers the session lifecycle.

### 14.3 Quick revision

Capabilities tell each side which optional features the other supports. Check them before using a feature and declare your own accurately. The next lesson covers the session lifecycle and how a connection starts and runs and ends.

