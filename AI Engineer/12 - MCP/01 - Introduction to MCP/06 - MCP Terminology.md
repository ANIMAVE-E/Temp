# MCP Terminology

*AI Engineer › MCP › Introduction to MCP* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/mcp-terminology

The previous lesson traced the MCP workflow end to end. This lesson defines the shared vocabulary used throughout the rest of this course so every later topic can be understood without confusion.

![MCP containing host client and server and tool resource and prompt as the core vocabulary](../images/mcp-terminology/1785824411019-692304073.png)

*This diagram maps out the core MCP vocabulary covered in this lesson.*

---

## 1. Introduction

### 1.1 What is it?

MCP terminology is the small set of words the specification and the SDKs and this course use for the same things every time. It falls into four groups. Roles say who is talking: host and client and server. Primitives say what a server offers: tools and resources and prompts. Messages say how they talk: requests and responses and notifications over JSON-RPC. Lifecycle words say when they talk: connection and initialization and session.

There are also a few features that flow the other way from client to server. These are sampling and roots and elicitation. You will meet them properly in later modules but you should recognise the names now.

### 1.2 Why does it exist?

A shared vocabulary lets developers and documentation and this course talk about MCP precisely. The specification uses these exact words in its method names such as tools/call and resources/read. So knowing the terms also means you can read raw MCP traffic and logs.

### 1.3 Why should you learn it?

Every remaining lesson in this course assumes familiarity with these terms so getting them clear now avoids confusion later.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Medicine has precise shared terms like diagnosis and prognosis letting doctors communicate exactly without confusion. MCP has its own precise shared terms letting developers communicate about hosts clients servers tools resources and prompts without ambiguity.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Two engineers at a Hyderabad fintech review a design. One says the server should expose the account statement as a tool. The other hears tool and assumes the model will decide when to fetch statements. She actually meant read only data the app attaches when the user opens a chat. That is a resource. The mix up costs a week of rework. Precise MCP terms would have caught it in the first meeting.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a shared vocabulary reading MCP documentation or discussing MCP designs with a team becomes much harder and more error-prone.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Group | Meaning |
|---|---|---|
| Host | Role | The AI application the user works in such as Claude Desktop or an IDE or your own app. It owns one or more clients |
| Client | Role | A connector inside the host that keeps one connection to one server |
| Server | Role | A program that exposes tools and resources and prompts to clients |
| Tool | Server primitive | A model controlled action the model can decide to call such as get_weather |
| Resource | Server primitive | Application controlled data identified by a URI that the host can read and attach as context |
| Prompt | Server primitive | A user controlled template the user picks to start a task |
| Sampling | Client feature | The server asks the client to run a model completion for it |
| Roots | Client feature | The client tells the server which folders or URIs it may work within |
| Elicitation | Client feature | The server asks the user for extra input through the client |
| Request | Message | A JSON-RPC message with an id and a method that expects a response |
| Response | Message | The reply to a request carrying the same id and either a result or an error |
| Notification | Message | A JSON-RPC message with a method but no id. It expects no reply |
| Transport | Connection | How bytes move between client and server: stdio for local servers or Streamable HTTP for remote ones |
| Capabilities | Lifecycle | The features each side declares during initialization such as tools or sampling |
| Session | Lifecycle | A connection after the initialize handshake has finished and capabilities are agreed |

### 3.2 Fundamental principles

The terms stack in layers. The host contains clients. Each client talks to one server. The server offers primitives. Every exchange between a client and a server is a request with its response or a one way notification. All of it happens inside a session that starts with initialization.

![MCP containing host client and server with server containing tool resource and prompt](../images/mcp-terminology/1785799987812-472342822.png)

*This full term map is exactly the vocabulary structure every later lesson in this course builds on.*

### 3.3 Important components

1. The three roles: host and client and server already covered in earlier lessons and in depth in Module 2.
2. The three server primitives: tool and resource and prompt covered here and each in its own module from Module 6 to Module 8.
3. The client features: sampling and roots and elicitation introduced here and used in later modules.
4. The message types: request and response and notification covered here and in depth in Module 4.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify the role: is this the host or a client or a server?
> - If it is something a server offers identify the primitive: tool or resource or prompt.
> - Identify the message: request with a response or a notification.
> - Identify the lifecycle stage: initialization or normal operation or shutdown.
> - Use the four answers together to describe any MCP interaction precisely.

### 4.2 Internal processing

The key difference between the three primitives is who decides when they are used.

| Primitive | Who controls it | Typical example | Method used |
|---|---|---|---|
| Tool | The model decides to call it | get_weather or create_ticket | tools/call |
| Resource | The host application decides what to attach | config://settings or file:///notes.md | resources/read |
| Prompt | The user picks it | A packing list template | prompts/get |

![Tool as a model controlled action resource as application controlled data and prompt as a user controlled template](../images/mcp-terminology/1785799989226-960644986.png)

*This distinction between who controls each primitive is exactly what separates tools resources and prompts and it will matter throughout every later module covering them individually.*

### 4.3 Data flow

A request carries an id and a method and expects exactly one response. The response carries the same id so the client can match it. A notification has a method but no id so nobody replies to it. Here is one of each as raw JSON-RPC.

```json
{"jsonrpc": "2.0", "id": 7, "method": "tools/call", "params": {"name": "get_weather", "arguments": {"city": "Shimla"}}}

{"jsonrpc": "2.0", "id": 7, "result": {"content": [{"type": "text", "text": "Shimla: 9 C and foggy"}], "isError": false}}

{"jsonrpc": "2.0", "method": "notifications/tools/list_changed"}
```

![A request expecting a reply which is a response and a notification not expecting any reply described as fire and forget](../images/mcp-terminology/1785799990800-704417494.png)

*This distinction between request-response pairs and one-way notifications is exactly the vocabulary Module 4 builds on when covering the communication protocol in depth.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A connection becomes a session once initialization finishes. The client sends an initialize request with its protocol version and capabilities. The server replies with its own capabilities. The client then sends the notifications/initialized notification. Only after that do normal requests such as tools/list begin.

![A connection becoming a session after capability negotiation](../images/mcp-terminology/1785799992202-969713297.png)

*This distinction between a raw connection and a fully initialized session is exactly the vocabulary used in the session lifecycle lesson later in Module 2.*

### 5.2 Component interaction

1. This terminology underlies every module in this course from architecture through production deployment.
2. Module 2 covers host and client and server and tools and resources and prompts in much greater individual depth.
3. The next lesson covers the MCP ecosystem: the broader landscape of SDKs and servers and tools built around this vocabulary.

### 5.3 Scalability considerations

Precise terminology becomes more valuable as a system grows since larger teams need shared vocabulary to avoid miscommunication.

### 5.4 Where it fits in production

Production documentation incident reports and design discussions all rely on this shared vocabulary to stay precise and unambiguous.

---

## 6. Examples

### 6.1 Beginner example

A server lets the model search a folder for files by name. The model decides when to run the search so this is a tool. The same server exposes the contents of one fixed README as file:///project/README.md. The host attaches it as context so that is a resource.

### 6.2 Intermediate example

A server offers both a notes://today resource and a write_note tool. Reading today's notes is data the host can attach so it is a resource. Writing a note changes something and the model chooses when to do it so it is a tool. A good rule: anything with side effects should be a tool and not a resource.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team designing a new MCP server for its HR system writes a one page design document. It lists leave_balance as a resource and apply_leave as a tool and monthly_summary as a prompt. It also notes that the server sends notifications/resources/updated when a balance changes. Everyone reading it knows exactly how each piece will behave before any code is written.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a runnable server that offers one tool and one resource and one prompt. A client connects to it in memory and uses each one with the matching request. It uses the MCP Python SDK version 2 where the server class is called MCPServer. In version 1 it was FastMCP from mcp.server.fastmcp.

```python
import asyncio
import json

from mcp import Client
from mcp.server.mcpserver import MCPServer

server = MCPServer("weather-desk")
WEATHER = {"Pune": "31 C and clear", "Shimla": "9 C and foggy"}


@server.tool()
def get_weather(city: str) -> str:
    """Get the current weather for a city."""
    return f"{city}: {WEATHER.get(city, 'no data')}"


@server.resource("config://settings", mime_type="application/json")
def get_settings() -> str:
    """Units and default city for this server."""
    return json.dumps({"units": "celsius", "default_city": "Pune"})


@server.prompt()
def packing_list(city: str) -> str:
    """Ask for a packing list based on the weather in a city."""
    return f"Check the weather in {city} and suggest a short packing list."


async def main():
    async with Client(server) as client:
        tools = await client.list_tools()
        resources = await client.list_resources()
        prompts = await client.list_prompts()
        print("tools:", [t.name for t in tools.tools])
        print("resources:", [str(r.uri) for r in resources.resources])
        print("prompts:", [p.name for p in prompts.prompts])

        result = await client.call_tool("get_weather", {"city": "Shimla"})
        print("tool result:", result.content[0].text)

        settings = await client.read_resource("config://settings")
        print("resource contents:", settings.contents[0].text)

        prompt = await client.get_prompt("packing_list", {"city": "Shimla"})
        print("prompt message:", prompt.messages[0].content.text)


asyncio.run(main())
```

Running the file prints this output.

```text
tools: ['get_weather']
resources: ['config://settings']
prompts: ['packing_list']
tool result: Shimla: 9 C and foggy
resource contents: {"units": "celsius", "default_city": "Pune"}
prompt message: Check the weather in Shimla and suggest a short packing list.
```

### 7.2 Code explanation

1. MCPServer creates a server: the role that exposes capabilities to clients.
2. The @server.tool() decorator defines a tool: a model controlled action. The function name and type hints become the tool name and input schema.
3. The @server.resource() decorator defines a resource: application controlled data at the URI config://settings.
4. The @server.prompt() decorator defines a prompt: a user controlled template with a city argument.
5. Client opens a session. Opening it runs the initialize handshake. Each list and call and read and get line then sends one request and waits for its response.

### 7.3 Best coding practices

1. Use the exact MCP terms in docstrings and design documents.
2. Do not make something a tool if it is plain read only context. Make it a resource so the host stays in control.
3. Put anything with side effects such as writes or payments behind a tool so the host can ask the user for approval.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

1. The official MCP specification at modelcontextprotocol.io: the authoritative source for all terminology in this lesson.
2. The official MCP SDKs: they use these exact words in their class and method names such as list_tools and read_resource and get_prompt.

### 8.2 Frameworks

The Python SDK's MCPServer and the standalone FastMCP framework use this terminology directly in their decorator names: tool and resource and prompt.

### 8.3 Tools

MCP Inspector shows a connected server's capabilities in separate Tools and Resources and Prompts tabs and also shows the raw notifications it receives.

### 8.4 When to use each

Refer back to this lesson whenever a later lesson uses a term that feels unclear.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Gives every MCP developer and document a shared unambiguous vocabulary.
- Makes it easier to read official documentation and specification text.

### 9.2 Drawbacks

1. Some terms overlap with general software words. Resource and server and session mean something more specific in MCP than in everyday use.
2. Learning precise terminology takes some upfront investment before it becomes natural.

### 9.3 Trade-offs

Precise terminology trades a small amount of upfront learning effort for much clearer communication later.

### 9.4 Common mistakes

1. Confusing a tool with a resource. Both are server capabilities but the model controls one and the application controls the other.
2. Using the word server loosely to mean the host application instead of the actual MCP server.
3. Thinking a client is the whole AI app. The app is the host and it may contain many clients.
4. Expecting a reply to a notification. Notifications never get a response.

---

## 10. Best Practices

### 10.1 Industry standards

Official MCP documentation and specification text consistently use this exact terminology so following it keeps your own writing aligned with the standard.

### 10.2 Optimization techniques

Use this precise vocabulary in code reviews and design documents to speed up communication within a team.

### 10.3 Performance recommendations

Correct primitives do affect performance. A large file exposed as a resource is read only when the host needs it. The same data returned from a tool on every call fills the model's context and costs tokens each time.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemini CLI configures MCP servers in its settings file under an mcpServers block and lists the tools each server provides.

### 11.2 OpenAI

OpenAI's Agents SDK names its MCP classes after the transports in this lesson such as MCPServerStdio and MCPServerStreamableHttp.

### 11.3 Anthropic

Anthropic wrote the original specification. Claude Desktop reads its servers from an mcpServers block in claude_desktop_config.json and shows each server's tools and resources and prompts separately.

### 11.4 GitHub

The GitHub MCP server groups its many tools into toolsets such as issues and pull requests so a host can enable only the tools it needs.

### 11.5 Amazon

The open source AWS MCP servers published under awslabs document each server by the tools and resources it exposes using the same MCP terms.

### 11.6 Microsoft

VS Code configures MCP servers in an mcp.json file. Microsoft's C# SDK marks tools with McpServerTool attributes that mirror the tool term.

### 11.7 Production architecture

Production design documents and incident postmortems for MCP systems rely on this shared vocabulary to stay precise.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Write a short design document for a simple MCP server using precise terminology to describe every capability.

### 12.2 Step-by-step implementation

1. List every capability your server will expose.
2. Classify each one as a tool resource or prompt.
3. Describe the message types request response or notification involved in using each capability.
4. Review the document for any imprecise or ambiguous term usage.

### 12.3 Production-ready approach

A production-ready approach documents every server capability using this precise terminology before implementation begins.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug source is a developer implementing a tool when a resource would have been the more correct primitive causing confusing AI model behavior.

### 13.2 Debugging techniques

When debugging unexpected AI model behavior check whether a capability was implemented using the correct primitive for its intended control model.

### 13.3 Monitoring

Dashboards tracking MCP usage typically break metrics down by these exact terms: tool calls and resource reads and prompt gets per server.

### 13.4 Logging

Structured logs should record the method name such as tools/call and the request id. The id links every request to its response which makes slow or failed calls easy to find.

### 13.5 Security

Security reviews rely on precise terminology. Tools need the strictest checks because the model can trigger them. Resources need read access rules. Sampling needs limits because a server is asking to use your model.

### 13.6 Cost optimization

Precise vocabulary is not itself a cost factor but clearer team communication reduces wasted engineering time overall.

---

## 14. Summary

### 14.1 Key takeaways

1. MCP has a precise shared vocabulary covering roles and primitives and messages and the lifecycle.
2. Host and client and server describe the roles.
3. Tool and resource and prompt describe the three server primitives each with a different controller: model and application and user.
4. Sampling and roots and elicitation are features a client can offer to a server.

### 14.2 Important points to remember

1. A request has an id and gets one response with the same id. A notification has no id and gets no reply.
2. A connection becomes a session after the initialize handshake.
3. This vocabulary underlies every remaining lesson in this course.
4. The next lesson covers the MCP ecosystem: the broader landscape built around this vocabulary.

### 14.3 Quick revision

MCP terminology defines a precise shared vocabulary for roles and primitives and messages and the lifecycle that the rest of this course relies on. The next lesson covers the MCP ecosystem and explores the broader landscape of SDKs and servers and tools built around this vocabulary.

