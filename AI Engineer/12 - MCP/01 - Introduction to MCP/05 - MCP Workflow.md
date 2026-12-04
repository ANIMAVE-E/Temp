# MCP Workflow

*AI Engineer › MCP › Introduction to MCP* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-workflow

The previous lesson covered MCP architecture: the host client and server layers. This lesson traces exactly what happens end to end from connection to tool invocation when these three layers work together.

![Connect discover invoke and respond the four stage MCP workflow cycle](../images/mcp-workflow/1785824402375-460771573.png)

*This diagram shows the four stage cycle every MCP interaction follows: connect discover invoke and respond.*

---

## 1. Introduction

### 1.1 What is it?

The MCP workflow is the sequence a client and server go through: connect and agree on a protocol version and capabilities then discover what the server offers then invoke tools as the model needs them and finally close the connection.

### 1.2 Why does it exist?

This workflow exists so that every MCP client and server follow the same predictable sequence no matter who built them. A client written by one company can talk to a server written by another because both know what message comes first and what each reply contains.

### 1.3 Why should you learn it?

Understanding this exact sequence makes debugging a broken connection or a failed tool call far easier since you know exactly which step to check first.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Booking a hotel room follows a predictable sequence: check availability confirm the room details then complete the booking. MCP's workflow follows a similarly predictable sequence: connect discover what is available then invoke a specific tool.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Without a defined workflow one team's client might try to call a tool before ever checking what the server actually offers causing confusing failures. A standard workflow prevents this by defining discovery as a required step before invocation.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Knowing the exact workflow sequence helps you quickly identify whether a problem is happening during connection discovery or invocation.

---

## 3. Core Concepts

### 3.1 Key terminology

| Step | What Happens | Messages |
|---|---|---|
| Connect | The client starts a local server process or opens an HTTP connection to a remote server | Transport level only |
| Initialize | Client and server agree on a protocol version and exchange capabilities and names | initialize request then notifications/initialized (or server/discover in the 2026-07-28 revision) |
| Discover | The client asks what tools and resources and prompts the server offers | tools/list and resources/list and prompts/list |
| Invoke | The client calls a specific tool and receives a result | tools/call |
| Close | The client ends the session by closing the transport | Closing stdin for stdio or ending the HTTP session |

### 3.2 Fundamental principles

In the handshake revisions of the specification (2024-11-05 up to 2025-11-25) the client sends an initialize request with the latest protocol version it supports and its capabilities and its name. The server replies with the version it will use and its own capabilities and name. The client then sends a notifications/initialized message and the session is ready. Here is that exchange followed by discovery and one tool call:

```text
--> {"jsonrpc": "2.0", "id": 1, "method": "initialize",
     "params": {"protocolVersion": "2025-11-25", "capabilities": {"elicitation": {}},
                "clientInfo": {"name": "my-host", "version": "1.0"}}}
<-- {"jsonrpc": "2.0", "id": 1,
     "result": {"protocolVersion": "2025-11-25", "capabilities": {"tools": {"listChanged": true}},
                "serverInfo": {"name": "weather", "version": "1.0"}}}
--> {"jsonrpc": "2.0", "method": "notifications/initialized"}
--> {"jsonrpc": "2.0", "id": 2, "method": "tools/list"}
<-- {"jsonrpc": "2.0", "id": 2,
     "result": {"tools": [{"name": "get_temperature",
                           "description": "Return today's temperature for an Indian city.",
                           "inputSchema": {"type": "object",
                                           "properties": {"city": {"type": "string"}},
                                           "required": ["city"]}}]}}
--> {"jsonrpc": "2.0", "id": 3, "method": "tools/call",
     "params": {"name": "get_temperature", "arguments": {"city": "Bhopal"}}}
<-- {"jsonrpc": "2.0", "id": 3,
     "result": {"content": [{"type": "text", "text": "Bhopal: 24 C"}], "isError": false}}
```

The 2026-07-28 revision removes this handshake. A client may call server/discover to learn the server's supported versions and capabilities and then every request carries the chosen version and the client's capabilities in its _meta field. The Python SDK 2.x tries discovery first and falls back to initialize for servers that only know the older revisions. Either way the later steps are the same.

![A client connecting to a server the server responding with capabilities and the client marking the connection ready](../images/mcp-workflow/1785799910685-849806330.png)

*This connect and initialize sequence is exactly the first stage every MCP workflow goes through before anything else can happen.*

### 3.3 Important components

- Connection and initialization: the first stage that fixes the protocol version and the features both sides may use.
- Discovery: the second stage that tells the host which tools and resources and prompts exist and what arguments each tool takes.
- Invocation: the third stage repeated many times. Each call returns content and an isError flag.
- Shutdown: closing the transport when the host no longer needs the server.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The client connects and the two sides agree on a protocol version and capabilities.
> - The client sends tools/list and the server responds with each tool's name and description and input schema.
> - The host gives those tool definitions to the model along with the user's message.
> - When the model decides to use a tool the host sends tools/call through the client with the model's arguments.
> - The server runs the tool and returns content. The host adds the result to the conversation and the model writes its answer or calls another tool.
> - When the session ends the client closes the transport.

### 4.2 Internal processing

After initialization the client sends tools/list and the server responds with its tools. If the server declared listChanged for tools it can later send notifications/tools/list_changed and the client lists again. Large servers can split results into pages using a cursor.

![A client sending a list tools request to a server the server responding with a tool list and the client passing tools available to the host](../images/mcp-workflow/1785799912134-164385888.png)

*This discovery exchange is exactly the second stage of the workflow giving the host full knowledge of what the server can do.*

### 4.3 Data flow

When a user asks a question the model may decide to call a tool. The client sends tools/call and the server runs it. If the tool itself fails the server still returns a normal result with isError set to true and an error message so the model can read it and try something else. Protocol problems such as malformed requests come back as JSON-RPC errors instead.

![A user asking a question the AI model deciding to call a tool the client sending a call tool request the server running the tool the client receiving the result and the AI model using the result](../images/mcp-workflow/1785799913568-262678348.png)

*This invocation sequence is exactly the third and most frequently repeated stage of the workflow during an actual conversation.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Every MCP interaction follows this same four stage cycle: connect discover invoke and respond.

![Connect discover invoke and respond the four stage cycle of every MCP interaction](../images/mcp-workflow/1785799915145-673027250.png)

*This simplified four stage view is exactly the mental model worth keeping in mind whenever reasoning about how an MCP system behaves end to end.*

### 5.2 Component interaction

- Session Lifecycle in Module 2 examines connection state and shutdown in more depth.
- Request-Response Flow in Module 3 and the JSON-RPC lessons in Module 4 examine the exact message structure behind each step.
- The next lesson covers MCP terminology defining the vocabulary used throughout the rest of this course.

### 5.3 Scalability considerations

Discovery happens once per connection and again only when the server signals a change so the cost of listing tools is not paid before every call. A host connected to many servers runs the handshake and discovery for each one so startup time grows with the number of servers. Hosts often connect to servers in parallel to keep startup fast.

### 5.4 Where it fits in production

This exact workflow runs every time a production AI application connects to an MCP server whether that happens once at startup or repeatedly across a long session.

---

## 6. Examples

### 6.1 Beginner example

Connect to a single weather server and print the agreed protocol version and the server's name and its tools. This is the first half of the code in section 7.

### 6.2 Intermediate example

Run a full invoke cycle: one successful call and one call where the tool reports an error and one call to a tool name that does not exist. Watch how each comes back with is_error so the host can pass the message to the model.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A coding assistant connects to a file system server discovers a read_file tool and later invokes it when the AI model needs to read a specific file to answer a question all following this exact same workflow.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the full workflow with logging at each stage. It runs twice: once in the default auto mode (which uses the 2026-07-28 discovery path) and once in legacy mode (which forces the initialize handshake).

```python
import asyncio
import logging

from mcp import Client
from mcp.server.mcpserver import MCPServer
from mcp.server.mcpserver.exceptions import ToolError

logging.getLogger("mcp").setLevel(logging.CRITICAL)

server = MCPServer("weather")


@server.tool()
def get_temperature(city: str) -> str:
    """Return today's temperature for an Indian city."""
    readings = {"Bhopal": 24, "Chennai": 29}
    if city not in readings:
        raise ToolError(f"No reading for {city}. Try Bhopal or Chennai.")
    return f"{city}: {readings[city]} C"


async def run_workflow(mode: str):
    async with Client(server, mode=mode) as client:
        print(f"[connect] mode={mode} protocol version={client.protocol_version}")
        caps = client.server_capabilities
        print(f"[capabilities] server name={client.server_info.name} tools={caps.tools is not None}")

        listed = await client.list_tools()
        print(f"[discover] tools={[tool.name for tool in listed.tools]}")

        result = await client.call_tool("get_temperature", {"city": "Bhopal"})
        print(f"[invoke] {result.content[0].text} is_error={result.is_error}")

        failed = await client.call_tool("get_temperature", {"city": "Shimla"})
        print(f"[invoke] is_error={failed.is_error} {failed.content[0].text}")

        missing = await client.call_tool("get_humidity", {"city": "Bhopal"})
        print(f"[invoke] is_error={missing.is_error} {missing.content[0].text}")
    print("[close] session closed")


async def main():
    await run_workflow("auto")
    await run_workflow("legacy")


asyncio.run(main())
```

Output:

```text
[connect] mode=auto protocol version=2026-07-28
[capabilities] server name=weather tools=True
[discover] tools=['get_temperature']
[invoke] Bhopal: 24 C is_error=False
[invoke] is_error=True Error executing tool get_temperature: No reading for Shimla. Try Bhopal or Chennai.
[invoke] is_error=True Unknown tool: get_humidity
[close] session closed
[connect] mode=legacy protocol version=2025-11-25
[capabilities] server name=weather tools=True
[discover] tools=['get_temperature']
[invoke] Bhopal: 24 C is_error=False
[invoke] is_error=True Error executing tool get_temperature: No reading for Shimla. Try Bhopal or Chennai.
[invoke] is_error=True Unknown tool: get_humidity
[close] session closed
```

### 7.2 Code explanation

- Entering async with Client(...) performs connect and initialize. The SDK fills protocol_version and server_info and server_capabilities so you never call initialize yourself with this class.
- list_tools is the discover stage and call_tool is the invoke stage.
- ToolError lets the tool return a clear message. The client receives it as a result with is_error=True rather than an exception so the model can read the message and recover.
- Calling a tool the server does not have also comes back with is_error=True in this SDK. Check tool names against discovery results before calling.
- Leaving the async with block closes the session. The mcp logger is silenced only to keep the printed output short.

### 7.3 Best coding practices

- Let the SDK's Client run the handshake. If you use the lower level ClientSession call initialize before any other request.
- Keep discovery results for the life of a connection and refresh them on a list changed notification.
- Check is_error on every result and pass error text back to the model instead of crashing.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official MCP Python SDK provides Client with list_tools and call_tool and the lower level ClientSession with an explicit initialize method.
- The official TypeScript SDK and the other official SDKs provide equivalent methods.

### 8.2 Frameworks

The Python SDK's MCPServer class (FastMCP in SDK 1.x) handles the server side of this workflow: it answers the handshake and builds tools/list from your decorated functions and turns exceptions into isError results.

### 8.3 Tools

The MCP Inspector lets you step through connect and discover and invoke by hand against a real server and shows every message in its history panel.

### 8.4 When to use each

Use the SDK's session methods directly when building a custom host application that needs fine control over this workflow.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides a predictable consistent sequence every MCP client and server follows.
- Separates discovery from invocation letting a host know what is available before committing to a specific call.

### 9.2 Drawbacks

- Adds a small amount of upfront latency during connection and discovery before any tool can be invoked.
- A server whose available tools change over time needs a way to signal that covered later under notifications.

### 9.3 Trade-offs

This workflow trades a small amount of upfront connection overhead for a much more predictable and debuggable interaction pattern.

### 9.4 Common mistakes

- Using the low level ClientSession and sending tools/call before initialize has completed.
- Re-running tools/list before every single tool call instead of keeping the result for the connection.
- Treating a result with isError true as a success because no exception was raised.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice follows this exact connect discover invoke sequence for every MCP client implementation.

### 10.2 Optimization techniques

Cache discovery results and only refresh them when the server signals a change rather than repeating discovery unnecessarily.

### 10.3 Performance recommendations

Keep a connection open across a full session instead of reconnecting for every individual tool call.

---

## 11. Real Company Usage

### 11.1 Google

Gemini CLI connects to its configured MCP servers at startup and its /mcp command lists each server with its connection status and discovered tools.

### 11.2 OpenAI

The OpenAI Agents SDK lists tools from each MCP server when the agent runs. Its MCP server classes take a cache_tools_list option that keeps the discovered list between runs and an invalidate_tools_cache method to refresh it.

### 11.3 Anthropic

Claude Code connects to its configured servers and its /mcp command shows which servers connected and which failed. The Claude API MCP connector runs discovery and tool calls against a remote server inside a single Messages API request.

### 11.4 MCP Inspector

The official MCP Inspector from the Model Context Protocol project connects to a server and shows the result of each stage: the negotiated capabilities and then the tools and resources and prompts lists and then the results of calls you make by hand.

### 11.5 Amazon

Amazon Bedrock AgentCore Gateway puts many APIs behind one MCP endpoint so a host runs a single connect and discover sequence instead of one per API.

### 11.6 Microsoft

VS Code's MCP: List Servers command shows each configured server's state and lets you open its output log which records the connection and discovery steps.

### 11.7 Production architecture

A production system typically runs the connect and discover stages once at startup then repeats the invoke stage many times throughout a session.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a client that logs each stage of the workflow as it happens: connect discover and invoke.

### 12.2 Step-by-step implementation

1. Build a simple MCP server exposing one tool.
2. Write a client that connects and logs when initialization completes.
3. Call list_tools and log the discovered tools.
4. Call the tool and log the final result received.

### 12.3 Production-ready approach

A production-ready approach handles failures at each stage separately since a connection failure needs different handling than a failed tool invocation.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is attempting to invoke a tool that discovery never actually returned usually due to a typo in the tool name.

### 13.2 Debugging techniques

When a workflow fails check which stage it failed at first: connection discovery or invocation each point to a different root cause.

### 13.3 Monitoring

Track how long each stage takes separately since a slow connection stage points to a different issue than a slow invocation stage.

### 13.4 Logging

Log the transition between each workflow stage making it easy to see exactly where an interaction is at any given moment.

### 13.5 Security

Before showing a new server's tools to the model check that the server is one you configured and expected. Show the user which server each tool comes from and ask for approval before calls that change data. Treat tool descriptions and tool results as untrusted text because they go straight into the model's context.

### 13.6 Cost optimization

Avoid repeating the discovery stage unnecessarily since each discovery call adds a small amount of avoidable overhead.

---

## 14. Summary

### 14.1 Key takeaways

- The MCP workflow follows four stages: connect discover invoke and respond.
- Discovery happens once per connection giving the host full knowledge of available tools.
- Invocation is the stage repeated most often during an actual conversation.

### 14.2 Important points to remember

- Always initialize a connection before attempting discovery or invocation.
- Cache discovery results rather than repeating them before every tool call.
- The next lesson covers MCP terminology defining the vocabulary used throughout the rest of this course.

### 14.3 Quick revision

The MCP workflow follows a predictable connect discover invoke and respond cycle giving every client and server a shared consistent sequence to follow. The next lesson covers MCP terminology defining the vocabulary used throughout the rest of this course.

